/* target: ovr182 */
/* td286: seg064 */
/* td286 bc30: seg068 */
/* tdw: seg020_0000 */
/* opts: -mm -O -d -Y -Z */
/* also target: ovr183 */
/* tdw bc30: seg024_0000 */
/* td bc30: ovr192 ovr193 */
/* INSPECT.C: Inspector windows, which show a value and its parts: one on each line, and the type of the selected one at
   the bottom. The functions of the panes are in an overlay of their own, ovr183 */
#include <dos.h>
#include "COMMANDS.H"
#include "ASK.H"
#include "UNMANGLE.H"
#include "EXPR.H"
#include "OVERLAYS.H"
#include "PASUNITS.H"
#include "BREAKWIN.H"
#include "WATCHES.H"
#include "INSPECT.H"
#include "CLASSWIN.H"
#include "CPUWIN.H"
#include "MODWIN.H"
#include "STACKWIN.H"
#include "TEXTS.H"
#ifdef BC30
#include "CLIPBRD.H"
#endif

typedef struct {
	int type;
	address at;			/* the value */
	address context;		/* where NAME is worked out */
	list *members;			/* of a class: a classMember for each of the data members; else 0 */
	listPane *parts;		/* line 1 is the value itself, the others are its parts */
	char *name;			/* its expression, or a name to show */
	char kind;			/* IK_ */
	int first;			/* the first element that shows, ... */
	unsigned count;			/* ... and how many the user has asked for; or 0 */
	int lineCount;
	list *methods;			/* of a class: a classMember for each of the functions; else 0 */
	listPane *methodLines;
	unsigned char inherited;	/* those of the parents show, too */
	unsigned char typePane;		/* number of the pane at the bottom */
	int again;			/* NAME is worked out again when the program has run */
	char stale;			/* that has to be done */
	char where;			/* AT_ */
	unsigned mask;			/* with AT_BITS */
	extended constant;		/* with AT_CONSTANT: AT points to this copy of the value */
	typeBuffer *ownTypes;		/* the debugger's own types, when TYPE is one of them */
	int castOffset;			/* where the class that it was cast to lies in the object */
	int realType;			/* before the cast */
} inspector;

#define IK_SCALAR	0		/* it has no parts */
#define IK_OTHER	1		/* an array, a function, a set ... */
#define IK_POINTER	2		/* to something without members */
#define IK_STRUCT	3
#define IK_TO_STRUCT	4
#define IK_CLASS	5
#define IK_TO_CLASS	6

#define PARTS_PANE	1
#define METHODS_PANE	2		/* only when the methods show */

/* the arguments of newFunctionPane() for a list that only has lines and their number */
#ifdef BC30
#define PANE_OF(text, count)	(lineText)(text), (lineCounter)(count), 0
#else
#define PANE_OF(text, count)	(lineText)(text), 0, (lineCounter)(count)
#endif

#define ASK_VARIABLE	27		/* headings: "Enter variable to inspect" */
#define ASK_CAST	28		/* "Enter type cast" */
#define VALUE_HELP	BY_VERSION(152, 154)

/* what the Data menu, and the local menu's "New expression", inspect; and what was typed before, for the prompts.
   match: each compiler lays these out by a sum over the name, and the names give both programs their order */
#if defined(BC30) && !defined(TD286)	/* match: the order of the variables */
int rangeStart;
static list *lastNewValues;
int rangeCount;				/* the answer to askElements() */
static list *inspectHistory;
static int inspectionType;
static address evaluatedPlace;
static char resultIsWhere;
static list *typedCastNames;
#else
static list *typedCastNames;
static char resultIsWhere;
static address evaluatedPlace;
static int inspectionType;
static list *inspectHistory;
int rangeCount;				/* the answer to askElements() */
static list *lastNewValues;
int rangeStart;
#endif

/* copies the debugger's own types that TYPE is made of */
#if defined(BC30) && !defined(TD286)		/* match: how the two constants are put together */
#define OWN_SIZE(type)		(((unsigned)(type) + (1 - FIRST_OWN_TYPE)) * sizeof(typeBuffer))
#else
#define OWN_SIZE(type)		(((unsigned)(type) - FIRST_OWN_TYPE + 1) * sizeof(typeBuffer))
#endif
#define isOwnType(type)		((unsigned)(type) >= FIRST_OWN_TYPE)

/* the panes are set whenever it is known what a window will show */
#define SET_PANES(w, function)	((w)->arrange = (w)->type->arrange = (function))
typedef void (far *arranger)(window *w);
/* the panes when no methods show */
#if defined(TDW) || defined(TD286)
#define LAYOUTS
#define LAYOUT(kind)	((kind) ? placeWithType : arrangeSimpleValue)
#else
/* match: TD.EXE reads both addresses from memory, a pair for each of the three functions that choose between them */
#define LAYOUTS		static arranger parts = placeWithType, value = arrangeSimpleValue;
#define LAYOUT(kind)	((kind) ? parts : value)
#endif

#ifdef BC30				/* match: the order of the entries */
#ifdef TD286
static
#endif
void far pascal partName(window *w, char *to, int class);
int far inspectSelectedPart(window *w);
int far changePart(window *w);
int far changeRange(window *w);
int far descendThePart(window *w);
int far newExpression(window *w);
int far changeType(window *w);
int far toggleInheritedMembers(void);
int far hierarchyOfType(window *w);
int far toggleMethodPanes(void);
char * far parentsYesOrNo(void);
char * far methodsText(void);
int far setInspectorPanes(window *w);

char * far partLineAt(int n, window *w);
int far countPartLines(window *w);
char * far methodsLineText(int n, window *w);
int far countMethods(window *w);
void far showPartType(window *w, int what);
int far pascal classifyType(int type, unsigned count, char where);
void far pascal forgetMembers(inspector *i);
void far pascal collectLists(inspector *i);
int far hasClassMembers(int kind, int count);
void far showPartList(window *w, int what);
int far partsKey(window *w, int key);
void far clipPart(window *w, int what);
int far markParts(window *w, int what);
void far showTheMethods(window *w, int what);
int far methodKey(window *w, int key);
int far selectMethods(window *w, int what);
void far arrangeSimpleValue(window *w);
void far placeWithType(window *w);
void far addMethodsPanes(window *w);
void far closeInspectorData(window *w);
#else
int far changeRange(window *w);
int far changePart(window *w);
int far inspectSelectedPart(window *w);
int far descendThePart(window *w);
int far newExpression(window *w);
int far changeType(window *w);
int far toggleMethodPanes(void);
char * far methodsText(void);
int far toggleInheritedMembers(void);
char * far parentsYesOrNo(void);
int far hierarchyOfType(window *w);
void far showPartList(window *w, int what);
int far partsKey(window *w, int key);
int far markParts(window *w, int what);
void far showPartType(window *w, int what);
void far showTheMethods(window *w, int what);
int far methodKey(window *w, int key);
int far selectMethods(window *w, int what);
void far closeInspectorData(window *w);
void far arrangeSimpleValue(window *w);
int far pascal classifyType(int type, unsigned count, char where);
int far hasClassMembers(int kind, int count);
void far pascal collectLists(inspector *i);
void far pascal forgetMembers(inspector *i);
#endif

char methodsShow = 1;			/* "Methods" of the local menu: classes have a pane with them */
char descendText[] = "Descend";
char newExpressionText[] = "New expression";

extern menuItem MENU_FAR valueItems[], MENU_FAR classItems[], MENU_FAR methodItems[];
menu MENU_FAR valueMenu = { valueItems, 0, 0, 0, ML_BAR, 'C' - '@' };
menuItem MENU_FAR valueItems[] = {
	{ rangeText, 'R', changeRange, 0, MF_ASKS, BY_VERSION(340, 351), 0, 0, MI_CLOSES, 36 },
	{ changeText, 'C', changePart, 0, MF_ASKS, BY_VERSION(242, 244), 0, 1, MI_CLOSES, 37 },
	{ inspectText, 'I', inspectSelectedPart, 0, 0, BY_VERSION(241, 243), 0, 0, MI_CLOSES, 41 },
	{ descendText, 'D', descendThePart, 0, 0, BY_VERSION(243, 245), 0, 0, MI_CLOSES, 42 },
	{ newExpressionText, 'N', newExpression, 0, MF_ASKS, BY_VERSION(359, 370), 0, 0, MI_CLOSES, 43 },
	{ "Type cast", 'T', changeType, 0, MF_ASKS, BY_VERSION(244, 246), 0, 0, MI_CLOSES, 44 },
	{ 0 }
};
menu MENU_FAR classMenu = { classItems, 0, 0, 0, ML_BAR, 'C' - '@' };
menuItem MENU_FAR classItems[] = {
	{ rangeText, 'R', changeRange, 0, MF_ASKS, BY_VERSION(340, 351), 0, 0, MI_CLOSES, 36 },
	{ changeText, 'C', changePart, 0, MF_ASKS, BY_VERSION(242, 244), 0, 0, MI_CLOSES, 37 },
	{ "Methods             ", 'M', (menuCommand)toggleMethodPanes, methodsText, 0, BY_VERSION(536, 546), 0, 0, MI_SETTING, 38 },
	{ showInheritedText, 'S', (menuCommand)toggleInheritedMembers, parentsYesOrNo, 0, BY_VERSION(538, 548), 0, 1, MI_SETTING, 39 },
	{ inspectText, 'I', inspectSelectedPart, 0, 0, BY_VERSION(241, 243), 0, 0, MI_CLOSES, 41 },
	{ descendText, 'D', descendThePart, 0, 0, BY_VERSION(243, 245), 0, 0, MI_CLOSES, 42 },
	{ newExpressionText, 'N', newExpression, 0, MF_ASKS, BY_VERSION(359, 370), 0, 0, MI_CLOSES, 43 },
	{ "Type cast", 'T', changeType, 0, MF_ASKS, BY_VERSION(244, 246), 0, 0, MI_CLOSES, 44 },
	{ hierarchyTitle, 'H', hierarchyOfType, 0, 0, BY_VERSION(537, 547), 0, 0, MI_CLOSES, 40 },
	{ 0 }
};
menu MENU_FAR methodsMenu = { methodItems, 0, 0, 0, ML_BAR, 0 };
menuItem MENU_FAR methodItems[] = {
	{ rangeText, 'R', changeRange, 0, MF_ASKS, BY_VERSION(340, 351), 0, 0, MI_CLOSES, 36 },
	{ "Methods             ", 'M', (menuCommand)toggleMethodPanes, methodsText, 0, BY_VERSION(536, 546), 0, 0, MI_SETTING, 38 },
	{ showInheritedText, 'S', (menuCommand)toggleInheritedMembers, parentsYesOrNo, 0, BY_VERSION(538, 548), 0, 1, MI_SETTING, 39 },
	{ inspectText, 'I', inspectSelectedPart, 0, 0, BY_VERSION(241, 243), 0, 0, MI_CLOSES, 41 },
	{ descendText, 'D', descendThePart, 0, 0, BY_VERSION(243, 245), 0, 0, MI_CLOSES, 42 },
	{ newExpressionText, 'N', newExpression, 0, MF_ASKS, BY_VERSION(359, 370), 0, 0, MI_CLOSES, 43 },
	{ "Type cast", 'T', changeType, 0, MF_ASKS, BY_VERSION(244, 246), 0, 0, MI_CLOSES, 44 },
	{ hierarchyTitle, 'H', hierarchyOfType, 0, 0, BY_VERSION(537, 547), 0, 0, MI_CLOSES, 40 },
	{ 0 }
};
#define INSPECTOR_HELP	BY_VERSION(139, 142)
#define TYPE_HELP	BY_VERSION(140, 143)
paneType partsPane = { showPartList, partsKey, BY_VERSION(0, clipPart), markParts, &valueMenu, CLICK_AND_HELP(0, INSPECTOR_HELP) };
paneType typePane = { showPartType, 0, 0, 0, 0, CLICK_AND_HELP(0, TYPE_HELP) };
paneType methodsPane = { showTheMethods, methodKey, BY_VERSION(0, clipPart), selectMethods, &methodsMenu, CLICK_AND_HELP(0, BY_VERSION(535, 545)) };
paneType typeBelowMethods = { showPartType, 0, 0, 0, 0, CLICK_AND_HELP(0, TYPE_HELP) };
place leastInspector = { 30, 2 };
windowType inspectorWindow = { &leastInspector, 3, WB_SINGLE, 0, closeInspectorData, W_INSPECTOR, sizeof(inspector), INSPECTOR_HELP };

/* ---- the panes */
#ifndef TDW
#pragma codeseg INSPANES_TEXT
#endif
char * far partLineAt(int n, window *w)
{
	address at;
	inspector *i = w->data;

	if (i->members && n != 1) {
		at = i->at;
		return formatLineInPane(w, &at, i->members, n - 1, i->type, WANT_DATA);
	}
	return partLine(w, i->type, &i->at, i->first, i->count, n, i->where, i->mask);
}

int far countPartLines(window *w)
{
	return ((inspector *)w->data)->lineCount;
}

char * far methodsLineText(int n, window *w)
{
	address at;
	inspector *i = w->data;

	at = i->at;
	return formatLineInPane(w, &at, i->methods, n, i->type, WANT_FUNCTIONS);
}

int far countMethods(window *w)
{
	return listCount(((inspector *)w->data)->methods);
}

/* the type of the part that is selected in the other panes */
void far showPartType(window *w, int what)
{
	int line;
	int length;
	int hasKeyword;
	address at;
	int pane;
	inspector *i = w->data;
	int type;

	showInherited = i->inherited;
	if (what == PS_DRAW && i->kind) {
		classMember *m;
		int bits;
		char where;
		char text[82];

		hasKeyword = 0;
		at = i->at;
		pane = w->entered;
		selectPane(w, i->typePane);
		if (pane == METHODS_PANE)
			line = listCount(i->methods) ? i->methodLines->line + 1 : 1;
		else
			line = i->parts->line;
		fillLine(w, 0, ' ');
		*text = 0;
		if (line > 1) {
			bits = 0;
			where = i->where;
			if (i->kind == IK_TO_STRUCT || i->kind == IK_TO_CLASS)
				type = partOf(&at, i->type, 2, 0, &where, 0);
			else
				type = i->type;
			if (pane == METHODS_PANE) {
				m = listItem(i->methods, line - 1);
				type = typeAndBitsOf(m->number, &bits);
				hasKeyword = keywordsKind(text, bits, type);
			} else if (i->members) {
				m = listItem(i->members, line - 1);
				type = typeAndBitsOf(m->number, &bits);
			} else
				type = partOf(&at, type, line, 0, &where, 0);
		} else
			type = i->type;
		if (isOwnType(type) && i->ownTypes)
			movmem(i->ownTypes, parserTypes, OWN_SIZE(type));
		length = strlen(text);
		if (!hasKeyword || language != LANGUAGE_PASCAL)
			typeText(type, text + length, 0, 81 - length - 1);
		putText(w, &origin, text);
		showLines(w);
	}
	showInherited = 1;
}

/* IK_; COUNT is how many elements the user has asked for */
int far pascal classifyType(int type, unsigned count, char where)
{
	int class;
	int isClass;

	isClass = isClassType(type, &class);
	if (class == TC_POINTER && count <= 1) {
		int pointer;
		address at;
		int target;

		/* a pointer that has no value: only its type counts. TD286.EXE takes the selector of the data, from the far pointer
		   that the compiler makes of a near one */
#ifdef TD286
		at.segment = FP_SEG((void far *)(void *)(unsigned)&pointer);
#else
		at.segment = _SS;
#endif
		at.offset = (unsigned)&pointer;
		target = partOf(&at, type, 2, 0, &where, 0);
		isClass = isClassType(target, &class);
		if (isClass)
			return IK_TO_CLASS;
		if (class == TC_STRUCT)
			return IK_TO_STRUCT;
		if (class == TC_FUNCTION)
			return IK_OTHER;
		return IK_POINTER;
	}
	if (isClass)
		return IK_CLASS;
	if (class == TC_STRUCT)
		return IK_STRUCT;
	if (class != TC_INTEGER && class != TC_REAL && class != TC_CHOICE)
		return IK_OTHER;
	return IK_SCALAR;
}

void far pascal forgetMembers(inspector *i)
{
	disposeListAndItems(i->members);
	disposeListAndItems(i->methods);
	dispose(i->ownTypes);
	i->ownTypes = 0;
	i->members = 0;
	i->methods = 0;
}

void far pascal collectLists(inspector *i)
{
	address at;
	char where;
	int target;

	at = i->at;
	where = i->where;
	i->members = newList(0);
	i->methods = newList(0);
	if (i->kind == IK_TO_CLASS) {
		target = partOf(&at, i->type, 2, 0, &where, 0);
		at.offset += i->castOffset + i->first * typeSize(target);
	}
	listObjectMembersInProgram(i->type, i->methods, i->members, &at);
	i->lineCount = listCount(i->members) + 1;
}

/* a class, or a pointer to one that is not taken for an array */
int far hasClassMembers(int kind, int count)
{
	return kind == IK_CLASS || kind == IK_TO_CLASS && count < 2;
}

void far showPartList(window *w, int what)
{
	int where;
	inspector *i = w->data;

	showInherited = i->inherited;
	if (what == PS_ENTER)
		showPartType(w, PS_DRAW);
	selectPane(w, PARTS_PANE);
	if (i && what == PS_DRAW && i->name && i->again && i->stale) {
		i->stale = 0;
		forgetMembers(i);
		lookInVisibleOnly();
		where = valueAtPlace(i->name, &i->context, &i->at, &i->type, &i->mask, 0);
		lookEverywhere();
		if (where != AT_NOWHERE) {
			i->kind = classifyType(i->type, i->count, i->where);
			if (hasClassMembers(i->kind, i->count))
				collectLists(i);
			else
				i->lineCount = numberOfParts(i->type, &i->at, i->first, i->count, i->where);
			if (where == AT_CONSTANT) {
				int kind;

				kind = typeKind(i->type);
#ifdef BC30
				i->constant = *(extended far *)POINTER(i->at);
				if (kind != TID_PSTR && kind != TID_SET)
					POINTER(i->at) = &i->constant;
				else
					i->at = *(address *)&i->constant;	/* there the value is the address of the text or the set */
			}
			if (isOwnType(i->type)) {
				i->ownTypes = newZeroed(OWN_SIZE(i->type));
				movmem(parserTypes, i->ownTypes, OWN_SIZE(i->type));
			}
#else
				if (kind != TID_PSTR && kind != TID_SET) {
					i->constant = *(extended far *)POINTER(i->at);
					POINTER(i->at) = &i->constant;
				}
			}
#endif
		} else
			i->lineCount = 0;
		i->where = where;
	} else if (isOwnType(i->type))		/* bug: ownTypes may be 0; then this copies from address 0 */
		movmem(i->ownTypes, parserTypes, OWN_SIZE(i->type));
	showList(w, i->parts, what);
#ifdef BC30
	if (isOwnType(i->type))
		movmem(parserTypes, i->ownTypes, OWN_SIZE(i->type));
#endif
	showInherited = 1;
}

int far partsKey(window *w, int key)
{
	int result = 1;
	inspector *i = w->data;

	showInherited = i->inherited;
	if (key == K_ESC)
		closeCurrent();
	else if (key == K_ENTER)
		inspectSelectedPart(w);
	else {
		result = listKey(w, i->parts, key);
		showPartType(w, PS_DRAW);
		selectPane(w, PARTS_PANE);
	}
	showInherited = 1;
	return result;
}

#ifdef BC30
/* the function of both panes for the clipboard: the part that is selected, with its place and its expression. Finds the part as
   findSelectedPartValue() does.
   bug (read, not run): for a constant that is a string or a set the clip is given back, and its kind is then written to address 0 */
void far clipPart(window *w, int what)
{
	clip *c;

	if (what == PC_COPY && (c = newZeroed(sizeof(clip))) != 0) {
		inspector *i = w->data;
		int nothing = 0;

		c->of.value.where = i->where;
		c->of.value.type = i->type;
		c->of.value.at = i->at;
		if (i->where == AT_BITS)
			c->of.value.mask = i->mask;
		else {
			classMember *m;
			int bits;
			int pane;
			int line;
			int target;

			pane = w->entered;
			target = 0;
			line = pane == METHODS_PANE ? i->methodLines->line + 1 : i->parts->line;
			if ((i->kind == IK_TO_STRUCT || i->kind == IK_TO_CLASS) && line != 1)
				target = c->of.value.type = partOf(&c->of.value.at, c->of.value.type, 2, 0, &c->of.value.where,
				    &c->of.value.mask);
			else if (i->first && line != 1)
				target = findTarget(c->of.value.type, &c->of.value.at, i->where == AT_REGISTER ? 1 : 0);
			c->of.value.at.offset += i->castOffset + (target ? i->first * typeSize(target) : 0);
			if (pane == METHODS_PANE || i->members && line > 1) {
				m = listItem(pane == METHODS_PANE ? i->methods : i->members, line - 1);
				if (m) {
					c->of.value.type = typeAndBitsOf(m->number, &bits);
					c->of.value.at = m->at;
					if (i->members) {
						int flags;

						flags = memberAt(m->number)->bits;
						if (!(flags & IS_FLAGGED))
							if ((flags = flags & WIDTH_MASK) != 0)
								bitFieldMask(flags, m->bit, &c->of.value.mask);
					}
				} else
					nothing = 1;
			} else
				c->of.value.type = partOf(&c->of.value.at, c->of.value.type, line, 0, &c->of.value.where,
				    &c->of.value.mask);
		}
		if (!nothing) {
			char text[102];
			int kind;

			partName(w, text, classOfType(i->type));
			c->of.value.name = copyText(text);
			switch (c->of.value.where) {
			case AT_MEMORY:
				c->kind = CK_VALUE;
				break;
			case AT_CONSTANT:
				kind = typeKind(c->of.value.type);
				if (kind != TID_PSTR && kind != TID_SET) {
#ifndef TD286
					*(extended *)(c->of.value.at.offset = (unsigned)newZeroed(sizeof(extended))) = i->constant;
#else
					c->of.value.at.offset = (unsigned)newZeroed(sizeof(extended));
					*(extended *)c->of.value.at.offset = i->constant;
#endif
				} else {
					dispose(c);
					c = 0;
				}
				c->kind = CK_OWN_VALUE;
				break;
			case AT_REGISTER:
				c->kind = CK_REGISTER_VALUE;
				break;
			case AT_BITS:
				c->kind = CK_BITS;
				break;
			}
			if (c)
				addToClipboard(c);
		} else
			dispose(c);
	}
}

#endif
int far markParts(window *w, int what)
{
	int result;
	inspector *i = w->data;

	showInherited = i->inherited;
	result = markCurrentItem(w, i->parts, what, 0);
	showInherited = 1;
	return result;
}

void far showTheMethods(window *w, int what)
{
	inspector *i = w->data;

	showInherited = i->inherited;
	if (what == PS_ENTER)
		showPartType(w, PS_DRAW);
	selectPane(w, METHODS_PANE);
	if (i && what == PS_DRAW && i->name && i->again && i->where != AT_NOWHERE) {
		i->kind = classifyType(i->type, i->count, i->where);
		if (i->where == AT_CONSTANT) {
			i->constant = *(extended far *)POINTER(i->at);
			POINTER(i->at) = &i->constant;
		}
	}
	showList(w, i->methodLines, what);
	showInherited = 1;
}

int far methodKey(window *w, int key)
{
	int result = 1;
	inspector *i = w->data;

	showInherited = i->inherited;
	if (key == K_ESC)
		closeCurrent();
	else if (key == K_ENTER)
		inspectSelectedPart(w);
	else {
		result = listKey(w, i->methodLines, key);
		showPartType(w, PS_DRAW);
		selectPane(w, METHODS_PANE);
	}
	showInherited = 1;
	return result;
}

int far selectMethods(window *w, int what)
{
	int result;
	inspector *i = w->data;

	showInherited = i->inherited;
	result = markCurrentItem(w, i->methodLines, what, 0);
	showInherited = 1;
	return result;
}

/* a value without parts: one pane, which shows its type as well */
void far arrangeSimpleValue(window *w)
{
	partsPane.localMenu = &valueMenu;
	addPane(w, 0, 0, &partsPane);
}

void far placeWithType(window *w)
{
	place size;
	inspector *i = w->data;

	if (i && hasClassMembers(i->kind, i->count))
		partsPane.localMenu = &classMenu;
	else
		partsPane.localMenu = &valueMenu;
	size.column = 0;
	size.row = insideHeight(w) - 2;
	addPane(w, 1, &size, &typePane);
	addPane(w, 0, 0, &partsPane);
}

void far addMethodsPanes(window *w)
{
	int rows;
	place size;

	partsPane.localMenu = &classMenu;
	size.column = 0;
	rows = insideHeight(w) - 2;
	size.row = rows / 2;
	addPane(w, 1, &size, &methodsPane);
	size.row = rows;
	addPane(w, 2, &size, &typeBelowMethods);
	addPane(w, 0, 0, &partsPane);
}

/* bug: ownTypes is not given back */
void far closeInspectorData(window *w)
{
	inspector *i = w->data;

	if (w && i) {
		dispose(i->parts);
		disposeListAndItems(i->members);
		dispose(i->methodLines);
		disposeListAndItems(i->methods);
		dispose(i->name);
	}
}

/* ---- the window */
#ifndef TDW
#pragma codeseg
#endif
/* type and place of what the selected line shows. Gives an AT_, but AT_CONSTANT for AT_MEMORY, too; 0 when it has no place */
int far pascal findSelectedPartValue(window *w, address *at, int *type, unsigned *mask)
{
	char where;
	inspector *i = w->data;

	where = i->where;
	*type = i->type;
	*at = i->at;
	if (i->where == AT_BITS)
		*mask = i->mask;
	else {
		classMember *m;
		int bits;
		int pane;
		int line;
		int target;

		pane = w->entered;
		target = 0;
		line = pane == METHODS_PANE ? i->methodLines->line + 1 : i->parts->line;
		if ((i->kind == IK_TO_STRUCT || i->kind == IK_TO_CLASS) && line != 1)
			target = *type = partOf(at, *type, 2, 0, &where, mask);
		else {
			if (where == AT_CONSTANT && (classOfType(*type) != TC_POINTER || line == 1))
				return 0;
			if (i->first && line != 1)
				target = findTarget(*type, at, i->where == AT_REGISTER ? 1 : 0);
		}
		at->offset += i->castOffset + (target ? i->first * typeSize(target) : 0);
		if (pane == METHODS_PANE || i->members && line > 1) {
			*mask = 0;
			m = listItem(pane == METHODS_PANE ? i->methods : i->members, line - 1);
			if (m) {
				*type = typeAndBitsOf(m->number, &bits);
				*at = m->at;
				if (i->members && mask) {
					int flags;

					flags = memberAt(m->number)->bits;
					*mask = 0;
					if (!(flags & IS_FLAGGED))
						if ((flags = flags & WIDTH_MASK) != 0)
							bitFieldMask(flags, m->bit, mask);
				}
			} else
				return 0;
#ifdef BC30
		} else if (i->first && line != 1) {
			at->offset += target ? (line - 2) * typeSize(target) : 0;	/* line 2 shows the first element */
			*type = target;
			*mask = 0;
#endif
		} else
			*type = partOf(at, *type, line, 0, &where, mask);
	}
	return where == AT_MEMORY ? 1 : where;
}

static int near pascal placeOfInspector(window *w, address *to)
{
	*to = ((inspector *)w->data)->context;
	return 1;
}

/* the place in the program that the current window shows, in which names are looked up; 0 when it has none: then the place
   where the program stands */
int far pascal scopeOfNames(address *to)
{
	window *w;
	int found = 0;

	w = frontWindow;
	*to = programAt;
	if (w)
		switch (frontWindow->kind) {
		case W_CPU:
			found = instructionAddress(frontWindow, to);
			codeToStubSegment(to);
			break;
		case W_MODULE:
			if ((found = codeAtCursor(frontWindow, to)) == 0)
				to->offset = to->segment = 0;
			break;
		case W_INSPECTOR:
			found = placeOfInspector(frontWindow, to);
			break;
		case W_VARIABLES:
			found = scopeOfVariablesWindow(frontWindow, to);
			break;
		case W_STACK:
			found = placeOfCall(frontWindow, to);
			break;
		case W_BREAKPOINTS:
			found = addressOfCurrentEntry(frontWindow, to);
			break;
		}
	return found;
}

/* asks for a new value of a variable. 0 when nothing was changed */
int far pascal assignValueAt(address *at, int type, char *title, int inRegister, unsigned mask)
{
	int length;
	int changed = 0;

	if (isScalarType(type)) {
		message prompt;
		char text[80];
		char *answer;
		strcpy(text, "Enter new value for ");
		length = strlen(text);
		typeText(type, text + length, title, 81 - length - 3);
		prompt.text = text;
		prompt.help = VALUE_HELP;
		answer = askText(&prompt, &lastNewValues);
		if (answer) {
			changed = assignValueRefresh(at, type, answer, inRegister, mask);
			dispose(answer);
		}
	} else
		showMessage(&errors[NOT_CHANGED]);
	return changed;
}

int far pascal showInspectorWindow(address *at, int type, char *title, char where, char again, unsigned mask)
{
	int opened = 0;
	int more = 0;			/* lines for the methods */
	unsigned lines;
	rectangle frame;
	place size;
	char text[81];
	char kind;
	LAYOUTS
	window *w;
	inspector *i;

	inspectorWindow.last.top = 0;
	kind = classifyType(type, rangeCount, where);
#if defined(BC30) && !defined(TD286)
	if ((lines = numberOfParts(type, at, rangeStart, rangeCount, where)) == 2 && kind == IK_POINTER)
#else
	lines = numberOfParts(type, at, rangeStart, rangeCount, where);
	if (lines == 2 && kind == IK_POINTER)
#endif
		more = 1;
	if (hasClassMembers(kind, rangeCount) && methodsShow) {
		inspectorWindow.arrange = addMethodsPanes;
		leastInspector.row = 6;
		more = countFunctions(type);
		more += more ? 1 : 2;
	} else {
		if (hasClassMembers(kind, rangeCount))
			partsPane.localMenu = &classMenu;
		else
			partsPane.localMenu = &valueMenu;
		inspectorWindow.arrange = LAYOUT(kind);
		leastInspector.row = kind ? 4 : 2;
	}
	strcpy(text, "Inspecting ");
	if (*title == '@') {
		i = (inspector *)strlen(text);		/* match: the length is in the register of I, which has no value yet */
		readableName(title, 0, 81 - (int)i, 0, text + (int)i, 0);
	} else
		strncat(text, title, 81 - strlen(text) - 1);
	size.column = smaller(larger(strlen(text) + 16, 30), 79);
	size.row = smaller(lines > 8 ? 10 : lines + more + (kind ? 3 : 1), 10);
	placeAtCursor(&frame, &size);
	frame.top++;
	frame.bottom++;
	if ((w = buildWindow(&frame, &inspectorWindow)) != 0) {
		i = w->data;
		scopeOfNames(&i->context);
		i->kind = kind;
		i->realType = i->type = type;
		i->first = rangeStart;
		i->count = rangeCount;
		i->lineCount = lines;
		i->again = again && title ? 1 : 0;
		i->mask = mask;
		i->at = *at;
		i->inherited = 1;
#ifdef BC30
		if ((i->where = where) == AT_CONSTANT)
			i->stale = 1;
#else
		i->where = where;
#endif
		if (hasClassMembers(i->kind, i->count)) {
			collectLists(i);
			if (methodsShow)
				i->typePane = 3;
			else
				i->typePane = 2;
		} else
			i->typePane = 2;
		if (i->where == AT_CONSTANT) {
			int class;

#if defined(BC30) && !defined(TD286)
			class = typeKind(i->type);
			if (class != TID_PSTR && class != TID_SET) {
#else
			if ((class = typeKind(i->type)) != TID_PSTR && class != TID_SET) {
#endif
				i->constant = *(extended far *)POINTER(i->at);
				POINTER(i->at) = &i->constant;
			}
		}
		if (i->again && isOwnType(type)) {
			i->ownTypes = newZeroed(OWN_SIZE(type));
			movmem(parserTypes, i->ownTypes, OWN_SIZE(type));
		}
#if defined(BC30) && (defined(TD286) || defined(INSTALLER))
		if ((i->parts = newFunctionPane(PANE_OF(partLineAt, countPartLines), w)) == 0
		|| (i->methodLines = newFunctionPane(PANE_OF(methodsLineText, countMethods), w)) == 0)
			return noRoomForWindow(w);
		selectFirst(i->parts);
#else
		if ((i->parts = newFunctionPane(PANE_OF(partLineAt, countPartLines), w)) == 0)
			return noRoomForWindow(w);
		if ((i->methodLines = newFunctionPane(PANE_OF(methodsLineText, countMethods), w)) == 0)
			return noRoomForWindow(w);
#ifdef BC30
		selectFirst(i->parts);
#else
		i->parts->top = i->parts->line = 1;
#endif
#endif
		i->name = copyText(title ? title : noText);
		redraw = 1;
		setCurrentTitle(w, text);
		addWindow(w);
		changePane(w, PARTS_PANE);
		opened = 1;
	}
	rangeStart = rangeCount = 0;
	return opened;
}

/* the expression for the selected part, as the language writes it. CLASS is the TC_ of what the window shows */
#ifdef BC30
#ifdef TD286
static
#endif
void far pascal partName(window *w, char *to, int class)
#else
static void near pascal partName(window *w, char *to, int class)
#endif
{
	int line;
	int pane;
	inspector *i = w->data;

	pane = w->entered;
	if (pane == METHODS_PANE)
		line = i->methodLines->line;
	else
		line = i->parts->line - 1;
	strncpy(to, i->name, 80);
	if (line)
		if (i->kind > IK_POINTER) {
			address at;
			int type;

			at = i->at;
			if (i->kind == IK_TO_STRUCT || i->kind == IK_TO_CLASS)
				type = partOf(&at, i->type, i->first + 2, 0, &i->where, 0);
			else
				type = i->type;
			if (i->kind > IK_TO_STRUCT) {
				classMember *m;

				showInherited = i->inherited;
				if (pane == METHODS_PANE) {
					int bits;

					m = listItem(i->methods, line);
#ifdef BC30
					memberNameWithClass(classByType(CLASS_OF(typeNumbered(typeAndBitsOf(m->number, &bits)))),
					    m->number, to, 0);
#else
					startClassPrefix(classByType(CLASS_OF(typeNumbered(typeAndBitsOf(m->number, &bits)))), to);
					readableNameOfMemberInto(m->number, to + strlen(to));
#endif
				} else {
					m = listItem(i->members, line);
					PLAIN_MEMBER_NAME(m->number, to);
				}
				showInherited = 1;
			} else
				putNameOfMember(typeNumbered(type), to, line);
		} else if (class == TC_POINTER) {
			int n;

			n = i->first + line - 1;
			if (language == LANGUAGE_PASCAL) {
				if (n == 0)
					sprintf(to, "%s^", i->name);
				else
					sprintf(to, "%s^[%d]", i->name, n);
			} else if (language == LANGUAGE_ASM) {
				if (n == 0)
					sprintf(to, "[%s]", i->name);
				else
					sprintf(to, "[%s + %d]", i->name,
						n * typeSize(findTarget(i->type, 0, i->where == AT_REGISTER ? 1 : 0)));
			} else {
				*to++ = '*';
				if (n == 0)
					strcpy(to, i->name);
				else
					sprintf(to, "(%s + %d)", i->name, n);
			}
		} else if (class == TC_ARRAY) {
			char value[82];
			typeRecord far *t;

			t = typeNumbered(i->type);
			strcpy(to, i->name);
			to += strlen(to);
			if (language == LANGUAGE_PASCAL && t->id != TID_PSTR)
				elementBrackets(t, value, to, i->first, line + 1);
			else
				sprintf(to, "[%d]", i->first + line - 1);
		}
}

int far changePart(window *w)
{
	inspector *i = w->data;
	address at;
	int type;
	unsigned mask;
	int changed = 0;
	int where;

	if ((where = findSelectedPartValue(w, &at, &type, &mask)) != 0) {
		char text[102];
		int saved;

		saved = i->where;
		i->where = where == AT_CONSTANT ? AT_MEMORY : where;
		partName(w, text, classOfType(i->type));
		changed = assignValueAt(&at, type, text, i->where, mask);
		i->where = saved;
	} else
		shortBeep();
	return changed;
}

/* another Inspector window for the selected part; for a function, its source */
int far inspectSelectedPart(window *w)
{
	inspector *i = w->data;
	address at;
	int type;
	unsigned mask;
	int class;
	int opened = 0;

	if (findSelectedPartValue(w, &at, &type, &mask) && type != UNKNOWN_TYPE && !isNumber(class = classOfType(i->type))
	&& class != TC_SET && class != TC_OTHER) {
		char text[102];
		int saved;
		int line;

		saved = i->where;
		line = i->parts->line;
		if (w->entered == METHODS_PANE)
			line = 2;
		if (class == TC_FUNCTION) {
			if (at.segment || at.offset)
				return showCode(&at, 1);
		} else {
			partName(w, text, class);
			opened = showInspectorWindow(&at, type, text,
				mask ? AT_BITS : saved == AT_REGISTER && line == 1 ? AT_REGISTER : AT_MEMORY,
				line == 1 && i->again, mask);
			i->where = saved;
		}
	} else
		shortBeep();
	return opened;
}

/* asks which elements are to show. bug: gives no value back */
int far changeRange(window *w)
{
	int type;
	LAYOUTS
	inspector *i = w->data;

	type = i->type;
	if (askElements(type)) {
		char resize;
		char members;

		if ((resize = hasClassMembers(i->kind, i->count)) != 0)
			forgetMembers(i);
		i->first = rangeStart;
		i->count = rangeCount;
		i->lineCount = numberOfParts(i->type, &i->at, i->first, i->count, i->where);
		i->kind = classifyType(i->type, i->count, i->where);
		if ((members = hasClassMembers(i->kind, rangeCount)) != 0 && methodsShow) {
			SET_PANES(w, addMethodsPanes);
			i->typePane = 3;
			resize = 0;
		} else {
			SET_PANES(w, LAYOUT(i->kind));
			i->typePane = 2;
		}
		if (members)
			partsPane.localMenu = &classMenu;
		else
			partsPane.localMenu = &valueMenu;
		if (members)
			collectLists(i);
		if (rangeCount > 1 && i->kind == IK_TO_STRUCT || i->kind >= IK_CLASS || resize)
			changeRectangle(w, &w->frame);
		changeOfKind(w, W_INSPECTOR);
		rangeStart = rangeCount = 0;
	} else
		shortBeep();
}

/* TEXT is disposed of */
static int near pascal inspectResult(char *text)
{
	int opened = 0;

	if (text) {
		opened = showInspectorWindow(&evaluatedPlace, inspectionType, text, resultIsWhere, !askedOnce, 0);
		dispose(text);
	}
	return opened;
}

/* the same for an expression that has to be worked out */
int far pascal inspectExpression(char *text)
{
	unsigned mask;
	address context;

	scopeOfNames(&context);
	lookInVisibleOnly();
	resultIsWhere = valueAtPlace(text, &context, &evaluatedPlace, &inspectionType, &mask, 1);
	lookEverywhere();
	if (resultIsWhere != AT_NOWHERE)
		return inspectResult(text);
	dispose(text);
	return 0;
}

char * far getInspectedVariable(void)
{
	return askExpressionAt(frontWindow, &headings[ASK_VARIABLE], &inspectHistory);
}

int far pascal assignSymbol(int number, int module)
{
	char *name;
	address at;
	int type;

	name = symbolAddressAndType(&at, number, module, &type);
	return assignValueAt(&at, type, name, 0, 0);
}

int far pascal inspectTheSymbol(int number, int module)
{
	char *name;
	address at;
	int type;

	name = symbolAddressAndType(&at, number, module, &type);
	if (classOfType(type) == TC_FUNCTION)
		return showCode(&at, 1);
	return showInspectorWindow(&at, type, name, AT_MEMORY, 0, 0);
}

/* the current window takes the place of OLD, and is as large, unless it is larger already */
static void near pascal replaceWindow(window *old)
{
	rectangle frame;

	if (old->flags & WF_ZOOMED)
		fullOrNormal();
	else {
		frame = frontWindow->frame;
		if (heightOf(&frame) < heightOf(&old->frame)) {
			frame.top = old->frame.top;
			frame.bottom = old->frame.bottom;
		}
		if (widthOf(&frame) < widthOf(&old->frame)) {
			frame.left = old->frame.left;
			frame.right = old->frame.right;
		}
		changeRectangle(frontWindow, &frame);
	}
}

int far newExpression(window *w)
{
	place at;
	char *text;

	text = askForValue(&headings[ASK_VARIABLE], &inspectHistory, &inspectionType, &evaluatedPlace, &resultIsWhere);
	if (text) {
		at = *(place *)&w->frame;
		at.row--;
		placeCursor(&at);
		if (inspectResult(text)) {
			replaceWindow(frontWindow);
			disposeWindow(w);
		}
	}
	return 0;
}

/* the selected part takes the place of the window. bug: when the value has parts, partName() gets CLASS without a value;
   it only looks at it when there are none. And the window's data is written after it was disposed of */
int far descendThePart(window *w)
{
	inspector *i = w->data;
	address at;
	int type;
	unsigned mask;
	int class;
	int opened = 0;

	if (findSelectedPartValue(w, &at, &type, &mask)
	&& (i->kind > IK_OTHER || !isNumber(class = classOfType(type)) && class != TC_SET && class != TC_FUNCTION)) {
		char text[82];
		int saved;
		place corner;

		saved = i->where;
		corner = *(place *)&w->frame;
		corner.row--;
		placeCursor(&corner);
		partName(w, text, class);
		if ((opened = showInspectorWindow(&at, type, text, AT_MEMORY, i->parts->line == 1 && i->again, mask)) != 0) {
			replaceWindow(frontWindow);
			disposeWindow(w);
		}
		i->where = saved;
	} else
		shortBeep();
	return opened;
}

/* shows the value as one of another type; an empty line brings the real type back */
int far changeType(window *w)
{
	char *text;
	int rows;
	LAYOUTS
	inspector *i;

	if ((text = askTextDialog(&headings[ASK_CAST], &typedCastNames, 0, 1
#ifdef BC30
	    , PASTE_ANY
#endif
	    )) != 0) {
		int type;

		i = w->data;
		type = *text ? typeNamed(text) : i->realType;
		dispose(text);
		if (type && i->type != type) {
			int zoomed;
			rectangle frame;

			zoomed = w->flags & WF_ZOOMED;
			frame = zoomed ? w->restored : w->frame;
			if (castOffset(type, i->realType, &i->castOffset)) {
				forgetMembers(i);
				if (isOwnType(type)) {
					i->ownTypes = newZeroed(OWN_SIZE(type));
					movmem(parserTypes, i->ownTypes, OWN_SIZE(type));
				}
				i->type = type;
				i->again = 0;
#if defined(BC30) && !defined(TD286)
				i->kind = classifyType(type, i->count, i->where);
#else
				i->kind = classifyType(i->type, i->count, i->where);
#endif
				if (hasClassMembers(i->kind, i->count)) {
					if (methodsShow) {
						i->typePane = 3;
						SET_PANES(w, addMethodsPanes);
						rows = 6;
					} else {
						i->typePane = 2;
						SET_PANES(w, placeWithType);
						rows = 4;
					}
					collectLists(i);
					partsPane.localMenu = &classMenu;
				} else {
					SET_PANES(w, LAYOUT(i->kind));
					i->typePane = 2;
					i->lineCount = numberOfParts(i->type, &i->at, i->first, i->count, i->where);
					partsPane.localMenu = &valueMenu;
					rows = i->kind ? 4 : 2;
					w->pane = PARTS_PANE;
				}
				if (heightOf(&frame) < rows + 2)
					frame.bottom = frame.top + rows + 1;
				changeOfKind(w, W_INSPECTOR);
				changeRectangle(w, &frame);
				if (zoomed)
					fullOrNormal();
			}
		}
	}
	return 1;
}

void far removeInspectors(void)
{
	window *w;

	while ((w = findKind(W_INSPECTOR)) != 0) {
		bringToFront(w);
		closeCurrent();
	}
}

/* for findWindow(), after methodsShow has changed: gives W the pane with the methods, or takes it away. 1 when memory
   runs out */
int far setInspectorPanes(window *w)
{
	int zoomed;
	rectangle frame;
	inspector *i = w->data;

	if (w->kind == W_INSPECTOR && hasClassMembers(i->kind, i->count)) {
		zoomed = w->flags & WF_ZOOMED;
		frame = w->frame;
		w->flags &= ~WF_ZOOMED;
		if (methodsShow == 0) {		/* match: !methodsShow widens the byte first */
			SET_PANES(w, placeWithType);
			partsPane.localMenu = &classMenu;
			i->typePane = 2;
		} else {
			if (heightOf(&frame) < 7) {
				frame.bottom = frame.top + 7;
				keepInside(&frame);
			}
			SET_PANES(w, addMethodsPanes);
			i->typePane = 3;
		}
		selectFirst(i->parts);
		if (!enoughMemory(cellsOf(&frame) * 2) || !useRectangle(w, &frame))
			return 1;
		showTitle(w);
		w->flags |= WF_CHANGED;
		changePane(w, PARTS_PANE);
		if (zoomed) {
			w->flags |= WF_ZOOMED;
			w->type->last = w->restored;
		}
	}
	return 0;
}

int far toggleMethodPanes(void)
{
	methodsShow = 1 - methodsShow;
	redraw = 1;
	if (findWindow((windowTest)setInspectorPanes, 0)) {
		methodsShow = 0;
		findWindow((windowTest)setInspectorPanes, 0);
		outOfMemory();
	}
	tellPane(PS_ENTER);
	updateScreen(0);
	return 1;
}

char * far methodsText(void)
{
	return noYesBothTexts[methodsShow];
}

/* bug: for a pointer to an object, partOf() gets neither the address of the pointer nor where it is */
int far hierarchyOfType(window *w)
{
	char where;
	address at;
	inspector *i = w->data;
	int type;

	type = i->type;
	if (i->kind == IK_TO_CLASS)
		type = partOf(&at, type, 2, 0, &where, 0);
	return openHierarchyWindow(0, classByType(type));
}

int far toggleInheritedMembers(void)
{
	inspector *i = frontWindow->data;

	showInherited = i->inherited = 1 - i->inherited;
	forgetMembers(i);
	collectLists(i);
	showInherited = 1;
	redraw = 1;
	changeOfKind(frontWindow, W_INSPECTOR);
	updateScreen(0);
	return 1;
}

char * far parentsYesOrNo(void)
{
	return noYesBothTexts[((inspector *)frontWindow->data)->inherited];
}

#ifndef TDW
#pragma codeseg INSPANES_TEXT
#endif
/* for forEach(), after the program has run: the values are read again when the window is drawn */
int far refreshInspectorValue(window *w)
{
	if (w->kind == W_INSPECTOR) {
		((inspector *)w->data)->stale = 1;
		changeOfKind(w, W_EVERY);
	}
	return 1;
}

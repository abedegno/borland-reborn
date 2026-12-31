/* target: ovr180 */
/* tdw: seg019_1642 */
/* td286: seg063 */
/* td286 bc30: seg067 */
/* opts: -mm -O -d -Y -Z */
/* also target: ovr181 */
/* VARWIN.C: the Variables window: the global symbols, and below them those of a module or function. The functions of
   its panes are in an overlay of their own */
#include "LISTPANE.H"
#include "MENUS.H"
#include "SYMLOAD.H"
#include "VALUETXT.H"
#include "PASUNITS.H"
#include "WATCHES.H"
#include "INSPECT.H"
#include "MODWIN.H"
#include "CONFIG.H"
#include "TEXTS.H"
#include "HINTTEXT.H"

typedef struct {
	int module;			/* whose variables are in the second pane, or 0 */
	int scope;			/* the function, or 0 */
	unsigned statics;		/* how many symbols of the module are in it */
	int unitSymbols;		/* symbols of units in the first pane, which are not sorted */
	listPane *globals;
	listPane *locals;
	pairs *stack;			/* the local variables: names and values */
	char shown;			/* SHOW_ */
} variables;
#define SHOW_STATIC	0		/* the order of the radio buttons */
#define SHOW_AUTO	1
#define SHOW_BOTH	2
#define SHOW_MODULE	3		/* of a module that the user has picked */
#define SHOW_ANOTHER	4		/* another module was picked: it becomes SHOW_MODULE at once */

int far inspectLocalVariable(window *w);
int far changeSelectedLocalVariable(window *w);
int far watchLocalVariable(window *w);
int far askWhatToShow(window *w);
int far inspectSelectedGlobal(window *w);
int far changeGlobal(window *w);
int far watchSelectedGlobal(window *w);
void far showLocalList(window *w, int what);
int far useKeyOfLocals(window *w, int key);
int far markInLocals(window *w, int what);
void far showGlobals(window *w, int what);
int far globalsKey(window *w, int key);
int far markGlobals(window *w, int what);
void far addVariablePanes(window *w);
void far variablesClosed(window *w);
/* TD286 calls a function as a static one; in the overlays of the other programs it has an entry in the stub */
#ifdef TD286
#define LOCAL		static
#else
#define LOCAL
#endif

LOCAL int far countGlobals(window *w);

extern menuItem globalItems[], localItems[];
menu globalsMenu = { globalItems, 0, 0, 0, ML_FIRST, 0 };
menuItem globalItems[] = {
	{ inspectText, 'I', inspectSelectedGlobal, 0, 0, 238, 0, 0, MI_CLOSES, HT_GLOBALS_INSPECT },
	{ changeText, 'C', changeGlobal, 0, MF_ASKS, 239, 0, 0, MI_CLOSES, HT_GLOBALS_CHANGE },
	{ watchText, 'W', watchSelectedGlobal, 0, 0, 603, 0, 0, MI_CLOSES, HT_GLOBALS_WATCH },
	{ 0 }
};
menu localsMenu = { localItems, 0, 0, 0, ML_FIRST, 0 };
menuItem localItems[] = {
	{ inspectText, 'I', inspectLocalVariable, 0, 0, 236, 0, 0, MI_CLOSES, HT_LOCALS_INSPECT },
	{ changeText, 'C', changeSelectedLocalVariable, 0, MF_ASKS, 237, 0, 0, MI_CLOSES, HT_LOCALS_CHANGE },
	{ watchText, 'W', watchLocalVariable, 0, 0, 604, 0, 0, MI_CLOSES, HT_LOCALS_WATCH },
	{ "Show", 'S', askWhatToShow, 0, MF_ASKS, 601, 0, 0, MI_CLOSES, HT_PANE_CONTENTS },
	{ 0 }
};
#define GLOBALS_HELP	BY_VERSION(136, 139)
#define LOCALS_HELP	BY_VERSION(137, 140)
paneType localsPane = { showLocalList, useKeyOfLocals, 0, markInLocals, &localsMenu, LOCALS_HELP };
paneType globalsPane = { showGlobals, globalsKey, 0, markGlobals, &globalsMenu, GLOBALS_HELP };
place leastVariables = { 25, 7 }, variablesSize = { 46, 15 };
windowType variablesWindow = { &leastVariables, SET_DATA, WB_SINGLE, addVariablePanes, variablesClosed, W_VARIABLES, sizeof(variables),
	GLOBALS_HELP };

#define FIRST_CHOICE	1		/* items of the dialog */
#define SHOW_OK		5
extern dialogItem showItems[];
dialog showDialog = { { 0, 0 }, { 34, 7 }, 1, 0, 0, SHOW_OK, "Local Display", showItems };
dialogItem showItems[] = {
	{ DI_TEXT, { 1, 0 }, { 20, 4 }, DF_HIDDEN | DF_STOP | DF_GROUP, 0 },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, DF_STOP | DF_GROUP, "Static", 'S', { 0 }, BY_VERSION(602, 616), HT_VARIABLE_CATEGORY },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Auto", 'A', { 0 }, BY_VERSION(602, 616), HT_VARIABLE_CATEGORY },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Both", 'B', { 0 }, BY_VERSION(602, 616), HT_VARIABLE_CATEGORY },
	{ DI_RADIO, { 0, -1 }, { 0, 0 }, 0, "Module", 'M', { 0 }, BY_VERSION(602, 616), HT_VARIABLE_CATEGORY },
	{ DI_BUTTON, { 24, 1 }, { 6, 0 }, DF_DEFAULT | DF_AT_START | DF_STOP | DF_GROUP, okText, 'k', { 0 }, HELP_OK, HT_OK },
	{ DI_BUTTON, { 24, 3 }, { 0, 0 }, DF_CANCEL | DF_STOP | DF_GROUP, cancelText, 0, { 0 }, HELP_CANCEL, HT_CANCEL },
	{ DI_BUTTON, { 24, 5 }, { 6, 0 }, DF_HELP | DF_STOP | DF_GROUP, helpTitle, 0, { 0 }, BY_VERSION(601, 615), HT_HELP },
	{ DI_END }
};

#ifndef TDW
#pragma codeseg VARPANES_TEXT
#endif
void far variablesClosed(window *w)
{
	variables *v = w->data;

	if (w && v) {
		dispose(v->globals);
		dispose(v->locals);
		emptyPairList(v->stack);
		freeListOfPairs(v->stack);
	}
}

void far showGlobals(window *w, int what)
{
	variables *v = w->data;

	selectPane(w, 1);
	if (v->unitSymbols)
		showList(w, v->globals, what);
	else
		showListAndCursor(w, v->globals, what);
}

void far showLocalList(window *w, int what)
{
	selectPane(w, 2);
	showList(w, ((variables *)w->data)->locals, what);
}

int far globalsKey(window *w, int key)
{
	variables *v = w->data;

	if (key == K_ENTER)
		inspectSelectedGlobal(w);
	else {
		if (v->unitSymbols)
			return listKey(w, v->globals, key);
		return findSortedLine(w, v->globals, key);
	}
	return 1;
}

int far useKeyOfLocals(window *w, int key)
{
	if (key == K_ENTER)
		inspectLocalVariable(w);
	else
		return listKey(w, ((variables *)w->data)->locals, key);
	return 1;
}

int far markGlobals(window *w, int what)
{
	variables *v = w->data;

	return markCurrentItem(w, v->globals, what, v->unitSymbols ? 0 : 1);
}

int far markInLocals(window *w, int what)
{
	return markCurrentItem(w, ((variables *)w->data)->locals, what, 0);
}

void far addVariablePanes(window *w)
{
	place size;

	size.column = 0;
	size.row = insideHeight(w) / 2;
	addPane(w, 1, &size, &localsPane);
	addPane(w, 0, 0, &globalsPane);
}

#ifndef TDW
#pragma codeseg
#endif
/* the number of the selected global symbol */
static int near pascal selectedGlobal(window *w)
{
	int number;
	variables *v = w->data;

	number = v->globals->line;
	return symbolTable->globalCount ? number : symbolNumberInUnit(0, (unsigned *)&number);
}

int far changeGlobal(window *w)
{
	if (countGlobals(w))
		return assignSymbol(selectedGlobal(w), 0);
	return 0;
}

int far inspectSelectedGlobal(window *w)
{
	if (countGlobals(w))
		return inspectTheSymbol(selectedGlobal(w), 0);
	return 0;
}

int far watchSelectedGlobal(window *w)
{
	variables *v = w->data;
	int type;
	address at;
	int number;

	if ((number = v->globals->line) != 0) {
		char *name;

		if (symbolTable->globalCount)
			number = *(unsigned far *)recordAt(number, T_GLOBALS_BY_NAME);
		name = fullNameOfNumber(number);
		type = addressOfNumbered(number, &at);
		if (classOfType(type) != TC_FUNCTION)
			return storeWatchLine(copyText(name));
	}
	return 0;
}

int far changeSelectedLocalVariable(window *w)
{
	int n;
	variables *v = w->data;

	n = v->locals->line;
	if (v->shown != SHOW_AUTO) {
		if (v->statics >= n)
			return assignSymbol(n, v->module);
		n -= v->statics;
	}
	return changeEntryValue(n, v->stack);
}

int far inspectLocalVariable(window *w)
{
	int n;
	variables *v = w->data;

	if ((n = v->locals->line) != 0) {
		if (v->shown != SHOW_AUTO) {
			if (v->statics >= n)
				return inspectTheSymbol(n, v->module);
			n -= v->statics;
		}
		return inspectEntry(n, v->stack);
	}
	return 0;
}

int far watchLocalVariable(window *w)
{
	char *name;
	variables *v = w->data;
	int n;

	if ((n = v->locals->line) != 0) {
		name = 0;
		if (v->shown != SHOW_AUTO) {
			if (v->statics >= n) {
				name = nameInModule(n, v->module);
				n = -1;
			} else
				n -= v->statics;
		}
		if (n != -1)
			name = firstOfPair(v->stack, n);
		if (name)
			storeWatchLine(copyText(name));
	}
	return 0;
}

/* ---- the panes */
#ifndef TDW
#pragma codeseg VARPANES_TEXT
#endif
LOCAL int far countGlobals(window *w)
{
	variables *v = w->data;

	return symbolTable->globalCount + v->unitSymbols;
}

char * far globalsLineAt(int n, window *w)
{
	if (symbolTable->globalCount)
		return lineForGlobalSymbol(n, w);
	return lineForUnitSymbol(n, w);
}

int far countLocals(window *w)
{
	variables *v = w->data;

	if (v->shown == SHOW_AUTO)
		return v->stack->count;
	else if (v->shown == SHOW_BOTH)
		return v->statics + v->stack->count;
	return v->statics;
}

char * far localLine(unsigned n, window *w)
{
	variables *v = w->data;

	if (v->shown != SHOW_AUTO) {
		if (v->statics >= n)
			return lineForModuleSymbol(n, v->module, w);
		n -= v->statics;
	}
	if (v->scope)
		return lineForVariableEntry(w, n, v->stack);
	return 0;
}

void far pascal showLocalsAt(window *w, address *at, unsigned bp, char toLocals)
{
	sourcePlace place;
	variables *v = w->data;

	if (v->shown != SHOW_MODULE)
		if (PLACE_OF(at, &place))
			v->module = place.module;
		else
			v->module = 0;
	v->unitSymbols = unitCount();
	v->statics = 0;
	v->scope = 0;
	emptyPairList(v->stack);
	if (v->module) {
		v->statics = countWithAddress(v->module);
		if (v->shown != SHOW_MODULE && (v->scope = innerScopeOf(at)) != 0)
			localsOfFunction(v->stack, v->scope, bp);
	}
	if (toLocals) {
		if (v->shown == SHOW_AUTO || v->shown == SHOW_BOTH)
			v->locals->line = larger(1, v->statics + (v->stack->count ? 1 : 0));
		changePane(w, 2);
	}
}

void far refreshVariables(void)
{
	window *w;

	w = findKind(W_VARIABLES);
	if (w)
		showLocalsAt(w, &programAt, 0, 0);
}

#ifndef TDW
#pragma codeseg
#endif
int far pascal scopeOfVariablesWindow(window *w, address *to)
{
	variables *v = w->data;

	scopeAddress(to, v->scope);
	return 1;
}

int far pascal selectedVariable(window *w, address *at, int *type)
{
	int n;
	variables *v = w->data;

	if (w->pane == 1) {
		if (symbolAddressAndType(at, v->globals->line, 0, type))
			return 1;
	} else if ((n = v->locals->line) != 0) {
		if (v->statics >= n) {
			if (symbolAddressAndType(at, n, v->module, type))
				return 1;
		} else
			return entryPlaceAndType(n - v->statics, v->stack, at, type);
	}
	return 0;
}

int far pascal hasFunctionLine(window *w, address *at)
{
	int type;

	return selectedVariable(w, at, &type) && classOfType(type) == TC_FUNCTION;
}

int far pascal openVariableWindow(place *size)
{
	rectangle frame;
	place *wanted;
	window *w;
	variables *v;

	if (!hasProgramName() && !hasSymbolTable) {
		showMessage(&errors[NO_PROGRAM_HERE]);
		return 0;
	}
	if (!showKind(W_VARIABLES)) {
		wanted = size ? size : &variablesSize;
		placeAtCursor(&frame, wanted);
		if ((w = buildWindow(&frame, &variablesWindow)) != 0) {
			v = w->data;
			redraw = 1;
			selectPane(w, 1);
			v->globals = newFunctionPane((lineText)globalsLineAt, 0, (lineCounter)countGlobals, w);
			selectPane(w, 2);
			v->locals = newFunctionPane((lineText)localLine, 0, (lineCounter)countLocals, w);
			v->stack = newPairList(0);
			if (!v->globals || !v->locals || !v->stack)
				return noRoomForWindow(w);
			v->shown = SHOW_BOTH;
			showLocalsAt(w, &programAt, 0, 0);
			setCurrentTitle(w, variablesTitle);
			addWindow(w);
			changePane(w, 1);
		} else
			return 0;
	}
	return 1;
}

int far showEvent(dialog *d, int item, int event, window **context)
{
	char chosen;
	int module;
	variables *v = (*context)->data;

	switch (event) {
	case DE_PREPARE:
		d->first = v->shown + 1;
		selectRadioButton(d, FIRST_CHOICE, v->shown);
		return 1;
	case DE_DONE:
		if (item == SHOW_OK) {
			chosen = whichIsOn(d, FIRST_CHOICE);
			if (chosen == SHOW_MODULE)
				if ((module = pickModule()) != 0 && (module = sourceModule(module)) != 0 && v->module != module) {
					v->module = module;
					v->shown = SHOW_ANOTHER;
				} else
					chosen = v->shown;
			if (v->shown != chosen) {
				redraw = 1;
				if ((v->shown = chosen) == SHOW_MODULE)
					showLocalsAt(*context, 0, 0, 0);
				changeOfKind(*context, W_VARIABLES);
			}
		}
	}
	return 0;
}

int far askWhatToShow(window *w)
{
	window *context = w;

	return runDialogBox(&showDialog, (dialogHandler)showEvent, &context);
}

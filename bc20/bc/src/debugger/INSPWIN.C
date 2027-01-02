/* target: ovr164 */
/* opts: -mm -p -Y -O -Z -d -y -rd */
/* in 3.0: 33 at 0000 */
/* INSPWIN.C: the Inspector windows: drawing them, and working in one. What they show comes from INSPITEM.C and CLASSES.C, the commands that
   open them are in INSPCMD.C.

   Inside of the frame there are up to three parts:

	row 1		the address, if the value has one: line 1 of the list of parts. Without parts its type and value are line 2
			the parts: elements, members, local names (struct inspector: line)
	functionRule	a line, and below it the functions of a class (struct inspector: function)
	typeRule	a line, and below it the type of what the bar is on

   A list scrolls and has a scroll bar. So while it is drawn or has the bar, a window of its own without a title lies over it, the pane */
#include "NAMES30.H"
#include "RTL.H"
#include "FILENAME.H"
#include "HANDLES.H"
#include "KEYS.H"
#include "HELPNUMS.H"
#include "SCREEN.H"
#include "SCRCOLRS.H"
#include "SHORTNAM.H"
#include "IDEWIN.H"
#include "LISTKEY.H"
#include "IDEMAIN.H"
#include "IDEMEM.H"
#include "NOTICE.H"
#include "TEXTS.H"
#include "PARSENUM.H"
#include "DIALOGS.H"
#include "DEBUGGER.H"
#include "MAINLOOP.H"
#include "INSPITEM.H"
#include "INSPECT.H"
#include "WATCH.H"
#include "VERSION.H"

extern void setScreenCursor(unsigned at);			/* LOWSCR.ASM */

#define INSPECTOR(handle)	(*(struct inspector far *)handleAddress(handle))
/* the beginning of an item's block is all that is needed here */
#define VALUE(handle)		(*(itemHead far *)handleAddress(handle))
#define ITEM_TEXT(text)		(handleAddress(it.value) + (text))

#ifdef BC30
#define KIND(inspector)	(_AX = (inspector).kind)	/* match: the kind goes through AX */
#else
#define KIND(inspector)	(inspector).kind
#endif
#define PLAIN_LINE	inspectorColours[TEXT_COLOUR]
#define BAR		inspectorColours[SELECTED_COLOUR]
#define PANE_BORDER	inspectorColours[BORDER_COLOUR]
#define MOVING		inspectorColours[ICON_COLOUR]		/* the frame while the size changes */

#define TEXT_SIZE	256		/* the most characters of a line, with the 0 */
#define SCREEN_WIDTH	80
#define VALUE_COLUMN	33		/* the second column of a list, if there is room */
#define MOST_LINES	0x7F00		/* of a range */

/* kinds of border: borderKinds[] */
#define SINGLE_BORDER	1
#define ACTIVE_RULE	6
#define PANE_FRAME	5		/* of a pane */

#define PANE_FLAGS	(CAN_MOVE | NO_NUMBER | HAS_ACROSS_BAR | HAS_DOWN_BAR | HAS_ZOOM_BOX | HAS_CLOSE_BOX)
#define LOWER_FLAGS	(NO_NUMBER | HAS_ACROSS_BAR | HAS_DOWN_BAR)	/* the title belongs to the pane above */

int inspectInherited = 1, inspectMethods = 1;	/* Options|Debugger, for the next inspectors */
int inspectNumbers = INSPECT_DECIMAL | INSPECT_HEX;

/* what drawListLine() and showBar() find out about the line with the bar */
char typeInspected[TEXT_LINE + 1];		/* for the bottom row */
int barEnd;				/* the length of its text */
int canEnter;				/* an inspector for it alone is possible */
char shownValue[TEXT_LINE];		/* the first word of its value, for the dialog that changes it */
int inspectorOutOfScope;		/* the names do not exist here: all lines are empty */
statusItem statusKeys[6];
unsigned newInspectorAt;		/* the place on the screen where the next window opens: at the line with the bar */
int canSetRange;			/* a pointer or an array */
unsigned shownInspector;		/* the one that is worked in, or was last */
int canSetPart;				/* it is a number or a pointer: the user can give it another value */
char rangeStart[10];		/* the dialog's inputs */
char rangeSize[10];
struct windowKind newPaneKind;	/* for the pane that is made */

/* ---- the panes. INSPECTOR is in the window W */

static void far makeLinesPane(REGISTER_20 unsigned inspector, register struct window near *w)
{
	struct window near *made;
	struct inspector it;

	it = INSPECTOR(inspector);
	RTL_MEMMOVE(&newPaneKind, OF(w, kind), sizeof newPaneKind);
	newPaneKind.place.left = OF(w, place.left);
	newPaneKind.place.top = OF(w, place.top);
	newPaneKind.place.right = OF(w, place.right);
	newPaneKind.place.bottom = OF(w, place.top) + it.lineRows + 1;
	if (it.kind == IK_ONE_LIST) newPaneKind.flags = PANE_FLAGS | HAS_CORNER;
	else newPaneKind.flags = PANE_FLAGS;
	if (!it.linesPane) {
		made = fillNew(makeWindowRecord(), &newPaneKind);
		INSPECTOR(inspector).linesPane = made;
	}
}

/* opens the part of the window with the lines, which is a page of its own, and returns its record */
static struct window near *far openLinesPane(unsigned inspector, char borderColour, char textColour)
{
	int withBlock = 0;
	int border;
	struct inspector it;
	register struct window near *w;

	it = INSPECTOR(inspector);
	w = it.linesPane;
	border = PANE_FRAME;
	OF(w, page) = openPage(OF(w, place.left) + 1, OF(w, place.top) + 1, OF(w, place.right) + 1, OF(w, place.bottom) + 1, border, borderColour,
		textColour, 0, withBlock, 1);
	checkDisplay();
	putOver(it.page);
	setWriteOptions(OF(w, kind)->writeOptions);
	showPage(0);
	checkDisplay();
	return w;
}

static struct window near *far showLinesPane(REGISTER_20 unsigned inspector, struct window near *w, char borderColour, char textColour)
{
	checkDisplay();
	makeLinesPane(inspector, w);
	return openLinesPane(inspector, borderColour, textColour);
}

/* KEEP: the text comes back when the pane is shown again */
static void far closeLinesPane(REGISTER_20 unsigned inspector, int keep)
{
	struct inspector it;

	it = INSPECTOR(inspector);
	if (it.linesPane) {
		usePage(OF(it.linesPane, page));
		checkDisplay();
		hidePage(keep);
		closePage();
		checkDisplay();
		removeThenActivateNext(it.linesPane);
		it.linesPane = 0;
		INSPECTOR(inspector) = it;
	}
}

/* the same for the functions */
static void far makeFunctionsPane(REGISTER_20 unsigned inspector, register struct window near *w)
{
	struct window near *made;
	struct inspector it;

	it = INSPECTOR(inspector);
	RTL_MEMMOVE(&newPaneKind, OF(w, kind), sizeof newPaneKind);
	newPaneKind.place.left = OF(w, place.left);
	newPaneKind.place.top = OF(w, place.top) + it.functionRule;
	newPaneKind.place.right = OF(w, place.right);
	newPaneKind.place.bottom = newPaneKind.place.top + it.functionRows + 1;
	if (it.kind == IK_ONE_LIST) newPaneKind.flags = PANE_FLAGS | HAS_CORNER;
	else if (it.kind == IK_WITH_ADDRESS) newPaneKind.flags = PANE_FLAGS;
	else if (it.kind == IK_NO_ADDRESS) newPaneKind.flags = LOWER_FLAGS | HAS_CORNER;
	else newPaneKind.flags = LOWER_FLAGS;
	if (!it.functionsPane) {
		made = fillNew(makeWindowRecord(), &newPaneKind);
		INSPECTOR(inspector).functionsPane = made;
	}
}

/* likewise the part with the functions */
static struct window near *far openFunctionsPane(unsigned inspector, char borderColour, char textColour)
{
	int withBlock = 0;
	int border;
	struct inspector it;
	register struct window near *w;

	it = INSPECTOR(inspector);
	w = it.functionsPane;
	border = PANE_FRAME;
	OF(w, page) = openPage(OF(w, place.left) + 1, OF(w, place.top) + 1, OF(w, place.right) + 1, OF(w, place.bottom) + 1, border, borderColour,
		textColour, 0, withBlock, 1);
	checkDisplay();
	putOver(it.page);
	setWriteOptions(OF(w, kind)->writeOptions);
	showPage(0);
	checkDisplay();
	return w;
}

static struct window near *far showFunctionsPane(REGISTER_20 unsigned inspector, struct window near *w, char borderColour, char textColour)
{
	checkDisplay();
	makeFunctionsPane(inspector, w);
	return openFunctionsPane(inspector, borderColour, textColour);
}

static void far closeFunctionsPane(REGISTER_20 unsigned inspector, int keep)
{
	struct inspector it;

	it = INSPECTOR(inspector);
	if (it.functionsPane) {
		usePage(OF(it.functionsPane, page));
		checkDisplay();
		hidePage(keep);
		closePage();
		checkDisplay();
		removeThenActivateNext(it.functionsPane);
		it.functionsPane = 0;
		INSPECTOR(inspector) = it;
	}
}

/* ---- texts */

/* TEXT over the frame of the page in use */
static void far writeOnFrame(int left, int top, int right, int bottom, register char *text, char colour)
{
	char cells[2 * SCREEN_WIDTH];
	register char *to;

	to = cells;
	while (*text) {
		*to++ = *text++;
		*to++ = colour;
	}
	writeCells(left, top, right, bottom, cells, 0);
}

/* the title of the window of INSPECTOR */
void drawTitleOfItem(unsigned inspector, char colour)
{
	char title[sizeof "Inspecting %s" + TEXT_SIZE];
	struct inspector it;
	itemHead value;
	register struct window near *w;
	register int left;

	for (w = 0, left = windowCount; left; ++w, --left) if (OF(w, inspector) == inspector) break;
	if (left) {
		it = INSPECTOR(inspector);
		value = VALUE(it.value);
		formatInto(title, "Inspecting %s", ITEM_TEXT(value.title));
		padTitle(w, title);
		setTitle(title, colour);
	}
}

static char far *far emptyLine(char far *line)
{
	RTL_MEMSET(line, ' ', TEXT_SIZE - 1);
	line[TEXT_SIZE - 1] = 0;
	return line;
}

/* puts TEXT into LINE from column AT on */
static void far putIntoLine(char far *line, register int at, char far *text)
{
	register int length;

	length = STRING_LENGTH(text);
	if (length + at > TEXT_SIZE - 1) {
		if ((length = TEXT_SIZE - 1 - at) <= 0) return;
	}
	RTL_MEMMOVE(line + at, text, length);
}

/* LINE gets NAME, and SECOND in another column. If there is not room for all of it, SECOND begins further to the left, but behind the name */
static void far putTwoColumns(unsigned inspector, unsigned name, unsigned second, char far *line)
{
	register int length;
	REGISTER_20 int nameLength;
	int width;
	REGISTER_101 int at;
	struct inspector it;

	it = INSPECTOR(inspector);
	nameLength = STRING_LENGTH(ITEM_TEXT(name));
	length = STRING_LENGTH(ITEM_TEXT(second));
	if (length && ITEM_TEXT(second)[length - 1] != ' ') length++;
	width = it.width;
	putIntoLine(emptyLine(line), 0, ITEM_TEXT(name));
	if (nameLength + 1 >= VALUE_COLUMN) at = nameLength + 1;
	else if (length + VALUE_COLUMN <= width) at = VALUE_COLUMN;
	else if ((at = width - length) <= nameLength) at = nameLength + 1;
	putIntoLine(line, at, ITEM_TEXT(second));
}

/* writes TEXT from COLUMN on, which is from 1 on, into a row of WIDTH columns. TEXT changes */
static void far writeLine(REGISTER_20 unsigned column, int row, char far *text, char colour, unsigned width)
{
	unsigned length;

	length = STRING_LENGTH(text);
	if (inspectorOutOfScope || column > length) formatInto(text, "%80c", ' ');
	else STRING_COPY(text, text + (column - 1));
	writeInColour(1, row, text, colour);
	if (STRING_LENGTH(text) < width) writeInColour(0, 0, blankLine, colour);
}

static void far clearRow(int row, char colour)
{
	writeInColour(1, row, blankLine, colour);
}

/* ---- the lines */

#define GET_PART(function, line) \
	function(handleWord(it.value), line, (char * far *)&name, (char * far *)&typeText, (char * far *)&valueText, &how)
#define ADDRESS_LINE	(value.flags & IF_CONSTANT ? 0 : 1)	/* the address is line 1 */

/* makes the text of a line of the list that has the bar or is drawn now, with WRITE also on the screen, and sets the variables for the bar.
   The answer is the text's length */
static int far drawListLine(register int line, char colour, int write)
{
	unsigned name, typeText;	/* offsets in the item's block, as getPart() gives them */
	unsigned valueText;
	signed char how;
	REGISTER_20 int column;
	REGISTER_101 int row;
	int length;
	unsigned oldPage;
#ifdef BC30
	char *space;
#endif
	struct inspector it;
	itemHead value;
	char text[TEXT_SIZE];

	valueText = 0;
	how = 0;
	oldPage = currentPage();
	it = INSPECTOR(shownInspector);
	value = VALUE(it.value);
	switch (KIND(it)) {
	case IK_ONE_LIST:
		if (value.kind == ITEM_VALUE) {
			if (value.flags & IF_CONSTANT) {
				if (line == 1) {
					putIntoLine(emptyLine(text), 0, ITEM_TEXT(value.typeText));
					column = it.lineColumn + 1;
					row = 1;
				}
			} else if (line == 1) {
				putIntoLine(emptyLine(text), 0, ITEM_TEXT(value.addressText));
				column = it.lineColumn + 1;
				row = 1;
			} else {
				putTwoColumns(shownInspector, value.typeText, value.valueText, text);
				column = it.lineColumn + 1;
				row = 2;
				valueText = value.valueText;
				canSetPart = value.flags & IF_CHANGEABLE;
			}
		} else if (value.kind == ITEM_FUNCTION) {
			putIntoLine(emptyLine(text), 0, ITEM_TEXT(value.typeText));
			column = it.lineColumn + 1;
			row = 1;
		} else {
			if (value.lines) {
				GET_PART(getPart, line - 1);
				column = it.lineColumn + 1;
				row = line - it.topLine + 1;
				putTwoColumns(shownInspector, name, typeText, text);
			} else if (value.functions) {
				GET_PART(itemMethod, line - 1);
				column = it.functionColumn + 1;
				row = line - it.topFunction + 1;
				putTwoColumns(shownInspector, name, typeText, text);
			} else {
				putIntoLine(emptyLine(text), 0, ITEM_TEXT(value.typeText));
				column = it.lineColumn + 1;
				row = 1;
			}
			if (line == it.line) canEnter = how & PART_CAN_ENTER;
		}
		break;
	case IK_WITH_ADDRESS:
		if (value.flags & IF_CONSTANT) {
			GET_PART(getPart, line - 1);
			column = it.lineColumn + 1;
			row = line - it.topLine + 1;
			putTwoColumns(shownInspector, name, valueText, text);
		} else if (line == 1) {
			putIntoLine(emptyLine(text), 0, ITEM_TEXT(value.addressText));
			column = it.lineColumn + 1;
			row = 1;
			typeText = value.typeText;
		} else if (value.lines) {
			GET_PART(getPart, line - 2);
			column = it.lineColumn + 1;
			row = line - it.topLine + 1;
			putTwoColumns(shownInspector, name, valueText, text);
		} else {
			GET_PART(itemMethod, line - 2);
			column = it.functionColumn + 1;
			row = line - it.topFunction + 1;
			putTwoColumns(shownInspector, name, valueText, text);
		}
		if (line == it.line || line == it.function) {
			RTL_STRNCPY(typeInspected, ITEM_TEXT(typeText), sizeof typeInspected);
			typeInspected[sizeof typeInspected - 1] = 0;
			canEnter = how & PART_CAN_ENTER;
			if (line == it.line) canSetPart = how & PART_CAN_CHANGE;
		}
		break;
	case IK_BOTH_LISTS:
		if (it.part == IP_LINES) {
			usePage(OF(it.linesPane, page));
			if (line == 1) {
				putIntoLine(emptyLine(text), 0, ITEM_TEXT(value.addressText));
				column = it.lineColumn + 1;
				row = 1;
				typeText = value.typeText;
			} else {
				GET_PART(getPart, line - 2);
				putTwoColumns(shownInspector, name, valueText, text);
				column = it.lineColumn + 1;
				row = line - it.topLine + 1;
			}
		} else {
			usePage(OF(it.functionsPane, page));
			GET_PART(itemMethod, line - 1);
			putTwoColumns(shownInspector, name, valueText, text);
			column = it.functionColumn + 1;
			row = line - it.topFunction + 1;
		}
		RTL_STRNCPY(typeInspected, ITEM_TEXT(typeText), sizeof typeInspected);
		typeInspected[sizeof typeInspected - 1] = 0;
		canSetPart = how & PART_CAN_CHANGE;
		canEnter = how & PART_CAN_ENTER;
		break;
	case IK_NO_ADDRESS:
		if (it.part == IP_LINES) {
			usePage(OF(it.linesPane, page));
			GET_PART(getPart, line - 1);
			putTwoColumns(shownInspector, name, typeText, text);
			column = it.lineColumn + 1;
			row = line - it.topLine + 1;
		} else {
			usePage(OF(it.functionsPane, page));
			GET_PART(itemMethod, line - 1);
			putTwoColumns(shownInspector, name, typeText, text);
			column = it.functionColumn + 1;
			row = line - it.topFunction + 1;
		}
		canEnter = how & PART_CAN_ENTER;
		break;
	}
	for (length = STRING_LENGTH(text) - 1; length != 0 && text[length] == ' '; --length) ;
	newInspectorAt = column + OF(activeWindow, place.left) + (row + OF(activeWindow, place.top) << 8);
	if (write) writeLine(column, row, text, colour, it.width);
	usePage(oldPage);
	if (canSetPart) {
		if (!valueText) shownValue[0] = 0;
		else {
			RTL_STRNCPY(shownValue, ITEM_TEXT(valueText), sizeof shownValue - 1);
			shownValue[sizeof shownValue - 1] = 0;
#ifdef BC30
			if ((space = findCharacter(shownValue, ' ')) != 0) *space = 0;
#else
			*findCharacter(shownValue, ' ') = 0;		/* bug (read, not run): there may be no space. 3.0 looks */
#endif
		}
	}
	return length;
}

/* a line of the list with the bar; an empty one when the value is out of scope. Returns the length of its text */
static int far showLine(int line, char colour)
{
	if (inspectorOutOfScope) {
		clearRow(1, colour);
		return 0;
	}
	return drawListLine(line, colour, 1);
}

static void far showType(register struct inspector *it)
{
	unsigned oldPage;

	oldPage = usePage(it->page);
	formatInto(typeInspected, "%-80s", (char far *)typeInspected);
	writeLine(1, it->typeRule + 1, typeInspected, PLAIN_LINE, it->width);
	usePage(oldPage);
}

/* the line with the bar in COLOUR, and its type; without WRITE only the type */
static void far showBar(register struct inspector *it, char colour, int write)
{
	itemHead value;
	register int line;

	value = VALUE(it->value);
	canEnter = 0;
	canSetPart = 0;
	shownValue[0] = 0;
	typeInspected[0] = 0;
	inspectorOutOfScope = value.flags & IF_LOST;
	canSetRange = value.flags & IF_POINTER;
	if (!inspectorOutOfScope) {
		if (it->part == IP_FUNCTIONS) line = it->function;
		else line = it->line;
		barEnd = drawListLine(line, colour, write);
	}
	if (it->kind == IK_WITH_ADDRESS || it->kind == IK_BOTH_LISTS) showType(it);
	if (!inspectorOutOfScope) setScreenCursor(newInspectorAt);
}

static void far drawBar(void)
{
	struct inspector it;

	it = INSPECTOR(shownInspector);
	showBar(&it, BAR, 1);
}

static void far removeBar(int line)
{
	showLine(line, PLAIN_LINE);
}

/* the contents of the window W, whose inspector is shownInspector */
void fillListsOfInspector(register struct window near *w)
{
	int part;
	unsigned oldPage;
	struct inspector it;
	itemHead value;
	register int line;

	if (!OF(w, inspector)) return;
	setInspectorFormat(OF(w, inspector));
	showPage(1);
	it = INSPECTOR(OF(w, inspector));
	value = VALUE(it.value);
	inspectorOutOfScope = value.flags & IF_LOST;
	canSetRange = value.flags & IF_POINTER;
	switch (KIND(it)) {
	case IK_ONE_LIST:
		if (value.kind == ITEM_VALUE && !(value.flags & IF_CONSTANT)) {
			showLine(1, PLAIN_LINE);
			showLine(2, PLAIN_LINE);
			break;
		}
		if (value.kind == ITEM_PARTS && (value.lines || value.functions)) {
			if (value.lines) {
				showLinesPane(OF(w, inspector), w, PANE_BORDER, PLAIN_LINE);
				it = INSPECTOR(OF(w, inspector));
				for (line = it.topLine; it.topLine + it.lineRows > line; line++) {
					if (line <= value.lines && !(value.flags & IF_LOST)) showLine(line, PLAIN_LINE);
					else clearRow(line - it.topLine + 1, PLAIN_LINE);
				}
				closeLinesPane(OF(w, inspector), 0);
			} else {
				showFunctionsPane(OF(w, inspector), w, PANE_BORDER, PLAIN_LINE);
				it = INSPECTOR(OF(w, inspector));
				for (line = it.topFunction; it.topFunction + it.functionRows > line; line++) {
					if (line <= value.functions && !(value.flags & IF_LOST)) showLine(line, PLAIN_LINE);
					else clearRow(line - it.topFunction + 1, PLAIN_LINE);
				}
				closeFunctionsPane(OF(w, inspector), 0);
			}
		} else showLine(1, PLAIN_LINE);
		break;
	case IK_WITH_ADDRESS:
		if (value.lines || value.functions) {
			if (value.lines) {
				showLinesPane(OF(w, inspector), w, PANE_BORDER, PLAIN_LINE);
				it = INSPECTOR(OF(w, inspector));
				for (line = it.topLine; it.topLine + it.lineRows > line; line++) {
					if (value.lines + ADDRESS_LINE >= line && !(value.flags & IF_LOST)) showLine(line, PLAIN_LINE);
					else clearRow(line - it.topLine + 1, PLAIN_LINE);
				}
				closeLinesPane(OF(w, inspector), 0);
			} else {
				showFunctionsPane(OF(w, inspector), w, PANE_BORDER, PLAIN_LINE);
				it = INSPECTOR(OF(w, inspector));
				for (line = it.topFunction; it.topFunction + it.functionRows > line; line++) {
					if (value.functions + ADDRESS_LINE >= line && !(value.flags & IF_LOST)) showLine(line, PLAIN_LINE);
					else clearRow(line - it.topLine + 1, PLAIN_LINE);	/* bug (seen by running): topFunction is meant.
						A list that is scrolled down keeps old rows when it is out of scope */
				}
				closeFunctionsPane(OF(w, inspector), 0);
			}
		} else if (inspectorOutOfScope) clearRow(1, PLAIN_LINE);
		else showLine(1, PLAIN_LINE);
		break;
	case IK_BOTH_LISTS:
	case IK_NO_ADDRESS:
		/* drawListLine() goes by .part */
		part = INSPECTOR(OF(w, inspector)).part;
		INSPECTOR(OF(w, inspector)).part = IP_LINES;
		showLinesPane(OF(w, inspector), w, PANE_BORDER, PLAIN_LINE);
		it = INSPECTOR(OF(w, inspector));
		for (line = it.topLine; it.topLine + it.lineRows > line; line++) {
			if (value.lines + ADDRESS_LINE >= line && !(value.flags & IF_LOST)) showLine(line, PLAIN_LINE);
			else clearRow(line - it.topLine + 1, PLAIN_LINE);
		}
		closeLinesPane(OF(w, inspector), 0);
		INSPECTOR(OF(w, inspector)).part = IP_FUNCTIONS;
		showFunctionsPane(OF(w, inspector), w, PANE_BORDER, PLAIN_LINE);
		it = INSPECTOR(OF(w, inspector));
		for (line = it.topFunction; it.topFunction + it.functionRows > line; line++) {
			if (line <= value.functions && !(value.flags & IF_LOST)) showLine(line, PLAIN_LINE);
			else clearRow(line - it.topFunction + 1, PLAIN_LINE);
		}
		closeFunctionsPane(OF(w, inspector), 0);
		INSPECTOR(OF(w, inspector)).part = part;
		break;
	}
	it = INSPECTOR(OF(w, inspector));
	if (it.kind == IK_WITH_ADDRESS || it.kind == IK_BOTH_LISTS) {
		oldPage = usePage(it.page);
		if (inspectorOutOfScope) clearRow(it.typeRule + 1, PLAIN_LINE);
		else showBar(&it, PLAIN_LINE, 0);
		usePage(oldPage);
	}
}

/* ---- the frame */

/* shares the rows of W between the lists, in proportion to their lines */
void divideInspector(REGISTER_20 struct window near *w)
{
	register int lineRows;
	REGISTER_101 int functionRows;
	int height;
	int rows;
	itemHead value;
	struct inspector it;

	it = INSPECTOR(OF(w, inspector));
	value = VALUE(it.value);
	if (!(value.flags & IF_CONSTANT)) {		/* the address is a line, too */
		if (it.part == IP_FUNCTIONS && !value.lines) value.functions++;
		else value.lines++;
	}
	height = OF(w, place.bottom) - OF(w, place.top) + 1;
	it.functionRule = it.lineRows = it.functionRows = 0;
	it.typeRule = height - 3;
	switch (KIND(it)) {
	case IK_ONE_LIST:
		it.typeRule = 0;
		if (value.kind == ITEM_PARTS) {
			if (value.lines) it.lineRows = height - 2;
			else if (value.functions) it.functionRows = height - 2;
		}
		break;
	case IK_WITH_ADDRESS:
		if (value.lines) it.lineRows = height - 4;
		else if (value.functions) it.functionRows = height - 4;
		else it.lineRows = 1;
		break;
	case IK_NO_ADDRESS:
		it.typeRule = 0;
	case IK_BOTH_LISTS:
		rows = height - 3 - (it.typeRule ? 2 : 0);
		{
			register unsigned total;

			total = value.functions + value.lines;
			if (!total) {
				functionRows = rows >> 1;
				lineRows = rows - functionRows;
			} else if (value.functions >= value.lines) {
				functionRows = value.functions * rows / total;
				if (functionRows == 0) functionRows = 1;
				lineRows = rows - functionRows;
			} else {
				lineRows = value.lines * rows / total;
				if (lineRows == 0) lineRows = 1;
				functionRows = rows - lineRows;
			}
		}
		it.functionRule = lineRows + 1;
		it.lineRows = lineRows;
		it.functionRows = functionRows;
		break;
	}
	it.width = OF(w, place.right) - OF(w, place.left) - 1;
	INSPECTOR(OF(w, inspector)) = it;
}

/* a line across the window at ROW; RIGHT: the column of the frame */
static void far drawRule(REGISTER_20 int row, register int right, int active, char colour)
{
	char line[SCREEN_WIDTH + 2];

	RTL_MEMSET(line, borderKinds[SINGLE_BORDER].across, SCREEN_WIDTH);
	if (active) {
		line[0] = borderKinds[ACTIVE_RULE].leftTee;
		line[right] = borderKinds[ACTIVE_RULE].rightTee;
	} else {
		line[0] = borderKinds[SINGLE_BORDER].leftTee;
		line[right] = borderKinds[SINGLE_BORDER].rightTee;
	}
	line[right + 1] = 0;
	checkDisplay();
	writeOnFrame(0, row, right, row, line, colour);
	checkDisplay();
}

void paintInspectorFrame(register struct window near *w, int active)
{
	unsigned strips[4];
	struct inspector it;

	divideInspector(w);
	hideSides(w, 0xF, strips);
	it = INSPECTOR(OF(w, inspector));
	if (active) {
		setBorder(OF(w, kind)->activeBorder, inspectorColours[ACTIVE_BORDER]);
		drawTitleOfItem(OF(w, inspector), inspectorColours[ACTIVE_TITLE]);
		drawFrameIcons();
		if (it.typeRule) drawRule(it.typeRule, it.width + 1, 1, inspectorColours[ACTIVE_BORDER]);
		if (it.functionRule) drawRule(it.functionRule, it.width + 1, 1, inspectorColours[ACTIVE_BORDER]);
	} else {
		setBorder(OF(w, kind)->border, inspectorColours[BORDER_COLOUR]);
		drawTitleOfItem(OF(w, inspector), inspectorColours[TITLE_COLOUR]);
		if (it.typeRule) drawRule(it.typeRule, it.width + 1, 0, inspectorColours[BORDER_COLOUR]);
		if (it.functionRule) drawRule(it.functionRule, it.width + 1, 0, inspectorColours[BORDER_COLOUR]);
		writeNumber(w);
	}
	uncoverSides(strips);
}

/* the least height that a window of this kind (IK_) needs inside its frame */
int inspectorHeight(int kind)
{
	switch (kind) {
	case IK_ONE_LIST:
		return 1;
	case IK_WITH_ADDRESS:
	case IK_NO_ADDRESS:
		return 3;
	default:
		return 5;
	}
}

/* W has another size, and the user is not done with it: moves the lines across the window */
void adjustInspectorWindow(register struct window near *w)
{
	struct windowKind *kind;
	char noTitle;
	int oldFunctionRule;
	struct inspector it;
	register int oldTypeRule;

	kind = OF(w, kind);
	noTitle = 0;
	if (!OF(w, inspector)) return;
	it = INSPECTOR(OF(w, inspector));
	oldTypeRule = it.typeRule;
	oldFunctionRule = it.functionRule;
	divideInspector(w);
	it = INSPECTOR(OF(w, inspector));
	kind->height = inspectorHeight(it.kind);
	setTitle(&noTitle, MOVING);
	setBorder(OF(w, kind)->border, MOVING);
	if (it.typeRule) {
		if (oldTypeRule != it.typeRule) {
			clearRow(oldTypeRule, MOVING);
			clearRow(oldTypeRule + 1, PLAIN_LINE);
		}
		drawRule(it.typeRule, it.width + 1, 0, MOVING);
	}
	if (it.functionRule) {
		if (oldFunctionRule != it.typeRule) clearRow(oldFunctionRule, MOVING);	/* functionRule is meant, but it does no harm:
			the line that is cleared too much is drawn again here */
		drawRule(it.functionRule, it.width + 1, 0, MOVING);
	}
}

/* the open() of the kind of window */
void paintWholeInspector(REGISTER_20 struct window near *w)
{
	if (!quietInspectors) {
		adjustInspectorWindow(w);
		fillListsOfInspector(w);
	}
}

/* tells the evaluator how INSPECTOR shows its value, or, for -1, how the options say. Returns the format as struct inspector keeps it:
   8 with inherited members, 4 with functions, 2 hexadecimal, 1 decimal */
int setInspectorFormat(REGISTER_20 int inspector)
{
	register int format;
	int decimal;
	REGISTER_101 int hex;

	if (inspector == -1) {
		decimal = inspectNumbers & INSPECT_DECIMAL;
		hex = inspectNumbers & INSPECT_HEX ? 1 : 0;
		setFormat(inspectInherited, inspectMethods, decimal, hex);
		return inspectInherited << 3 | inspectMethods << 2 | inspectNumbers;
	}
	format = INSPECTOR(inspector).format;
	setFormat(format >> 3 & 1, format >> 2 & 1, format & 1, format >> 1 & 1);
	return format;
}

/* nobody calls it: INSPCMD.C has the same in setActivePart() */
static void far chooseActivePart(register struct window near *w)
{
	itemHead value;
	struct inspector it;

	it = INSPECTOR(OF(w, inspector));
	value = VALUE(it.value);
	switch (value.kind) {
	case ITEM_VALUE:
		it.part = IP_VALUE;
		OF(w, flags) |= HAS_ACROSS_BAR;
		break;
	case ITEM_PARTS:
	case ITEM_FUNCTION:
		if (value.lines) it.part = IP_LINES;
		else if (value.functions) it.part = IP_FUNCTIONS;
		else it.part = value.flags & IF_CONSTANT ? IP_VALUE : IP_LINES;
		break;
	}
	INSPECTOR(OF(w, inspector)) = it;
}

/* works out the value again and draws it */
void renewInspectorValue(register struct window near *w)
{
	unsigned oldInspector;

	if (OF(w, inspector)) {
		oldInspector = shownInspector;
		shownInspector = OF(w, inspector);
		usePage(PAGE_OF(w));
		setInspectorFormat(OF(w, inspector));
		if (!openEvaluator()) {		/* bug (read, not run): otherwise shownInspector stays W's */
			evaluateItemAgain(handleWord(INSPECTOR(OF(w, inspector)).value));
			closeEvaluator();
			fillListsOfInspector(w);
			shownInspector = oldInspector;
		}
	}
}

/* ---- the mouse */

/* a place on the frame of the current inspector */
#define ON_CLOSE_BOX	0
#define ON_TITLE	1
#define ON_ZOOM_BOX	2
#define ON_CORNER	3
#define ELSEWHERE	4

static int far partOfFrame(unsigned at)
{
	int row;
	unsigned oldPage;
	int lastRow;
	int right;
	struct page far *page;
	struct inspector it;
	register unsigned column;
	register int part;

	part = ELSEWHERE;
	it = INSPECTOR(shownInspector);
	oldPage = usePage(it.page);
	at = placeInPage(at);
	row = (unsigned char)(at >> 8);
	column = (unsigned char)at;
	right = it.width + 1;
	page = pageRecord();
	lastRow = page->outerBottom - page->outerTop;
	if (row == 0) {
		if (column > 1 && column < 5) part = ON_CLOSE_BOX;
		else if (right - 5 < column && right - 1 > column) part = ON_ZOOM_BOX;
		else part = ON_TITLE;
	} else if (row == lastRow && right - 2 < column) part = ON_CORNER;
	usePage(oldPage);
	return part;
}

/* 1: AT is in the list that has not the bar; the line there gets it, if there is one */
static int far pressedOtherList(unsigned at)
{
	unsigned column;
	int other = 0;
	unsigned oldPage;
	int lastRow;
	struct page far *page;
	struct inspector it;
	register unsigned row, line;

	it = INSPECTOR(shownInspector);
	if (it.kind >= IK_BOTH_LISTS) {
		oldPage = usePage(it.page);
		page = pageRecord();
		lastRow = page->outerBottom - page->outerTop;
		at = placeInPage(at);
		row = (unsigned char)(at >> 8);
		column = (unsigned char)at;
		if (it.part == IP_LINES) {
			if (column > 1 && column <= it.width && row > it.functionRule
			 && (it.kind == IK_NO_ADDRESS && row < lastRow || it.kind == IK_BOTH_LISTS && row < it.typeRule)) {
				other = 1;
				line = it.topFunction + (row - it.functionRule) - 1;
				if (VALUE(it.value).functions >= line) it.function = line;
			}
		} else if (it.part == IP_FUNCTIONS) {
			if (column && column <= it.width && row && row < it.functionRule) {
				other = 1;
				line = it.topLine + row - 1;
				if (VALUE(it.value).lines >= line) it.line = line;
			}
		}
		INSPECTOR(shownInspector) = it;
		usePage(oldPage);
	}
	return other;
}

/* ---- working in the window */

/* how many columns there are from FROM to TO */
static int far columnsBetween(REGISTER_20 unsigned from, REGISTER_20 unsigned to)
{
	register int count;

	count = 0;
	if (to >= from) count = to - from + 1;
	return count;
}

/* the inspector shownInspector has the keyboard until the user leaves it. Gives what comes next, for the main loop */
int useInspector(void)
{
	unsigned place;
	int key;
	sourceLine at;
	int width;
	int newColumn, oldColumn;
	int newLine, oldLine;
	int newTop, oldTop;
	struct window near *pane;
	int drawBars = 1, newStatus = 1;
	int lastLine;
	itemHead value;
	struct inspector it;
	register struct window near *w;
	register int n;

	for (w = 0; OF(w, inspector) != shownInspector; ++w) ;
	it = INSPECTOR(shownInspector);
	paintInspectorFrame(w, 1);
	fillListsOfInspector(w);
	if (INSPECTOR(shownInspector).part == IP_LINES) pane = showLinesPane(OF(w, inspector), w, PANE_BORDER, PLAIN_LINE);
	else if (INSPECTOR(shownInspector).part == IP_FUNCTIONS) pane = showFunctionsPane(OF(w, inspector), w, PANE_BORDER, PLAIN_LINE);
	else pane = w;
	it = INSPECTOR(shownInspector);
	value = VALUE(it.value);
	width = it.width;
	if (it.part == IP_LINES || it.part == IP_VALUE) {
		lastLine = it.topLine + it.lineRows - 1;
		if (lastLine < it.line) {
#ifdef TC101
			it.line = lastLine;
#else
			it.line = lastLine ? lastLine : 1;
#endif
			INSPECTOR(shownInspector) = it;
		}
		oldLine = it.line;
		oldColumn = it.lineColumn;
		oldTop = it.topLine;
	} else {
		lastLine = it.topFunction + it.functionRows - 1;
		if (lastLine < it.function) {
			it.function = lastLine;
			INSPECTOR(shownInspector) = it;
		}
		oldLine = it.function;
		oldColumn = it.functionColumn;
		oldTop = it.topFunction;
	}
	drawBar();
	for (;;) {
		n = 0;
		helpNumber = HC_INSPECTOR_WINDOW;
		statusText = statusKeys;
		if (newStatus) {
			RTL_MEMSET(statusKeys, 0, sizeof statusKeys);
			statusKeys[n].text = helpKey;
			statusKeys[n].key = SK_HELP;
			n++;
			if (inspectorOutOfScope) {
				statusKeys[n].text = outOfScopeText;
				statusKeys[n].key = SK_NONE;
				n++;
			} else {
				if (value.kind == ITEM_FUNCTION && !(value.flags & IF_CONSTANT)) {
					statusKeys[n].text = viewFunctionKey;
					statusKeys[n].key = ENTER;
					n++;
				} else if (canEnter) {
					statusKeys[n].text = inspectKey;
					statusKeys[n].key = ENTER;
					n++;
				}
				if (canSetPart) {
					statusKeys[n].text = modifyFieldKey;
					statusKeys[n].key = ALT_M;
					n++;
				}
				if (canSetRange) {
					statusKeys[n].text = setIndexRangeKey;
					statusKeys[n].key = ALT_I;
					n++;
				}
			}
			statusKeys[n].text = menuKey;
			statusKeys[n].key = SK_MENU;
			n++;
			statusKeys[n].text = 0;
			statusKeys[n].key = SK_NONE;
			refreshStatus(REDRAW_STATUS);
			newStatus = 0;
		}
		if (drawBars) {
			if (it.part == IP_VALUE) {
				drawScrollBars(pane);
				changeSliderDown(pane, partAt(1, value.kind & ITEM_VALUE ? 1 : 2, it.line));	/* bug (read, not run): a value with an address has 2 lines.
					The window of an int, run, has no bar at the side, not even zoomed */
				checkDisplay();
				changeAcrossSlider(pane, partAt(0, TEXT_SIZE, it.lineColumn));
				checkDisplay();
			} else if (it.part == IP_LINES) {
				drawScrollBars(pane);
				changeSliderDown(pane, partAt(1, value.lines, it.line));
				checkDisplay();
				changeAcrossSlider(pane, partAt(0, TEXT_SIZE, it.lineColumn));
				checkDisplay();
			} else if (it.part == IP_FUNCTIONS) {
				drawScrollBars(pane);
				changeSliderDown(pane, partAt(1, value.functions, it.function));
				checkDisplay();
				changeAcrossSlider(pane, partAt(0, TEXT_SIZE, it.functionColumn));
				checkDisplay();
			}
			drawBars = 0;
		}
		if (it.part == IP_VALUE) {
			key = listKey(inspectorOutOfScope ? 0 : ADDRESS_LINE + 1, it.lineRows, width, &it.lineColumn, &it.line, &it.topLine,
				columnsBetween(width, barEnd), 3, 0, 0);
			newLine = it.line;
			newTop = it.topLine;
			newColumn = it.lineColumn;
		} else if (it.part == IP_LINES) {
			key = listKey(inspectorOutOfScope ? 0 : value.lines + ADDRESS_LINE, it.lineRows, width, &it.lineColumn, &it.line, &it.topLine,
				columnsBetween(width, barEnd), 3, 0, 0);
			newLine = it.line;
			newTop = it.topLine;
			newColumn = it.lineColumn;
		} else {
			key = listKey(inspectorOutOfScope ? 0 : value.functions + (value.flags & IF_CONSTANT || it.kind == IK_BOTH_LISTS ? 0 : 1),
				it.functionRows, width, &it.functionColumn, &it.function, &it.topFunction, columnsBetween(width, barEnd), 3, 0, 0);
			newLine = it.function;
			newTop = it.topFunction;
			newColumn = it.functionColumn;
		}
		INSPECTOR(shownInspector) = it;
		if (key < NO_MEANING && key != PRESSED_OUTSIDE) break;
		if (!inspectorOutOfScope) {
			if (newTop != oldTop || newColumn != oldColumn) {
				if (it.part == IP_LINES) closeLinesPane(OF(w, inspector), 0);
				else if (it.part == IP_FUNCTIONS) closeFunctionsPane(OF(w, inspector), 0);
				fillListsOfInspector(w);
				if (it.part == IP_LINES) pane = showLinesPane(OF(w, inspector), w, PANE_BORDER, PLAIN_LINE);
				else if (it.part == IP_FUNCTIONS) pane = showFunctionsPane(OF(w, inspector), w, PANE_BORDER, PLAIN_LINE);
				drawBar();
				newStatus = 1;
			} else if (newLine != oldLine) {
				removeBar(oldLine);
				drawBar();
				newStatus = 1;
			}
			oldTop = newTop;
			oldLine = newLine;
			oldColumn = newColumn;
		}
		if (key < NO_MEANING && key != PRESSED_OUTSIDE) break;
		switch (key) {
		case ALT_M: {
			int result;

			if (it.part == IP_LINES) closeLinesPane(OF(w, inspector), 0);
			else if (it.part == IP_FUNCTIONS) closeFunctionsPane(OF(w, inspector), 0);
			if (canSetPart) {
				STRING_COPY(inspectText, shownValue);
				if (showDialog(&modifyDialog) == ANSWER_OK) {
					if (!openEvaluator()) {
						result = setPartValue(handleWord(it.value), newLine - 2, inspectText);
						closeEvaluator();
					} else result = ITEM_NO_ROOM;
					if (result) {
						if (result == ITEM_WRONG) showFatal(TOKEN_TEXT_BUFFER, 0);
						else showFatal("Out of memory", 0);
					} else {
						redrawAllInspectors();
						redrawWatches();
						redrawRegisters();
					}
				}
			} else showFatal("Cannot be modified", 0);
			return DONE;
		}
		case ALT_I: {
			int ok;

			if (it.part == IP_LINES) closeLinesPane(OF(w, inspector), 0);
			else if (it.part == IP_FUNCTIONS) closeFunctionsPane(OF(w, inspector), 0);
			if (canSetRange) {
				STRING_COPY(rangeStart, "0");
				STRING_COPY(rangeSize, "5");
				if (showDialog(&rangeDialog) == ANSWER_OK) {
					value.firstLine = RTL_ATOL(rangeStart);
					value.lines = parseWord(rangeSize, &ok);
					if (value.lines <= 0) value.lines = 1;
					if (value.lines > MOST_LINES) value.lines = MOST_LINES;
					value.functions = 0;
					value.flags |= IF_RANGE;
					VALUE(it.value) = value;
					it.line = it.topLine = 1;
					INSPECTOR(shownInspector).line = 1;
					INSPECTOR(shownInspector).topLine = 1;
					if (!openEvaluator()) {
						evaluateItemAgain(handleWord(it.value));
						closeEvaluator();
					} else {
						showFatal("Out of memory", 0);
						return DONE;		/* match: so BCC joins the end of this call with the one below */
					}
				}
			} else showFatal("Does not have range.", 0);
			return DONE;
		}
		case ENTER:
			if (inspectorOutOfScope) break;
			if (value.kind == ITEM_FUNCTION && !(value.flags & IF_CONSTANT)) {
				removeBar(it.line);
				closeLinesPane(shownInspector, 0);
				it = INSPECTOR(shownInspector);
				at = value.line;
				if (!at.file) {
					showFatal(symbolNotFound, 0);
					return DONE;
				}
				showLineOfFile(at);
				return PART_EDITOR;
			}
			if (!canEnter) break;
			if (it.part == IP_LINES) {
				removeBar(it.line);
				closeLinesPane(OF(w, inspector), 0);
			} else if (it.part == IP_FUNCTIONS) {
				removeBar(it.function);
				closeFunctionsPane(OF(w, inspector), 0);
			}
			makeInspector(0, 1, newLine);
			return DONE;
		case ESCAPE:
			key = SK_CLOSE;
			goto leave;
		case PRESSED_OUTSIDE:
			if (pageAt(lastKey->at, &place) != PAGE_OF(w)) {
				key = PRESSED_OUTSIDE;
				goto leave;
			}
			INSPECTOR(shownInspector) = it;
			if (pressedOtherList(lastKey->at)) {
				it = INSPECTOR(shownInspector);
				goto otherList;
			}
			switch (partOfFrame(lastKey->at)) {
			case ON_CLOSE_BOX:
				key = SK_CLOSE;
				goto leave;
			case ON_TITLE:
				key = ORDER_DRAG_TITLE;
				goto leave;
			case ON_ZOOM_BOX:
				key = ORDER_ZOOM;
				goto leave;
			case ON_CORNER:
				key = ORDER_DRAG_CORNER;
				goto leave;
			}
			break;
		case TAB_KEY:
		otherList:
			if (inspectorOutOfScope) break;
			if (!it.functionRule) break;
			if (it.part == IP_FUNCTIONS) {
				INSPECTOR(shownInspector) = it;
				removeBar(it.function);
				closeFunctionsPane(OF(w, inspector), 0);
				INSPECTOR(shownInspector).part = IP_LINES;
				paintInspectorFrame(w, 1);
				pane = showLinesPane(OF(w, inspector), w, PANE_BORDER, PLAIN_LINE);
				it = INSPECTOR(shownInspector);
				oldColumn = it.lineColumn;
				oldLine = it.line;
				oldTop = it.topLine;
			} else {
				INSPECTOR(shownInspector) = it;
				removeBar(it.line);
				closeLinesPane(OF(w, inspector), 0);
				INSPECTOR(shownInspector).part = IP_FUNCTIONS;
				paintInspectorFrame(w, 1);
				pane = showFunctionsPane(OF(w, inspector), w, PANE_BORDER, PLAIN_LINE);
				it = INSPECTOR(shownInspector);
				oldColumn = it.functionColumn;
				oldLine = it.function;
				oldTop = it.topFunction;
			}
			drawBar();
			newStatus = 1;
			drawBars = 1;
			break;
		}
	}
leave:
	INSPECTOR(shownInspector) = it;
	if (it.part == IP_LINES || it.part == IP_VALUE) {
		removeBar(it.line);
		if (it.part == IP_LINES) closeLinesPane(OF(w, inspector), 0);
	} else {
		removeBar(it.function);
		closeFunctionsPane(OF(w, inspector), 0);
	}
	return key;
}

/* ---- all inspectors */

void redrawAllInspectors(void)
{
	unsigned oldPage;
	register int left;
	register struct window near *w;

	oldPage = currentPage();
	if (kindIsOpen(INSPECTOR_WINDOW)) for (w = 0, left = windowCount; left; ++w, --left) renewInspectorValue(w);
	usePage(oldPage);
}

/* closes those whose value belongs to a program that is gone */
void closeInvalidInspectors(void)
{
	int closed;
	register struct window near *w;
	register int left;

	do {
		closed = 0;
		if (kindIsOpen(INSPECTOR_WINDOW)) {
			for (w = 0, left = windowCount; left; ++w, --left) {
				if (OF(w, inspector) && isOld(handleWord(INSPECTOR(OF(w, inspector)).value))) {
					endOneWindow(w);		/* the records have moved: begin again */
					closed = 1;
					break;
				}
			}
		}
	} while (closed);
}

/* gives the memory back, not the window */
void dropInspector(register unsigned inspector)
{
	if (inspector) {
		if (INSPECTOR(inspector).value) freeHandle(INSPECTOR(inspector).value);
		freeHandle(inspector);
	}
}

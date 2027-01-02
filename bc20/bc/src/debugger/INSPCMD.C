/* target: ovr165 */
/* opts: -mm -p -Y -O -Z -d -y -rd */
/* in 3.0: 32 at 06C7 */
/* INSPCMD.C: the commands that open an Inspector window, for an expression or for a line of another inspector. What
   the windows show is in INSPITEM.C */
#include "NAMES30.H"
#include "RTL.H"
#include "HANDLES.H"
#include "KEYS.H"
#include "SCREEN.H"
#include "VIDEO.H"
#include "IDEWIN.H"
#include "MENUS.H"
#include "MENUCMDS.H"
#include "NOTICE.H"
#include "IDEMAIN.H"
#include "IDEMEM.H"
#include "DIALOGS.H"
#include "DEBUGGER.H"
#include "INSPITEM.H"
#include "INSPECT.H"
#include "EDBUFFER.H"
#include "VERSION.H"

#define MOST_WINDOWS	63

#define INSPECTOR(handle)	(*(struct inspector far *)handleAddress(handle))
/* the beginning of an item's block is all that is needed here */
#define VALUE(handle)		(*(itemHead far *)handleAddress(handle))

char quietInspectors;		/* do not draw */
char inspectText[256];		/* the dialog's expression */
textPlace inspectionPlace;		/* where the names of the expression are looked up */

/* the bar begins in the first list that has lines */
void setActivePart(register struct window near *w)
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

#define ROWS(count)	((count) > 6 ? 6 : (count))	/* a new window shows no more */

/* the place of a new window: below the cursor, or as far down and to the right as there is room */
static void far placeInspector(register struct window near *w)
{
	int height, width, at, least;
	itemHead value;
	struct inspector it;

	it = INSPECTOR(OF(w, inspector));
	value = VALUE(it.value);
	width = STRING_LENGTH(handleAddress(it.value) + value.title) + 30;
	if (width > SCREEN_COLUMNS) width = SCREEN_COLUMNS;
	if ((least = windowKinds[INSPECTOR_WINDOW].width + 2) > width) width = least;
	at = (unsigned char)newInspectorAt + 1;
	if (at + width >= SCREEN_COLUMNS) at -= at + width - SCREEN_COLUMNS;
	OF(w, place.left) = at;
	OF(w, place.right) = OF(w, place.left) + width - 1;
	switch (it.kind) {
	case IK_ONE_LIST:
		if (value.flags & IF_CONSTANT) {
			if (value.kind) height = 3;
			else if (value.lines) height = ROWS(value.lines) + 2;
			else if (value.functions) height = ROWS(value.functions) + 2;
			else height = 3;
		} else if (value.kind == ITEM_VALUE) height = 4;
		break;
	case IK_WITH_ADDRESS:
		if (value.lines) height = ROWS(value.lines) + 5;
		else if (value.functions) height = ROWS(value.functions) + 5;
		else height = 5;
		break;
	case IK_BOTH_LISTS:
		height = ROWS(value.functions) + ROWS(value.lines) + 6;
		break;
	case IK_NO_ADDRESS:
		height = ROWS(value.functions) + ROWS(value.lines) + 3;
		break;
	}
	at = (unsigned char)(newInspectorAt >> 8) + 1;
	if (at + height >= ideScreen.rows - 2) at -= at + height - (ideScreen.rows - 1);
	OF(w, place.bottom) = (OF(w, place.top) = at) + height - 1;
	OF(w, unzoomed) = OF(w, place);
	INSPECTOR(OF(w, inspector)) = it;
}

/* the kind of the current inspector, by the lists that its value has */
void chooseListsShown(void)
{
	itemHead value;
	struct inspector it;

	it = INSPECTOR(shownInspector);
	value = VALUE(it.value);
	if (value.flags & IF_CONSTANT) {
		if (value.kind == ITEM_FUNCTION && value.lines) it.kind = IK_WITH_ADDRESS;
		else it.kind = value.lines && value.functions ? IK_NO_ADDRESS : IK_ONE_LIST;
	} else if (value.kind == ITEM_VALUE) it.kind = IK_ONE_LIST;
	else if (value.lines && value.functions) it.kind = IK_BOTH_LISTS;
	else it.kind = IK_WITH_ADDRESS;
	INSPECTOR(shownInspector) = it;
}

/* opens a window for the expression TEXT or, with FOLLOW, for LINE of the list in the current inspector that has the bar */
int makeInspector(char far *text, int follow, REGISTER_20 int line)
{
	int result;
	REGISTER_101 unsigned made;
	unsigned i;			/* match: these three are used for one thing after another */
	int n, count;
	itemHead value;
	struct inspector it;
	register struct window near *w;

	count = 0;
	for (i = 0, n = windowCount; n + count >= MOST_WINDOWS; i += sizeof(struct window), --n) {
		if (OF((struct window near *)i, inspector)) {
			if (++count >= MOST_WINDOWS) {
				showFatal("Too many inspectors", 0);
				return DONE;
			}
		}
	}
	made = allocHandle(sizeof it);
	RTL_MEMSET(&it, 0, sizeof it);
	it.line = it.topLine = it.function = it.topFunction = 1;
	it.value = allocHandle(sizeof value);
	it.format = setInspectorFormat(follow ? shownInspector : -1);
	INSPECTOR(made) = it;
	RTL_MEMSET(&value, 0, sizeof value);
	VALUE(it.value) = value;
	if (follow) {
		i = 0;				/* 1: a function */
		n = INSPECTOR(shownInspector).value;
		count = VALUE(n).flags;
		if (INSPECTOR(shownInspector).part == IP_LINES) {
			if (!(count & IF_CONSTANT)) --line;
			if (count & IF_RANGE) line += VALUE(n).firstLine;
		} else if (INSPECTOR(shownInspector).part == IP_FUNCTIONS) {
			i = 1;
			if (!(count & IF_CONSTANT) && !VALUE(n).lines) --line;
		}
		if (!openEvaluator()) {
			result = itemFromLine(handleWord(INSPECTOR(shownInspector).value), handleWord(it.value), i, line - 1);
			closeEvaluator();
		} else result = ITEM_NO_ROOM;
	} else if (!openEvaluator()) {		/* bug (read, not run): otherwise result has no value */
		result = inspect(text, handleWord(it.value), inspectionPlace, 0);
		closeEvaluator();
	}
	if (result) {
		/* match: on one line, or BCC does not join the ends of the two calls */
		if (result == ITEM_WRONG) showFatal(TOKEN_TEXT_BUFFER, 0); else showFatal("Out of memory evaluating expression", 0);
		dropInspector(made);
		return DONE;
	}
	value = VALUE(it.value);
	shownInspector = made;
	if (windowCount) makeInactive(activeWindow);
	w = addWindow(INSPECTOR_WINDOW);
	OF(w, inspector) = made;
	chooseListsShown();
	placeInspector(w);
	setActivePart(w);
	divideInspector(w);
	quietInspectors++;
	i = putOnScreen(w);
	INSPECTOR(made).page = i;
	quietInspectors--;
	return DONE;
}

/* inspects the word at the cursor, or asks when there is none */
int inspectWord(REGISTER_20 int withWord)
{
	REGISTER_101 int file;
	windowHandle editor;

	closeMenus(-1);
	RTL_MEMSET(&inspectionPlace, 0, sizeof inspectionPlace);
	if (activeWindow != NO_WINDOW && OF(activeWindow, kind) == &windowKinds[EDITOR_WINDOW] && (editor = findTopmost()) == EDITED_WINDOW
	 && (file = lookUpFile(whichFile(findTopmost()), EDITOR_RECORD(editor)->cursor.line)) != 0) {
		inspectionPlace.line.file = file;
		inspectionPlace.line.line = EDITOR_RECORD(editor)->cursor.line;
		inspectionPlace.column = EDITOR_RECORD(editor)->cursor.column;
	}
	inspectText[0] = 0;
	if (withWord) takeWordAtCursor(inspectText, sizeof inspectText);
	if (inspectText[0]) {
		if (!OF(activeWindow, inspector)) {
			newInspectorAt = screenCursor();
			if (!OF(activeWindow, editor)) newInspectorAt = newInspectorAt & 0xFF00 | OF(activeWindow, place.left) + 1;
		}
		return makeInspector(inspectText, 0, 0);
	}
	return askWhatToInspect(withWord);
}

int inspectName(void)
{
	return inspectWord(1);
}

/* the dialog; it begins with the word at the cursor */
int askWhatToInspect(int withWord)
{
	register int key;

	RTL_MEMSET(&inspectionPlace, 0, sizeof inspectionPlace);
	inspectText[0] = 0;
	if (withWord) takeWordAtCursor(inspectText, sizeof inspectText);
	switch (showDialog(&inspectDialog)) {
	case ANSWER_OK:
		newInspectorAt = 1 << 8 | 40;
		key = makeInspector(inspectText, 0, 0);
		break;
	default:
		key = DONE;
	}
	return key;
}

int commandInspect(void)
{
	return askWhatToInspect(1);
}

/* the dialog's OK button: without an expression the dialog stays */
int pressedInspectOk(void)
{
	return STRING_LENGTH(inspectText) == 0 ? 0 : 1;
}

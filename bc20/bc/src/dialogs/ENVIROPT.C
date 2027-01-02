/* target: ovr148 */
/* opts: -mm -p -Y -O -Z -d -y */
/* in 3.0: 23 at 0000 */
/* ENVIROPT.C: what the dialogs of Options|Environment do: Preferences, Mouse with its test of the double click, and Editor */
#include "RTL.H"
#include "HANDLES.H"
#include "HEAPPOOL.H"
#include "FILENAME.H"
#include "NOTICE.H"
#include "KEYS.H"
#include "MOUSE.H"
#include "VIDEO.H"
#include "SCREEN.H"
#include "IDEWIN.H"
#include "OPTIONS.H"
#include "TEXTS.H"
#include "DIALOG.H"
#include "INPUTLIN.H"
#include "DLGFUNCS.H"
#include "DLGVARS.H"
#include "EDBUFFER.H"
#include "PROJFILE.H"
#include "MENUS.H"
#include "VERSION.H"
#ifdef BC30
#include "IDEMAIN.H"
extern char far *RTL_LTOA(long value, char far *to, int radix);
#endif

int mouseReversed;		/* the dialog's buttonsSwapped */
/* the double click's time as the dialog found it */
static int oldClickTime;

/* the list behind the slider: the text to click on, and in its frame the scroll bar */
#define PANE_OF(control)	(((ownControl far *)farAddress(control))->data)

/* is the mouse on the switch that lies in the control */
int pressACheckBox(void far *control, int column, int row)
{
	return (*controlHits[CK_CHECK])(PANE_OF(control), column, row);
}

/* only an EGA or VGA with more than 200 lines of points can show 43 or 50 rows of text */
void beginScreenPreferences(void far *control, int event)
{
	choice far *manyLines;

	manyLines = (choice far *)farAddress(((drawnControl far *)farAddress(control))->data) + 1;
	if (ideScreen.adapter & (VA_EGA | VA_VGA)) {
		if (ideScreen.scanLines == 200) manyLines->head.state |= CS_GREY;
	} else manyLines->head.state |= CS_GREY;
}

int checkTabSize(void far *field, int key, int event)
{
	if (!(event & CD_END)) return key;
	if (checkByteInField(&tabSize, tabSizeText, 2, 16)) return key;
	return 0;
}

int donePreferencesDialog(REGISTER_101 int answer)
{
	if (screenSmallLetters && screenSize == USUAL_ROWS || !screenSmallLetters && screenSize > USUAL_ROWS) {
		if (screenSmallLetters) useSmallLetters();
		else useLargeLetters();
	}
#ifdef TC101
	if (answer != ANSWER_LEFT && answer != -1 && shortMenus) setTabSizes();
#endif
#ifdef BC30
	if (answer != ANSWER_LEFT && answer != -1) {
		switch (commandSet) {
			case COMMANDS_CUA:
				if (editorKeys != cuaEditorKeys) {
					keyMap = cuaMeanings;
					useEditorKeys(cuaEditorKeys);
					setRightButton(rightButtonDoes);
				}
				alternateKeys = 0;
				break;
			default:
				if (editorKeys != alternateEditorKeys) {
					keyMap = alternateMeanings;
					useEditorKeys(alternateEditorKeys);
					setRightButton(rightButtonDoes);
				}
				alternateKeys = 1;
		}
	}
#endif
	return answer;
}

void enterMouseOptions(void far *control, int event)
{
	oldClickTime = doubleClickTime;
	rightButtonDoes = rightButton();
	mouseReversed = buttonsSwapped;
}

int acceptMouseSettings(register int answer)
{
	if (answer == ANSWER_LEFT || answer == -1) doubleClickTime = oldClickTime;	/* match: the same number twice, here and below */
	else {
		setRightButton(rightButtonDoes);
		buttonsSwapped = mouseReversed;
	}
	return answer;
}

void enterEditorOptions(void far *control, int event)
{
	editorToVariables();
}

int leaveEditOptions(register int answer)
{
	if (answer != ANSWER_LEFT && answer != -1) {
		dialogToEditor();
		setTabSizes();
	}
	return answer;
}

int pressMouseSlider(void far *control, int column, int row)
{
	return (*controlHits[CK_LIST])(PANE_OF(control), column, row);
}

int letterMouseSpeed(void far *control, char key)
{
	return (*controlLetters[CK_LIST])(PANE_OF(control), key);
}

/* A double click on the text changes its colour: so the user sees whether the time suits */
int enterMouseSpeed(void far *control)
{
	listPane far *pane;
	struct window near *window;
#ifdef TC101
	unsigned width;
	int dragging, done;
	register int marked, key;
#else
	int dragging, done, marked;
	register int key;
	register unsigned width;
#endif

	dragging = done = marked = 0;
	width = STRING_LENGTH(OVR_ENSURE_IMAGE_LOADED(mouseTestLine));
	openWindowForList(PANE_OF(control), dialogColours[DC_TEXT], dialogColours[DC_LIST], CD_ACTIVE);
	displayTitle(((listPane far *)farAddress(PANE_OF(control)))->title, CD_ACTIVE);
	writeAt(2, 1, mouseTestLine);
	pane = farAddress(PANE_OF(control));
	window = pane->record;
	useHelpAndHint(pane->help, pane->hint);
	isMouseDown();
	drawLowerScrollBar(window);
	while (1) {
		changeAcrossSlider(window, partAt(2, width, doubleClickTime));
		if (done) break;
		useHelpAndHint(((listPane far *)farAddress(PANE_OF(control)))->help, ((listPane far *)farAddress(PANE_OF(control)))->hint);
		key = keyOf(nextInput());
		if (dragging) {
			if (key == MOUSE_UP) dragging = 0;
			continue;
		}
		switch (key) {
			case MOUSE_DOWN:
			case MOUSE_TWICE:
				if (!isInWindow(lastKey->at)) goto leave;
				dragging = 1;
				if ((char)(placeInPage(lastKey->at) >> 8) == 1 && key == MOUSE_TWICE) {
					if (marked) {
						marked = 0;
						writeAt(2, 1, mouseTestLine);
					} else {
						marked = 1;
						writeInColour(2, 1, mouseTestLine, dialogColours[DC_LIST_ACTIVE]);
					}
				}
				break;
			case COLUMN_LEFT:
			case PAGE_LEFT:
				if (doubleClickTime > 2) doubleClickTime--;
				break;
			case COLUMN_RIGHT:
			case PAGE_RIGHT:
				if (doubleClickTime < width) doubleClickTime++;
				break;
			case ACROSS_BAR_DRAGGED:
				doubleClickTime = sliderAt(2, width, lastKey->at);
				break;
			default:
			leave:
				done = 1;
		}
	}
	displayTitle(((listPane far *)farAddress(PANE_OF(control)))->title, CD_NORMAL);
	endListPane(PANE_OF(control), 0);
	return key;
}

void drawMouseSpeed(void far *control, REGISTER_20 int event)
{
	REGISTER_101 int width;
	register struct window near *window;

	width = STRING_LENGTH(OVR_ENSURE_IMAGE_LOADED(mouseTestLine)) - 2;
	openWindowForList(PANE_OF(control), dialogColours[DC_TEXT], dialogColours[DC_LIST], event);
	displayTitle(((listPane far *)farAddress(PANE_OF(control)))->title, event);
	writeAt(2, 1, mouseTestLine);
	window = ((listPane far *)farAddress(PANE_OF(control)))->record;
	drawLowerScrollBar(window);
	changeAcrossSlider(window, partAt(1, width, doubleClickTime));
	window = ((listPane far *)farAddress(PANE_OF(control)))->record;
	endListPane(PANE_OF(control), 0);
}

#ifdef BC30
/* the field Library Page Size of Options|Librarian */
int checkPageSize(void far *field, int key, int event)
{
	long wanted, size;
	int shift;

	size = 16;
	shift = 4;
	if (!(event & CD_END)) return key;
	wanted = RTL_ATOL(pageSizeText);
	while (size < 32769) {
		if (wanted == size) {
			libraryPageSize = size;
			libraryPageShift = shift;
			return key;
		}
		size *= 2;
		shift++;
	}
	showFatal("Page size must be a power of 2", "no smaller than 16 and no larger than 32768.");
	RTL_LTOA(libraryPageSize, pageSizeText, 10);
	return 0;
}

/* Options|Librarian */
int askLibrarianOptions(void)
{
	unsigned oldSize;
	int oldShift;

	oldSize = libraryPageSize;
	oldShift = libraryPageShift;
	RTL_LTOA(libraryPageSize, pageSizeText, 10);
	if (showDialog(currentArgument()) != ANSWER_OK) {
		libraryPageSize = oldSize;
		libraryPageShift = oldShift;
	}
	return DONE;
}

#else
/* the dots that the user has typed go away: there is one before the text already */
int checkDefaultExtension(void far *field, REGISTER_20 int key, int event)
{
	register char *s;

	if (!(event & CD_END)) return key;
	s = defaultExtension;
	while (*s == '.') copyText(s, s + 1);
	if (splitPath(dottedExtension, 0, 0, 0, 0) & HAS_WILDCARD) {
		showFatal("Extension may not contain wildcards", defaultExtension);
		return 0;
	}
	return key;
}

#endif
/* Del in a list is the button Delete: the dialog gets its letter */
int keyDel(void far *list, REGISTER_20 int key)
{
	if (key == SK_DEL) {
		lastKey->key = 'D';
		return SK_NONE;
	}
	return key;
}

#ifdef BC30
/* the dots that the user has typed go away: there is one before the text already */
int checkDefaultExtension(void far *field, register int key, int event)
{
	char *s, *wrong;
	char text[10];

	if (event & CD_END) {
		s = defaultExtension;
		while (*s == '.') copyText(s, s + 1);
		if (findAnyOf(dottedExtension, "?*")) {
			showFatal("Extension may not contain wildcards", 0);
			return 0;
		}
		if ((wrong = findAnyOf(dottedExtension, ";,=+<>|\"[]")) != 0) {
			formatInto(text, "'%c'", *wrong);
			showFatal("Extension contains invalid character", text);
			return 0;
		}
	}
	return key;
}
#endif

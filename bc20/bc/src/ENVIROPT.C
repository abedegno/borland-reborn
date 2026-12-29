/* target: ovr148 */
/* opts: -mm -p -Y -O -Z -d -y */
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
#include "DLGTOOLS.H"
#include "DLGFUNCS.H"
#include "DLGVARS.H"

extern void editorToDialog(void);		/* 11F4:0650: the bits of the editor's options to the variables of the dialog, */
extern void dialogToEditor(void);		/* 11F4:06E5: and back */
extern void setTabSizes(void);			/* 11F4:05E4: tabSize to all editors */
extern int checkNumber(char *number, char *text, int from, int to);	/* 1288:0B5A: takes it from the text; or a message, and 0 */
extern int nextInput(void);			/* 03FF:096C */
extern unsigned placeInPage(unsigned at);	/* 15B6:0550 */
extern char tabSize;				/* DS:21B5 */
extern char dottedExtension[];			/* DS:220E: the point, and defaultExtension */

#define CANCELLED	(-1)

/* the double click's time as the dialog found it */
static int oldClickTime;

/* the list behind the slider: the text to click on, and in its frame the scroll bar */
#define PANE_OF(control)	(((ownControl far *)farAddress(control))->data)

int pressACheckBox(void far *control, int column, int row)
{
	return (*controlHits[CK_CHECK])(PANE_OF(control), column, row);
}

/* 43 and 50 lines are not for all adapters */
void beginScreenPreferences(void far *control, int event)
{
	choice far *manyLines;

	manyLines = (choice far *)farAddress(((drawnControl far *)farAddress(control))->data) + 1;
	if (ideScreen.adapter & (VA_EGA | VA_VGA)) {
		if (ideScreen.scanLines == 200) manyLines->head.state |= 8;
	} else manyLines->head.state |= 8;
}

int checkTabSize(void far *field, int key, int event)
{
	if (!(event & FIELD_LEFT)) return key;
	if (checkNumber(&tabSize, tabSizeText, 2, 16)) return key;
	return 0;
}

int donePreferencesDialog(int answer)
{
	if (screenLines && screenSize == 25 || !screenLines && screenSize > 25) {
		if (screenLines) useSmallLetters();
		else useLargeLetters();
	}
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
	if (answer == CANCELLED || answer == -1) doubleClickTime = oldClickTime;
	else {
		setRightButton(rightButtonDoes);
		buttonsSwapped = mouseReversed;
	}
	return answer;
}

void enterEditorOptions(void far *control, int event)
{
	editorToDialog();
}

int leaveEditOptions(register int answer)
{
	if (answer != CANCELLED && answer != -1) {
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
	int dragging, done, marked;
	register int key;
	register unsigned width;

	dragging = done = marked = 0;
	width = STRING_LENGTH(OVR_ENSURE_IMAGE_LOADED(mouseTestLine));
	openPane(PANE_OF(control), dialogColours[3], dialogColours[0x2E], DRAW_CURRENT);
	drawCaption(((listPane far *)farAddress(PANE_OF(control)))->title, DRAW_CURRENT);
	writeAt(2, 1, mouseTestLine);
	pane = farAddress(PANE_OF(control));
	window = (struct window near *)pane->handle;
	showControlHint(pane->help, pane->hint);
	wasPressed();
	drawLowerScrollBar(window);
	while (1) {
		changeAcrossSlider(window, partAt(2, width, doubleClickTime));
		if (done) break;
		showControlHint(((listPane far *)farAddress(PANE_OF(control)))->help, ((listPane far *)farAddress(PANE_OF(control)))->hint);
		key = keyOf(nextInput());
		if (dragging) {
			if (key == MOUSE_UP) dragging = 0;
			continue;
		}
		switch (key) {
			case 0x43:
			case MOUSE_TWICE:
				if (!isInWindow(lastKey->at)) goto leave;
				dragging = 1;
				if ((char)(placeInPage(lastKey->at) >> 8) == 1 && key == MOUSE_TWICE) {
					if (marked) {
						marked = 0;
						writeAt(2, 1, mouseTestLine);
					} else {
						marked = 1;
						writeInColour(2, 1, mouseTestLine, dialogColours[0x30]);
					}
				}
				break;
			case 0x15:
			case 0x2A:
				if (doubleClickTime > 2) doubleClickTime--;
				break;
			case 0x16:
			case 0x2B:
				if (doubleClickTime < width) doubleClickTime++;
				break;
			case 0x4A:
				doubleClickTime = sliderAt(2, width, lastKey->at);
				break;
			default:
			leave:
				done = 1;
		}
	}
	drawCaption(((listPane far *)farAddress(PANE_OF(control)))->title, DRAW_IDLE);
	closePane(PANE_OF(control), 0);
	return key;
}

void drawMouseSpeed(void far *control, register int event)
{
	int width;
	register struct window near *window;

	width = STRING_LENGTH(OVR_ENSURE_IMAGE_LOADED(mouseTestLine)) - 2;
	openPane(PANE_OF(control), dialogColours[3], dialogColours[0x2E], event);
	drawCaption(((listPane far *)farAddress(PANE_OF(control)))->title, event);
	writeAt(2, 1, mouseTestLine);
	window = (struct window near *)((listPane far *)farAddress(PANE_OF(control)))->handle;
	drawLowerScrollBar(window);
	changeAcrossSlider(window, partAt(1, width, doubleClickTime));
	window = (struct window near *)((listPane far *)farAddress(PANE_OF(control)))->handle;
	closePane(PANE_OF(control), 0);
}

/* the points that the user has typed go away: there is one before the text already */
int checkDefaultExtension(void far *field, register int key, int event)
{
	register char *s;

	if (!(event & FIELD_LEFT)) return key;
	s = defaultExtension;
	while (*s == '.') copyText(s, s + 1);
	if (splitPath(dottedExtension, 0, 0, 0, 0) & HAS_WILDCARD) {
		showFatal("Extension may not contain wildcards", defaultExtension);
		return 0;
	}
	return key;
}

/* Del in a list is the button Delete: the dialog gets its letter */
int keyDel(void far *list, register int key)
{
	if (key == SK_DEL) {
		lastKey->key = 'D';
		return SK_NONE;
	}
	return key;
}

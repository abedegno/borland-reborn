/* target: ovr149 */
/* opts: -mm -p -Y -O -Z -d -y -rd */
/* in 3.0: 24 at 0000 */
/* opts in 3.0: -rd */
/* DIALOG.C: dialog boxes. A dialog is a record with a list of its controls (DIALOG.H). For each kind of control there are
   four functions, in four tables: is the mouse on it, does a letter select it, let the user work with it, draw it.

   The records are data of overlays, and so are most texts. farAddress() gives their address, and any call can move the overlay:
   so the code asks for the address again and again and keeps the "handle" pointer. RECORD(type, p) stands for that.

   While a dialog runs, its variables get the new values at once. saveValues() keeps the old ones, and Esc brings them back.
   One dialog can open another; askDialog() keeps the state of the first one on the stack. */
#include "RTL.H"
#include "HANDLES.H"
#include "SCREEN.H"
#include "VIDEO.H"
#include "KEYS.H"
#include "MOUSE.H"
#include "FILENAME.H"
#include "ENABLE.H"
#include "MENUS.H"
#include "MENUCMDS.H"
#include "LISTKEY.H"
#include "IDETEXT.H"
#include "NOTICE.H"
#include "DIALOG.H"
#include "INPUTLIN.H"
#include "FILEBOX.H"
#include "MAINLOOP.H"
#include "COMPILER.H"
#include "HELPNUMS.H"
#include "VERSION.H"

#define THE_DIALOG	RECORD(dialog, theDialog)
/* one of several records behind each other, of which P is the first */
#define ITEM(type, p, i)	(RECORD(type, p) + (i))
/* the control from the outside: which record it has */
#define CONTROL(i)	RECORD(control, controlAt(i))

#define IN_COLOUR	(ideScreen.colours == ALL_COLOURS)
#define AT_COLUMN	((unsigned char)lastKey->at)
#define AT_ROW	((unsigned char)(lastKey->at >> 8))

/* commands of the menus and the frame */

#define LEFT_BY_COMMAND	8		/* an answer, when commandEnds is set */
#define PRESS_TIME	20		/* milliseconds that a button stays down after a key */

/* a control that cannot be reached: 1.01 also forgot what happens to it (the high byte of EVENT) */
#ifdef TC101
#define DRAW_GREY(event)	event = CD_DISABLED
#else
#define DRAW_GREY(event)	event &= ~CD_KIND; event |= CD_DISABLED
#endif

#ifdef BC30
#define IS_ASCII(c)	((unsigned)(c) < 0x80)
/* only the offsets: of a record of an overlay, the segment can be its number in one of them and the paragraph in the other */
#define SAME_RECORD(a, b)	((unsigned)(a) == (unsigned)(b))
#define REGISTER_30	register	/* a variable that 3.0 keeps in a register, */
#define REGISTER_NOT_30			/* and one that only the older versions do */
#define REGISTER_ONLY_20
#else
#define REGISTER_30
#define REGISTER_NOT_30	register
#define REGISTER_ONLY_20	REGISTER_20
#define IS_ASCII(c)	((unsigned)((c) + 1) < 0x81)
#define SAME_RECORD(a, b)	((a) == (b))
#endif

static char lowerHalf[] = "\xDC";		/* the shadow of a button: half a character below, */
static char checkText[] = " [ ] ";
static char radioText[] = " ( ) ";
static unsigned mostInputs = 15;		/* of one field that are kept */
/* the lines of the list of former inputs */
static void (far *historyLines)(void far *list, int line, int event) = writeHistoryLine;
static unsigned char historyMark[] = { 0xDD, 2, 0x19, 1, 0xDE, 2 };	/* a down arrow behind an input field; drawing sets the colours */

/* the functions, by the kind of the control */
int (far *controlHits[])(void far *control, unsigned column, unsigned row) = {
	hitsInputField, hitRadioGroup, insideLoneCheck, insideCheckList, clickedSingleButton, hitsListPane, hitsListWithInput, hitsFileRows,
	0, 0, 0, 0, 0, mouseOnCustomControl
};
int (far *controlLetters[])(void far *control, char key) = {
	shortcutOfInputLine, selectsRadioBox, findSingleCheckBox, letterForCheckGroup, shortcutOfPushButton, lettersListBox, lettersListBox, lettersListBox,
	0, 0, 0, 0, 0, letterOfCustom
};
int (far *controlRuns[])(void far *control) = {
	handleInputField, handleRadioControl, workCheck, doCheckGroup, runOneButton, runListBox, enterInputList, operateFileRows,
	0, 0, 0, 0, 0, enterCustom
};
void (far *controlDraws[])(void far *control, int event) = {
	displayInputField, displayRadioItems, writeCheckField, showChecks, drawPushButton, drawOneList, showPick, putFileRows,
	paintFixedText, putInformationLine, paintTitledBox, showRule, writeDrawnRecord, showOwn
};

static unsigned long shortcutLetters;	/* letters and digits that select a control, a bit for each */
static unsigned typedDigits;
static unsigned typedLength;		/* of the text in the line with the bar */
static unsigned inputCount;		/* former inputs of the field at hand */
static struct windowKind listWindowKind;
static int commandEnds;			/* a command of the menus ends the dialog. Nothing sets it */
static int controlTotal;		/* controls of theDialog */
static unsigned offsetsOfTexts;		/* handles of the former inputs of the field at hand: where each begins, */
static unsigned formerTexts;		/* and the texts */
int isHistoryOpen;			/* the list of former inputs is open */
dialog far *theDialog;
static int result;			/* the answer; 0 while the dialog runs */
control far *theControl;		/* the one that gets the keys, */
int currentIndex;		/* and its number */
inputField far *historyOwner;		/* while its list of former inputs is open */

/* used before they are defined */
#ifndef BC30
static void near findCurrentChoice(void far *group);
#endif
static int near pickFormerInput(void far *field);
static void near keepInput(void far *field, char *text);
static void near keepPicked(void far *list, char *text);

/* the help and the hint that belong to the control which gets the keys */
void far useHelpAndHint(int help, char far *hint)
{
	if (!(helpNumber = help)) helpNumber = HC_NO_TOPIC;
	setHint(hint);
}

/* ---- where is the mouse */

static int near canBeReached(void far *record)
{
	return !(RECORD(controlHead, record)->state & CS_DISABLED) ? 1 : 0;
}

static int near isOnTitle(caption far *title, REGISTER_20 unsigned column, int row)
{
	return (title = farAddress(title)) != 0 && title->row == row && title->column <= column && title->width > column;
}

static int near isOnControl(controlHead far *head, REGISTER_20 unsigned column, int row)
{
	return (head = farAddress(head))->row == row && head->column <= column && head->width > column && !(head->state & CS_DISABLED);
}

int far isMouseDown(void)
{
	int key;

	return (key = keyOf(lastKey->key)) == MOUSE_DOWN || key == MOUSE_TWICE;
}

static void near cursorTo(int column, int row)
{
	moveCursor(column, row);
	setCursor(cursorShape(CURSOR_LINE));
}

static void near noCursor(void)
{
	setCursor(cursorShape(CURSOR_HIDDEN));
}

/* ---- the controls of the dialog */

static control far * near controlAt(int i)
{
	return ITEM(control, THE_DIALOG->controls, i);
}

int far selectThisControl(void far *record)
{
	void far *other;
	register int i;

	for (i = 0; i < controlTotal; i++) {
		other = controlAt(i)->record;
		if (SAME_RECORD(other, record)) break;
	}
	if (i < controlTotal) currentIndex = i;
	return currentIndex;
}

void far setButtonForEnter(void far *button)
{
	showButtonAs(button, CD_SECOND);
	THE_DIALOG->marked = button;
}

/* does the letter or digit select a control */
int far letterKnownHere(unsigned c)
{
	if (!IS_ASCII(c &= 0xFF)) return 0;
	if (IS_LETTER(c)) return shortcutLetters & 1L << (char)(RTL_TOUPPER(c) - 'A') ? 1 : 0;
	if (IS_DIGIT(c)) return typedDigits & 1 << (char)(c - '0') ? 1 : 0;
	return 0;
}

void far addLetter(unsigned c)
{
	if (IS_ASCII(c &= 0xFF)) {
		if (IS_LETTER(c)) shortcutLetters |= 1L << (char)(RTL_TOUPPER(c) - 'A');
		else if (IS_DIGIT(c)) typedDigits |= 1 << (char)(c - '0');
	}
}

/* writes a text in which a ~ stands before the letter that selects the control. The cursor is behind it then.
   bug (read, not run): a ~ at the end of the text, or before a control character, is an endless loop */
void far writeHotText(char column, char row, char far *text, int colour, int letterColour)
{
	register char *to;
	char far *from;
	unsigned char end;
	char cells[160];		/* character and colour in turn */

	to = cells;
	from = farAddress(text);
	while (*from) {
		if (*from == '~') {
			if (from[1] >= ' ') {
				from++;
				*to = *from;
				to++;
				addLetter(*from++);
				*to++ = letterColour;
			}
		} else {
			*to++ = *from++;
			*to++ = colour;
		}
	}
	writeCells(column, row, end = column + (to - cells) / 2 - 1, row, cells, 0);
	moveCursor(++end, row);
}

/* writes a text, cut or filled up with blanks to its width */
void far showTextInWidth(caption far *text, char colour)
{
	register char *end;
	caption far *p;
	char line[256];
	register int missing;

	RTL_STRNCPY(line, farAddress(RECORD(caption, text)->text), RECORD(caption, text)->width);
	p = RECORD(caption, text);
	line[p->width] = 0;
	end = line + (missing = STRING_LENGTH(line));
	missing = p->width - missing;
	for (; missing; missing--) *end++ = ' ';
	*end = 0;
	p = RECORD(caption, text);
	writeInColour(p->column, p->row, line, colour);
}

void far paintFixedText(void far *text, int event)
{
	showTextInWidth(text, dialogColours[DC_TEXT]);
}

void far putInformationLine(void far *text, int event)
{
	showTextInWidth(text, dialogColours[DC_INFORMATION]);
}

/* The screen library draws a frame only around a page. So this opens one, shows it without its text, and closes it again:
   what was behind it is not brought back, and the frame stays */
void far paintTitledBox(void far *box, REGISTER_20 int event)
{
	char colour;

#ifndef TC101
	if (RECORD(titledBox, box)->state & CS_GREY) {
		DRAW_GREY(event);
	}
#endif
	switch (event & CD_KIND) {
		case CD_ACTIVE: colour = dialogColours[DC_CHECK_ACTIVE]; break;
		case CD_NORMAL: colour = dialogColours[DC_CHECK]; break;
		case CD_DISABLED: colour = dialogColours[DC_GREY]; break;
	}
	openPage(OF(activeWindow, place.left) + RECORD(titledBox, box)->left + 1,
		OF(activeWindow, place.top) + RECORD(titledBox, box)->top + 1,
		OF(activeWindow, place.left) + RECORD(titledBox, box)->left + RECORD(titledBox, box)->width,
		OF(activeWindow, place.top) + RECORD(titledBox, box)->top + RECORD(titledBox, box)->height, 7, 0, 0, 0, 0, 1);
	showPage(0);
	setTitle(RECORD(titledBox, box)->title, colour);
	hidePage(0);
	closePage();
}

void far showRule(void far *line, int event)
{
	struct place far *at;
	char row;

	row = RECORD(rule, line)->row;
	at = (struct place far *)&OF(activeWindow, place);
	openPage(at->left + 1, at->top + row + 1, at->right + 1, at->bottom + 1, 6, 0, 0, 0, 0, 1);
	showPage(0);
	setBorder(6, dialogColours[DC_BORDER]);
	hidePage(0);
	closePage();
}

/* the title of a control; TITLE can be 0 */
void far displayTitle(caption far *title, int event)
{
	caption far *p;
#ifdef TC101
	unsigned char colour, letterColour;
	int column, row;
	char text[80];		/* the mark, and the title behind it */
	register char *mark;
	register int end;
#else
	unsigned char colour, letterColour, plain;
	int column, row;
	int mark;		/* a text with one character */
	int end;
	char text[82];
#endif

	if (!title) return;
#ifdef TC101
	mark = text;
	*(int *)mark = 0;
	*mark = ' ';
#else
	mark = 0;
	*(char *)&mark = ' ';
	plain = dialogColours[DC_TEXT];
#endif
	switch (event & CD_KIND) {
		case CD_ACTIVE:
#ifdef TC101
			colour = dialogColours[DC_TITLE_ACTIVE];
			letterColour = dialogColours[DC_TITLE_ACTIVE + 1];
			*mark = '\xAF';
#else
			plain = colour = dialogColours[DC_TITLE_ACTIVE];
			letterColour = dialogColours[DC_TITLE_ACTIVE + 1];
			*(char *)&mark = '\xAF';
#endif
			break;
		case CD_NORMAL:
			colour = dialogColours[DC_TITLE];
			letterColour = dialogColours[DC_TITLE + 1];
			break;
		case CD_DISABLED:
			colour = letterColour = dialogColours[DC_GREY];
			break;
	}
	p = RECORD(caption, title);
	column = p->column;
	row = p->row;
#ifdef TC101
	STRING_APPEND(text, farAddress(p->text));
	if (!IN_COLOUR) column--;
	else mark++;
	writeHotText(column, row, mark, colour, letterColour);
#else
	STRING_COPY(text, farAddress(p->text));
	if (!IN_COLOUR) writeHotText(column - 1, row, (char *)&mark, plain, plain);
	writeHotText(column, row, text, colour, letterColour);
#endif
	end = COLUMN_OF(cursorPlace());
	RECORD(caption, title)->width = end;
}

/* ---- the variables of the controls */

/* gets the controls ready, and adds up the sizes of their variables */
static int near beginControls(void)
{
	control far *p;
	union {
		inputField far *input;
		checkBox far *box;
		pickInput far *pick;
	} of;
	int count, item;
	char text[256];
	register int size, i;

	size = 0;
	for (i = 0; i < controlTotal; i++) {
		p = controlAt(i);
		switch (RECORD(control, p)->kind) {
			case CK_INPUT:
				p = controlAt(i);
				of.input = farAddress(RECORD(control, p)->record);
				size += of.input->size;
				if (of.input->history) {
					of.input->flags |= IF_HISTORY;
					STRING_COPY(text, of.input->text);
					keepInput(CONTROL(i)->record, text);
				}
				break;
			case CK_RADIO:
				size += RECORD(radioGroup, RECORD(control, p)->record)->size;
				break;
			case CK_CHECK:
				size += RECORD(checkBox, RECORD(control, p)->record)->size;
				break;
			case CK_CHECKS:
				count = RECORD(checkGroup, RECORD(control, p)->record)->count;
				for (item = 0; item < count; item++) {
					p = controlAt(i);
					of.box = ITEM(checkBox, RECORD(checkGroup, RECORD(control, p)->record)->boxes, item);
					size += of.box->size;
				}
				break;
			case CK_PICK_INPUT:
				of.pick = farAddress(CONTROL(i)->record);
				of.pick->pane.window.flags |= WF_AS_INPUT;
				of.pick->pane.current = 1;
				of.pick->pane.top = 1;
				of.pick->pane.does = historyLines;
				size += of.pick->size;
				STRING_COPY(text, of.pick->text);
				keepPicked(farAddress(CONTROL(i)->record), text);
				break;
		}
	}
	return size;
}

/* puts all variables one behind the other into the block */
static void near saveValues(unsigned handle)
{
	control far *p;
	char far *to;
	void far *from;
	union {
		inputField far *input;
		radioGroup far *radio;
		checkBox far *box;
		pickInput far *pick;
	} of;
	int count, item;
	register int size, i;

	to = fixHandle(handle);
	for (i = 0; i < controlTotal; i++) {
		p = controlAt(i);
		switch (RECORD(control, p)->kind) {
			case CK_INPUT:
				p = controlAt(i);
				of.input = farAddress(RECORD(control, p)->record);
				size = of.input->size;
				from = of.input->text;
				RTL_MEMMOVE(to, from, size);
				to += size;
				break;
			case CK_RADIO:
				findCurrentChoice(RECORD(control, p)->record);
				of.radio = farAddress(CONTROL(i)->record);
				size = of.radio->size;
				from = of.radio->variable;
				RTL_MEMMOVE(to, from, size);
				to += size;
				break;
			case CK_CHECK:
				of.box = farAddress(RECORD(control, p)->record);
				size = of.box->size;
				from = of.box->variable;
				RTL_MEMMOVE(to, from, size);
				to += size;
				break;
			case CK_CHECKS:
				count = RECORD(checkGroup, RECORD(control, p)->record)->count;
				for (item = 0; item < count; item++) {
					p = controlAt(i);
					of.box = ITEM(checkBox, RECORD(checkGroup, RECORD(control, p)->record)->boxes, item);
					size = of.box->size;
					from = of.box->variable;
					RTL_MEMMOVE(to, from, size);
					to += size;
				}
				break;
			case CK_PICK_INPUT:
				of.pick = farAddress(CONTROL(i)->record);
				size = of.pick->size;
				from = of.pick->text;
				RTL_MEMMOVE(to, from, size);
				to += size;
				break;
		}
	}
	unfixHandle(handle);
	unlockHandle(handle);
}

/* and back again */
static void near restoreValues(unsigned handle)
{
	control far *p;
	char far *from;
	void far *to;
	union {
		inputField far *input;
		radioGroup far *radio;
		checkBox far *box;
		pickInput far *pick;
	} of;
	int count, item;
	register int size, i;

	from = fixHandle(handle);
	for (i = 0; i < controlTotal; i++) {
		p = controlAt(i);
		switch (RECORD(control, p)->kind) {
			case CK_INPUT:
				of.input = farAddress(RECORD(control, p)->record);
				size = of.input->size;
				to = of.input->text;
				RTL_MEMMOVE(to, from, size);
				from += size;
				break;
			case CK_RADIO:
				of.radio = farAddress(RECORD(control, p)->record);
				size = of.radio->size;
				to = of.radio->variable;
				RTL_MEMMOVE(to, from, size);
				from += size;
				break;
			case CK_CHECK:
				of.box = farAddress(RECORD(control, p)->record);
				size = of.box->size;
				to = of.box->variable;
				RTL_MEMMOVE(to, from, size);
				from += size;
				break;
			case CK_CHECKS:
				count = RECORD(checkGroup, RECORD(control, p)->record)->count;
				for (item = 0; item < count; item++) {
					p = controlAt(i);
					of.box = ITEM(checkBox, RECORD(checkGroup, RECORD(control, p)->record)->boxes, item);
					size = of.box->size;
					to = of.box->variable;
					RTL_MEMMOVE(to, from, size);
					from += size;
				}
				break;
			case CK_PICK_INPUT:
				of.pick = farAddress(CONTROL(i)->record);
				size = of.pick->size;
				to = of.pick->text;
				RTL_MEMMOVE(to, from, size);
				from += size;
				break;
		}
	}
	unfixHandle(handle);
	unlockHandle(handle);
}

/* the current control cannot get the keys: it has no use for them, or it, or all of its items, are disabled */
static int near mustSkip(void)
{
	control far *p;
	union {
		choice far *item;
		checkBox far *box;
	} of;
	int count;
	register int i;

	p = controlAt(currentIndex);
	switch (RECORD(control, p)->kind) {
		case CK_TEXT:
		case CK_TEXT9:
		case CK_BOX:
		case CK_RULE:
		case CK_DRAWN:
			return 1;
		case CK_INPUT:
		case CK_CHECK:
		case CK_BUTTON:
			return !canBeReached(RECORD(control, p)->record) ? 1 : 0;
		case CK_LIST:
		case CK_PICK_INPUT:
		case CK_FILES:
			return (RECORD(listPane, RECORD(control, p)->record)->state & CS_DISABLED) ? 1 : 0;
		case CK_RADIO:
			if (RECORD(radioGroup, RECORD(control, p)->record)->state & CS_DISABLED) return 1;
			count = RECORD(radioGroup, RECORD(control, p)->record)->count;
			for (i = 0; i < count; i++) {
				p = controlAt(currentIndex);
				of.item = ITEM(choice, RECORD(radioGroup, RECORD(control, p)->record)->choices, i);
				if (!(of.item->head.state & CS_DISABLED)) return 0;
			}
			return 1;
		case CK_CHECKS:
			if (RECORD(checkGroup, RECORD(control, p)->record)->state & CS_DISABLED) return 1;
			count = RECORD(checkGroup, RECORD(control, p)->record)->count;
			for (i = 0; i < count; i++) {
				p = controlAt(currentIndex);
				of.box = ITEM(checkBox, RECORD(checkGroup, RECORD(control, p)->record)->boxes, i);
				if (!(of.box->head.state & CS_DISABLED)) return 0;
			}
			return 1;
	}
	return 0;
}

/* ---- a press of the mouse: is it for this control */

int far hitsInputField(void far *field, register unsigned column, REGISTER_20 unsigned row)
{
	inputField far *p;
	REGISTER_101 int end;

	p = RECORD(inputField, field);
	end = p->head.column + p->head.width;
	if (p->head.row == row && p->head.column <= column && column < end) return 1;
	/* the arrow for the former inputs */
	if (p->history && p->head.row == row && end <= column && end + 3 > column) {
		pushKey(command(LINE_DOWN));
		return 1;
	}
	if (isOnTitle(RECORD(inputField, field)->title, column, row)) {
		lastKey->key = 0;
		return 1;
	}
	return 0;
}

int far hitRadioGroup(void far *group, REGISTER_20 unsigned column, unsigned row)
{
	REGISTER_101 int count;
	register int i;

	count = RECORD(radioGroup, group)->count;
	for (i = 0; i < count; i++) {
		if (isOnControl(&ITEM(choice, RECORD(radioGroup, group)->choices, i)->head, column, row)) {
			RECORD(radioGroup, group)->current = i;
			return 1;
		}
	}
	if (isOnTitle(RECORD(radioGroup, group)->title, column, row)) {
		lastKey->key = 0;
		return 1;
	}
	return 0;
}

int far insideLoneCheck(void far *box, unsigned column, unsigned row)
{
	return isOnControl(box, column, row);
}

int far insideCheckList(void far *group, REGISTER_20 unsigned column, unsigned row)
{
	REGISTER_101 int count;
	register int i;

	count = RECORD(checkGroup, group)->count;
	for (i = 0; i < count; i++) {
		if (isOnControl(&ITEM(checkBox, RECORD(checkGroup, group)->boxes, i)->head, column, row)) {
			RECORD(checkGroup, group)->current = i;
			return 1;
		}
	}
	if (isOnTitle(RECORD(checkGroup, group)->title, column, row)) {
		lastKey->key = 0;
		return 1;
	}
	return 0;
}

int far clickedSingleButton(void far *button, unsigned column, unsigned row)
{
	return isOnControl(button, column, row);
}

int far insideAnyList(void far *list, register unsigned column, register unsigned row)
{
	listPane far *p;

	p = RECORD(listPane, list);
	if (p->window.place.left <= column && p->window.place.left + p->window.width >= column &&
		p->window.place.top <= row && p->window.place.top + p->window.height + 1 >= row) return 1;
	if (isOnTitle(RECORD(listPane, list)->title, column, row)) {
		lastKey->key = 0;
		return 1;
	}
	return 0;
}

int far hitsListPane(void far *list, unsigned column, unsigned row)
{
	return insideAnyList(list, column, row);
}

int far hitsListWithInput(void far *list, unsigned column, unsigned row)
{
	return insideAnyList(list, column, row);
}

int far findClickedControl(unsigned at)
{
	control far *p;
	register int i, kind;

	for (i = 0; i < controlTotal; i++) {
		p = controlAt(i);
		kind = RECORD(control, p)->kind;
		if (controlHits[kind] && (*controlHits[kind])(RECORD(control, p)->record, COLUMN_OF(at), ROW_OF(at))) {
			currentIndex = i;
			return kind + 1;
		}
	}
	return 0;
}

/* ---- controls with functions of their own */

int far mouseOnCustomControl(void far *control, unsigned column, unsigned row)
{
	ownControl far *p;

	p = RECORD(ownControl, control);
	if (!p->hit) return 0;
	return (*p->hit)(control, column, row);
}

int far letterOfCustom(void far *control, char key)
{
	ownControl far *p;

	p = RECORD(ownControl, control);
	if (!p->letter) return 0;
	return (*p->letter)(control, key);
}

int far enterCustom(void far *control)
{
	ownControl far *p;

	p = RECORD(ownControl, control);
	if (p->run) return (*p->run)(control);
	return keyOf(nextInput());
}

void far showOwn(void far *control, int event)
{
	ownControl far *p;

	p = RECORD(ownControl, control);
	if (p->draw) (*p->draw)(control, event);
}

void far writeDrawnRecord(void far *control, int event)
{
	drawnControl far *p;

	p = RECORD(drawnControl, control);
	if (p->draw) (*p->draw)(control, event);
}

/* ---- buttons */

int far pressedOk(void)
{
	return ANSWER_OK;
}

int far pressedCancel(void)
{
	return ANSWER_LEFT;
}

int far pressHelp(void)
{
	pushKey(KEY_F1);
	return 0;
}

static int near callMarkedButton(void)
{
	return (*RECORD(button, THE_DIALOG->marked)->pressed)();
}

/* In colours a button has a shadow; without them arrows, brackets or blanks at its sides show its state */
void far drawPushButton(void far *which, register int event)
{
	button far *p;
	char far *text;
	unsigned char colour, letterColour;
	int column, end, row;
	char line[80];

	p = RECORD(button, which);
	column = p->head.column;
	row = p->head.row;
	text = p->text;
	if (p->head.state & CS_HIDDEN) return;
	if (p->head.state & CS_GREY) {
		DRAW_GREY(event);
	}
	switch (event & CD_KIND) {
		case CD_ACTIVE:
			colour = dialogColours[DC_BUTTON_ACTIVE];
			letterColour = dialogColours[DC_BUTTON_ACTIVE + 1];
			break;
		case CD_NORMAL:
			colour = dialogColours[DC_BUTTON];
			letterColour = dialogColours[DC_BUTTON + 1];
			break;
		case CD_DISABLED:
			colour = letterColour = dialogColours[DC_BUTTON_GREY];
			break;
		default:
			colour = dialogColours[DC_BUTTON_MARKED];
			letterColour = dialogColours[DC_BUTTON_MARKED + 1];
	}
	writeHotText(column, row, text, colour, letterColour);
	setColour(dialogColours[DC_TEXT], 0);
	end = COLUMN_OF(cursorPlace());
	RECORD(button, which)->head.width = end;
	if (IN_COLOUR) {
		formatInto(line, "%q\xDF%40s", (char far *)"");		/* 40 upper halves of a character */
		typeText(lowerHalf);
		writeAt(column + 1, row + 1, &line[STRING_LENGTH(line) - (end - column)]);
	} else switch (event & CD_KIND) {
		case CD_ACTIVE:
			writeAt(column - 1, row, "\xAF");
			writeInColour(column, row, "[", colour);
			writeInColour(end - 1, row, "]", colour);
			writeAt(end, row, "\xAE ");
			break;
		case CD_NORMAL:
			writeAt(column - 1, row, " ");
			writeInColour(column, row, "[", colour);
			writeInColour(end - 1, row, "]", colour);
			writeAt(end, row, "  ");
			break;
		case CD_DISABLED:
			writeAt(column - 1, row, " ");
			writeInColour(column, row, " ", colour);
			writeInColour(end - 1, row, " ", colour);
			writeAt(end, row, "  ");
			break;
		default:
			writeAt(column - 1, row, "\x1A");
			writeInColour(column, row, "[", colour);
			writeInColour(end - 1, row, "]", colour);
			writeAt(end, row, "\x1B ");
	}
}

/* a button that is held down is one column further right, and has no shadow */
void far drawDownButton(void far *which)
{
	button far *p;
	int column, end, row;
	char far *text;
	char line[42];

	p = RECORD(button, which);
	column = ++p->head.column;
	row = p->head.row;
	text = p->text;
	moveCursor(column - 1 - !IN_COLOUR, row);
	setColour(dialogColours[DC_TEXT], 0);
	typeText(IN_COLOUR ? "  " : " \xAF");
	writeHotText(column, row, text, (unsigned char)dialogColours[DC_BUTTON_ACTIVE], (unsigned char)dialogColours[DC_BUTTON_ACTIVE + 1]);
	end = COLUMN_OF(cursorPlace());
	RECORD(button, which)->head.width = end;
	if (IN_COLOUR) {
		formatInto(line, "%40s", (char far *)"");
		setColour(dialogColours[DC_TEXT], 0);
		writeAt(column, row + 1, &line[STRING_LENGTH(line) - (end - column)]);
	} else writeInColour(end, row, "\xAE", dialogColours[DC_TEXT]);
}

/* the button is the marked one now, and the one before loses the mark */
void far showButtonAs(void far *which, int event)
{
	button far *before;

	before = THE_DIALOG->marked;
	drawPushButton(THE_DIALOG->marked = which, event);
	if (!SAME_RECORD(before, which)) drawPushButton(before, CD_NORMAL);
}

/* The mouse was pressed on the button; the button goes up and down as the mouse leaves it and comes back.
   Gives 1 when the user let go inside, and the button's answer is in result then */
static int near holdButton(void far *which)
{
	int key;
	unsigned at;
	register int isDown;
	register unsigned start;	/* where the mouse was before the button moved */

	isDown = 0;
	watchMoves(1);
	showButtonAs(which, CD_ACTIVE);
	THE_DIALOG->marked = which;
	isDown = 1;
	drawDownButton(which);
	setMousePlace(COLUMN_OF(start = lastKey->at) + 1, AT_ROW);
	while ((key = keyOf(nextInput())) != MOUSE_UP) {
		if (key == MOUSE_MOVED && pageAt(lastKey->at + isDown, &at) == frontPage()) {
			if (isOnControl(which, COLUMN_OF(at), ROW_OF(at))) {
				if (!isDown) {
					setMousePlace(COLUMN_OF(start = lastKey->at) + 1, AT_ROW);
					isDown = 1;
					drawDownButton(which);
					continue;	/* match: a jump more */
				}
			} else if (isDown) {
				isDown = 0;
				if (RECORD(button, which)->head.row == AT_ROW) setMousePlace(AT_COLUMN - 1, AT_ROW);
				RECORD(button, which)->head.column--;
				showButtonAs(which, CD_ACTIVE);
			}
		}
	}
	if (isDown) {
		RECORD(button, which)->head.column--;
		setMousePlace(AT_COLUMN - (lastKey->at != start), AT_ROW);
		showButtonAs(which, CD_ACTIVE);
		watchMoves(0);
		result = (*RECORD(button, which)->pressed)();
	} else watchMoves(0);
	return isDown;
}

int far runOneButton(void far *which)
{
	int key;

	useHelpAndHint(RECORD(button, which)->head.help, RECORD(button, which)->head.hint);
	if (isMouseDown()) {
		holdButton(which);
		return NO_MEANING;
	}
	showButtonAs(which, CD_ACTIVE);
	key = nextInput();
	showButtonAs(which, THE_DIALOG->standard == which ? CD_SECOND : CD_NORMAL);
	return keyOf(key);
}

/* ---- input fields */

/* a page of the screen library for the field; it does not stay */
static unsigned near openInputPage(controlHead far *head)
{
	unsigned page;

	checkDisplay();
	page = openPage(OF(activeWindow, place.left) + RECORD(controlHead, head)->column + 1,
		OF(activeWindow, place.top) + RECORD(controlHead, head)->row + 1,
		OF(activeWindow, place.left) + RECORD(controlHead, head)->column + RECORD(controlHead, head)->width,
		OF(activeWindow, place.top) + RECORD(controlHead, head)->row + 1, 0, dialogColours[DC_TEXT], dialogColours[DC_TEXT], 0, 0, 1);
	setWriteOptions(WRITE_CUT);
	showPage(0);
	checkDisplay();
	moveCursor(2, 1);
	return page;
}

static void near closeInputPage(unsigned page)
{
	usePage(page);
	hidePage(0);
	closePage();
}

int far editInputLine(void far *field, char *text, register int event)
{
	inputField far *p;
	unsigned page, before;
#ifdef BC30
	int greyGetsKeys;		/* the field is grey, but the dialog has come to it; then any key leaves it */
#endif
	inputEdit line;
	char colours[16];		/* only the two that displayInput() takes */
	register int key;

	key = NO_MEANING;
#ifdef BC30
	greyGetsKeys = 0;
#endif
	p = RECORD(inputField, field);
	if (p->head.state & CS_HIDDEN) return key;
#ifdef TC101
	if (p->head.state & CS_GREY) {
		DRAW_GREY(event);
	}
#else
	if (event & CD_TITLE) {
		if (p->head.state & CS_GREY) {
#ifdef BC30
			if ((event & (CD_BEGIN | CD_ACTIVE)) == (CD_BEGIN | CD_ACTIVE)) greyGetsKeys = 1;
#endif
			DRAW_GREY(event);
		}
		displayTitle(p->title, event);
	}
#endif
	line.width = p->head.width + -2;
	listColours = colours;
	switch (event & CD_KIND) {
		case CD_ACTIVE:
			colours[TEXT_COLOUR] = dialogColours[DC_INPUT_OTHER];
			colours[SELECTED_COLOUR] = dialogColours[DC_INPUT_ACTIVE];
			break;
		case CD_NORMAL:
		case CD_SECOND:
			colours[TEXT_COLOUR] = colours[SELECTED_COLOUR] = dialogColours[DC_INPUT];
			break;
		case CD_DISABLED:
			colours[TEXT_COLOUR] = colours[SELECTED_COLOUR] = dialogColours[DC_INPUT];
	}
	line.cursor = line.shift = line.markedFrom = line.markedTo = 0;
	line.text = text;
#ifdef TC101
	if (event & CD_TITLE) displayTitle(p->title, event);
#endif
	before = currentPage();
	page = openInputPage(field);
	if (event & CD_ACTIVE) {
		line.markedTo = STRING_LENGTH(text);
		p = RECORD(inputField, field);
		line.flags = p->flags;
		line.size = p->size;
		wordFromEditor = line.flags & IF_WORD && !(disabledCommands & 1L << CB_EDITOR);
		key = editInput(&line);
	}
#ifdef BC30
	else if (greyGetsKeys) key = keyOf(nextInput());
#endif
	line.markedFrom = line.markedTo = 0;
	displayInput(&line);
	closeInputPage(page);
	usePage(before);
	return key;
}

/* a checksum, by which a changed text is known */
static unsigned near checksum(register char *text)
{
	register unsigned sum;
	register int bits;

	sum = 0;
	while (*text) {
		sum = (unsigned char)*text ^ sum;
		text++;
		for (bits = 8; bits; bits--) sum = sum & 1 ? sum >> 1 ^ 0x8404 : sum >> 1;
	}
	return sum;
}

int far handleInputField(void far *field)
{
	unsigned before;
	char text[256];
	register int key;

	if (RECORD(inputField, field)->check) (*RECORD(inputField, field)->check)(field, 0, CD_ENTERED);
	useHelpAndHint(RECORD(inputField, field)->head.help, RECORD(inputField, field)->head.hint);
	isMouseDown();
	STRING_COPY(text, farAddress(RECORD(inputField, field)->text));
	before = checksum(text);
	for (;;) {
		key = editInputLine(field, text, CD_ENTERED);
		if (key == PRESSED_OUTSIDE) key = MOUSE_DOWN;
		if (RECORD(inputField, field)->flags & IF_CAPITALS) capitals(text);
		if (RECORD(inputField, field)->history) {
			switch (key) {
				case LINE_DOWN:
					pickFormerInput(field);
					STRING_COPY(text, farAddress(RECORD(inputField, field)->text));
					continue;
				case LINE_UP:
				case ESCAPE:
				case PAGE_UP:
				case PAGE_DOWN:
				case FIRST_LINE:
				case LAST_LINE:
					break;
				default:
					if (checksum(text) != before) {
						STRING_COPY(farAddress(RECORD(inputField, field)->text), text);
						keepInput(field, text);
					}
			}
		} else STRING_COPY(farAddress(RECORD(inputField, field)->text), text);
		break;
	}
	if (key != ESCAPE && RECORD(inputField, field)->check) key = (*RECORD(inputField, field)->check)(field, key, CD_LEFT);
	if (key == PRESSED_OUTSIDE) key = MOUSE_DOWN;
	STRING_COPY(text, farAddress(RECORD(inputField, field)->text));
	editInputLine(field, text, CD_LEFT);
	return key;
}

void far displayInputField(void far *field, REGISTER_20 int event)
{
	inputField far *p;
	int end, row;
	char text[256];

	historyMark[3] = dialogColours[DC_BUTTON];
	historyMark[1] = historyMark[5] = ((unsigned char)dialogColours[DC_TEXT] & 0xF0) >> 4 | historyMark[3] & 0xF0;
	row = (p = RECORD(inputField, field))->head.row;
	end = p->head.column + p->head.width;
	if (p->head.state & CS_HIDDEN) return;
#ifndef TC101
	if (p->head.state & CS_GREY) {
		DRAW_GREY(event);
	}
#endif
	if (p->history) writeCells(end, row, end + 2, row, historyMark, 0);
	STRING_COPY(text, farAddress(RECORD(inputField, field)->text));
	editInputLine(field, text, event | CD_BEGIN | CD_TITLE);
}

/* ---- radio buttons */

/* the variable gets the value of the current button */
static void near takeChoice(void far *group)
{
	choice far *item;
	radioGroup far *p;
	controlValue value;
	int current;

	p = RECORD(radioGroup, group);
	current = p->current;
	item = ITEM(choice, p->choices, current);
	value = item->value;
	if (!(item->head.state & CS_DISABLED)) {
		p = RECORD(radioGroup, group);
#ifdef BC30
		switch (p->size) {
			case 1: *(char far *)p->variable = value; break;
			case 2: *(int far *)p->variable = value; break;
			case 4: *(long far *)p->variable = value; break;
		}
#else
		if (p->size == 1) *(char far *)p->variable = value;
		else *(int far *)p->variable = value;
#endif
	}
}

void far dragRadioButtons(void far *group)
{
	choice far *item;
	unsigned at;
	int key;
	REGISTER_20 int i;
	register int column;
	REGISTER_101 int row;

	watchMoves(1);
	displayRadioItems(group, CD_ENTERED);
	i = RECORD(radioGroup, group)->current;
	item = ITEM(choice, RECORD(radioGroup, group)->choices, i);
	column = item->head.column + 2;
	row = item->head.row;
	cursorTo(column, row);
	while ((key = keyOf(nextInput())) != MOUSE_UP) {
		if (key == MOUSE_MOVED && pageAt(lastKey->at, &at) == frontPage()) {
			if (isOnControl(&ITEM(choice, RECORD(radioGroup, group)->choices, i)->head, COLUMN_OF(at), ROW_OF(at))) cursorTo(column, row);
			else noCursor();
		}
	}
	watchMoves(0);
	if (pageAt(lastKey->at, &at) == frontPage() &&
		isOnControl(&ITEM(choice, RECORD(radioGroup, group)->choices, i)->head, COLUMN_OF(at), ROW_OF(at))) takeChoice(group);
	displayRadioItems(group, CD_END | CD_TITLE | CD_ACTIVE);
	cursorTo(column, row);
}

/* the current button is the one whose value the variable has */
#ifdef BC30
void far findCurrentChoice(void far *group)
#else
static void near findCurrentChoice(void far *group)
#endif
{
	radioGroup far *p;
	choice far *item;
	int count;
#ifdef BC30
	long value;
	register int i;
#else
	register int i, value;
#endif

	p = RECORD(radioGroup, group);
	count = p->count;
#ifdef BC30
	switch (p->size) {
		case 1: value = *(char far *)p->variable; break;
		case 2: value = *(int far *)p->variable; break;
		case 4: value = *(long far *)p->variable; break;
	}
#else
	if (p->size == 1) value = *(char far *)p->variable;
	else value = *(int far *)p->variable;
#endif
	for (i = 0; i < count; i++) {
		item = ITEM(choice, RECORD(radioGroup, group)->choices, i);
		if (item->value == value) {
			RECORD(radioGroup, group)->current = i;
			return;
		}
	}
}

void far displayRadioItems(void far *group, REGISTER_20 int event)
{
	choice far *item;
	radioGroup far *p;
	int isOn, current, count;
#ifdef BC30
	int size;
	long value;
#else
	int value, size;
#endif
	int column, row;
	unsigned length;
	char far *text;
	void far *variable;
	unsigned char colour, letterColour;
	int isActive;
	REGISTER_101 int how;
	char line[80];
	register int i;

	p = RECORD(radioGroup, group);
	if (p->state & CS_HIDDEN) return;
	current = p->current;
	count = p->count;
	variable = p->variable;
	size = p->size;
#ifndef TC101
	if (p->state & CS_GREY) {
		DRAW_GREY(event);
	}
#endif
	displayTitle(RECORD(radioGroup, group)->title, event);
	for (i = 0; i < count; i++) {
		item = ITEM(choice, RECORD(radioGroup, group)->choices, i);
		value = item->value;
		column = item->head.column;
		row = item->head.row;
		text = item->text;
		if (item->head.state & CS_HIDDEN) continue;
		if (item->head.state & CS_GREY) how = CD_DISABLED;
		else how = event;
		isActive = 0;
		switch (how & CD_KIND) {
			case CD_ACTIVE:
				if (i == current) {
					isActive = 1;
					colour = dialogColours[DC_GROUP_ACTIVE];
					letterColour = dialogColours[DC_GROUP_ACTIVE + 1];
					break;
				}
			case CD_NORMAL:
				colour = dialogColours[DC_GROUP];
				letterColour = dialogColours[DC_GROUP + 1];
				break;
			case CD_DISABLED:
				colour = letterColour = dialogColours[DC_GROUP_GREY];
				break;
		}
#ifdef BC30
		switch (size) {
			case 1: isOn = *(char far *)variable == (char)value ? 1 : 0; break;
			case 2: isOn = *(int far *)variable == (int)value ? 1 : 0; break;
			case 4: isOn = *(long far *)variable == value ? 1 : 0; break;
		}
#else
		if (size == 1) isOn = *(char far *)variable == (char)value ? 1 : 0;
		else isOn = *(int far *)variable == value ? 1 : 0;
#endif
		STRING_APPEND(STRING_COPY(line, radioText), farAddress(text));
		length = textLength(line);
		ITEM(choice, RECORD(radioGroup, group)->choices, i)->head.width = column + length;
		line[2] = isOn ? 7 : ' ';	/* the BIOS's dot */
		if (!IN_COLOUR && isActive) {
			line[0] = '\xAF';
			line[length - 1] = '\xAE';
		}
		writeHotText(column, row, line, colour, letterColour);
	}
}

int far handleRadioControl(void far *group)
{
	choice far *item;
	choice far *p;
#ifdef TC101
	int first;
	radioGroup far *all;
	register int key, count;
#else
	int count;
	radioGroup far *all;
	register int first, key;
#endif

	count = RECORD(radioGroup, group)->count;
	if (isMouseDown()) dragRadioButtons(group);
	first = CD_BEGIN | CD_TITLE;
	for (;;) {
		item = ITEM(choice, RECORD(radioGroup, group)->choices, RECORD(radioGroup, group)->current);
		p = RECORD(choice, item);
		useHelpAndHint(p->head.help, p->head.hint);
		displayRadioItems(group, CD_ACTIVE | first);
		first = 0;
		item = ITEM(choice, RECORD(radioGroup, group)->choices, RECORD(radioGroup, group)->current);
		p = RECORD(choice, item);
		cursorTo(p->head.column + 2, p->head.row);
		key = keyOf(nextInput());
		switch (key) {
			case LINE_UP:
			case COLUMN_LEFT:
				all = RECORD(radioGroup, group);
				if (!all->current) all->current = count;
				all->current--;
				takeChoice(group);
				break;
			case LINE_DOWN:
			case COLUMN_RIGHT:
				all = RECORD(radioGroup, group);
				if (++all->current == count) all->current = 0;
				takeChoice(group);
				break;
			default:
				noCursor();
				displayRadioItems(group, CD_LEFT);
				return key;
		}
	}
}

/* ---- switches */

/* writes one. The active one has its colours already; without colours it has marks at the sides, too */
static void near writeCheck(void far *box, int event, unsigned char colour, unsigned char letterColour)
{
	checkBox far *p;
	char far *text;
	int column, row;
	char line[80];
	register unsigned length;
	register int isOn;

	p = RECORD(checkBox, box);
	column = p->head.column;
	row = p->head.row;
	text = p->text;
#ifdef BC30
	switch (p->size) {
		case 1: isOn = *(char far *)p->variable == (char)p->on ? 1 : 0; break;
		case 2: isOn = *(int far *)p->variable == (int)p->on ? 1 : 0; break;
		case 4: isOn = *(long far *)p->variable == p->on ? 1 : 0; break;
	}
#else
	if (p->size == 1) isOn = *(char far *)p->variable == (char)p->on ? 1 : 0;
	else isOn = *(int far *)p->variable == p->on ? 1 : 0;
#endif
	STRING_APPEND(STRING_COPY(line, checkText), farAddress(text));
	line[2] = isOn ? 'X' : ' ';
	length = textLength(line);
	RECORD(checkBox, box)->head.width = column + length;
	if (!IN_COLOUR && event & CD_ACTIVE) {
		line[0] = '\xAF';
		line[length - 1] = '\xAE';
	}
	writeHotText(column, row, line, colour, letterColour);
}

/* a switch that stands alone */
void far writeCheckField(void far *box, register int event)
{
	checkBox far *p;
	unsigned char colour, letterColour;

	p = RECORD(checkBox, box);
	if (p->head.state & CS_HIDDEN) return;
	if (p->head.state & CS_GREY) {
		DRAW_GREY(event);
	}
	switch (event & CD_KIND) {
		case CD_ACTIVE:
			colour = dialogColours[DC_CHECK_ACTIVE];
			letterColour = dialogColours[DC_CHECK_ACTIVE + 1];
			break;
		case CD_NORMAL:
			colour = dialogColours[DC_CHECK];
			letterColour = dialogColours[DC_CHECK + 1];
			break;
		case CD_DISABLED:
			colour = letterColour = dialogColours[DC_GREY];
			break;
	}
	writeCheck(box, event, colour, letterColour);
}

/* one of a group */
static void near writeGroupedCheck(void far *box, REGISTER_20 int event)
{
	unsigned char colour, letterColour;

	switch (event & CD_KIND) {
		case CD_ACTIVE:
			colour = dialogColours[DC_GROUP_ACTIVE];
			letterColour = dialogColours[DC_GROUP_ACTIVE + 1];
			break;
		case CD_NORMAL:
			colour = dialogColours[DC_GROUP];
			letterColour = dialogColours[DC_GROUP + 1];
			break;
		case CD_DISABLED:
			colour = letterColour = dialogColours[DC_GROUP_GREY];
			break;
	}
	writeCheck(box, event, colour, letterColour);
}

void far showChecks(void far *group, REGISTER_20 int event)
{
	checkGroup far *p;
	int current, count;
	register int i;
	REGISTER_101 int how;

#ifdef TC101
	if (RECORD(checkGroup, group)->state & CS_HIDDEN) return;
	displayTitle(RECORD(checkGroup, group)->title, event);
#else
	p = RECORD(checkGroup, group);
	if (p->state & CS_HIDDEN) return;
	if (p->state & CS_GREY) {
		DRAW_GREY(event);
	}
	displayTitle(p->title, event);
#endif
	p = RECORD(checkGroup, group);
	count = p->count;
	current = p->current;
	for (i = 0; i < count; i++) {
		how = event;
		if (event & CD_ACTIVE && i != current) {
			how &= ~CD_KIND;
			how |= CD_NORMAL;
		}
		if (ITEM(checkBox, RECORD(checkGroup, group)->boxes, i)->head.state & CS_GREY) how = CD_DISABLED;
		writeGroupedCheck(ITEM(checkBox, RECORD(checkGroup, group)->boxes, i), how);
	}
}

/* turns the switch over */
static void near toggleCheck(void far *box)
{
	checkBox far *p;
	controlValue on, off;
	void far *variable;

	p = RECORD(checkBox, box);
	if (p->head.state & CS_DISABLED) return;
	on = p->on;
	off = p->off;
	variable = p->variable;
#ifdef BC30
	switch (p->size) {
		case 1:
			if (*(char far *)variable == (char)on) *(char far *)variable = off;
			else *(char far *)variable = on;
			break;
		case 2:
			if (*(int far *)variable == (int)on) *(int far *)variable = off;
			else *(int far *)variable = on;
			break;
		case 4:
			if (*(long far *)variable == on) *(long far *)variable = off;
			else *(long far *)variable = on;
			break;
	}
#else
	if (p->size == 1) {
		if (*(char far *)variable == (char)on) *(char far *)variable = off;
		else *(char far *)variable = on;
	} else {
		if (*(int far *)variable == on) *(int far *)variable = off;
		else *(int far *)variable = on;
	}
#endif
}

/* the mouse was pressed on the switch; it changes when the user lets go inside. KIND is CK_CHECK or CK_CHECKS */
static void near holdCheck(void far *box, int kind)
{
	int key;
	unsigned at;
	checkBox far *p;
	register int column, row;

	p = RECORD(checkBox, box);
	column = p->head.column + 2;
	row = p->head.row;
	watchMoves(1);
	if (kind == CK_CHECK) writeCheckField(box, CD_ACTIVE);
	else writeGroupedCheck(box, CD_ACTIVE);
	cursorTo(column, row);
	while ((key = keyOf(nextInput())) != MOUSE_UP) {
		if (key == MOUSE_MOVED && pageAt(lastKey->at, &at) == frontPage()) {
			if (isOnControl(box, COLUMN_OF(at), ROW_OF(at))) cursorTo(column, row);
			else noCursor();
		}
	}
	watchMoves(0);
	if (pageAt(lastKey->at, &at) == frontPage() && isOnControl(box, COLUMN_OF(at), ROW_OF(at))) toggleCheck(box);
	if (kind == CK_CHECK) writeCheckField(box, CD_ACTIVE);
	else writeGroupedCheck(box, CD_ACTIVE);
	cursorTo(column, row);
}

int far workCheck(void far *box)
{
	checkBox far *p;
	int typed, column, row;
	register int key;

	if (isMouseDown()) {
		holdCheck(box, CK_CHECK);
		return 0;
	}
	p = RECORD(checkBox, box);
	column = p->head.column + 2;
	row = p->head.row;
	useHelpAndHint(RECORD(checkBox, box)->head.help, RECORD(checkBox, box)->head.hint);
	writeCheckField(box, CD_ACTIVE);
	cursorTo(column, row);
	switch (key = keyOf(typed = nextInput())) {
		case NO_MEANING:
			if ((char)typed == ' ') {
				toggleCheck(box);
				return 0;
			}
		default:
			noCursor();
			writeCheckField(box, CD_NORMAL);
			return key;
	}
}

int far doCheckGroup(void far *group)
{
	checkBox far *p;
	REGISTER_20 int first;
	int typed, column, row;
	REGISTER_101 int key;
	register int current;

	current = RECORD(checkGroup, group)->current;
	if (isMouseDown()) {
		showChecks(group, CD_BEGIN | CD_TITLE | CD_NORMAL);
		holdCheck(ITEM(checkBox, RECORD(checkGroup, group)->boxes, current), CK_CHECKS);
	}
	first = CD_BEGIN | CD_TITLE;
	for (;;) {
		p = ITEM(checkBox, RECORD(checkGroup, group)->boxes, current);
		useHelpAndHint(p->head.help, p->head.hint);
		p = ITEM(checkBox, RECORD(checkGroup, group)->boxes, current);
		column = p->head.column + 2;
		row = p->head.row;
		showChecks(group, CD_ACTIVE | first);
		first = 0;
		cursorTo(column, row);
		key = keyOf(typed = nextInput());
		p = ITEM(checkBox, RECORD(checkGroup, group)->boxes, current);
		switch (key) {
			case LINE_UP:
				current = p->up;
				RECORD(checkGroup, group)->current = current;
				break;
			case COLUMN_LEFT:
				current = p->left;
				RECORD(checkGroup, group)->current = current;
				break;
			case LINE_DOWN:
				current = p->down;
				RECORD(checkGroup, group)->current = current;
				break;
			case COLUMN_RIGHT:
				current = p->right;
				RECORD(checkGroup, group)->current = current;
				break;
			case NO_MEANING:
				if ((char)typed == ' ') {
					toggleCheck(ITEM(checkBox, RECORD(checkGroup, group)->boxes, current));
					continue;
				}
			default:
				noCursor();
				showChecks(group, CD_LEFT);
				return key;
		}
	}
}

/* ---- lists */

/* a window of the IDE's kind for the list, inside of the dialog */
static void near makeListRecord(void far *list)
{
	struct window near *w;

	RTL_MEMMOVE(&listWindowKind, farAddress(list), sizeof(listWindowKind));
#ifdef BC30
	listWindowKind.place.left += OF(activeWindow, place.left) - 1;
#else
	listWindowKind.place.left = OF(activeWindow, place.left) + listWindowKind.place.left - 1;
#endif
	listWindowKind.place.top += OF(activeWindow, place.top);
	listWindowKind.place.right = listWindowKind.place.left + listWindowKind.width + 1;
	listWindowKind.place.bottom = listWindowKind.place.top + listWindowKind.height + 1;
	w = fillNew(makeWindowRecord(), &listWindowKind);
	RECORD(listPane, list)->record = w;
}

static void near openListPage(void far *list, char borderColour, char colour)
{
	listPane far *p;
	int inFront, border, options;
	register struct window near *w;

	p = RECORD(listPane, list);
	inFront = p->window.flags & WF_IN_FRONT ? 1 : 0;
	options = p->window.writeOptions;
	w = p->record;
	border = (unsigned char)p->window.activeBorder;
	OF(w, page) = openPage(OF(w, place.left) + 1, OF(w, place.top) + 1, OF(w, place.right) + 1, OF(w, place.bottom) + 1,
		border, borderColour, colour, 0, inFront, 1);
	setWriteOptions(options);
	showPage(0);
	if (border != 7) setBorder(border, borderColour);
}

void far openWindowForList(void far *list, char borderColour, char colour, int event)
{
	makeListRecord(list);
	openListPage(list, borderColour, colour);
}

void far endListPane(void far *list, int how)
{
	checkDisplay();
	hidePage(how);
	closePage();
	checkDisplay();
	removeThenActivateNext(RECORD(listPane, list)->record);
}

/* the lines that show, and the scroll bar at the right */
static void near drawLines(void far *list, REGISTER_20 int event)
{
	listPane far *p;
	int end, count;
	char empty[2];
	register int line;
	REGISTER_101 int how;

	empty[0] = 0;
	if (event & CD_TITLE) {
#ifdef TC101
		displayTitle(RECORD(listPane, list)->title, event);
#else
		p = RECORD(listPane, list);
		if (p->state & CS_GREY) {
			DRAW_GREY(event);
		}
		displayTitle(p->title, event);
#endif
	}
	p = RECORD(listPane, list);
	count = p->count;
	if (p->top < 1) p->top = 1;
	else if (p->top > count) p->top = count;
	if (p->current < p->top) p->current = p->top;
	else if (p->current > count) p->current = count;
	line = p->top;
	end = line + p->window.height;
	if (count) {
		writeDownScrollBar(p->record);
		changeSliderDown(RECORD(listPane, list)->record, partAt(1, count, RECORD(listPane, list)->current));
	}
#ifdef BC30
	if (!isHistoryOpen) takeMouseAway();
#endif
	for (; line < end; line++) {
		how = event & ~CD_KIND;
		p = RECORD(listPane, list);
		if (event & CD_ACTIVE) how |= p->current == line ? CD_ACTIVE : CD_NORMAL;
		else if (event & CD_NORMAL) how |= p->current == line ? CD_SECOND : CD_NORMAL;
		if (p->state & CS_GREY) how = CD_DISABLED;
		if (count && line <= count) (*p->does)(list, line, how);
		else displayListText(list, empty, line, how);
		how &= CD_KIND;
	}
#ifdef BC30
	if (!isHistoryOpen) bringMouseBack();
#endif
}

/* the user works with the list, whose window is open; closes it */
static int near workInList(void far *list)
{
	int oldCurrent, oldTop, current, top, oldShift, shift, inFront;
	listPane far *p;
	register int key, c;

#ifdef TC101
	inFront = RECORD(listPane, list)->window.flags & WF_IN_FRONT ? 1 : 0;
	drawLines(list, CD_ENTERED);
#endif
	oldTop = (p = RECORD(listPane, list))->top;
	oldCurrent = p->current;
	oldShift = p->shift;
#ifndef TC101
	inFront = p->window.flags & WF_IN_FRONT ? 1 : 0;
	drawLines(list, CD_ENTERED);
#endif
	for (;;) {
		top = (p = RECORD(listPane, list))->top;
		current = p->current;
		shift = p->shift;
		useHelpAndHint(p->help, p->hint);
		p = RECORD(listPane, list);
		key = moveInList(p->count, p->window.height, p->window.width, &shift, &current, &top, 0, 0);
		p = RECORD(listPane, list);
		p->top = top;
		p->current = current;
		p->shift = shift;
		if (((listBox far *)p)->key) {
			key = (*((listBox far *)p)->key)(list, key);
			top = (p = RECORD(listPane, list))->top;
			current = p->current;
			shift = p->shift;
		}
		/* which keys leave the list: these, commands, and the letters that select a control */
		switch (key) {
			case PRESSED_OUTSIDE:
			case ENTER:
			case ESCAPE:
			case CTRL_KEY:
			case TAB_KEY:
			case BACK_TAB:
				break;
			default:
				c = altCharacter(lastKey->key);
				if (key == NO_MEANING || letterKnownHere(c)) {
					if (!c) c = lastKey->key & 0xFF;
					if (letterKnownHere(c)) break;
				} else if (key < NO_MEANING) break;
				key = 0;
		}
		if (key) break;
		if (top != oldTop) {
			drawLines(list, CD_NORMAL);
			(*RECORD(listPane, list)->does)(list, current, CD_ACTIVE);
		} else if (current != oldCurrent) {
			(*RECORD(listPane, list)->does)(list, oldCurrent, CD_NORMAL);
			(*RECORD(listPane, list)->does)(list, current, CD_ACTIVE);
		} else if (isHistoryOpen) {
			(*RECORD(listPane, list)->does)(list, current, CD_ACTIVE);
		} else if (oldShift != shift) {
			c = RECORD(listPane, list)->window.width;
			if ((int)typedLength < c) shift = 0;
			else if (typedLength - c < shift) shift = typedLength - c;
			RECORD(listPane, list)->shift = shift;
			drawLines(list, CD_NORMAL);
			(*RECORD(listPane, list)->does)(list, current, CD_ACTIVE);
		}
		oldTop = top;
		oldCurrent = current;
		oldShift = shift;
	}
	if (key != ENTER) drawLines(list, CD_LEFT);
	endListPane(list, inFront);
	return key;
}

/* writes TEXT as a line of the list */
void far displayListText(void far *list, char far *text, int line, REGISTER_30 int event)
{
	listPane far *p;
	char colour;
	caption field;
	register int asInput;
	REGISTER_NOT_30 unsigned length;

	length = STRING_LENGTH(farAddress(text));
	field.column = 2;
	field.width = (p = RECORD(listPane, list))->window.width - 1;
	field.row = line - p->top + 1;
	field.text = text + (p->shift <= length ? p->shift : length);
	asInput = p->window.flags & WF_AS_INPUT ? 1 : 0;
	if (p->state & CS_GREY) event = CD_DISABLED;
	switch (event & CD_KIND) {
		case CD_ACTIVE:
			colour = asInput ? dialogColours[DC_INPUT_ACTIVE] : dialogColours[DC_LIST_ACTIVE];
#ifndef BC30
			typedLength = length;
#endif
			break;
		case CD_NORMAL:
			colour = asInput ? dialogColours[DC_INPUT] : dialogColours[DC_LIST];
			break;
		case CD_DISABLED:
			colour = asInput ? dialogColours[DC_INPUT_OTHER] : dialogColours[DC_LIST_GREY];
#ifndef BC30
			typedLength = length;
#endif
			break;
		default:
			colour = asInput ? dialogColours[DC_INPUT] : dialogColours[DC_LIST_SECOND];
	}
#ifdef BC30
	typedLength = length + 2;		/* of every line, and with the two blanks at its sides */
#endif
	showTextInWidth(&field, colour);
	field.column--;
	field.width++;
	/* without colours the line with the bar has marks at its sides */
	if (!asInput && !IN_COLOUR) {
		switch (event & CD_KIND) {
			case CD_ACTIVE:
				writeInColour(field.column, field.row, "\xAF", dialogColours[DC_LIST]);
				writeInColour(field.width, field.row, "\xAE", dialogColours[DC_LIST]);
				break;
			case CD_NORMAL:
			case CD_DISABLED:
				writeInColour(field.column, field.row, " ", colour);
				writeInColour(field.width, field.row, " ", colour);
				break;
			default:
				writeInColour(field.column, field.row, "\x1A", colour);
				writeInColour(field.width, field.row, "\x1B", colour);
				break;
		}
	} else {
		writeInColour(field.column, field.row, " ", colour);
		writeInColour(field.width, field.row, " ", colour);
	}
}

void far drawOneList(void far *list, register int event)
{
	if (!(RECORD(listPane, list)->state & CS_HIDDEN)) {
		openWindowForList(list, dialogColours[DC_TEXT], dialogColours[DC_LIST], event);
		drawLines(list, (event & CD_DISABLED ? event : event & ~CD_KIND | CD_NORMAL) | CD_BEGIN | CD_TITLE);
		endListPane(list, 0);
	}
}

int far runListBox(void far *list)
{
	openWindowForList(list, dialogColours[DC_TEXT], dialogColours[DC_LIST], CD_ACTIVE);
	isMouseDown();
	return workInList(list);
}

/* ---- former inputs. Two blocks: the texts one behind the other, and the offset of each; the oldest text is the first,
   but in the list the newest one comes first */

static char far * near formerText(unsigned texts, unsigned offsets, int i)
{
	unsigned at;

	at = ((unsigned far *)handleAddress(offsets))[i];
	return handleAddress(texts) + at;
}

char * far fetchHistoryItem(REGISTER_20 char *to, void far *field, int line)
{
	inputField far *p;

	p = RECORD(inputField, field);
	STRING_COPY(to, formerText(p->historyTexts, p->historyStarts, line));
	return to;
}

static void near dropFormerText(REGISTER_20 int i)
{
	unsigned length, later;
	REGISTER_101 unsigned start;
	unsigned far *offset;
	char far *text;
	register unsigned size;

	size = blockSize(formerTexts);
	text = formerText(formerTexts, offsetsOfTexts, i);
	size -= length = STRING_LENGTH(text) + 1;
	start = (unsigned)text;
	if (size - start > 0) RTL_MEMMOVE(text, text + length, size - start);
	resizeHandle(formerTexts, size);
	offset = (unsigned far *)handleAddress(offsetsOfTexts) + i;
	inputCount--;
	for (later = i; later < inputCount; later++, offset++) {
		offset[0] = offset[1];
		if (*offset > start) *offset -= length;
	}
	resizeHandle(offsetsOfTexts, inputCount << 1);
}

/* drops all texts that are equal to the newest one, TEXT */
static void near dropSameTexts(char *text)
{
	char far *other;
	register int i;

	for (i = inputCount - 2; i >= 0; i--) {
		other = formerText(formerTexts, offsetsOfTexts, i);
		if (!STRING_COMPARE(other, text)) dropFormerText(i);
	}
}

/* 0 when there was room.
   bug (read, not run): when only the second block cannot grow, the text is not counted out again */
static int near appendText(REGISTER_ONLY_20 char *text)
{
	int length;
	unsigned offsetsSize;
	REGISTER_101 REGISTER_30 int failed;
	register unsigned size;

	if (inputCount >= mostInputs) dropFormerText(0);
	length = STRING_LENGTH(text) + 1;
	size = blockSize(formerTexts);
	offsetsSize = blockSize(offsetsOfTexts);
	if (!(failed = resizeHandle(formerTexts, size + length)) && !(failed = resizeHandle(offsetsOfTexts, ++inputCount << 1))) {
		STRING_COPY(handleAddress(formerTexts) + size, text);
		((unsigned far *)handleAddress(offsetsOfTexts))[inputCount - 1] = size;
		if (inputCount > 1) dropSameTexts(text);
	} else {
		showFatal(noRoomForHistory, 0);
		resizeHandle(formerTexts, size);
		resizeHandle(offsetsOfTexts, offsetsSize);
	}
	return failed;
}

/* no memory: the field has no history any longer */
static void near endHistory(void far *field)
{
	inputField far *p;

	p = RECORD(inputField, field);
	p->flags &= ~IF_HISTORY;
	p->history = 0;
	p->historyTexts = p->historyStarts = 0;
	if (formerTexts != NO_HANDLE) freeHandle(formerTexts);
	if (offsetsOfTexts != NO_HANDLE) freeHandle(offsetsOfTexts);
}

/* TEXT is the newest input of the field.
   bug (read, not run): whether there was memory for the blocks is asked of the variables of the field before, not of the new handles */
static void near keepInput(void far *field, REGISTER_20 char *text)
{
	inputField far *p;
	register unsigned handle;

	p = RECORD(inputField, field);
	inputCount = p->historyCount;
	if (p->flags & IF_CAPITALS) capitals(text);
	if (!p->historyTexts) {
		handle = allocHandle(0);
		RECORD(inputField, field)->historyTexts = handle;
		handle = allocHandle(0);
		RECORD(inputField, field)->historyStarts = handle;
		if (formerTexts == NO_HANDLE || offsetsOfTexts == NO_HANDLE) {
			endHistory(field);
			return;
		}
	}
	formerTexts = RECORD(inputField, field)->historyTexts;
	offsetsOfTexts = RECORD(inputField, field)->historyStarts;
	appendText(text);
	p = RECORD(inputField, field);
	p->historyCount = inputCount;
	p->historyTop = p->historyLine = 1;
	unlockHandle(formerTexts);
	unlockHandle(offsetsOfTexts);
}

/* the same for a list with an input field */
static void near endPickHistory(void far *list)
{
	pickInput far *p;

	p = RECORD(pickInput, list);
	p->pane.inputFlags &= ~IF_HISTORY;
	p->pane.window.height = 0;
	p->texts = p->offsets = 0;
	if (formerTexts != NO_HANDLE) freeHandle(formerTexts);
	if (offsetsOfTexts != NO_HANDLE) freeHandle(offsetsOfTexts);
}

static void near keepPicked(void far *list, REGISTER_20 char *text)
{
	pickInput far *p;
	register unsigned handle;

	p = RECORD(pickInput, list);
	inputCount = p->pane.count;
	if (p->pane.inputFlags & IF_CAPITALS) capitals(text);
	if (!p->texts) {
		handle = allocHandle(0);
		RECORD(pickInput, list)->texts = handle;
		handle = allocHandle(0);
		RECORD(pickInput, list)->offsets = handle;
		if (formerTexts == NO_HANDLE || offsetsOfTexts == NO_HANDLE) {
			endPickHistory(list);
			return;
		}
	}
	formerTexts = RECORD(pickInput, list)->texts;
	offsetsOfTexts = RECORD(pickInput, list)->offsets;
	appendText(text);
	p = RECORD(pickInput, list);
	p->pane.count = inputCount;
	p->pane.current = p->pane.top = 1;
	unlockHandle(formerTexts);
	unlockHandle(offsetsOfTexts);
}

static void near drawPickTitle(void far *list, int event)
{
	caption far *p;
	unsigned char colour, letterColour;

	if (!RECORD(listPane, list)->title) return;
	switch (event & CD_KIND) {
		case CD_ACTIVE:
			if (isHistoryOpen) {
				colour = dialogColours[DC_HISTORY_TITLE_ACTIVE];
				letterColour = dialogColours[DC_HISTORY_TITLE_ACTIVE + 1];
			} else {
				colour = dialogColours[DC_TITLE_ACTIVE];
				letterColour = dialogColours[DC_TITLE_ACTIVE + 1];
			}
			break;
		case CD_NORMAL:
			if (isHistoryOpen) {
				colour = dialogColours[DC_HISTORY_TITLE];
				letterColour = dialogColours[DC_HISTORY_TITLE + 1];
			} else {
				colour = dialogColours[DC_TITLE];
				letterColour = dialogColours[DC_TITLE + 1];
			}
			break;
		case CD_DISABLED:
			if (isHistoryOpen) colour = letterColour = dialogColours[DC_HISTORY_TITLE_GREY];
			else colour = letterColour = dialogColours[DC_GREY];
			break;
	}
	p = RECORD(caption, RECORD(listPane, list)->title);
	writeHotText(p->column, p->row, p->text, colour, letterColour);
}

/* a line of former inputs. The one with the bar is an input field; the key that leaves it goes back into the queue */
void far writeHistoryLine(void far *list, REGISTER_20 int line, register int event)
{
	REGISTER_101 int key;
	pickInput far *p;
	char text[256];
	inputField field;

	if (event & CD_TITLE) drawPickTitle(list, event);
	RTL_MEMSET(&field, 0, sizeof(field));
	p = RECORD(pickInput, list);
	field.head.row = line - p->pane.top + 1;
	field.head.column = 1;
	field.text = p->text;
	field.size = p->size;
	field.head.width = p->pane.window.width;
	field.head.help = p->pane.help;
	field.head.hint = p->pane.hint;
	field.flags = p->pane.inputFlags;
	field.head.state = p->pane.state;
	formerTexts = p->texts;
	offsetsOfTexts = p->offsets;
	line = p->pane.count - line;
	STRING_COPY(text, formerText(formerTexts, offsetsOfTexts, line));
	unlockHandle(formerTexts);
	unlockHandle(offsetsOfTexts);
	if (event & CD_ACTIVE) {
		STRING_COPY(farAddress(field.text), text);
		key = editInputLine(&field, text, event);
		pushKey(command(key));
		STRING_COPY(farAddress(RECORD(pickInput, list)->text), text);
		switch (key) {
			case PRESSED_OUTSIDE:
			case LINE_UP:
			case LINE_DOWN:
			case ESCAPE:
			case PAGE_UP:
			case PAGE_DOWN:
			case FIRST_LINE:
			case LAST_LINE:
			case MOUSE_DOWN:
			case MOUSE_TWICE:
				break;
			default:
				keepPicked(list, text);
		}
	} else editInputLine(&field, text, event);
}

static void near openPickWindow(void far *list, int event)
{
	char borderColour, colour;

	borderColour = isHistoryOpen ? dialogColours[DC_HISTORY_BORDER] : dialogColours[DC_TEXT];
	colour = dialogColours[DC_INPUT];
	openWindowForList(list, borderColour, colour, event);
}

void far showPick(void far *list, register int event)
{
	if (!(RECORD(listPane, list)->state & CS_HIDDEN)) {
		openPickWindow(list, event);
		drawLines(list, (event & CD_DISABLED ? event : event & ~CD_KIND | CD_NORMAL) | CD_BEGIN | CD_TITLE);
		endListPane(list, 0);
	}
}

int far enterInputList(void far *list)
{
	register int key;

	openPickWindow(list, CD_NORMAL);
	isMouseDown();
	key = workInList(list);
	if (key != ESCAPE && RECORD(pickInput, list)->check) key = (*RECORD(pickInput, list)->check)(list, key);
	return key;
}

/* opens the list of former inputs over the field. The text that the user takes is in the field's variable then */
static int near pickFormerInput(void far *field)
{
	inputField far *p;
	char border;
	pickInput list;
	char text[256];
	register int key;

	isHistoryOpen = 1;
	historyOwner = field;
	/* only as much as a listBox: nothing reads the last members before they are set */
	RTL_MEMSET(&list, 0, sizeof(listBox));
	list.pane.window.colours = THE_DIALOG->window.colours;
	p = RECORD(inputField, field);
	list.pane.window.width = p->head.width;
	list.pane.window.height = p->history;
	list.pane.window.place.left = p->head.column;
	list.pane.window.place.top = p->head.row - 1;
	list.pane.window.flags = WF_IN_FRONT | WF_AS_INPUT | WF_LIST;
	list.pane.window.border = list.pane.window.activeBorder = 5;
	list.pane.window.writeOptions = WRITE_CUT;
	list.pane.help = p->head.help;
	list.pane.hint = p->head.hint;
	list.pane.does = historyLines;
	list.pane.inputFlags = p->flags;
	list.pane.current = 2;
	list.pane.count = p->historyCount;
	list.pane.top = 1;
	list.texts = p->historyTexts;
	list.offsets = p->historyStarts;
	list.text = text;
	list.size = p->size;
	list.pane.window.colours = THE_DIALOG->window.colours;
	border = dialogColours[DC_BORDER];
	dialogColours[DC_BORDER] = dialogColours[DC_HISTORY_BORDER];
	openPickWindow(&list, CD_ACTIVE);
	dialogColours[DC_BORDER] = border;
	drawLines(&list, CD_NORMAL);
	key = workInList(&list);
	p = RECORD(inputField, field);
	p->historyLine = list.pane.current;
	p->historyCount = list.pane.count;
	p->historyTop = list.pane.top;
	historyOwner = 0;
	isHistoryOpen = 0;
	if (key == ESCAPE) key = NO_MEANING;
	else STRING_COPY(farAddress(RECORD(inputField, field)->text), text);
	return key;
}

/* ---- letters: does the key select this control. Most controls change at once, or show that they are active */

static int near hasLetter(char far *text, char key)
{
	int letter;
	char far *p;

	p = farAddress(text);
	key = RTL_TOUPPER(key);
	do {
		do
			if (*p == 0) return 0;
		while (*p++ != '~');
		if (IS_ASCII(*p)) letter = RTL_TOUPPER(*p);
	} while (key != letter);
	return 1;
}

int far shortcutOfInputLine(void far *field, char key)
{
	if (RECORD(inputField, field)->head.state & CS_DISABLED) return 0;
	return hasLetter(RECORD(caption, RECORD(inputField, field)->title)->text, key);
}

int far selectsRadioBox(void far *group, char key)
{
	choice far *item;
	int count;
	register int i;

	count = RECORD(radioGroup, group)->count;
	for (i = 0; i < count; i++) {
		item = ITEM(choice, RECORD(radioGroup, group)->choices, i);
		if (!(item->head.state & CS_DISABLED) && hasLetter(RECORD(choice, item)->text, key)) {
			RECORD(radioGroup, group)->current = i;
			takeChoice(group);
			displayRadioItems(group, CD_END | CD_TITLE | CD_ACTIVE);
			return 1;
		}
	}
	return 0;
}

int far findSingleCheckBox(void far *box, char key)
{
	if (RECORD(checkBox, box)->head.state & CS_DISABLED) return 0;
	if (hasLetter(RECORD(checkBox, box)->text, key)) {
		toggleCheck(box);
		writeCheckField(box, CD_ACTIVE);
		return 1;
	}
	return 0;
}

int far letterForCheckGroup(void far *group, char key)
{
	int count;
	checkBox far *box;
	register int i;

	count = RECORD(checkGroup, group)->count;
	for (i = 0; i < count; i++) {
		box = ITEM(checkBox, RECORD(checkGroup, group)->boxes, i);
		if (!(box->head.state & CS_DISABLED) && hasLetter(RECORD(checkBox, box)->text, key)) {
			RECORD(checkGroup, group)->current = i;
			box = ITEM(checkBox, RECORD(checkGroup, group)->boxes, i);
			toggleCheck(box);
			showChecks(group, CD_ENTERED);
			return 1;
		}
	}
	return 0;
}

int far shortcutOfPushButton(void far *which, char key)
{
	if (RECORD(button, which)->head.state & CS_DISABLED) return 0;
	if (hasLetter(RECORD(button, which)->text, key)) {
		showButtonAs(which, CD_ACTIVE);
		return 1;
	}
	return 0;
}

int far lettersListBox(void far *list, char key)
{
	if (RECORD(listPane, list)->state & CS_DISABLED) return 0;
	if (hasLetter(RECORD(caption, RECORD(listPane, list)->title)->text, key)) return 1;
	return 0;
}

/* the next control that the key selects gets the keys; gives its kind, or -1 */
static int near goToLetter(char key)
{
	control far *p;
	REGISTER_101 int tried;
	register int i;
	REGISTER_20 int kind;

	if (letterKnownHere(key)) {
		i = currentIndex + 1;
		for (tried = 0; tried < controlTotal; tried++, i++) {
			if (i == controlTotal) i = 0;
			p = controlAt(i);
			kind = RECORD(control, p)->kind;
			if (controlLetters[kind] && (*controlLetters[kind])(RECORD(control, p)->record, key)) {
				theControl = controlAt(currentIndex = i);
				return kind;
			}
		}
	}
	return -1;
}

/* ---- the dialog */

/* lets the user work with the current control, and does what the key that left it asks for */
static void near workWithControl(void)
{
	unsigned at;
	int c, kind;
	register int key;

	if (RECORD(control, theControl)->kind != CK_BUTTON) showButtonAs(THE_DIALOG->standard, CD_SECOND);
	key = (*controlRuns[RECORD(control, theControl)->kind])(RECORD(control, theControl)->record);
	if ((c = altCharacter(lastKey->key)) != 0 && letterKnownHere(c)) {
		key = NO_MEANING;
		*(char *)&lastKey->key = c;
	}
	switch (key) {
		case PRESSED_OUTSIDE:
		case MOUSE_DOWN:
		case MOUSE_TWICE:
			if (pageAt(lastKey->at, &at) == frontPage()) {
				int before;

				before = currentIndex;
				if (ROW_OF(at) == 0) {			/* on the frame, */
					if ((unsigned char)at >= 2 && (unsigned char)at < 5 && OF(activeWindow, flags) & HAS_CLOSE_BOX) {
						dropMouse = 1;
						if (commandEnds) {
							lastKey->key = command(SK_CLOSE);
							result = LEFT_BY_COMMAND;
							break;
						}
						result = ANSWER_LEFT;
					} else moveWindow(ORDER_DRAG_TITLE);
				} else if (findClickedControl(at)) {	/* or on a control, which gets the click again */
					if (currentIndex != before) pushKey(command(keyOf(lastKey->key)));
					break;
				}
			} else if (commandEnds) {
				result = LEFT_BY_COMMAND;
				break;
			}
			lastKey->key = 0;
			break;
		case TAB_KEY:
			do {
				currentIndex++;
				if (currentIndex == controlTotal) currentIndex = 0;
			} while (mustSkip());
			break;
		case BACK_TAB:
			do {
				if (!currentIndex) currentIndex = controlTotal;
				currentIndex--;
			} while (mustSkip());
			break;
		case NO_MEANING:
			if (*(char *)&lastKey->key != ' ') {
				if ((kind = goToLetter(lastKey->key)) == -1) break;
				if (kind != CK_BUTTON) break;
			} else if (RECORD(control, theControl)->kind != CK_BUTTON) break;
		case ENTER:
			drawDownButton(THE_DIALOG->marked);
			pause(PRESS_TIME);
			RECORD(button, THE_DIALOG->marked)->head.column--;
			showButtonAs(THE_DIALOG->marked, CD_ACTIVE);
			result = callMarkedButton();
			break;
		case SK_CLOSE:
			if (commandEnds) {
				result = LEFT_BY_COMMAND;
				break;
			}
		case ESCAPE:
			result = ANSWER_LEFT;
			break;
		case ORDER_DRAG_TITLE:
			moveWindow(ORDER_DRAG_TITLE);
			break;
		case ORDER_SIZE_MOVE:
			sizeMoveCommand();
			break;
		default:
			if (key < NO_MEANING && commandEnds) result = LEFT_BY_COMMAND;
			break;
	}
}

void far paintControls(void)
{
	control far *p;
	register int i;

	controlTotal = THE_DIALOG->count;
	for (i = 0; i < controlTotal; i++) {
		p = controlAt(i);
		(*controlDraws[p->kind])(p->record, CD_NORMAL);
	}
}

static void near workInDialog(void)
{
	result = 0;
	lastKey->key = 0;
	while (!result) {
		theControl = controlAt(currentIndex);
		workWithControl();
	}
}

/* opens the window and draws the dialog; gives the size of its variables. WINDOW gets the kind of window */
static int near openDialog(register struct windowKind *window, int inWindow)
{
	int size;
#ifndef TC101
	register int kind;
#endif

	RTL_MEMMOVE(window, farAddress(theDialog), sizeof(*window));
#ifndef TC101
	window->flags |= HAS_SHADOW;
#endif
	if (window->place.left == CENTRED) {
		window->place.left = 39 - window->width / 2;
		window->place.top = (ideScreen.rows > USUAL_ROWS) * 4 + 11 - window->height / 2;	/* with small letters above the middle */
	}
	window->place.right = window->place.left + window->width + 1;
	window->place.bottom = window->place.top + window->height + 1;
	controlTotal = THE_DIALOG->count;
	size = beginControls();
	{	/* match: first, and w below, are variables of their own blocks: both have the same place on the stack */
		button far *first;

		first = THE_DIALOG->standard;
		THE_DIALOG->marked = first;
	}
	for (currentIndex = 0; mustSkip(); currentIndex++);
	theControl = controlAt(currentIndex);
	if (inWindow) {
#ifdef TC101
		register int kind;
#endif
		struct window near *w;

		kind = THE_DIALOG->windowNumber;
		makeNewWindow(kind);
		w = topOfKind(kind);
		THE_DIALOG->record = w;
	} else {
		REGISTER_101 struct window near *w;

		w = fillNew(makeWindowRecord(), window);
		THE_DIALOG->record = w;
		putOnScreen(THE_DIALOG->record);
		drawFrameIcons();
		showPage(1);
	}
#ifdef BC30
	takeMouseAway();
	paintControls();
	bringMouseBack();
#else
	paintControls();
#endif
	return size;
}

/* the window that has the current page, or 0 */
struct window near * far pageOwner(void)
{
	unsigned page;
	register struct window near *w;
	register int i;

	page = currentPage();
	for (w = 0, i = 0; i < windowCount; i++, w++)
		if (OF(w, page) == page) return w;
	return 0;
}

static void near closeDialog(int quiet)
{
	closeKeeping(pageOwner(), quiet);
}

/* Runs the dialog and gives its answer.
   bug (read, not run): the block with the old values is freed only when the user leaves with Esc or Cancel */
int far askDialog(dialog far *what, REGISTER_20 int keepMenus)
{
	int size;
	dialog far *oldDialog;
	control far *oldControl;
	int oldResult;
	REGISTER_101 int answer;
	int oldIndex, wasInDialog, oldTotal;
	unsigned long oldLetters;
	unsigned oldDigits;
	int oldCommandEnds;
	struct windowKind window;
	register unsigned saved;

	if (!keepMenus) closeMenus(-1);
	oldDialog = theDialog;
	oldControl = theControl;
	oldResult = result;
	oldIndex = currentIndex;
	wasInDialog = dialogActive;
	oldLetters = shortcutLetters;
	oldDigits = typedDigits;
	oldTotal = controlTotal;
	oldCommandEnds = commandEnds;
	theDialog = what;
	commandEnds = 0;
	shortcutLetters = 0;
	typedDigits = 0;
	dialogActive = 1;
	saved = 0;
	result = 1;
	if ((size = openDialog(&window, 0)) != 0) {
		if ((saved = allocHandle(size)) == NO_HANDLE) {
			showFatal(notEnoughMemory, 0);
			result = ANSWER_LEFT;
		} else saveValues(saved);
	}
	if (result == 1) {
		workInDialog();
		if (size && (result == ANSWER_LEFT || result == ANSWER_LEFT)) {	/* match: two equal comparisons, perhaps of two names for -1 */
			restoreValues(saved);
			freeHandle(saved);
		}
	}
	closeDialog(keepMenus);
#ifdef TC101
	if (THE_DIALOG->done) answer = (*THE_DIALOG->done)(result);
	else answer = result;
#else
	answer = THE_DIALOG->done ? (*THE_DIALOG->done)(result) : result;
#endif
	controlTotal = oldTotal;
	result = oldResult;
	theControl = oldControl;
	currentIndex = oldIndex;
	theDialog = oldDialog;
	dialogActive = wasInDialog;
	shortcutLetters = oldLetters;
	typedDigits = oldDigits;
	commandEnds = oldCommandEnds;
	return answer;
}

int far showDialog(dialog far *what)
{
	return askDialog(what, 0);
}

int far askInDialog(dialog far *what)
{
	return askDialog(what, 1);
}

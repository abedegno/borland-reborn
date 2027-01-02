/* target: ovr151 */
/* opts: -mm -p -Y -O -Z -d -y */
/* in 3.0: 26 at 0000 */
/* opts in 3.0: -y */
/* EDITWIN.C: the editor's windows: records for them, painting, titles, the block and the clipboard, the mouse, the dialogs of the menu Search,
   and the loop that gives keys to the editor engine (src/editor).

   A windowHandle points to a struct editorWindow in the block editRecords, but its segment is the block's handle: each use needs farAddress(), and
   the address holds only until the next call.  The text has a block of its own, struct editorText, which can be on the disk; several windows may
   share it */
#include <dos.h>
#include "NAMES30.H"
#include "VERSION.H"
#include "RTL.H"
#include "DATA.H"
#ifdef BC30
#include "IDEMAIN.H"
#endif
#include "IDE.H"
#include "HANDLES.H"
#include "HEAPPOOL.H"
#include "CATCH.H"
#include "FILES.H"
#include "FILENAME.H"
#include "SHORTNAM.H"
#include "PARSENUM.H"
#include "KEYS.H"
#include "MOUSE.H"
#include "SCREEN.H"
#include "SCRCOLRS.H"
#include "IDEWIN.H"
#include "IDEMEM.H"
#include "IDEMAIN.H"
#include "EDITOR.H"
#include "EDBUFFER.H"
#include "TEXTLIST.H"
#include "MESSAGE.H"
#include "BREAKS.H"
#include "LINKER.H"
#include "PROJECT.H"
#include "OPTIONS.H"
#include "NOTICE.H"
#include "DIALOG.H"
#include "DIALOGS.H"
#include "INPUTLIN.H"
#include "DLGFUNCS.H"
#include "DLGVARS.H"
#include "COMPILER.H"
#include "VIDEO.H"
#include "MSGWIN.H"
#include "HELPNUMS.H"
#include "MAINLOOP.H"
#ifdef BC30
#include "DEBUGGER.H"
#include "TRANSFER.H"
#endif
#ifdef TC101
#include "MENUS.H"
#include "ENABLE.H"
#include "TEXTS.H"
#endif

#define LOW(x)		((unsigned char)(x))
#define HIGH(x)		((unsigned char)((x) >> 8))
#define AT(place)	((char far *)(place))

/* a member of a text, when TEXT points to the word that has its segment */
#define IN_TEXT(text, member)	(((struct editorText _seg *)*(text))->member)

/* the options that the dialog Editor options sets */
#ifdef BC30
#define DIALOG_FLAGS	(SHOW_SYNTAX | OVERWRITE_BLOCK | REPLACE_BLOCK | GROUP_UNDO | CURSOR_IN_TABS | OPTIMAL_FILL | AUTO_OUTDENT \
			| TAB_MODE | AUTO_INDENT | OVERWRITE_MODE)
#elif defined(TC101)
#define DIALOG_FLAGS	(CURSOR_IN_TABS | OPTIMAL_FILL | AUTO_OUTDENT | TAB_MODE | AUTO_INDENT | OVERWRITE_MODE)
#else
#define DIALOG_FLAGS	(REPLACE_BLOCK | GROUP_UNDO | CURSOR_IN_TABS | OPTIMAL_FILL | AUTO_OUTDENT | TAB_MODE | AUTO_INDENT | OVERWRITE_MODE)
#endif

/* findFlags and struct findText; EDITFIND.ASM uses the low ones */
#define FIND_BACK	0x0001
#define FIND_FROM_START	0x0002
#define FIND_IN_BLOCK	0x0004
#define FIND_CASE	0x0008
#define FIND_REGULAR	0x0010
#define FIND_WHOLE_WORD	0x0020
#define REPLACE_IT	0x1000
#define NO_QUESTION	0x2000
#define REPLACE_ALL	0x4000

/* what the buttons of the dialogs give back, besides ANSWER_OK and ANSWER_LEFT */
#define EACH_ONE	0x1001		/* Change All */
#define THIS_ONE	0x1002

/* runKey() and doKeys(): a command that is not the editor's. The engine gives small numbers for the commands of its table of keys that the IDE
   carries out (OP_RETURN in EDITKEYS.ASM), and -1 for a key that is not there */
#ifndef BC30
#define NOT_IN_TABLE	-1
#define DO_MENU		1
#define DO_WRITE_BLOCK	2
#define DO_READ_BLOCK	3
#define DO_FIND		4
#define DO_SEARCH_AGAIN	5
#define DO_REPLACE	6
#define DO_WORD_HELP	9
#define DO_PRINT_BLOCK	11
#define DO_SAVE		18
#define DO_GO_TO_LINE	19
#endif

#define FIND_SIZE	80
struct findText {
	int flags;
	char length;
#ifdef BC30
	char text[FIND_SIZE];
#else
	char text[FIND_SIZE + 1];
#endif
};

extern void UPDATE_EDITOR_FILE_TIME(void);			/* of the file in EDITED_WINDOW */
extern void KEEPNODEINMEMORY(unsigned far *block);
extern unsigned far *OVR_DATA_ADDRESS(void far *image);		/* the word that has the segment of an overlay with data */
extern unsigned far EDITORKEYS[];				/* EDITKEYS.ASM */
#ifdef BC30
extern void OVR_KEEP_IN_MEMORY(void far *image);		/* the segment stays there, */
extern void OVR_LET_SWAP(void far *image);			/* or not any longer */
#endif
extern char trackedFile[];

char messageTracking = 0;
unsigned char tabSize = 8;
unsigned textFlags = CURSOR_IN_TABS | OPTIMAL_FILL | AUTO_OUTDENT | TAB_MODE | AUTO_INDENT;
unsigned findFlags = 0;
windowHandle clipboardEditor = 0;
windowHandle EDITED_WINDOW = 0;
#ifdef BC30
char lastBlockFile[PATH_SIZE] = "*.CPP";
#endif
int leaveToEditor = 0;
static void (*editorTrouble)(int) = showTextTroubles;
static char positionText[] = "%qB%L8u:%T-7u";		/* the character after %q belongs to the frame */
#define FRAME_LINE	positionText[2]

/* keys that move the cursor, with Shift: they mark a block */
static struct shiftKey {
	int meaning;		/* keyOf() */
	int plain;		/* the key without Shift, as the BIOS gives it */
} shiftKeys[] = {
	{ MARK_DOWN, CODE(0x50) },	/* Down */
	{ MARK_LEFT, CODE(0x4B) },	/* Left */
	{ MARK_RIGHT, CODE(0x4D) },	/* Right */
	{ MARK_UP, CODE(0x48) },	/* Up */
	{ MARK_PAGE_UP, CODE(0x49) },	/* PgUp */
	{ MARK_PAGE_DOWN, CODE(0x51) },	/* PgDn */
	{ MARK_LEFT_END, CODE(0x47) },	/* Home */
	{ MARK_RIGHT_END, CODE(0x4F) },	/* End */
	{ 0, 0 }
};
#ifdef BC30
/* 3.0: the tables of keys give the IDE numbers of this kind, in the order of the names that the macro compiler has for the commands. The numbers
   that doForEditor() does itself have no order */
#define NUMBER(n)	(0xFC00 | (n))
#define DO_MENU		NUMBER(0x19)
#define DO_FIND		NUMBER(0x2C)
#define DO_GO_TO_LINE	NUMBER(0x2D)
#define DO_PRINT_BLOCK	NUMBER(0x43)
#define DO_READ_BLOCK	NUMBER(0x45)
#define DO_SEARCH_AGAIN	NUMBER(0x46)
#define DO_REPLACE	NUMBER(0x47)
#define DO_SAVE		NUMBER(0x4D)
#define DO_WRITE_BLOCK	NUMBER(0x64)
#define BAR(which)	(ORDER_MENU + (which))

static int orders[] = {
	0, ORDER_ADD_WATCH, ORDER_TOGGLE_BREAKPOINT, -1, ORDER_CHANGE_DIRECTORY, -1, ORDER_COPY, ORDER_CUT,
	ORDER_PASTE, ORDER_SHOW_CLIPBOARD, SK_CLOSE, SK_COMPILE, BAR(BAR_COMPILE), -1, BAR(BAR_DEBUG), BAR(BAR_EDIT),
	SK_MENU, ORDER_QUIT, BAR(BAR_FILE), ORDER_FIND, ORDER_GO_TO_LINE, ORDER_WINDOW_1, ORDER_WINDOW_1 + 1, ORDER_WINDOW_1 + 2,
	ORDER_WINDOW_1 + 3, ORDER_WINDOW_1 + 4, ORDER_WINDOW_1 + 5, ORDER_WINDOW_1 + 6, ORDER_WINDOW_1 + 7, ORDER_WINDOW_1 + 8, SK_HELP, SK_HELP_INDEX,
	BAR(BAR_HELP), ORDER_INSPECT, SK_PREVIOUS_TOPIC, SK_MAKE, ORDER_EVALUATE, SK_NEXT_MESSAGE, ORDER_NEXT_WINDOW, SK_OPEN,
	BAR(BAR_OPTIONS), SK_PREVIOUS_MESSAGE, 0, BAR(BAR_PROJECT), 0, ORDER_SEARCH_AGAIN, ORDER_REPLACE, ORDER_RESET,
	BAR(BAR_RUN), GO_RUN, GO_TO_CURSOR, ORDER_SAVE_ALL, SK_SAVE, ORDER_SAVE_AS, BAR(BAR_SEARCH), GO_STEP,
	BAR(BAR_SYSTEM), GO_TRACE, SHIFT_F2, SHIFT_F3, SHIFT_F4, SHIFT_F5, SHIFT_F6, SHIFT_F7,
	SHIFT_F8, SHIFT_F9, SHIFT_F10, SHIFT_F10 + 1, ORDER_CALL_STACK, ORDER_USER_SCREEN, ORDER_WINDOW_LIST, BAR(BAR_WINDOW),
	-40, -39, SK_HELP_ON_WORD, 0, ORDER_ZOOM
};
#endif
static char commentMark[2] = { '/', '*' };

#if !defined(TC101) && !defined(BC30)
char lastBlockFile[PATH_SIZE];			/* for EDBUFFER.C: the file of the last block that was read or written */
#endif
static int anySearched;			/* since the program has started; before that, Search again takes the last inputs of the dialogs */
windowHandle projectNotes;
int onlyWholeWord;
static char shown[PATH_SIZE];			/* for whichFile() */
int editBackspaceUnindents;
int findWithinSelection;
int searchFromBeginning;
int updating;
int editAuto;
int findRegularExpression;
int editUseTabs;
unsigned editRecords;
int isOverwriteMode;
int findBack;
int optimalFill;
windowHandle programOutputWindow;
#ifdef BC30
char far *editorKeys;
#endif
int movedBlockText;
unsigned openFilePool;
int findCase;
int confirmEveryChange;
int editThroughTabs;
#ifndef TC101
int keysReplace;
#endif
char keepChanged;
#ifndef TC101
int editGroupUndos;
#endif
#ifdef BC30
int overwritesBlocksOption;
#endif
static struct findText theSearchText;
static struct findText theReplaceText;

static void near paintInactive(windowHandle window, int command);
static void near showInFrames(windowHandle window);

/* the cursor's line into the middle of the window: the corner is put below it, and the engine centres a cursor that is outside */
static void cursorToMiddle(windowHandle window)
{
	struct editorWindow far *w = farAddress(window);

	w->corner.line = w->cursor.line + 1;
#ifndef TC101
	CallEditor(window, ED_CENTER_FIX_SCREEN_POS);
#endif
	refreshEditor(window);
}

/* The next key, in 3.0 as the editor has it; lastKey has it as it was typed.  After the Message window has led to a place in the text, its message stands in the last line of the editor window until then */
static int readBelowMessage(windowHandle window)
{
#ifdef TC101
	struct window near *w;
	int key;
	unsigned old;
	int width, height;
#else
	int key;
	unsigned old;
	int width, height;
	register struct window near *w;
#endif

	if (leaveToEditor && findTopmost() == window && writeMessageAsText(currentLine) == A_MESSAGE) {
		char cells[160], kept[160];

		w = windowOfEditor(window);
		width = windowWidth(w);
		height = windowLines(w);
		old = usePage(PAGE_OF(w));
		{
			struct editorWindow far *e;

#ifdef TC101
			if (height > 1) {
				e = farAddress(window);
				if (e->cursor.line == e->corner.line + height - 1) cursorToMiddle(window);
				else refreshEditor(window);
			} else refreshEditor(window);
#else
			if (height > 1 && (e = farAddress(window)) != 0 && e->cursor.line == e->corner.line + height - 1) cursorToMiddle(window);
			else {
				CallEditor(window, ED_CENTER_FIX_SCREEN_POS);
				refreshEditor(window);
			}
#endif
		}
		{	/* without the name of the file and the line: from the letter of the drive to the colon behind the number */
			char far *colon, far *next;

			if ((colon = RTL_STRCHR(TOKEN_TEXT_BUFFER, ':')) != 0 && (next = RTL_STRCHR(colon + 1, ':')) != 0) STRING_COPY(colon - 2, next);
		}
		fillWords(cells, (messageColours[5] << 8) + ' ', width);
		{
#ifdef TC101
			register char *from, *to;
			int n;
#else
			char *from, *to;
			register int n;
#endif

			n = STRING_LENGTH(TOKEN_TEXT_BUFFER);
			from = TOKEN_TEXT_BUFFER;
			to = cells;
			if (n > width) n = width;
			for (; n--; from++, to += 2) *to = *from;
		}
		readCells(1, height, width, height, kept, 0);
		writeCells(1, height, width, height, cells, 0);
		while (keyOf(key = READ_KEY()) == MOUSE_UP);
		writeCells(1, height, width, height, kept, 0);
		usePage(old);
	} else key = READ_KEY();
	leaveToEditor = 0;
#ifdef BC30
	return editorKeyOf(key, lastKey->shifts);
#else
	return key;
#endif
}

void measureFrame(windowHandle window)
{
	struct page far *p;
	unsigned old;

	old = usePage(EDITOR_RECORD(window)->page);
	if ((p = pageRecord()) != 0) {
		window = farAddress(window);
		((struct editorWindow far *)window)->columns = p->textRight - p->textLeft + 1;
		((struct editorWindow far *)window)->rows = p->textBottom - p->textTop + 1;
	}
	usePage(old);
}

void clearChanged(windowHandle window)
{
	unsigned far *text;

	if (keepChanged == 0) {
		text = EDITOR_RECORD(window)->text;
		if (text) {
			NEED(text);
			IN_TEXT(text, status) &= ~(TEXT_MODIFIED | JUST_MODIFIED);
		}
	}
}

#ifdef BC30
/* another set of keys, for all editor windows */
void useEditorKeys(char far *table)
{
	windowHandle window;

	if (editorKeys) OVR_LET_SWAP(editorKeys);
	editorKeys = table;
	OVR_KEEP_IN_MEMORY(editorKeys);
	if (editRecords)
		for (window = MK_FP(editRecords, 0); EDITOR_RECORD(window)->page != LAST_RECORD; FP_OFF(window) += EDITOR_STATE_SIZE)
			if (EDITOR_RECORD(window)->page != HAS_NO_WINDOW) EDITOR_RECORD(window)->keyTable = OVR_DATA_ADDRESS(editorKeys);
}
#endif

void makeEditorRecord(windowHandle far *window)
{
	register unsigned size;
	char far *q;
	struct editorWindow far *p;
	unsigned far *keys;

	if (!editRecords) {
		editRecords = allocOwnMemory(EDITOR_STATE_SIZE + 2);
		*window = MK_FP(editRecords, 0);
	} else {
		size = blockSize(editRecords);
		resizeHandle(editRecords, size + EDITOR_STATE_SIZE);
#ifdef BC30
		*window = ADDRESS(editRecords, size + 0xFFFE);			/* over the end mark */
#else
		*window = (char far *)MK_FP(editRecords, size) - 2;		/* over the end mark */
#endif
	}
	p = farAddress(*window);
	q = (char far *)p;
	for (size = EDITOR_STATE_SIZE; size; q++, size--) *q = 0;
#ifdef BC30
	OVR_ENSURE_IMAGE_LOADED(editorKeys);
	OVR_KEEP_IN_MEMORY(editorKeys);
	keys = OVR_DATA_ADDRESS(editorKeys);
	EDITOR_RECORD(*window)->keyTable = keys;
#else
	OVR_ENSURE_IMAGE_LOADED(EDITORKEYS);
	keys = OVR_DATA_ADDRESS(EDITORKEYS);
	EDITOR_RECORD(*window)->keyTable = keys;
	KEEPNODEINMEMORY(EDITOR_RECORD(*window)->keyTable);
#endif
	p = farAddress(*window);
	p->textColour = editorColours[TEXT_COLOUR];
	p->blockColour = editorColours[SELECTED_COLOUR];
	p->runColour[0] = editorColours[12];
	p->tabSize = tabSize;
	p->flags = textFlags;
	p->page = NOT_SHOWN;
	p->cursor.column = 1;
	p->cursor.line = 1;
	p->corner.line = 1;
	p->corner.column = 1;
	p->errorRoutine = editorTrouble;
	p++;
	p->page = LAST_RECORD;
}

void dropTextWindow(windowHandle window)
{
	struct editorWindow far *p;
	register int i;

	if (window == programOutputWindow) programOutputWindow = 0;
	freeTheText(window);
	p = farAddress(window);
	for (i = 1; p[i].page != LAST_RECORD; i++) RTL_MEMMOVE(&p[i - 1], &p[i], EDITOR_STATE_SIZE);
	p[i - 1].page = LAST_RECORD;
	resizeHandle(editRecords, blockSize(editRecords) - EDITOR_STATE_SIZE);
}

void openEditorWindow(struct window near *w)
{
	if (!OF(w, editor)) OF(w, editor) = EDITED_WINDOW;
	else redrawInactive(OF(w, editor));
}

static void near setWindowFlags(int flags)
{
	struct editorWindow far *p;

	flags &= DIALOG_FLAGS;
	p = MK_FP(FP_SEG(handleAddress(editRecords)), 0);
	while (p->page != LAST_RECORD) {
		p->flags = p->flags & ~DIALOG_FLAGS | flags;
		p++;
		p = MK_FP(FP_SEG(handleAddress(editRecords)), FP_OFF(p));
	}
	if (clipboardEditor) {
#ifndef TC101
		p = farAddress(clipboardEditor);
#endif
#ifdef TC101
		EDITOR_RECORD(clipboardEditor)->flags |= KEEP_PLACES;
#else
		p->flags = (p->flags | KEEP_PLACES) & ~REPLACE_BLOCK;
#endif
	}
}

void setTabSizes(void)
{
	struct editorWindow far *p;

	p = (struct editorWindow far *)handleAddress(editRecords);
	if (p->tabSize != tabSize) while (p->page != LAST_RECORD) {
		p->tabSize = tabSize;
		if (p->page != HAS_NO_WINDOW) callAtSize(ADDRESS(editRecords, FP_OFF(p)), ED_PAINT_SCREEN);
		p++;
		p = MK_FP(FP_SEG(handleAddress(editRecords)), FP_OFF(p));
	}
}

void editorToVariables(void)
{
	isOverwriteMode = (textFlags & OVERWRITE_MODE) != 0;
	editAuto = (textFlags & AUTO_INDENT) != 0;
	editUseTabs = (textFlags & TAB_MODE) != 0;
	optimalFill = (textFlags & OPTIMAL_FILL) != 0;
	editBackspaceUnindents = (textFlags & AUTO_OUTDENT) != 0;
	editThroughTabs = (textFlags & CURSOR_IN_TABS) != 0;
#ifndef TC101
	editGroupUndos = (textFlags & GROUP_UNDO) != 0;
	keysReplace = (textFlags & REPLACE_BLOCK) != 0;
#endif
#ifdef BC30
	overwritesBlocksOption = (textFlags & OVERWRITE_BLOCK) != 0;
#endif
}

void dialogToEditor(void)
{
	textFlags &= ~DIALOG_FLAGS;
	if (isOverwriteMode) textFlags |= OVERWRITE_MODE;
	if (editAuto) textFlags |= AUTO_INDENT;
	if (editUseTabs) textFlags |= TAB_MODE;
	if (optimalFill) textFlags |= OPTIMAL_FILL;
	if (editBackspaceUnindents) textFlags |= AUTO_OUTDENT;
	if (editThroughTabs) textFlags |= CURSOR_IN_TABS;
#ifndef TC101
	if (editGroupUndos) textFlags |= GROUP_UNDO;
	if (keysReplace) textFlags |= REPLACE_BLOCK;
#endif
#ifdef BC30
	if (overwritesBlocksOption) textFlags |= OVERWRITE_BLOCK;
#endif
	setWindowFlags(textFlags);
}

/* findFlags from the variables of the dialogs, and back */
static int findFlagsOfDialog(void)
{
	register int flags = 0;

	if (searchFromBeginning) flags |= FIND_FROM_START;
	if (findWithinSelection) flags |= FIND_IN_BLOCK;
	if (findBack) flags |= FIND_BACK;
	if (findCase) flags |= FIND_CASE;
	if (onlyWholeWord) flags |= FIND_WHOLE_WORD;
	if (findRegularExpression) flags |= FIND_REGULAR;
	if (!confirmEveryChange) flags |= NO_QUESTION;
	return flags;
}

static void findFlagsToDialog(int flags)
{
	findWithinSelection = (flags & FIND_IN_BLOCK) != 0;
	searchFromBeginning = (flags & FIND_FROM_START) != 0;
	findBack = (flags & FIND_BACK) != 0;
	findCase = (flags & FIND_CASE) != 0;
	onlyWholeWord = (flags & FIND_WHOLE_WORD) != 0;
	findRegularExpression = (flags & FIND_REGULAR) != 0;
	confirmEveryChange = (flags & NO_QUESTION) == 0;
}

#define WIDEST_LINE	400		/* for the lower slider */
#define DIRTY_MARK	15		/* a character like a sun */

void showPosition(windowHandle window, REGISTER_20 int active)
{
	struct page far *p;
	REGISTER_101 unsigned old;
	char text[18];

	FRAME_LINE = borderKinds[active ? 5 : 1].across;
	formatInto(text, positionText, EDITOR_RECORD(window)->cursor.line, EDITOR_RECORD(window)->cursor.column);
	if (hasModified(window)) text[0] = DIRTY_MARK;
	old = usePage(EDITOR_RECORD(window)->page);
	p = pageRecord();
	drawFrameText(2, p->textBottom - p->textTop + 1 + 1, STRING_LENGTH(text) + 1, p->textBottom - p->textTop + 1 + 1, text, active ? editorColours[ACTIVE_BORDER] : editorColours[BORDER_COLOUR]);
	if (active) {
		changeAcrossSlider(activeWindow, partAt(1, WIDEST_LINE, EDITOR_RECORD(window)->corner.column));
		changeSliderDown(activeWindow, partAt(1, CallEditor(window, ED_COUNT_LINES_COMMAND), EDITOR_RECORD(window)->corner.line));
	}
	usePage(old);
}

/* showPosition() for all windows with the same text */
static void near showInFrames(windowHandle window)
{
	struct editorWindow far *w;
	struct editorWindow far *p;
	unsigned page;
	unsigned far *text;

	text = EDITOR_RECORD(window)->text;
	for (w = MK_FP(FP_SEG(window), 0); (page = (p = farAddress(w))->page) != LAST_RECORD; w++)
		if (p->text == text) showPosition(w, PAGE_OF(activeWindow) == page);
}

int getFixedName(windowHandle window, register char *to)
{
	if (window && window == programOutputWindow) STRING_COPY(to, OVR_ENSURE_IMAGE_LOADED((void far *)transferOutputTitle));
	else if (window == projectNotes) STRING_COPY(to, OVR_ENSURE_IMAGE_LOADED((void far *)projectNotesTitle));
	else if (window == clipboardEditor) STRING_COPY(to, OVR_ENSURE_IMAGE_LOADED((void far *)clipboardTitle));
	else return 0;
	return 1;
}

void writeEditorTitle(windowHandle window, char colour)
{
	unsigned old;
	unsigned strips[4];
	char name[PATH_SIZE + 2];		/* with a blank on both sides */
	register struct window near *w;
	register unsigned page;

	page = EDITOR_RECORD(window)->page;
	if (page == HAS_NO_WINDOW || page == NOT_SHOWN) return;
	w = windowOfEditor(window);
	if (!getFixedName(window, name)) {
		STRING_COPY(name, " ");
		if (!nameOfText(window, name + 1)) return;
		measureFrame(window);
		shortPath(name + 1, name + 1, EDITOR_RECORD(window)->columns - 16);
		STRING_APPEND(name, " ");
	} else padTitle(w, name);
	hideSides(w, 1, strips);
	old = PAGE_OF(activeWindow);
	usePage(EDITOR_RECORD(window)->page);
	setTitle(name, colour);
	if (w == activeWindow) {
		OF(activeWindow, down) = partAt(1, CallEditor(window, ED_COUNT_LINES_COMMAND), EDITOR_RECORD(window)->corner.line);
		OF(activeWindow, across) = partAt(1, WIDEST_LINE, EDITOR_RECORD(window)->corner.column);
		drawFrameIcons();
	} else writeNumber(w);
	uncoverSides(strips);
	usePage(old);
}

/* ---- texts without a file */
void openClipboardText(void)
{
	if (!atMostEditors()) {
		makeEditorRecord(&clipboardEditor);
		EDITOR_RECORD(clipboardEditor)->page = HAS_NO_WINDOW;
#ifdef BC30
		EDITOR_RECORD(clipboardEditor)->flags = (EDITOR_RECORD(clipboardEditor)->flags | KEEP_PLACES) & ~REPLACE_BLOCK;
#else
		EDITOR_RECORD(clipboardEditor)->flags |= KEEP_PLACES;
#endif
		CallEditor(clipboardEditor, ED_NO_COMMAND);
	}
}

void startNotes(int load)
{
	if (!projectNotes) {
		if (atMostEditors()) return;
		makeEditorRecord(&projectNotes);
		EDITOR_RECORD(projectNotes)->page = HAS_NO_WINDOW;
	} else CallEditor(projectNotes, ED_CLEAR_TEXT);
	CallEditor(projectNotes, ED_NO_COMMAND);
	if (load) {
		CallEditor(projectNotes, ED_LOAD_TEXT_FILE, FROM_LIST);
		clearOutputList(&movedBlockText);
	}
	showKeptState(projectNotes);
}

#define CLIPBOARD_LINES	1000		/* the oldest ones go when there are more */

/* WINDOW: the user looks at this one.  If it is the clipboard itself, the cursor stays; else the new lines are marked there */
void toEndOfClipboard(windowHandle window)
{
	int column, left, top;
	struct editorWindow far *p;
	register int line, first;

	if (!movedBlockText) return;
	if (window == clipboardEditor) {
		p = farAddress(clipboardEditor);
		column = p->cursor.column;
		line = p->cursor.line;
		top = p->corner.line;
		left = p->corner.column;
	}
	CallEditor(clipboardEditor, ED_END_CURSOR);
	if (EDITOR_RECORD(clipboardEditor)->cursor.column != 1) CallEditor(clipboardEditor, ED_INSERT_STRING, (char far *)"\r");
	CallEditor(clipboardEditor, ED_READ_BLOCK, FROM_LIST);
	clearOutputList(&movedBlockText);
	p = farAddress(clipboardEditor);
	if (window != clipboardEditor) {
		if (p->blockEnd.line > CLIPBOARD_LINES + 1) {
			first = p->blockEnd.line - CLIPBOARD_LINES;
			line = p->blockStart.line;
			first = (unsigned)first < line ? first + 1 : line;
			CallEditor(clipboardEditor, ED_MOVE_TO_BLOCK_BEG);
			CallEditor(clipboardEditor, ED_SET_BLOCK_END);
			EDITOR_RECORD(clipboardEditor)->blockEnd.line = first;
			CallEditor(clipboardEditor, ED_HOME_CURSOR);
			CallEditor(clipboardEditor, ED_SET_BLOCK_BEG);
			CallEditor(clipboardEditor, ED_DELETE_BLOCK);
			CallEditor(clipboardEditor, ED_SET_BLOCK_BEG);
			EDITOR_RECORD(clipboardEditor)->blockStart.line = line - first + 1;
			CallEditor(clipboardEditor, ED_END_CURSOR);
			CallEditor(clipboardEditor, ED_SET_BLOCK_END);
		}
		CallEditor(clipboardEditor, ED_MOVE_TO_BLOCK_BEG);
		CallEditor(clipboardEditor, ED_CENTER_FIX_SCREEN_POS);
		if (EDITOR_RECORD(clipboardEditor)->page != HAS_NO_WINDOW) updateAnyWindow(clipboardEditor);
	} else {
#ifdef TC101
		p->cursor.column = column;
		p->cursor.line = line;
		p->corner.line = top;
		p->corner.column = left;
#else
		p->corner.line = top;
		p->corner.column = left;
		CallEditor(clipboardEditor, ED_GOTO_POSITION, line, column);
#endif
	}
}

/* ---- the menu Edit */
void copyPart(windowHandle window)
{
	movedBlockText = 0;
	CallEditor(window, ED_WRITE_BLOCK, FROM_LIST);
	toEndOfClipboard(window);
}

static void deleteTheBlock(windowHandle window)
{
	CallEditor(window, ED_DELETE_BLOCK);
#ifndef TC101
	readBreaksBack(window);
#endif
	CallEditor(window, ED_CENTER_FIX_SCREEN_POS);
	showInFrames(window);
}

void eraseSelected(windowHandle window)
{
	deleteTheBlock(window);
}

void cutSelectedText(windowHandle window)
{
	int line, column, top, left;

	if (window != clipboardEditor) {
		copyPart(window);
		deleteTheBlock(window);
	} else {	/* to its end */
		column = EDITOR_RECORD(window)->cursor.column;
		line = EDITOR_RECORD(window)->cursor.line;
		top = EDITOR_RECORD(window)->corner.line;
		left = EDITOR_RECORD(window)->corner.column;
		CallEditor(window, ED_END_CURSOR);
		CallEditor(window, ED_MOVE_BLOCK);
#ifdef TC101
		EDITOR_RECORD(window)->cursor.column = column;
		EDITOR_RECORD(window)->cursor.line = line;
		EDITOR_RECORD(window)->corner.line = top;
		EDITOR_RECORD(window)->corner.column = left;
#else
		EDITOR_RECORD(window)->corner.line = top;
		EDITOR_RECORD(window)->corner.column = left;
		CallEditor(window, ED_GOTO_POSITION, line, column);
#endif
		CallEditor(window, ED_FIX_SCREEN_POS);
	}
}

void pasteFromClipboard(windowHandle window)
{
	movedBlockText = 0;
	CallEditor(clipboardEditor, ED_WRITE_BLOCK, FROM_LIST);
	if (movedBlockText) {
		CallEditor(window, ED_READ_BLOCK, FROM_LIST);
		clearOutputList(&movedBlockText);
	}
#ifndef TC101
	readBreaksBack(window);
#endif
	redrawUppermost(window);
}

#ifdef TC101
/* is there a block to see */
static int hasBlock(windowHandle window)
{
	window = farAddress(window);
	if (!(((struct editorWindow far *)window)->flags & BLOCK_HIDDEN)
	 && (((struct editorWindow far *)window)->blockStart.column != ((struct editorWindow far *)window)->blockEnd.column
	  || ((struct editorWindow far *)window)->blockStart.line != ((struct editorWindow far *)window)->blockEnd.line)) return 1;
	return 0;
}

#endif
/* ---- marking a block with the mouse or with Shift.  One end, the anchor, stays where it was when the marking began; the other follows the cursor */
static void takeAnchor(windowHandle window, register struct textPlace *anchor)
{
	struct editorWindow far *w;

	CallEditor(window, ED_SET_TEMP_POS);
	w = farAddress(window);
	if (w->temporary.line < w->blockStart.line) {
		anchor->column = w->blockEnd.column;
		anchor->line = w->blockEnd.line;
	} else if (w->temporary.line > w->blockStart.line) {
		anchor->column = w->blockStart.column;
		anchor->line = w->blockStart.line;
	} else if (w->temporary.column < w->blockStart.column) {
		anchor->column = w->blockEnd.column;
		anchor->line = w->blockEnd.line;
	} else {
		anchor->column = w->blockStart.column;
		anchor->line = w->blockStart.line;
	}
}

static void markFromAnchor(windowHandle window, register struct textPlace *anchor)
{
	struct editorWindow far *w;

	CallEditor(window, ED_SET_TEMP_POS);
	w = farAddress(window);
	if (w->temporary.line < anchor->line) {
		w->blockEnd.column = anchor->column;
		w->blockEnd.line = anchor->line;
		CallEditor(window, ED_SET_BLOCK_BEG);
	} else if (w->temporary.line > anchor->line) {
		w->blockStart.column = anchor->column;
		w->blockStart.line = anchor->line;
		CallEditor(window, ED_SET_BLOCK_END);
	} else if (w->temporary.column < anchor->column) {
		w->blockEnd.column = anchor->column;
		w->blockEnd.line = anchor->line;
		CallEditor(window, ED_SET_BLOCK_BEG);
	} else {
		w->blockStart.column = anchor->column;
		w->blockStart.line = anchor->line;
		CallEditor(window, ED_SET_BLOCK_END);
	}
}

/* the same in whole lines, after two clicks; BELOW: the cursor is below the anchor's line */
static void markLines(windowHandle window, register struct textPlace *anchor, register int *below)
{
	int line, column, top;

	column = EDITOR_RECORD(window)->cursor.column;
	line = EDITOR_RECORD(window)->cursor.line;
	top = EDITOR_RECORD(window)->corner.line;
	if (EDITOR_RECORD(window)->blockEnd.line > anchor->line) {
#ifdef TC101
		EDITOR_RECORD(window)->cursor.line++;
		CallEditor(window, ED_LEFT_OF_LINE);
#else
		CallEditor(window, ED_GOTO_POSITION, EDITOR_RECORD(window)->cursor.line + 1, 1);
#endif
		markFromAnchor(window, anchor);
		if (!*below) {
#ifdef TC101
			EDITOR_RECORD(window)->cursor.line = anchor->line + 1;
			CallEditor(window, ED_LEFT_OF_LINE);
#else
			CallEditor(window, ED_GOTO_POSITION, anchor->line + 1, 1);
#endif
			markFromAnchor(window, anchor);
			*below = 1;
		}
	} else {
		CallEditor(window, ED_LEFT_OF_LINE);
		markFromAnchor(window, anchor);
		if (*below == 1) {
#ifdef TC101
			EDITOR_RECORD(window)->cursor.line = anchor->line;
			CallEditor(window, ED_LEFT_OF_LINE);
#else
			CallEditor(window, ED_GOTO_POSITION, anchor->line, 1);
#endif
			markFromAnchor(window, anchor);
			*below = 0;
		}
	}
#ifdef TC101
	EDITOR_RECORD(window)->cursor.column = column;
	EDITOR_RECORD(window)->cursor.line = line;
#else
	CallEditor(window, ED_GOTO_POSITION, line, column);
#endif
	EDITOR_RECORD(window)->corner.line = top;
}

#ifdef TC101
#define PAINT_MARKED(window)	updateScreen(window)
#else
#define PAINT_MARKED(window)	refreshEditor(window)
#endif
#define CTRL_SHIFT	4		/* struct keyEvent.shifts, as EITHER_SHIFT */

/* from the press of the button to its end. Gives 0 when the place is not in the window */
#ifdef TC101
static int dragSelection(windowHandle window, int key)
#elif defined(BC30)
static int dragSelection(windowHandle window, int key)
#else
static int dragSelection(windowHandle window, register int key)
#endif
{
	struct page far *p;
	unsigned row, column;
	unsigned at;
#ifdef TC101
	register int event;
#else
	int flags;
#ifdef BC30
	register int event;
#else
	int event;
#endif
#endif
	int first;
	int below;
	struct textPlace anchor;
#ifdef TC101
	int place;
#else
	int toColumn, toLine;
#endif
	register int moved;

	if (!isInWindow(lastKey->at)) return 0;
	CallEditor(window, ED_SET_PREV_POS);
	watchMoves(1);
#ifdef TC101
	usePage(frontPage());
#else
	flags = EDITOR_RECORD(window)->flags;
	EDITOR_RECORD(window)->flags &= ~REPLACE_BLOCK;
#endif
	p = pageRecord();
	first = moved = below = 1;
	for (;;) {
		if (isInWindow(lastKey->at)) {
			at = placeInPage(lastKey->at);
#ifdef TC101
			place = LOW(at) + EDITOR_RECORD(window)->corner.column - 1;
			EDITOR_RECORD(window)->cursor.column = place;
			place = HIGH(at) + EDITOR_RECORD(window)->corner.line - 1;
			EDITOR_RECORD(window)->cursor.line = place;
#else
			toColumn = LOW(at) + EDITOR_RECORD(window)->corner.column - 1;
			toLine = HIGH(at) + EDITOR_RECORD(window)->corner.line - 1;
			CallEditor(window, ED_GOTO_POSITION, toLine, toColumn);
#endif
			if (first) {
				first = 0;
				EDITOR_RECORD(window)->flags &= ~BLOCK_HIDDEN;
				if (!(lastKey->shifts & EITHER_SHIFT)) {
#ifdef BC30
					if (key == MOUSE_TWICE) {	/* the word; 2.0 takes the line */
						CallEditor(window, ED_CURSOR_RIGHT);
						CallEditor(window, ED_WORD_LEFT);
						CallEditor(window, ED_RIGHT_OF_WORD);
						CallEditor(window, ED_SET_BLOCK_BEG);
						CallEditor(window, ED_SET_BLOCK_END);
						takeAnchor(window, &anchor);
						CallEditor(window, ED_WORD_LEFT);
						if (EDITOR_RECORD(window)->cursor.line == EDITOR_RECORD(window)->blockEnd.line) CallEditor(window, ED_SET_BLOCK_BEG);
					} else {
						CallEditor(window, ED_SET_BLOCK_BEG);
						takeAnchor(window, &anchor);
						CallEditor(window, ED_SET_BLOCK_END);
					}
#else
					if (key == MOUSE_TWICE) CallEditor(window, ED_LEFT_OF_LINE);
					CallEditor(window, ED_SET_BLOCK_BEG);
					takeAnchor(window, &anchor);
					if (key == MOUSE_TWICE) CallEditor(window, ED_CURSOR_DOWN);
					CallEditor(window, ED_SET_BLOCK_END);
#endif
				} else {
					takeAnchor(window, &anchor);
					markFromAnchor(window, &anchor);
				}
#ifdef BC30
			} else markFromAnchor(window, &anchor);
#else
			} else if (key == MOUSE_TWICE) markLines(window, &anchor, &below);
			else markFromAnchor(window, &anchor);
#endif
			updateScreen(window);
			showPosition(window, 1);
		} else {	/* outside: the text scrolls until the next event */
			column = LOW(lastKey->at);
			row = HIGH(lastKey->at);
			do {
				if (p->textTop + 1 >= row && EDITOR_RECORD(window)->cursor.line) {
#ifdef TC101
					place = EDITOR_RECORD(window)->corner.line;
					EDITOR_RECORD(window)->cursor.line = place;
					CallEditor(window, ED_CURSOR_UP);
#else
					CallEditor(window, ED_GOTO_POSITION, EDITOR_RECORD(window)->corner.line - 1, EDITOR_RECORD(window)->cursor.column);
#endif
					moved = 1;
				}
				if (p->textBottom <= row) {
#ifdef TC101
					place = EDITOR_RECORD(window)->corner.line + EDITOR_RECORD(window)->rows;
					EDITOR_RECORD(window)->cursor.line = place;
					CallEditor(window, ED_CURSOR_DOWN);
#else
					CallEditor(window, ED_GOTO_POSITION, EDITOR_RECORD(window)->corner.line + EDITOR_RECORD(window)->rows, EDITOR_RECORD(window)->cursor.column);
#endif
					moved = 1;
				}
				if (p->textLeft + 1 + 1 >= column && EDITOR_RECORD(window)->cursor.column) {
#ifdef TC101
					place = EDITOR_RECORD(window)->corner.column;
					EDITOR_RECORD(window)->cursor.column = place;
#else
					CallEditor(window, ED_GOTO_POSITION, EDITOR_RECORD(window)->cursor.line, EDITOR_RECORD(window)->corner.column);
#endif
					CallEditor(window, ED_CURSOR_SWITCHED_LEFT);
					moved = 1;
				}
				if (p->textRight <= column) {
#ifdef TC101
					place = EDITOR_RECORD(window)->corner.column + EDITOR_RECORD(window)->columns;
					EDITOR_RECORD(window)->cursor.column = place;
#else
					CallEditor(window, ED_GOTO_POSITION, EDITOR_RECORD(window)->cursor.line, EDITOR_RECORD(window)->corner.column + EDITOR_RECORD(window)->columns);
#endif
					CallEditor(window, ED_CURSOR_SWITCHED_RIGHT);
					moved = 1;
				}
				if (moved) {
					if (key == MOUSE_TWICE) markLines(window, &anchor, &below);
					else markFromAnchor(window, &anchor);
					PAINT_MARKED(window);
					showPosition(window, 1);
					pause(100);
				}
				moved = 0;
			} while (!PEEK_KEY());
		}
		do {
			while (!(event = PEEK_KEY()));
			if ((event = keyOf(event)) == MOUSE_UP) {
				watchMoves(0);
#ifndef TC101
				EDITOR_RECORD(window)->flags &= ~DIALOG_FLAGS;
				EDITOR_RECORD(window)->flags |= flags & DIALOG_FLAGS;
#endif
				return 1;
			}
			READ_KEY();
		} while (event != MOUSE_MOVED);
	}
}

/* Shift with a key for the cursor, and all such keys that follow */
#ifdef TC101
static void markWithKeys(windowHandle window, unsigned *place, int meaning)
#else
static void markWithKeys(windowHandle window, unsigned *place, register int meaning)
#endif
{
#ifdef TC101
	register int key;
	struct textPlace anchor;
#else
	int key;
	struct textPlace anchor;
#ifndef BC30
	int flags;
#endif
#endif
	register struct shiftKey *s;
#ifdef BC30
	int flags;
#endif
	for (s = shiftKeys; s->meaning != meaning; s++) if (!s->meaning) return;
#ifdef TC101
	usePage(frontPage());
	EDITOR_RECORD(window)->flags &= ~BLOCK_HIDDEN;
#else
	flags = EDITOR_RECORD(window)->flags;
	EDITOR_RECORD(window)->flags &= ~(REPLACE_BLOCK | BLOCK_HIDDEN);
#endif
	if (lastKey->shifts & CTRL_SHIFT) {
		takeAnchor(window, &anchor);
		markFromAnchor(window, &anchor);
	} else {
		CallEditor(window, ED_SET_BLOCK_BEG);
		takeAnchor(window, &anchor);
		CallEditor(window, ED_SET_BLOCK_END);
	}
	for (;;) {
		markFromAnchor(window, &anchor);
		PAINT_MARKED(window);
#ifdef BC30
		runKey(window, place, 0, s->plain);
#else
		runKey(window, place, s->plain);
#endif
#ifndef TC101
		EDITOR_RECORD(window)->flags &= ~REPLACE_BLOCK;
#endif
		markFromAnchor(window, &anchor);
		PAINT_MARKED(window);
		showPosition(window, 1);
		while (!(key = PEEK_KEY()));
		meaning = keyOf(key);
#ifdef TC101
		for (s = shiftKeys; s->meaning != meaning; s++) if (!s->meaning) return;
#else
		for (s = shiftKeys; s->meaning != meaning; s++) if (!s->meaning) {
			EDITOR_RECORD(window)->flags &= ~DIALOG_FLAGS;
			EDITOR_RECORD(window)->flags |= flags & DIALOG_FLAGS;
			return;
		}
#endif
		READ_KEY();
	}
}

/* ---- the menu Search */
#define INPUT(field)	((inputField far *)farAddress(&(field)))

int findInEditor(windowHandle window)
{
#ifdef BC30
	struct findText oldText;

#endif
	findFlagsToDialog(findFlags);
#ifdef BC30
	oldText = theSearchText;
#endif
	INPUT(textToFindField)->text = theSearchText.text;
	INPUT(textToFindField)->size = FIND_SIZE;
	takeWordAtCursor(theSearchText.text, FIND_SIZE);
#ifdef BC30
	if (showDialog(&findDialog) == ANSWER_LEFT) {
		theSearchText = oldText;
		return -1;
	}
#else
	if (showDialog(&findDialog) == ANSWER_LEFT) return -1;
#endif
	theSearchText.length = STRING_LENGTH(theSearchText.text);
	findFlags = findFlagsOfDialog();
	findFlags &= ~(REPLACE_IT | NO_QUESTION | REPLACE_ALL);
#ifndef BC30
	theSearchText.flags = findFlags;
#endif
	searchLoop(window);
	return 1;
}

/* the buttons of the dialog Replace: OK and Change All */
int pressedReplaceOne(void)
{
	return THIS_ONE;
}

int choseReplaceAll(void)
{
	return EACH_ONE;
}

int beginReplacing(windowHandle window)
{
	int answer;
#ifdef BC30
	struct findText oldText, oldReplacement;
#endif

	findFlagsToDialog(findFlags);
#ifdef BC30
	oldText = theSearchText;
	oldReplacement = theReplaceText;
#endif
	INPUT(textToFindField)->text = theSearchText.text;
	INPUT(textToFindField)->size = FIND_SIZE;
	INPUT(newTextField)->text = theReplaceText.text;
	INPUT(newTextField)->size = FIND_SIZE;
	takeWordAtCursor(theSearchText.text, FIND_SIZE);
#ifdef BC30
	if ((answer = showDialog(&replaceDialog)) == ANSWER_LEFT) {
		theSearchText = oldText;
		theReplaceText = oldReplacement;
		return -1;
	}
#else
	if ((answer = showDialog(&replaceDialog)) == ANSWER_LEFT) return -1;
#endif
	findFlags = findFlagsOfDialog();
	if (answer == EACH_ONE) findFlags |= REPLACE_ALL;
#ifndef BC30
	theSearchText.flags = findFlags & ~(REPLACE_IT | NO_QUESTION | REPLACE_ALL);
#endif
	findFlags |= REPLACE_IT;
	theSearchText.length = STRING_LENGTH(theSearchText.text);
	theReplaceText.length = STRING_LENGTH(theReplaceText.text);
	searchLoop(window);
	return 1;
}

int okForLine(void)
{
	unsigned number;
	char text[16];
	register int lines;

	STRING_COPY(text, INPUT(enterNewLineNumberField)->text);
	if ((lines = CallEditor(EDITED_WINDOW, ED_COUNT_LINES_COMMAND)) == 0) lines++;
	return checkWordInField(&number, text, 1, lines) != 0;
}

void lineNumberDialog(windowHandle window)
{
	int ok;
	int line;
	char text[16];

	text[0] = 0;
	INPUT(enterNewLineNumberField)->text = text;
	INPUT(enterNewLineNumberField)->size = 15;
	if (showDialog(&goToLineDialog) != ANSWER_LEFT) {
		line = parseWord(text, &ok);
		if (ok) {
#ifdef TC101
			EDITOR_RECORD(window)->cursor.line = line;
			EDITOR_RECORD(window)->cursor.column = 1;
#else
			CallEditor(window, ED_GOTO_POSITION, line, 1);
			CallEditor(window, ED_CENTER_FIX_SCREEN_POS);
#endif
			refreshEditor(window);
		}
	}
}

/* the cursor to the mouse. Gives 0 when that is not in the window */
static int near clickCursor(windowHandle window)
{
#ifdef TC101
	unsigned at;
	register int place;
#else
	unsigned at;
#endif

	if (isInWindow(lastKey->at)) {
		CallEditor(window, ED_SET_PREV_POS);
		at = placeInPage(lastKey->at);
#ifdef TC101
		place = LOW(at) + EDITOR_RECORD(window)->corner.column - 1;
		EDITOR_RECORD(window)->cursor.column = place;
		place = HIGH(at) + EDITOR_RECORD(window)->corner.line - 1;
		EDITOR_RECORD(window)->cursor.line = place;
#else
		CallEditor(window, ED_GOTO_POSITION, HIGH(at) + EDITOR_RECORD(window)->corner.line - 1, LOW(at) + EDITOR_RECORD(window)->corner.column - 1);
#endif
		updateScreen(window);
		return 1;
	}
	return 0;
}

/* the last text that the user typed into a field; the desktop file keeps them */
static void near takeLastInput(inputField far *field, register struct findText *to)
{
	register int n;

	if (((inputField far *)farAddress(field))->historyTexts) {
		n = blockSize(((inputField far *)farAddress(field))->historyStarts) / sizeof(int);
		fetchHistoryItem(to->text, field, --n);
		to->length = textLength(to->text);
	}
}

#ifndef TC101
/* the buttons of the question at each text: Change All, */
int chosenTheRest(void)
{
	return EACH_ONE;
}

/* and No: searchLoop() changes nothing for this answer and goes on */
int skipThis(void)
{
	return THIS_ONE;
}
#endif

#ifdef TC101
#define replaceQuestion	askYesNoDialog	/* its place is left as it was afterwards */
#else
#define replaceQuestion	replaceAskDialog
#endif
/* searches as findFlags says, and replaces when REPLACE_IT is there */
void searchLoop(windowHandle window)
{
#ifdef BC30
	int found, kept, flags;
	unsigned long now, next;		/* to show how far it is, every 4 ticks */
	dialog far *box;
	struct page far *p;
	int middle, row, below;
	register int lowest, count;
	int above;

	count = 1;
	found = 0;
	flags = EDITOR_RECORD(window)->flags;
	next = clockTicks() + 4;
	EDITOR_RECORD(window)->flags = flags & ~REPLACE_BLOCK;
	kept = findFlags;
	theSearchText.flags = findFlags & ~(REPLACE_IT | NO_QUESTION | REPLACE_ALL);
#else
#ifndef TC101
	int kept;
#endif
	dialog far *box;
	struct page far *p;
	int middle, below, lowest, above;
	register int count, row;

	count = 1;
#ifndef TC101
	kept = findFlags;
#endif
#endif
	while (count--) {
#ifdef BC30
		if (!breakPressed() && !CallEditor(window, ED_SEARCH, (struct findText far *)&theSearchText)) {
			found = 1;
#else
		if (!CallEditor(window, ED_SEARCH, (struct findText far *)&theSearchText)) {
#endif
			if (findFlags & REPLACE_IT) {
				if (findFlags & REPLACE_ALL) count++;
				if (!(findFlags & NO_QUESTION)) {
					cursorToMiddle(window);
					/* the question must not hide the text that was found */
					box = farAddress(&replaceQuestion);
					p = pageRecord();
					middle = (p->textBottom + p->textTop) >> 1;
					row = HIGH(placeOnScreen(cursorPlace()));
					below = middle + 4;
					lowest = screenSize - box->window.height - 3;
					above = row - 7 - box->window.height;
					if (below <= lowest) box->window.place.top = below;
					else if (lowest > row) box->window.place.top = lowest;
					else if (above > 2) box->window.place.top = above;
					else box->window.place.top = 2;
					box->window.place.left = (SCREEN_COLUMNS - box->window.width) / 2;
#ifdef TC101
					switch (showNoticeBox(NK_YES_NO, (char far *)replaceAsk, 0L)) {
					case ANSWER_YES:
						CallEditor(window, ED_REPLACE_FOUND, (struct findText far *)&theReplaceText);
						break;
					case ANSWER_CANCEL:
						count = 0;
					}
#else
					switch (showDialog(&replaceAskDialog)) {
					case ANSWER_OK:
						CallEditor(window, ED_REPLACE_FOUND, (struct findText far *)&theReplaceText);
						break;
					case EACH_ONE:
						CallEditor(window, ED_REPLACE_FOUND, (struct findText far *)&theReplaceText);
						findFlags |= NO_QUESTION;
						findFlags |= REPLACE_ALL;
						count = 1;
						break;
					case ANSWER_LEFT:
						count = 0;
					}
#endif
					box = farAddress(&replaceQuestion);
					box->window.place.left = box->window.place.top = CENTRED;
				} else
#ifdef BC30
				{
					CallEditor(window, ED_REPLACE_FOUND, (struct findText far *)&theReplaceText);
					now = clockTicks();
					if (now >= next) {
						CallEditor(window, ED_CENTER_FIX_SCREEN_POS);
						refreshEditor(window);
						showPosition(window, 1);
						next = now + 4;
					}
				}
#else
					CallEditor(window, ED_REPLACE_FOUND, (struct findText far *)&theReplaceText);
#endif
			}
		} else {
#ifdef BC30
			if (!found || !(findFlags & REPLACE_ALL)) showFatal(searchNotFound, 0L);
#else
			if (!(findFlags & REPLACE_ALL)) showFatal(searchNotFound, 0);
#endif
			count = 0;
		}
		theSearchText.flags &= ~FIND_FROM_START;
	}
#ifdef BC30
	EDITOR_RECORD(window)->flags = flags;
#endif
#ifndef TC101
	CallEditor(window, ED_CENTER_FIX_SCREEN_POS);
#endif
	refreshEditor(window);
#ifndef TC101
	findFlags = kept;
#endif
}

/* what a search has found is not shown any longer */
static void forgetFound(windowHandle window)
{
	unsigned far *text;

	text = EDITOR_RECORD(window)->text;
	NEED(text);
	if (IN_TEXT(text, foundColumn) != NOTHING_FOUND) {
		IN_TEXT(text, foundColumn) = NOTHING_FOUND;
		EDITOR_RECORD(window)->redraw |= DRAW_LINE;
		updateScreen(window);
	}
}

#ifdef BC30
/* the command Search again */
static void searchAgain(windowHandle window)
{
	if (!anySearched) {
		takeLastInput(&textToFindField, &theSearchText);
		takeLastInput(&newTextField, &theReplaceText);
		anySearched = 1;
	}
	searchLoop(window);
}

/* the order for a number of the editor, or -1 */
static int orderOf(register int number)
{
	number = number + 999;		/* -999 is the first one */
	if (number >= 0 && number < sizeof orders / sizeof orders[0]) return orders[number];
	return -1;
}

/* Does what a key or a macro wants from the IDE, as far as it belongs to the editor; then the macro goes on.  Gives 0, a number that is
   not done here, or an order */
static int doForEditor(windowHandle window, register int number)
{
	register int result = 0;

	while (number) {
		switch (number) {
		case DO_MENU:
			break;
		case DO_WRITE_BLOCK:
			result = openNewFile();
			if (result >= 0) {
				if (CallEditor(window, ED_WRITE_BLOCK, result) < 0) showFatal(fileWriteError, 0L);
				CLOSE_FILE(result);
				checkNewerFiles();
			}
			break;
		case DO_READ_BLOCK:
			result = openToRead();
			if (result >= 0) {
				CallEditor(window, ED_READ_BLOCK, result);
				CLOSE_FILE(result);
				updateScreen(window);
				break;
			}
			break;
		case DO_PRINT_BLOCK:
			printBlock();
			break;
		case DO_FIND:
			if ((result = findInEditor(window)) >= -1) anySearched = 1;
			break;
		case DO_SEARCH_AGAIN:
			searchAgain(window);
			break;
		case DO_REPLACE:
			if ((result = beginReplacing(window)) >= -1) anySearched = 1;
			break;
		case DO_SAVE:
			saveEditor(window);
			break;
		case DO_GO_TO_LINE:
			lineNumberDialog(window);
			break;
		default:
			return number;
		}
		if (result < -1) return result;
		if (EDITOR_RECORD(window)->macroPlace) number = CallEditor(window, ED_CONTINUE_MACRO);
		else number = 0;
	}
	return 0;
}

/* A key that the editor does not have: the mouse, and orders for the IDE.  Gives 0, or an order */
static int doOtherKey(windowHandle window, register int key, unsigned *place)
{
	register int result;

	switch (result = keyOf(key)) {
	/* the scroll bars give KEY_MEANING: they move the text, and the cursor stays */
	case LINE_UP:
		if (key == KEY_MEANING) CallEditor(window, ED_SCROLL_SCREEN_DOWN);
		else {
			CallEditor(window, ED_FIX_SCREEN_POS);
			CallEditor(window, ED_CURSOR_UP);
			CallEditor(window, ED_FIX_CURSOR_POS);
		}
		showScrolled(window);
		break;
	case LINE_DOWN:
		if (key == KEY_MEANING) CallEditor(window, ED_SCROLL_SCREEN_UP);
		else {
			CallEditor(window, ED_FIX_SCREEN_POS);
			CallEditor(window, ED_CURSOR_DOWN);
			CallEditor(window, ED_FIX_CURSOR_POS);
		}
		showScrolled(window);
		break;
	case PAGE_UP:
		if (key == KEY_MEANING) CallEditor(window, ED_PAGE_SCREEN_UP);
		else {
			CallEditor(window, ED_FIX_SCREEN_POS);
			CallEditor(window, ED_PAGE_UP);
			CallEditor(window, ED_FIX_CURSOR_POS);
		}
		showScrolled(window);
		break;
	case PAGE_DOWN:
		if (key == KEY_MEANING) CallEditor(window, ED_PAGE_SCREEN_DOWN);
		else {
			CallEditor(window, ED_FIX_SCREEN_POS);
			CallEditor(window, ED_PAGE_DOWN);
			CallEditor(window, ED_FIX_CURSOR_POS);
		}
		showScrolled(window);
		break;
	case COLUMN_LEFT:
		if (key == KEY_MEANING) {
			if (EDITOR_RECORD(window)->corner.column > 1) EDITOR_RECORD(window)->corner.column--;
		} else {
			CallEditor(window, ED_FIX_SCREEN_POS);
			CallEditor(window, ED_CURSOR_SWITCHED_LEFT);
			CallEditor(window, ED_FIX_CURSOR_POS);
		}
		showScrolled(window);
		break;
	case COLUMN_RIGHT:
		if (key == KEY_MEANING) EDITOR_RECORD(window)->corner.column++;
		else {
			CallEditor(window, ED_FIX_SCREEN_POS);
			CallEditor(window, ED_CURSOR_SWITCHED_RIGHT);
			CallEditor(window, ED_FIX_CURSOR_POS);
		}
		showScrolled(window);
		break;
	case PAGE_LEFT:
		if (key == KEY_MEANING) {
			if (EDITOR_RECORD(window)->corner.column > EDITOR_RECORD(window)->columns) {
				int columns = EDITOR_RECORD(window)->columns;

				EDITOR_RECORD(window)->corner.column -= columns;
			} else EDITOR_RECORD(window)->corner.column = 1;
		} else {
			CallEditor(window, ED_FIX_SCREEN_POS);
			if (EDITOR_RECORD(window)->cursor.column > EDITOR_RECORD(window)->columns)
				CallEditor(window, ED_GOTO_POSITION, EDITOR_RECORD(window)->cursor.line, EDITOR_RECORD(window)->cursor.column - EDITOR_RECORD(window)->columns);
			else CallEditor(window, ED_LEFT_OF_LINE);
			CallEditor(window, ED_FIX_CURSOR_POS);
		}
		showScrolled(window);
		break;
	case DOWN_BAR_DRAGGED:
		result = sliderAt(1, CallEditor(window, ED_COUNT_LINES_COMMAND), lastKey->at);
		EDITOR_RECORD(window)->corner.line = (unsigned)result > 0 ? result : 1;
		showScrolled(window);
		break;
	case ACROSS_BAR_DRAGGED: {
		int column = sliderAt(1, WIDEST_LINE, lastKey->at);

		EDITOR_RECORD(window)->corner.column = column;
	}
		showScrolled(window);
		break;
	case PAGE_RIGHT:
		if (key == KEY_MEANING) {
			int columns = EDITOR_RECORD(window)->columns;

			EDITOR_RECORD(window)->corner.column += columns;
		} else {
			CallEditor(window, ED_FIX_SCREEN_POS);
			CallEditor(window, ED_GOTO_POSITION, EDITOR_RECORD(window)->cursor.line, EDITOR_RECORD(window)->cursor.column + EDITOR_RECORD(window)->columns);
			CallEditor(window, ED_FIX_CURSOR_POS);
		}
		showScrolled(window);
		break;
	case MOUSE_UP:
		watchMoves(0);
		break;
	case MARK_UP:
	case MARK_DOWN:
	case MARK_LEFT:
	case MARK_RIGHT:
	case MARK_LEFT_END:
	case MARK_RIGHT_END:
	case MARK_PAGE_UP:
	case MARK_PAGE_DOWN:
		markWithKeys(window, place, result);
		break;
	/* the right button: the command one lower is the same at the cursor that was put there */
	case SEARCH_NEXT:
		searchAgain(window);
		break;
	case UNDO_KEY:
		CallEditor(window, ED_UN_DO);
		showScrolled(window);
		break;
	case REDO_KEY:
		CallEditor(window, ED_RE_DO);
		showScrolled(window);
		break;
	case SK_HELP_RIGHT_BUTTON:
	case ORDER_GO_TO_MOUSE:
	case ORDER_EVALUATE_AT_MOUSE:
	case ORDER_BREAKPOINT_AT_MOUSE:
	case ORDER_ADD_WATCH_AT_MOUSE:
	case ORDER_INSPECT_AT_MOUSE:
	case ORDER_FIND_AT_MOUSE:
	case ORDER_SEARCH_AGAIN_AT_MOUSE:
	case ORDER_REPLACE_AT_MOUSE:
		if (pageAt(lastKey->at, place) == frontPage() && clickCursor(window)) result--;
		return result;
	case MOUSE_DOWN:
	case MOUSE_TWICE:
		if (pageAt(lastKey->at, place) == frontPage()) {
			if (lastKey->shifts & CTRL_SHIFT) clickCursor(window);
			else dragSelection(window, result);
			break;
		}
		return PRESSED_OUTSIDE;
	case -1:
		break;
	default:
		if (result < -1) return result;
	}
	return 0;
}

/* Does a key: EDITOR_KEY as the editor has it, or 0; KEY as it was typed.  PLACE gets where in the page the mouse was.  Gives 0, or a
   command for the IDE below -1 */
int runKey(windowHandle window, unsigned *place, register int editorKey, int key)
{
	register int result = -1;

	forgetFound(window);
	if (editorKey) {
		result = CallEditor(window, editorKey);
		if (result) result = doForEditor(window, result);
		textFlags = EDITOR_RECORD(window)->flags & (DIALOG_FLAGS & ~REPLACE_BLOCK) | textFlags & REPLACE_BLOCK;
		CallEditor(window, ED_END_MACRO);
	}
	if (result) result = orderOf(result);
	switch (result) {
	case SK_MENU:
		return SK_MENU;
	case -1:
		result = doOtherKey(window, key, place);
		if (result) goto leave;
		break;
	default:
		if (result < -1) goto leave;
	case 0:
		break;
	}
	CallEditor(window, ED_END_MACRO);
	return 0;
leave:
	CallEditor(window, ED_END_MACRO);
	showInFrames(window);
	return result;
}
#else
/* Does a key: the editor engine, or here.  PLACE gets where in the page the mouse was.  Gives 0, or a command for the IDE below -1 */
int runKey(windowHandle window, unsigned *place, register int key)
{
	register int result;

	forgetFound(window);
	result = CallEditor(window, key);
#ifdef TC101
	textFlags = EDITOR_RECORD(window)->flags;
	editorToVariables();
	dialogToEditor();
#else
	textFlags = EDITOR_RECORD(window)->flags & (DIALOG_FLAGS & ~REPLACE_BLOCK) | textFlags & REPLACE_BLOCK;
	CallEditor(window, ED_END_MACRO);
#endif
	switch (result) {
	case DO_MENU:
		return SK_MENU;
	case DO_WRITE_BLOCK:
		result = openNewFile();
		if (result >= 0) {
#ifdef TC101
			CallEditor(window, ED_WRITE_BLOCK, result);
#else
			if (CallEditor(window, ED_WRITE_BLOCK, result) < 0) showFatal(fileWriteError, 0);
#endif
			CLOSE_FILE(result);
#ifndef TC101
			checkNewerFiles();
#endif
			break;
		}
		if (result < -1) goto leave;
		break;
	case DO_READ_BLOCK:
		result = openToRead();
		if (result >= 0) {
			CallEditor(window, ED_READ_BLOCK, result);
			CLOSE_FILE(result);
			updateScreen(window);
			break;
		}
		if (result < -1) goto leave;
		break;
	case DO_PRINT_BLOCK:
		printBlock();
		break;
	case DO_FIND:
		if ((result = findInEditor(window)) < -1) goto leave;
		anySearched = 1;
		break;
	case DO_SEARCH_AGAIN:
		if (!anySearched) {
			takeLastInput(&textToFindField, &theSearchText);
			takeLastInput(&newTextField, &theReplaceText);
			anySearched = 1;
		}
		searchLoop(window);
		break;
	case DO_REPLACE:
		if ((result = beginReplacing(window)) < -1) goto leave;
		anySearched = 1;
		break;
	case DO_WORD_HELP:
		result = SK_HELP_ON_WORD;
		goto leave;
	case DO_SAVE:
		saveEditor(window);
		break;
	case DO_GO_TO_LINE:
		lineNumberDialog(window);
		break;
	case NOT_IN_TABLE:
		switch (result = keyOf(key)) {
		/* the scroll bars give KEY_MEANING: they move the text, and the cursor stays */
		case LINE_UP:
			if (key == KEY_MEANING) CallEditor(window, ED_SCROLL_SCREEN_DOWN);
			else {
				CallEditor(window, ED_FIX_SCREEN_POS);
				CallEditor(window, ED_CURSOR_UP);
				CallEditor(window, ED_FIX_CURSOR_POS);
			}
			showScrolled(window);
			break;
		case LINE_DOWN:
			if (key == KEY_MEANING) CallEditor(window, ED_SCROLL_SCREEN_UP);
			else {
				CallEditor(window, ED_FIX_SCREEN_POS);
				CallEditor(window, ED_CURSOR_DOWN);
				CallEditor(window, ED_FIX_CURSOR_POS);
			}
			showScrolled(window);
			break;
		case PAGE_UP:
			if (key == KEY_MEANING) CallEditor(window, ED_PAGE_SCREEN_UP);
			else {
				CallEditor(window, ED_FIX_SCREEN_POS);
				CallEditor(window, ED_PAGE_UP);
				CallEditor(window, ED_FIX_CURSOR_POS);
			}
			showScrolled(window);
			break;
		case PAGE_DOWN:
			if (key == KEY_MEANING) CallEditor(window, ED_PAGE_SCREEN_DOWN);
			else {
				CallEditor(window, ED_FIX_SCREEN_POS);
				CallEditor(window, ED_PAGE_DOWN);
				CallEditor(window, ED_FIX_CURSOR_POS);
			}
			showScrolled(window);
			break;
		case COLUMN_LEFT:
			if (key == KEY_MEANING) {
				if (EDITOR_RECORD(window)->corner.column > 1) EDITOR_RECORD(window)->corner.column--;
			} else {
				CallEditor(window, ED_FIX_SCREEN_POS);
				CallEditor(window, ED_CURSOR_SWITCHED_LEFT);
				CallEditor(window, ED_FIX_CURSOR_POS);
			}
			showScrolled(window);
			break;
		case COLUMN_RIGHT:
			if (key == KEY_MEANING) EDITOR_RECORD(window)->corner.column++;
			else {
				CallEditor(window, ED_FIX_SCREEN_POS);
				CallEditor(window, ED_CURSOR_SWITCHED_RIGHT);
				CallEditor(window, ED_FIX_CURSOR_POS);
			}
			showScrolled(window);
			break;
		case PAGE_LEFT:
			if (key == KEY_MEANING) {
				if (EDITOR_RECORD(window)->corner.column > EDITOR_RECORD(window)->columns) {
					int columns = EDITOR_RECORD(window)->columns;

					EDITOR_RECORD(window)->corner.column -= columns;
				} else EDITOR_RECORD(window)->corner.column = 1;
			} else {
				CallEditor(window, ED_FIX_SCREEN_POS);
#ifdef TC101
				if (EDITOR_RECORD(window)->cursor.column > EDITOR_RECORD(window)->columns) {
					int columns = EDITOR_RECORD(window)->columns;

					EDITOR_RECORD(window)->cursor.column -= columns;
				} else EDITOR_RECORD(window)->cursor.column = 1;
#else
				if (EDITOR_RECORD(window)->cursor.column > EDITOR_RECORD(window)->columns)
					CallEditor(window, ED_GOTO_POSITION, EDITOR_RECORD(window)->cursor.line, EDITOR_RECORD(window)->cursor.column - EDITOR_RECORD(window)->columns);
				else CallEditor(window, ED_LEFT_OF_LINE);
#endif
				CallEditor(window, ED_FIX_CURSOR_POS);
			}
			showScrolled(window);
			break;
		case DOWN_BAR_DRAGGED:
#ifdef TC101
			result = sliderAt(1, CallEditor(window, ED_COUNT_LINES_COMMAND), lastKey->at) - EDITOR_RECORD(window)->rows / 2;
			EDITOR_RECORD(window)->corner.line = result > 0 ? result : 1;
#else
			result = sliderAt(1, CallEditor(window, ED_COUNT_LINES_COMMAND), lastKey->at);
			EDITOR_RECORD(window)->corner.line = (unsigned)result > 0 ? result : 1;
#endif
			showScrolled(window);
			break;
		case ACROSS_BAR_DRAGGED: {
			int column = sliderAt(1, WIDEST_LINE, lastKey->at);

			EDITOR_RECORD(window)->corner.column = column;
		}
			showScrolled(window);
			break;
		case PAGE_RIGHT:
			if (key == KEY_MEANING) {
				int columns = EDITOR_RECORD(window)->columns;

				EDITOR_RECORD(window)->corner.column += columns;
#ifdef TC101
			} else {
				int columns;

				CallEditor(window, ED_FIX_SCREEN_POS);
				columns = EDITOR_RECORD(window)->columns;
				EDITOR_RECORD(window)->cursor.column += columns;
#else
			} else {
				CallEditor(window, ED_FIX_SCREEN_POS);
				CallEditor(window, ED_GOTO_POSITION, EDITOR_RECORD(window)->cursor.line, EDITOR_RECORD(window)->cursor.column + EDITOR_RECORD(window)->columns);
#endif
				CallEditor(window, ED_FIX_CURSOR_POS);
			}
			showScrolled(window);
			break;
		case MOUSE_UP:
			watchMoves(0);
			break;
		case MARK_UP:
		case MARK_DOWN:
		case MARK_LEFT:
		case MARK_RIGHT:
		case MARK_LEFT_END:
		case MARK_RIGHT_END:
		case MARK_PAGE_UP:
		case MARK_PAGE_DOWN:
			markWithKeys(window, place, result);
			break;
		/* the right button: the command one lower is the same at the cursor that was put there */
		case SK_HELP_RIGHT_BUTTON:
		case ORDER_GO_TO_MOUSE:
		case ORDER_EVALUATE_AT_MOUSE:
		case ORDER_BREAKPOINT_AT_MOUSE:
		case ORDER_ADD_WATCH_AT_MOUSE:
		case ORDER_INSPECT_AT_MOUSE:
			if (pageAt(lastKey->at, place) == frontPage() && clickCursor(window)) result--;
			goto leave;
		case MOUSE_DOWN:
		case MOUSE_TWICE:
			if (pageAt(lastKey->at, place) == frontPage()) {
				if (lastKey->shifts & CTRL_SHIFT) clickCursor(window);
				else dragSelection(window, result);
				break;
			}
			result = PRESSED_OUTSIDE;
		default:
			if (result < -1) goto leave;
		case -1:
			break;
		}
		break;
	default:
		if (result < -1) goto leave;
	case -2:
	case 0:
		break;
	}
#ifdef TC101
	return 0;
#else
	CallEditor(window, ED_END_MACRO);
	return 0;
#endif
leave:
#ifdef TC101
	showInFrames(window);
	enableCommands(COMMAND_BIT(CB_COPY) | COMMAND_BIT(CB_CUT), !hasBlock(window));
	enableCommands(COMMAND_BIT(CB_PASTE), !hasBlock(clipboardEditor));
	enableCommands(COMMAND_BIT(CB_RESTORE_LINE), EDITOR_RECORD(window)->restoreStart.line == 0);
#else
	CallEditor(window, ED_END_MACRO);
	showInFrames(window);
#endif
	return result;
}
#endif

/* the option Nested comments is also a flag in the editor's table of pairs (EDITKEYS.ASM), for the pair of comments */
static void near setCommentPair(windowHandle window)
{
	char far *p;
#ifdef BC30
	unsigned far *table;

	table = EDITOR_RECORD(window)->keyTable;
	p = MK_FP(FP_SEG(table), 0);
#else

	p = MK_FP(*EDITOR_RECORD(window)->keyTable, 0);
#endif
	FP_OFF(p) = ((unsigned far *)p)[1];
	while (*p != 2) {
		if (*(int far *)(p + 1) == *(int *)commentMark) {
			if (COMMENT_NESTED) *p |= 1;
			else *p &= ~1;
			break;
		}
		p += 5;
	}
}

int doKeys(windowHandle window)
{
	int key;
	unsigned place;
	register int result = 0;

	setCommentPair(window);
	updateScreen(window);
#ifdef BC30
	if (EDITOR_RECORD(window)->macroPlace) result = doForEditor(window, CallEditor(window, ED_CONTINUE_MACRO));
#endif
	while (!result) {
		if (!(cursorNow() & 0x2000)) setCursor(cursorShape(textFlags & OVERWRITE_MODE ? CURSOR_BLOCK : CURSOR_LINE));
		helpNumber = HC_EDITOR_WINDOW;
		statusText = statusForState();
		if (!PEEK_KEY()) showInFrames(window);
		key = readBelowMessage(window);
#ifdef BC30
		result = runKey(window, &place, key, lastKey->key);
#else
		result = runKey(window, &place, key);
#endif
	}
	return result;
}

/* ---- painting */
void callAtSize(windowHandle window, int command)
{
	if (window) {
		measureFrame(window);
		CallEditor(window, command);
	}
}

static void near paintWithSliders(windowHandle window, int command, int noSliders)
{
	unsigned old;

	if (window) {
		old = usePage(EDITOR_RECORD(window)->page);
		updating = 1;
		if (windowOfEditor(window) == activeWindow && !noSliders) {
			measureFrame(window);
			changeAcrossSlider(activeWindow, partAt(1, WIDEST_LINE, EDITOR_RECORD(window)->corner.column));
			changeSliderDown(activeWindow, partAt(1, CallEditor(window, ED_COUNT_LINES_COMMAND), EDITOR_RECORD(window)->corner.line));
		}
		callAtSize(window, command);
		updating = 0;
		usePage(old);
	}
}

static void near paintActive(windowHandle window, int command)
{
	paintWithSliders(window, command, 0);
}

static void near paintInactive(windowHandle window, int command)
{
	paintWithSliders(window, command, 1);
}

void showScrolled(windowHandle window)
{
	paintActive(window, ED_SMART_REFRESH_SCREEN);
}

void refreshEditor(windowHandle window)
{
#ifdef TC101
	CallEditor(window, ED_CENTER_FIX_SCREEN_POS);
#else
	CallEditor(window, ED_FIX_SCREEN_POS);
#endif
	EDITOR_RECORD(window)->paintedTop = 0;
	paintActive(window, ED_SMART_REFRESH_SCREEN);
}

void updateScreen(windowHandle window)
{
	paintActive(window, ED_PAINT_SCREEN);
}

void paintEditor(windowHandle window)
{
	paintActive(window, ED_FULL_PAINT_SCREEN);
}

void redrawInactive(windowHandle window)
{
	paintInactive(window, ED_FULL_PAINT_SCREEN);
}

void updateAnyWindow(windowHandle window)
{
	unsigned old;

	if (window) {
		old = usePage(EDITOR_RECORD(window)->page);
		updating = 1;
		callAtSize(window, ED_PAINT_SCREEN);
		updating = 0;
		usePage(old);
	}
}

void redrawUppermost(windowHandle window)
{
	drawInTopmostOfKind(EDITOR_WINDOW);
	callAtSize(window, ED_PAINT_SCREEN);
}

void paintBehind(windowHandle window)
{
	paintInactive(window, ED_PAINT_SCREEN);
}

/* ---- the user works in a window */
#ifndef TC101
/* when the text has changed since the last time: the breakpoints move with their lines, and the program must be made again */
static void noteChanges(windowHandle window)
{
	unsigned far *text;

	text = EDITOR_RECORD(window)->text;
	NEED(text);
	if (IN_TEXT(text, status) & JUST_MODIFIED) {
		IN_TEXT(text, status) &= ~JUST_MODIFIED;
		readBreaksBack(window);
		linkState = 1;
		UPDATE_EDITOR_FILE_TIME();
	}
}
#endif

int workEdit(windowHandle window)
{
	int command;
	unsigned far *text;

	markExecutionLine();
	showLinesOfBreaks(window);
	setWriteOptions(WRITE_CUT | WRITE_STAY);
	catches[++catchDepth].words[FRAME_SEGMENT] = -1;		/* no way back from here: MEMORY.C and ERRORBOX.C do not jump then */
	if (countedLines && trackedFile[0] == 0) {
		STRING_COPY(trackedFile, whichFile(window));
		followLines(trackedFile);
		text = EDITOR_RECORD(window)->text;
		NEED(text);
		IN_TEXT(text, tracked) = &trackedLines;
	}
	setCursor(cursorShape(CURSOR_LINE));
	command = doKeys(window);
#ifdef TC101
	text = EDITOR_RECORD(window)->text;
	NEED(text);
	if (IN_TEXT(text, status) & JUST_MODIFIED) {
		IN_TEXT(text, status) &= ~JUST_MODIFIED;
		readBreaksBack(window);
		linkState = 1;
		UPDATE_EDITOR_FILE_TIME();
	}
#else
	noteChanges(window);
#endif
	setCursor(cursorShape(CURSOR_HIDDEN));
	catchDepth--;
	return command;
}

/* ---- files */
#ifdef TC101
int saveEditorsTexts(int all)
{
	struct editorWindow far *p;
	unsigned far *text;

	for (p = (struct editorWindow far *)handleAddress(editRecords); p->page != LAST_RECORD; p++, p = MK_FP(FP_SEG(handleAddress(editRecords)), FP_OFF(p))) {
		text = p->text;
		if (text) {
			NEED(text);
			if (IN_TEXT(text, status) & TEXT_MODIFIED
			    && !(programOutputWindow && FP_OFF(p) == FP_OFF(programOutputWindow))
			    && FP_OFF(p) != FP_OFF(projectNotes) && FP_OFF(p) != FP_OFF(clipboardEditor)) {
				if (all != 1) {
					if (!askSaving(ADDRESS(editRecords, FP_OFF(p)))) return 0;
				} else if (saveEditor(ADDRESS(editRecords, FP_OFF(p))) == DONE) return 0;
				showInFrames(ADDRESS(editRecords, FP_OFF(p)));
			}
		}
	}
	return 1;
}
#else
int saveEditorsTexts(int all)
{
	struct editorWindow far *window;
	struct editorWindow far *w;
	unsigned far *text;
	register int marked = 0, answer = 1;

	for (window = MK_FP(editRecords, 0), w = farAddress(window); w->page != LAST_RECORD; w = farAddress(++window)) {
		text = w->text;
		if (text) {
			NEED(text);
			if (IN_TEXT(text, status) & TEXT_MODIFIED && !(IN_TEXT(text, status) & DO_NOT_SAVE)
			    && !(programOutputWindow && FP_OFF(window) == FP_OFF(programOutputWindow))
			    && FP_OFF(window) != FP_OFF(projectNotes) && FP_OFF(window) != FP_OFF(clipboardEditor)) {
				if (all != 1) {
					answer = askSaving(window);
					if (!answer) break;
					if (answer == SAVE_NOT) {
						w = farAddress(window);
						text = w->text;
						NEED(text);
						IN_TEXT(text, status) |= DO_NOT_SAVE;
						marked = 1;
					}
				} else if (saveEditor(window) == DONE) break;
				showInFrames(window);
			}
		}
	}
	if (marked == 1)
		for (window = MK_FP(editRecords, 0), w = farAddress(window); w->page != LAST_RECORD; w = farAddress(++window)) {
			if ((text = w->text) != 0) {
				NEED(text);
				if (IN_TEXT(text, status) & DO_NOT_SAVE) {
					IN_TEXT(text, status) &= ~DO_NOT_SAVE;
					if (answer) {
						forgetChanges(window);
						showInFrames(window);
					}
				}
			}
		}
	return answer != 0;
}
#endif

#ifdef BC30
/* for the project notes, which saveEditorsTexts() leaves out. 1: save the project, the user wants to keep them */
int askSavingNotes(void)
{
	struct editorWindow far *window;
	struct editorWindow far *w;
	unsigned far *text;

	for (window = MK_FP(editRecords, 0), w = farAddress(window); w->page != LAST_RECORD; w = farAddress(++window)) {
		text = w->text;
		if (text) {
			NEED(text);
			if (FP_OFF(window) == FP_OFF(projectNotes)) {
				if (IN_TEXT(text, status) & TEXT_MODIFIED && !(IN_TEXT(text, status) & DO_NOT_SAVE))
					return showNoticeBox(NK_YES_OR_NO | NK_WARNING, (char far *)notesNotSavedAsk, 0L) == ANSWER_YES ? 1 : 0;
				return 0;
			}
		}
	}
	return 0;
}
#endif

/* always gives 0. A file that is not there gives an empty text */
int loadTheFile(windowHandle window, register char *name)
{
	struct editorWindow far *w;
	struct openFile far *known;
	register int file;

	if ((known = findFileRecord(name)) != 0) {
		unsigned far *text;

		if (EDITOR_RECORD(window)->text) freeTheText(window);
		text = ((struct openFile far *)farAddress(known))->text;
		EDITOR_RECORD(window)->text = text;
	} else {
		if (EDITOR_RECORD(window)->text) {
			freeTheText(window);
			EDITOR_RECORD(window)->text = 0;
		}
		file = OPEN_FILE(name, READ_ONLY);
		if (file > 0) {
			CallEditor(window, ED_LOAD_TEXT_FILE, file);
			CLOSE_FILE(file);
			numberLinesOfWindow(window);
		} else {
			if (EDITOR_RECORD(window)->text) CallEditor(window, ED_CLEAR_TEXT);
			CallEditor(window, ED_NO_COMMAND);
		}
		addNewFileEntry(name, EDITOR_RECORD(window)->text);
	}
	w = farAddress(window);
	if (!w->page && activeWindow != NO_WINDOW) w->page = PAGE_OF(activeWindow);
	w->corner.column = 1;
	w->cursor.column = 1;
	w->corner.line = 1;
	w->cursor.line = 1;
	w->redraw = 0;
	showKeptState(window);
	return 0;
}

#ifdef TC101
int writeEditorFile(windowHandle window, char *name)
{
	int file;
	int trouble = 0;

	if ((file = OPEN_FILE(name, NEW_FILE)) < 0) trouble = WRITE_CREATE;
	else if (CallEditor(window, ED_WRITE_TEXT_FILE, file) < 0) {
		trouble = WRITE_FULL;
		CLOSE_FILE(file);
	} else {
		CLOSE_FILE(file);
		SET_KNOWN_FILE_TIME(name, FILE_TIME(name));
	}
	return trouble;
}
#else
int writeEditorFile(windowHandle window, register char *name)
{
	int trouble = 0;
	long time;
	struct openFile far *known;
	windowHandle other;
	register int file;

	if ((file = OPEN_FILE(name, NEW_FILE)) < 0) trouble = WRITE_CREATE;
	else {
		noteChanges(window);
		if (CallEditor(window, ED_WRITE_TEXT_FILE, file) < 0) {
			trouble = WRITE_FULL;
			CLOSE_FILE(file);
		} else {
			CLOSE_FILE(file);
			/* under another name: a window that has that file shows it as it is now */
			if (STRING_COMPARE(whichFile(window), name) && (other = editorOfFile(name)) != 0 && (file = OPEN_FILE(name, READ_ONLY)) > 0) {
				CallEditor(other, ED_LOAD_TEXT_FILE, file);
				CLOSE_FILE(file);
				updateAnyWindow(other);
			}
			time = FILE_TIME(name);
			SET_KNOWN_FILE_TIME(name, time);
			if ((known = findFileRecord(name)) != 0) ((struct openFile far *)farAddress(known))->timeOnDisk = time;
		}
	}
	return trouble;
}
#endif

#ifdef TC101
void nameEditor(windowHandle window, char *name)
{
	struct editorWindow far *other;
	struct editorWindow far *w;
	unsigned far *text;
	register unsigned page;

	if (recordOfEditor(window)) {
		dropRecordOfFile(window);
		addNewFileEntry(name, EDITOR_RECORD(window)->text);
	}
	page = (w = farAddress(window))->page;
	text = w->text;
	for (other = MK_FP(FP_SEG(window), 0); (w = farAddress(other))->page != LAST_RECORD; other++)
		if ((w->text == text) & (w->page != page)) writeEditorTitle(other, editorColours[TITLE_COLOUR]);
}
#else
void nameEditor(windowHandle window, register char *name)
{
	struct editorWindow far *other;
	struct editorWindow far *w;
	unsigned far *text;
	unsigned page;

	if (STRING_COMPARE(whichFile(window), name) && editorOfFile(name)) loadTheFile(window, name);
	else {
		if (recordOfEditor(window)) {
			dropRecordOfFile(window);
			addNewFileEntry(name, EDITOR_RECORD(window)->text);
		}
		page = (w = farAddress(window))->page;
		text = w->text;
		/* match: & and not &&, both are computed */
		for (other = MK_FP(FP_SEG(window), 0); (w = farAddress(other))->page != LAST_RECORD; other++)
			if ((w->text == text) & (w->page != page)) writeEditorTitle(other, editorColours[TITLE_COLOUR]);
	}
}
#endif

char *whichFile(windowHandle window)
{
	nameOfText(window, shown);
	return shown;
}

/* what the editor engine calls to read and write; TO and FROM are the segment word of a block */
int readEditorPart(REGISTER_20 int file, void far *to, REGISTER_20 unsigned size)
{
	if (file == (int)FROM_LIST) return takeOutput(&movedBlockText, to, size);
	return readFile(file, ADDRESS(*(unsigned far *)to, 0), size);
}

/* the same for writing. Returns how many bytes are written; a number below 0 is an error of DOS */
int writeTextPart(REGISTER_20 int file, void far *from, REGISTER_20 unsigned size)
{
	if (file == (int)FROM_LIST) return appendOutputList(&movedBlockText, from, size);
	return writeFile(file, ADDRESS(*(unsigned far *)from, 0), size);
}

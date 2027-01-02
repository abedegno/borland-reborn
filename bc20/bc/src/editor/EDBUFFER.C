/* target: ovr153 */
/* opts: -mm -p -Y -O -Z -d -y */
/* in 3.0: 27 at 0273 */
/* opts in 3.0: -y */
/* EDBUFFER.C: the texts that are open in the editor: finding the windows and the records of files, opening a file at a line,
   printing, the line where the program has stopped, the word at the cursor, and files that other programs change */
#include "NAMES30.H"
#include <dos.h>
#include <stddef.h>
#include "VERSION.H"
#include "RTL.H"
#include "HEAPPOOL.H"
#include "HANDLES.H"
#include "FILENAME.H"
#include "FILES.H"
#include "NOTICE.H"
#include "CATCH.H"
#include "IDEWIN.H"
#include "IDEMAIN.H"
#include "IDEMEM.H"
#include "OPTIONS.H"
#include "VIDEO.H"
#include "SCRCOLRS.H"
#include "PROJECT.H"
#include "DIALOGS.H"
#include "FILEBOX.H"
#include "EDITOR.H"
#include "EDBUFFER.H"
#include "BREAKS.H"
#include "DEBUGGER.H"
#include "INPUTLIN.H"
#include "MESSAGE.H"
#include "COMPILER.H"

#define MOST_EDITORS	63
#define UNDER_LAST	(NO_WINDOW - 1)		/* placeBelowText(): there is no window that shows a text */

extern unsigned char GET_DEFAULT_OWNER_TAG(void);
extern void SET_DEFAULT_OWNER_TAG(char owner);
#ifdef BC30
#define FREE_HEAP_BLOCK	DISPOSEHANDLE
#define HEAP_MODE_SET_BIT13	LOADBLOCK
#endif
extern void FREE_HEAP_BLOCK(unsigned far *block);		/* jumps to FREE_HANDLE_BLOCK() */
extern long DISK_FILE_TIME(char far *path);			/* -1: there is none, or it is empty */

extern char trackedFile[];		/* the file whose lines the messages follow; empty: none */
extern char lastBlockFile[];		/* the last name of openToRead() and openNewFile() */

int wordFromEditor;			/* the input line may take the word at the cursor */

void endTracking(windowHandle window)
{
	unsigned far *text;

	if (window) {
		text = EDITOR_RECORD(window)->text;
		NEED(text);
		TEXT(text)->tracked = 0;
		if (trackedLines) dropTracking();
		trackedFile[0] = 0;
	}
}

/* opens the file for the next two functions, and ends the CATCH_ERROR() that they have begun. Returns what OPEN_FILE() does */
static int openFor(char *name, int mode)
{
	int file;

	file = OPEN_FILE(name, mode);
	--catchDepth;
	if (file <= 0) showFatal(cannotOpen, name);
	return file;
}

#ifdef BC30
#define name	lastBlockFile		/* the box writes to it at once */
#endif
int openToRead(void)
{
#ifndef BC30
	char name[PATH_SIZE];
#endif

	if (CATCH_ERROR()) {
		--catchDepth;
		return -1;
	}
	if (runFileDialog(name, lastBlockFile, dottedExtension, &readBlockDialog) == -1) {
		--catchDepth;
		return -1;
	}
	return openFor(name, READ_ONLY);
}

int openNewFile(void)
{
	register int file = -1;
#ifndef BC30
	char name[PATH_SIZE];
#endif

	acceptPorts = 1;
	if (CATCH_ERROR()) --catchDepth;
	else if (runFileDialog(name, lastBlockFile, dottedExtension, &writeBlockDialog) == -1) --catchDepth;
	else if (fileExists(name) && !mayOverwrite(name)) --catchDepth;
	else file = openFor(name, NEW_FILE);
	acceptPorts = 0;
	return file;
}
#undef name

struct window near *placeForDisplay(unsigned page)
{
	register struct window near *w = (struct window near *)0 + windowCount - 1;
	register int left;

	for (left = windowCount; left; --w, --left) if (OF(w, page) == page) return w;
	return 0;
}

/* NONAME00 to NONAME99, then NONAM100 and so on. The number is taken before it is counted: the arguments are worked out from the right */
void newNoName(char far *to)
{
	formatInto(to, "NONAM%c%02u%s", ++namesUsed > 100 ? namesUsed / 100 + '0' : 'E', namesUsed % 100, (char far *)dottedExtension);
}

windowHandle findTopmost(void)
{
	register struct window near *w = (struct window near *)0 + windowCount - 1;
	register int left;

	for (left = windowCount; left; --w, --left) {
		if (OF(w, editor) && OF(w, editor) != programOutputWindow && OF(w, editor) != clipboardEditor && OF(w, editor) != projectNotes)
			return OF(w, editor);
	}
	return 0;
}

/* where a new text goes: under the windows of messages, watches and so on that lie on top.
   Gives the uppermost window with a text, NO_WINDOW when that is the active one, and UNDER_LAST when there is none */
struct window near *placeBelowText(void)
{
	register struct window near *w = (struct window near *)0 + windowCount - 1;
	register int left;

	for (left = windowCount; left; --w, --left) {
		if (OF(w, editor) || OF(w, kind) == &windowKinds[OUTPUT_WINDOW] || OF(w, kind) == &windowKinds[PROJECT_WINDOW]) {
			if (left != windowCount) return w;
			return NO_WINDOW;
		}
	}
	return UNDER_LAST;
}

int atMostEditors(void)
{
	struct editorWindow far *window;
	register int count = 0;

	if (editRecords |= 0) {		/* match: the original has the OR; what for is not known */
		for (window = FIRST_WINDOW(); window->page != LAST_RECORD; count++, NEXT_WINDOW(window));
		if (count >= MOST_EDITORS) {
			showFatal(tooManyEditors, 0);
			return 1;
		}
	}
	return 0;
}

/* the active window if it has the file, else the first one in the list */
windowHandle editorOfFile(char *name)
{
	struct openFile far *file;
	struct editorWindow far *window;
	windowHandle found = 0;
	unsigned far *text;

	if ((file = findFileRecord(name)) != 0) {
		text = FILE_RECORD(file)->text;
		window = OF(activeWindow, editor);
		if (window && EDITOR_RECORD(window)->text == text) found = window;
		else for (window = FIRST_WINDOW(); window->page != LAST_RECORD; NEXT_WINDOW(window)) {
			if (window->text == text) {
				found = ADDRESS(editRecords, FP_OFF(window));
				break;
			}
		}
	}
	return found;
}

int openInEditor(char *name)
{
	struct window near *window;
	struct window near *active;
	windowHandle editor;
	char path[PATH_SIZE];
	register struct window near *place;

	if ((editor = editorOfFile(name)) != 0) {
		if ((place = placeBelowText()) != NO_WINDOW) {
			if (place == UNDER_LAST) place = NO_WINDOW;
			if ((window = windowOfEditor(editor)) != place) sendWindowAbove(window, place, 1);
		} else putWindowOnTop(windowOfEditor(editor));
		EDITED_WINDOW = editor;
	} else if (messageTracking && (EDITED_WINDOW = findTopmost()) != 0) {
		fullPath(path, name);
		if (!sameFile(whichFile(EDITED_WINDOW), path)) {
			if (!loadNewFile(name)) return 0;
			writeEditorTitle(EDITED_WINDOW, editorColours[TITLE_COLOUR]);
		}
		updateScreen(EDITED_WINDOW);
	} else {
		active = activeWindow;
		if (atMostEditors()) return 0;
		makeEditorRecord(&EDITED_WINDOW);
		if (!loadNewFile(name)) return 0;
		if ((place = placeBelowText()) != NO_WINDOW) {
			struct window near *added;
			unsigned page;

			page = putOnScreen(added = addWindow(EDITOR_WINDOW));
			EDITOR_RECORD(EDITED_WINDOW)->page = page;
			if (place == UNDER_LAST) place = NO_WINDOW;
			sendWindowAbove(added, place, 0);
			if (active != NO_WINDOW) putWindowOnTop(active);
			else showLastWindow();
		} else {
			unsigned page;

			makeInactive(activeWindow);
			page = putOnScreen(place = addWindow(EDITOR_WINDOW));
			EDITOR_RECORD(EDITED_WINDOW)->page = page;
			showLastWindow();
			putWindowOnTop(place);
		}
		measureFrame(EDITED_WINDOW);
	}
	return 1;
}

struct window near *windowOfEditor(windowHandle window)
{
	register struct window near *w = (struct window near *)0 + windowCount - 1;
	register int left;

	for (left = windowCount; left; --w, --left) if (OF(w, editor) == window) return w;
	return 0;
}

int readState(windowHandle window)
{
	unsigned far *text;

	text = EDITOR_RECORD(window)->text;
	if (text) {
		NEED(text);
		return TEXT(text)->status;
	}
	return 0;
}

void setStatus(windowHandle window, int status)
{
	unsigned far *text;

	text = EDITOR_RECORD(window)->text;
	if (text) {
		NEED(text);
		TEXT(text)->status = status;
	}
}

#ifdef TC101
#define setLastRow(printing)		/* 1.01 leaves it */
#else
/* the BIOS's number of lines: of the user's screen while something goes to the printer, when the IDE shows more lines than
   the user's program */
static void near setLastRow(int printing)
{
	if (!userShown && ideScreen.lastRow > userScreen.lastRow) {
		if (printing) biosData[BD_LAST_ROW] = userScreen.lastRow;
		else biosData[BD_LAST_ROW] = ideScreen.lastRow;
	}
}
#endif

/* .status is put back: a text that is printed is not saved */
#ifdef TC101
int printWhole(void)
#else
void printWhole(void)
#endif
{
	int status;

	status = readState(EDITED_WINDOW);
	if (!CATCH_ERROR()) {
		setLastRow(1);
		CallEditor(EDITED_WINDOW, ED_WRITE_TEXT_FILE, PRINTER);
	}
	--catchDepth;
	setLastRow(0);
	setStatus(EDITED_WINDOW, status);
#ifdef TC101
	return DONE;
#endif
}

int printBlock(void)
{
	int status;

	status = readState(EDITED_WINDOW);
	if (!CATCH_ERROR()) {
		setLastRow(1);
		CallEditor(EDITED_WINDOW, ED_WRITE_BLOCK, PRINTER);
	}
	--catchDepth;
	setLastRow(0);
	setStatus(EDITED_WINDOW, status);
	return DONE;
}

int goToPlace(char far *name, unsigned line)
{
#ifdef BC30
	int top;
#endif
	char path[PATH_SIZE];

	STRING_COPY(path, name);
	if (openInEditor(path) && line && CallEditor(EDITED_WINDOW, ED_COUNT_LINES_COMMAND) >= line) {
#ifdef TC101
		EDITOR_RECORD(EDITED_WINDOW)->cursor.line = line;
#else
#ifdef BC30
		top = EDITOR_RECORD(EDITED_WINDOW)->corner.line;
		CallEditor(EDITED_WINDOW, ED_SET_PREV_POS);
#endif
		CallEditor(EDITED_WINDOW, ED_GOTO_POSITION, line, EDITOR_RECORD(EDITED_WINDOW)->cursor.column);
#ifdef BC30
		EDITOR_RECORD(EDITED_WINDOW)->corner.line = top;
#endif
		CallEditor(EDITED_WINDOW, ED_CENTER_FIX_SCREEN_POS);
#endif
		refreshEditor(EDITED_WINDOW);
		showPosition(EDITED_WINDOW, windowOfEditor(EDITED_WINDOW) == activeWindow);
		return 1;
	}
	return 0;
}

unsigned allocOwnMemory(unsigned size)
{
	char owner;
	unsigned handle;

	owner = GET_DEFAULT_OWNER_TAG();
	SET_DEFAULT_OWNER_TAG(keptOwner);
	handle = allocHandle(size);
	SET_DEFAULT_OWNER_TAG(owner);
	return handle;
}

windowHandle editorOfScreen(unsigned page)
{
	struct editorWindow far *window;

	for (window = handleAddress(editRecords); window->page != LAST_RECORD; NEXT_WINDOW(window))
		if (window->page == page) return MK_FP(editRecords, FP_OFF(window));
	return 0;
}

/* a step of the engine may move lines that have breakpoints */
void revokeStep(windowHandle window)
{
#ifdef TC101
	CallEditor(window, ED_RESTORE_LINE);
#else
	CallEditor(window, ED_UN_DO);
	readBreaksBack(window);
#endif
	redrawUppermost(window);
}

#ifndef TC101
void stepAgain(windowHandle window)
{
	CallEditor(window, ED_RE_DO);
	readBreaksBack(window);
	redrawUppermost(window);
}
#endif

/* the engine colours the whole line; LINE 0: none */
static void setRunLine(int line)
{
	unsigned far *text;
	windowHandle window;

	window = findTopmost();
	if (window) {
		text = EDITOR_RECORD(window)->text;
		NEED(text);
		if (TEXT(text)->runLine != line) {
			TEXT(text)->runLine = line;
			EDITOR_RECORD(window)->redraw |= DRAW_ANY;
		}
	}
}

/* the debugger knows the line as it was in the file: ED_GOTO_OLD_LINE finds it in the changed text */
void markExecutionLine(void)
{
	windowHandle window;
	int line, column;

	window = findTopmost();
	if (window) {
#ifdef TC101
		if (stoppedHere.file && STRING_COMPARE(getFileName(stoppedHere.file), whichFile(window)) == 0) {
#else
		if (stoppedHere.file && sameFile(getFileName(stoppedHere.file), whichFile(window))) {
#endif
			line = EDITOR_RECORD(window)->cursor.line;
			column = EDITOR_RECORD(window)->cursor.column;
			CallEditor(window, ED_GOTO_OLD_LINE, stoppedHere.line);
			setRunLine(EDITOR_RECORD(window)->cursor.line);
#ifdef TC101
			EDITOR_RECORD(window)->cursor.line = line;
			EDITOR_RECORD(window)->cursor.column = column;
#else
			CallEditor(window, ED_GOTO_POSITION, line, column);
#endif
		} else setRunLine(0);
		updateAnyWindow(window);
	}
}

void clearRunBar(void)
{
	setRunLine(0);
}

/* LETTERS has capitals only */
static int isIn(char *letters, unsigned char c)
{
	return RTL_STRCHR(letters, RTL_TOUPPER(c)) ? 1 : 0;
}

char charFrom(windowHandle window, REGISTER_20 int n)
{
	char c, last = 0;
	int column, line;

	column = EDITOR_RECORD(window)->temporary.column;
	line = EDITOR_RECORD(window)->temporary.line;
	for (;;) {
		if ((c = CallEditor(window, ED_READ_CHAR_AT_TEMP)) < ' ') {
			if (c == 0) break;
			c = ' ';
		}
		if (c != ' ' || last != ' ') if (n-- == 0) break;
		last = c;
	}
	EDITOR_RECORD(window)->temporary.column = column;
	EDITOR_RECORD(window)->temporary.line = line;
	return c;
}

/* LETTERS: what a word has. The cursor may be behind the word. TO has room for SIZE characters with the 0 */
void wordInText(windowHandle window, char *to, REGISTER_20 char *letters, unsigned size)
{
	char c;
	char far *p;
#ifdef BC30
	int column, left, temporaryColumn;
	int line, top, temporaryLine;
#else
	int column, line;
	int top, left;
#endif
#ifdef TC101
	int temporaryColumn;
	register int temporaryLine;
#elif !defined(BC30)
	int temporaryColumn, temporaryLine;
#endif
#ifdef BC30
	register int flags;
	register unsigned count;
	struct editorWindow far *record;

	record = EDITOR_RECORD(window);
	flags = record->flags;
	column = record->cursor.column;
	line = record->cursor.line;
	left = record->corner.column;
	top = record->corner.line;
	flags = record->flags;
	record->flags = flags & ~REPLACE_BLOCK | NO_UNDO;
	CallEditor(window, ED_SET_TEMP_POS);
#else
	register unsigned count;

	column = EDITOR_RECORD(window)->cursor.column;
	line = EDITOR_RECORD(window)->cursor.line;
	left = EDITOR_RECORD(window)->corner.column;
	top = EDITOR_RECORD(window)->corner.line;
	CallEditor(window, ED_SET_TEMP_POS);
#endif
	while (EDITOR_RECORD(window)->cursor.column != 1) {
		CallEditor(window, ED_CURSOR_CHAR_LEFT);
		CallEditor(window, ED_SET_TEMP_POS);
		c = CallEditor(window, ED_READ_CHAR_AT_TEMP);
		if (!isIn(letters, c)) {
			CallEditor(window, ED_CURSOR_CHAR_RIGHT);
			CallEditor(window, ED_SET_TEMP_POS);
			break;
		}
		if (EDITOR_RECORD(window)->cursor.column == 1) CallEditor(window, ED_SET_TEMP_POS);
	}
	temporaryColumn = EDITOR_RECORD(window)->temporary.column;
	temporaryLine = EDITOR_RECORD(window)->temporary.line;
	for (count = 0, p = to; ++count < size && (c = CallEditor(window, ED_READ_CHAR_AT_TEMP)) != 0 && isIn(letters, c); *p++ = c);
	*p = 0;
#ifdef BC30
	record = EDITOR_RECORD(window);
	record->flags = flags;
	record->cursor.column = column;
	record->cursor.line = line;
	record->corner.column = left;
	record->corner.line = top;
	record->temporary.column = temporaryColumn;
	record->temporary.line = temporaryLine;
#else
#ifdef TC101
	EDITOR_RECORD(window)->cursor.column = column;
	EDITOR_RECORD(window)->cursor.line = line;
#endif
	EDITOR_RECORD(window)->corner.column = left;
	EDITOR_RECORD(window)->corner.line = top;
	EDITOR_RECORD(window)->temporary.column = temporaryColumn;
	EDITOR_RECORD(window)->temporary.line = temporaryLine;
#ifndef TC101
	CallEditor(window, ED_GOTO_POSITION, line, column);
#endif
#endif
}

/* ---- the records of files */

void addNewFileEntry(REGISTER_20 char *name, unsigned far *text)
{
	struct openFile file;

	file.text = text;
#ifdef TC101
	file.time = DISK_FILE_TIME(name);
#else
	file.timeOnDisk = file.time = DISK_FILE_TIME(name);
#endif
	fullPath(file.name, name);
	putIntoData(&openFilePool, &file, offsetof(struct openFile, name) + 1 + STRING_LENGTH(file.name));
}

fileNumber recordOfEditor(windowHandle window)
{
	int at;
	struct openFile far *file;
	register int number;

	if (window == 0) return 0;
	at = 0;
	while ((number = nextUsedInPool(openFilePool, &at)) != -1) {
		file = ADDRESS(openFilePool, (unsigned)offsetInPool(openFilePool, number));
		if (FILE_RECORD(file)->text == EDITOR_RECORD(window)->text) return MK_FP(openFilePool, number);
	}
	return 0;
}

int nameOfText(windowHandle window, register char *to)
{
	struct openFile far *file;

	file = recordOfEditor(window);
	if (file) {
		file = OPEN_FILE_AT(FP_SEG(handleAddress(FP_SEG(file))), offsetInPool(FP_SEG(file), FP_OFF(file)));
		STRING_COPY(to, file->name);
		return 1;
	}
	*to = 0;
	return 0;
}

void dropRecordOfFile(windowHandle window)
{
	fileNumber number;

	if ((number = recordOfEditor(window)) != 0) releaseData(FP_SEG(number), FP_OFF(number));
}

windowHandle otherOfWindow(windowHandle window)
{
	struct editorWindow far *other;
	unsigned far *text;
	unsigned page;

	page = ((struct editorWindow far *)(window = farAddress(window)))->page;
	text = ((struct editorWindow far *)window)->text;
	for (other = MK_FP(FP_SEG(window), 0); other->page != LAST_RECORD; NEXT_WINDOW(other))
		if (other->text == text && other->page != page) return MK_FP(editRecords, FP_OFF(other));
	return 0;
}

void freeTheText(windowHandle window)
{
	if (EDITOR_RECORD(window)->text && !otherOfWindow(window) && !closingAll) {
		saveWindow(window);
		dropRecordOfFile(window);
		CallEditor(window, ED_CLEAR_TEXT);
		FREE_HEAP_BLOCK(EDITOR_RECORD(window)->text);
		EDITOR_RECORD(window)->text = 0;
	}
}

int hasModified(windowHandle window)
{
	unsigned far *text;

	if (window && window != programOutputWindow && window != clipboardEditor && window != projectNotes) {
		text = EDITOR_RECORD(window)->text;
		if (text) {
			NEED(text);
			if (TEXT(text)->status & TEXT_MODIFIED) return 1;
		}
	}
	return 0;
}

int mayDrop(windowHandle window)
{
	if (hasModified(window) && !otherOfWindow(window)) return 0;
	return 1;
}

#ifndef TC101
int mayOverwriteChanged(char *name)
{
	windowHandle window;
	struct openFile far *file;
	char path[PATH_SIZE];

	if ((window = editorOfFile(name)) != 0) {
		file = recordOfEditor(window);
		file = ADDRESS(FP_SEG(file), (unsigned)offsetInPool(FP_SEG(file), FP_OFF(file)));
		STRING_COPY(path, FILE_RECORD(file)->name);
		if (FILE_RECORD(file)->timeOnDisk != DISK_FILE_TIME(path)
		 && showNoticeBox(NK_YES_NO | NK_WARNING, changedOverwriteAsk, FILE_NAME_NEXT, (char far *)whichFile(window), 0L) != ANSWER_YES)
			return 0;
	}
	return 1;
}
#endif

/* a user who does not want to read a file again is not asked a second time: the new time counts */
void checkNewerFiles(void)
{
	windowHandle window;
	struct openFile far *file;
	char path[PATH_SIZE];
	register int opened;

	for (window = MK_FP(editRecords, 0); EDITOR_RECORD(window)->page != LAST_RECORD; NEXT_WINDOW(window)) {
		if (!getFixedName(window, path)) {
			file = recordOfEditor(window);
			file = ADDRESS(FP_SEG(file), (unsigned)offsetInPool(FP_SEG(file), FP_OFF(file)));
			STRING_COPY(path, FILE_RECORD(file)->name);
#ifdef TC101
			if (FILE_RECORD(file)->time < DISK_FILE_TIME(path)) {
#else
			if (FILE_RECORD(file)->timeOnDisk != DISK_FILE_TIME(path)) {
#endif
				switch (showNoticeBox(NK_YES_NO | NK_WARNING, FILE_NAME_NEXT, (char far *)whichFile(window), changedReloadAsk, 0L)) {
				case ANSWER_YES: {
					long time;

					opened = OPEN_FILE(path, READ_ONLY);
					if (opened > 0) {
						CallEditor(window, ED_LOAD_TEXT_FILE, opened);
						CLOSE_FILE(opened);
#ifndef TC101
						updateAnyWindow(window);
#endif
					} else {
						if (EDITOR_RECORD(window)->text) CallEditor(window, ED_CLEAR_TEXT);
						CallEditor(window, ED_NO_COMMAND);
					}
					time = DISK_FILE_TIME(path);
#ifndef TC101
					FILE_RECORD(file)->timeOnDisk = time;
#endif
					FILE_RECORD(file)->time = time;
					break;
				}
				case ANSWER_CANCEL:
				case ANSWER_NO: {
					long time;

					time = DISK_FILE_TIME(path);
#ifndef TC101
					FILE_RECORD(file)->timeOnDisk = time;
#endif
					FILE_RECORD(file)->time = time;
				}
				default:
					break;
				}
			}
		}
	}
}

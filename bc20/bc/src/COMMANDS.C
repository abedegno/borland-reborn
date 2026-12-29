/* target: ovr173 */
/* opts: -mm -p -Y -O -Z -d -y */
/* COMMANDS.C: the commands of the menus, but those of the project, the debugger and the help. MENUS.C names them, and doOrder()
   of MAINLOOP.C calls some of them for a key.

   Each gives back what comes next (MAINLOOP.H): a part of the IDE that gets the keyboard, DONE for the active window, or
   STAY: the menu stays open */
#include "RTL.H"
#include "DATA.H"
#include "OVL.H"
#include "HANDLES.H"
#include "FILENAME.H"
#include "FILES.H"
#include "SCREEN.H"
#include "SCRCOLRS.H"
#include "VIDEO.H"
#include "MOUSE.H"
#include "KEYS.H"
#include "EDITOR.H"
#include "IDEWIN.H"
#include "SAVEDWIN.H"
#include "USERSCR.H"
#include "MSGWIN.H"
#include "MESSAGE.H"
#include "HELPPAGE.H"
#include "NOTICE.H"
#include "TEXTS.H"
#include "PROJFILE.H"
#include "IDEMEM.H"
#include "DIALOG.H"
#include "DIALOGS.H"
#include "FILEBOX.H"
#include "TRANSFER.H"
#include "DEBUGGER.H"
#include "MENUS.H"
#include "COMMANDS.H"
#include "MENUCMDS.H"
#include "MAINLOOP.H"
#include "EDBUFFER.H"

#define PATH_SIZE	80
#define FIELD_SIZE	80
#define MOST_TRANSFERS	16
#define FREE_PAGE	0xFFFE		/* editorWindow.page: the text is not in a window */
#define COMMAND_BIT(bit)	(1L << (bit))

extern void SET_KNOWN_FILE_TIME(char *name, long time);
extern void leaveForGood(int code);			/* 123A:0162 */

static char saveAsName[PATH_SIZE];	/* what the dialog of Save as begins with; it leaves the last name here */

/* ends what the keys have begun in the window */
#define FINISH_KEYS(window)	CallEditor(window, ED_END_MACRO)

int loadOtherFileCommand(void)
{
	return askOpening();
}

/* the next message, or for -1 the one before, and its place in the editor */
int toErrorLine(int step)
{
	int trackingBefore;
	register int line;

	closeMenus(-1);
	if (messageCount == 0) return STAY;
	line = currentLine;
	if ((currentLine = nextMessage(step)) == line) return STAY;
	trackingBefore = tracking;
	tracking = TRACK_ALL;
	if (goSourceLine()) {
		showWithoutBar(line);
		drawSelection();
		leaveToEditor = 1;
	}
	tracking = trackingBefore;
	return CURRENT_FILE_NAME ? IN_EDITOR : DONE;
}

/* the menu engine calls it before it opens a menu: the system menu ends with the transfer programs */
void fillTransfers(menu far *opening)
{
	if (opening == &systemMenu) updateMenuTitles();
}

/* for a line between items */
int doSeparatorCommand(void)
{
	return STAY;
}

int showGivenDialog(void)
{
	showDialog(currentArgument());
	return DONE;
}

int commandMenu(void)
{
	pushMenu(currentArgument());
	return STAY;
}

/* Changes a variable with the two values 0 and 1, whose texts stand beside the item. No menu has such an item.
   bug (read, not run): it writes two bytes, though the variable has one, and only in the data segment */
int switchOptionCommand(void)
{
	shownChoice far *choice;
	unsigned value;

	choice = currentArgument();
	value = *(char far *)farAddress(((shownChoice far *)farAddress(choice))->chosen);
	if (value > 0) value = 0;
	else value++;
	*(int near *)farAddress(((shownChoice far *)farAddress(choice))->chosen) = (unsigned char)value;
	return STAY;
}

/* ---- the File menu */
int createNewSource(void)
{
	windowHandle before;
	unsigned page;
	register int opened;

	closeMenus(-1);
	if (atMostEditors()) return DONE;
	before = EDITED_WINDOW;
	newNoName(currentFile);
	makeEditorRecord(&EDITED_WINDOW);
	if ((opened = loadNewFile(currentFile)) > 0) {
		makeInactive(activeWindow);
		page = putOnScreen(addWindow(EDITOR_WINDOW));
		EDITOR_RECORD(EDITED_WINDOW)->page = page;
		showLastWindow();
		opened = IN_EDITOR;
	} else {
		dropTextWindow(EDITED_WINDOW);
		EDITED_WINDOW = before;
	}
	return opened;
}

int writeFileCommand(void)
{
	register int next = DONE;

	closeMenus(-1);
	if (!EDITED_WINDOW) return IN_MENUS;
	FINISH_KEYS(EDITED_WINDOW);
	/* the project's notes and the clipboard are not in files of their own */
	if (EDITED_WINDOW == projectNotes) {
		mustSaveProject = 1;
		saveProject();
	} else if (EDITED_WINDOW == clipboardEditor) saveDesktopFile(0, 1);
	else if (EDITED_WINDOW == programOutputWindow) writeFileAs();
	else if ((next = saveEditor(EDITED_WINDOW)) != -1) next = DONE;
	return next;
}

int saveChangedFilesCommand(void)
{
	closeMenus(-1);
	if (EDITED_WINDOW) saveEditorsTexts(1);
	return DONE;
}

/* Save as */
int writeFileAs(void)
{
	closeMenus(-1);
	if (!EDITED_WINDOW) return IN_MENUS;
	if (runFileDialog(currentFile, saveAsName, dottedExtension, &saveAsDialog) == ANSWER_LEFT) return DONE;
	if (fileExists(currentFile) && !mayOverwrite(currentFile)) return DONE;
	FINISH_KEYS(EDITED_WINDOW);
	if (saveUnder(EDITED_WINDOW, currentFile) && !isSpecialWindow(EDITED_WINDOW)) {
		nameEditor(EDITED_WINDOW, currentFile);
		SET_KNOWN_FILE_TIME(currentFile, FILE_TIME(currentFile));
		writeEditorTitle(EDITED_WINDOW, editorColours[ACTIVE_TITLE]);
	}
	return DONE;
}

int commandChdir(void)
{
	register int length;

	currentDirectory(0, currentFile);
	if ((length = textLength(currentFile)) > 3) currentFile[length - 1] = 0;	/* the slash; "C:\" keeps it */
	askDirectory(currentFile);
	return DONE;
}

int commandPrintActive(void)
{
	closeMenus(-1);
	if (windowCount) {
		if (OF(activeWindow, kind) == &windowKinds[MESSAGE_WINDOW]) sendMessages(TO_PRINTER);
		if (OF(activeWindow, kind) == &windowKinds[OUTPUT_WINDOW]) copyUserScreen(TO_PRINTER);
		else if (OF(activeWindow, editor)) {
			FINISH_KEYS(EDITED_WINDOW);
			printWhole();
		}
	}
	return DONE;
}

int shellToDosCommand(void)
{
	int stopped;

	closeMenus(-1);
	if ((stopped = saveFilesAndDesktop(SAVE_DESKTOP, 0)) < 0) return stopped;
	dosShell();
	checkNewerFiles();
	return DONE;
}

/* Options|Transfer */
int changeTransfers(void)
{
	register unsigned count;

	closeMenus(-1);
	if ((count = countTransferList(transferPrograms)) >= MOST_TRANSFERS) count--;
	((listPane far *)farAddress(&programTitlesList))->count = count;
	beginListEdit();
	finishListChanges(showDialog(&transferDialog) == ANSWER_OK ? 1 : 0);
	return DONE;
}

int quitProgramCommand(void)
{
	register int stopped;

	closeMenus(-1);
	stopped = saveFilesAndDesktop(ASK_FOR_FILES | SAVE_DESKTOP, 1);
	if (stopped >= 0) leaveForGood(0);
	return stopped;
}

/* ---- the Search menu, but its messages */
int askForLineNumber(void)
{
	int next = STAY;

	closeMenus(-1);
	if (EDITED_WINDOW) {
		raiseNewWindow(topOfKind(EDITOR_WINDOW));
		FINISH_KEYS(EDITED_WINDOW);
		lineNumberDialog(EDITED_WINDOW);
		return IN_EDITOR;
	}
	return next;
}

int searchForStringCommand(void)
{
	closeMenus(-1);
	raiseNewWindow(topOfKind(EDITOR_WINDOW));
	FINISH_KEYS(EDITED_WINDOW);
	findInEditor(EDITED_WINDOW);
	return IN_EDITOR;
}

int commandSearchReplace(void)
{
	closeMenus(-1);
	raiseNewWindow(topOfKind(EDITOR_WINDOW));
	FINISH_KEYS(EDITED_WINDOW);
	beginReplacing(EDITED_WINDOW);
	return IN_EDITOR;
}

int commandRepeatFind(void)
{
	closeMenus(-1);
	raiseNewWindow(topOfKind(EDITOR_WINDOW));
	FINISH_KEYS(EDITED_WINDOW);
	searchLoop(EDITED_WINDOW);
	return IN_EDITOR;
}

/* ---- the Edit menu */
int clipboardWindowCommand(void)
{
	unsigned page;

	closeMenus(-1);
	EDITED_WINDOW = clipboardEditor;
	if (EDITOR_RECORD(clipboardEditor)->page == FREE_PAGE) {
		makeInactive(activeWindow);
		specialText = SAVED_CLIPBOARD;
		page = putOnScreen(addWindow(EDITOR_WINDOW));
		EDITOR_RECORD(clipboardEditor)->page = page;
		specialText = SAVED_FILE;
		showLastWindow();
		OF(activeWindow, editor) = EDITED_WINDOW;
		FINISH_KEYS(EDITED_WINDOW);
		CallEditor(clipboardEditor, ED_MOVE_TO_BLOCK_BEG);
		CallEditor(clipboardEditor, ED_CENTER_FIX_SCREEN_POS);
		redrawUppermost(clipboardEditor);
	}
	return IN_EDITOR;
}

int copyTextCommand(void)
{
	closeMenus(-1);
	if (windowCount) {
		if (OF(activeWindow, kind) == &windowKinds[HELP_WINDOW]) copyHelpText();
		else if (OF(activeWindow, kind) == &windowKinds[MESSAGE_WINDOW]) sendMessages(TO_EDITOR);
		else if (OF(activeWindow, kind) == &windowKinds[OUTPUT_WINDOW]) copyUserScreen(TO_EDITOR);
		else if (OF(activeWindow, editor)) {
			FINISH_KEYS(EDITED_WINDOW);
			copyPart(EDITED_WINDOW);
		}
	}
	return DONE;
}

/* Copy example */
int copyFromHelp(void)
{
	closeMenus(-1);
	if (windowCount && OF(activeWindow, kind) == &windowKinds[HELP_WINDOW]) copyHelpExample();
	return DONE;
}

int undoCommand(void)
{
	closeMenus(-1);
	FINISH_KEYS(EDITED_WINDOW);
	revokeStep(EDITED_WINDOW);
	return DONE;
}

int redoChangeCommand(void)
{
	closeMenus(-1);
	FINISH_KEYS(EDITED_WINDOW);
	stepAgain(EDITED_WINDOW);
	return DONE;
}

int cutBlock(void)
{
	closeMenus(-1);
	FINISH_KEYS(EDITED_WINDOW);
	cutSelectedText(EDITED_WINDOW);
	return DONE;
}

int pasteFromClipboardCommand(void)
{
	closeMenus(-1);
	FINISH_KEYS(EDITED_WINDOW);
	pasteFromClipboard(EDITED_WINDOW);
	return DONE;
}

int clearBlock(void)
{
	closeMenus(-1);
	FINISH_KEYS(EDITED_WINDOW);
	eraseSelected(EDITED_WINDOW);
	return DONE;
}

/* ---- the Search menu's last items: a function of the program that is loaded, */
int showAFunction(void)
{
	char name[FIELD_SIZE];
	sourceLine at;
	register int next = DONE;

	closeMenus(-1);
	((inputField far *)farAddress(&functionNameField))->text = name;
	((inputField far *)farAddress(&functionNameField))->size = FIELD_SIZE;
	takeWordAtCursor(name, FIELD_SIZE);
	if (showDialog(&locateDialog) == ANSWER_LEFT) return next;
	if (!openEvaluator()) {
		at = startLineOf(name);
		closeEvaluator();
		if (!at.file) showFatal(symbolNotFound, 0L);
		else {
			showLineOfFile(at);
			next = IN_EDITOR;
		}
	}
	return next;
}

/* and the messages */
int showMessageAfter(void)
{
	return toErrorLine(1);
}

int commandPreviousError(void)
{
	return toErrorLine(-1);
}

/* ---- the Run menu */
int runCommand(void)
{
	return doOrder(GO_RUN);
}

int resetCommand(void)
{
	return doOrder(ORDER_RESET);
}

int stepOverFunction(void)
{
	return doOrder(GO_STEP);
}

int traceIntoCallsCommand(void)
{
	return doOrder(GO_TRACE);
}

int runUntilCursor(void)
{
	return doOrder(GO_TO_CURSOR);
}

/* ---- the Window menu */
int openMessages(void)
{
	if (kindIsOpen(MESSAGE_WINDOW)) raiseNewWindow(topOfKind(MESSAGE_WINDOW));
	else {
		makeNewWindow(MESSAGE_WINDOW);
		showPage(1);
	}
	enableCommands(COMMAND_BIT(CB_COPY), !messageCount);
	enableCommands(COMMAND_BIT(CB_PRINT), !messageCount);
	return DONE;
}

int commandOutputPage(void)
{
	if (kindIsOpen(OUTPUT_WINDOW)) raiseNewWindow(topOfKind(OUTPUT_WINDOW));
	else {
		makeNewWindow(OUTPUT_WINDOW);
		showPage(1);
	}
	enableCommands(COMMAND_BIT(CB_COPY), 0);
	enableCommands(COMMAND_BIT(CB_PRINT), 0);
	return DONE;
}

int watchWindowCommand(void)
{
	if (kindIsOpen(WATCH_WINDOW)) raiseNewWindow(topOfKind(WATCH_WINDOW));
	else {
		makeNewWindow(WATCH_WINDOW);
		showPage(1);
	}
	return DONE;
}

int commandRegisters(void)
{
	if (kindIsOpen(REGISTER_WINDOW)) raiseNewWindow(topOfKind(REGISTER_WINDOW));
	else {
		makeNewWindow(REGISTER_WINDOW);
		showPage(1);
	}
	return DONE;
}

int closeActiveWindowCommand(void)
{
	if (OF(activeWindow, editor) && !offerSave(OF(activeWindow, editor))) return DONE;
	if (windowCount) endOneWindow(activeWindow);
	return DONE;
}

/* the user's screen, until a key or a click. With two monitors it is always there */
int showUserScreenCommand(void)
{
	unsigned cursor;
	register int meaning;

	closeMenus(-1);
	if (!dualMonitor) {
		saveMouse(savedMouse);
		hideMouse();
		cursor = userScreen.cursors[userScreen.page];
		showUserScreen();
		watchMoves(0);
		while ((meaning = keyOf(READ_KEY())) == MOUSE_UP);
		if (meaning == MOUSE_DOWN || meaning == MOUSE_TWICE)
			while (keyOf(READ_KEY()) != MOUSE_UP);
		lastKey->key = 0;
		showIdeScreen();
		userScreen.cursors[userScreen.page] = cursor;
		restoreMouse(savedMouse);
	}
	return DONE;
}

int takeNextWindowCommand(void)
{
	return goToBottomWindow();
}

/* ---- the system menu */
int repaintWholeScreenCommand(void)
{
	closeMenus(-1);
	resetIdeScreen(1);
	return DONE;
}

/* Clear desktop: closes all windows until the user stops it, and forgets the closed ones and the former inputs */
int emptyAllWindowsCommand(void)
{
	closeMenus(-1);
	while (windowCount) {
		if (OF(activeWindow, editor) && !offerSave(OF(activeWindow, editor))) goto stopped;
		endOneWindow(activeWindow);
	}
	dropLists(0);
	dropHistories();
stopped:
	return DONE;
}

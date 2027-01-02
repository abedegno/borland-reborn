/* target: ovr155 */
/* opts: -mm -p -Y -O -Z -d -y */
/* in 3.0: 28 at 0000 */
/* opts in 3.0: -y */
/* SAVEFILE.C: the files of the editor as the user sees them: opening one, in the window at hand or in a new one, the questions
   before a changed text is lost, and saving */
#include <dos.h>
#include "VERSION.H"
#include "RTL.H"
#include "HEAPPOOL.H"
#include "HANDLES.H"
#include "FILENAME.H"
#include "FILES.H"
#include "TEXTS.H"
#include "IDETEXT.H"
#include "NOTICE.H"
#include "CATCH.H"
#include "KEYS.H"
#include "SCREEN.H"
#include "SCRCOLRS.H"
#include "OPTIONS.H"
#include "IDEWIN.H"
#include "IDEMAIN.H"
#include "SAVEDWIN.H"
#include "MESSAGE.H"
#include "DIALOGS.H"
#include "FILEBOX.H"
#include "MENUCMDS.H"
#include "EDITOR.H"
#include "EDBUFFER.H"
#include "COMPILER.H"
#include "BREAKS.H"

#define STATUS_WIDTH	80

#define NOT_READ	2	/* of loadTheFile(), which gives only 0: a file that cannot be opened is taken for a new one, without a message */

extern int barActive;

#ifdef TC101
char dottedExtension[5] = ".C";
#elif defined(BC30)
extern char dottedExtension[];		/* with the other options */
#else
char dottedExtension[] = ".CPP";
#endif

#ifdef BC30
static char far openDirectory[PATH_SIZE];	/* File|Open goes on where the last file came from */
#endif

static char *inDirectory(REGISTER_20 char *name, char *directory)
{
	completeName(name, directory, 0, 0);
	return name;
}

/* GIVEN, or when that is empty USUAL, if there is such a file here or where the IDE is */
void findDefaultPath(REGISTER_20 char *given, REGISTER_101 char *usual, char *to)
{
	register char *found = emptyText;
	char path[PATH_SIZE];

	if (*given) found = given;
	else if (fileExists(usual)) found = usual;
	else if (*systemPath && fileExists(inDirectory(copyText(path, usual), systemPath))) found = path;
	copyText(to, found);
}

#ifndef TC101
void forgetChanges(windowHandle window)
{
	if (trackedLines) *(int far *)MK_FP(trackedLines, 0) = 0;
	endTracking(window);
	clearChanged(window);
	restoreBreakpointLines(window);
}
#endif

/* asks whether the changed text of WINDOW is to be saved, and saves it then. SAVE_DONE: it is saved; SAVE_NOT, in 1.01 also SAVE_DONE: the user does not want
   that; SAVE_STAY: the user cancels, or it could not be saved */
int askSaving(windowHandle window)
{
#ifdef TC101
	register int answer = SAVE_DONE;
#else
	register int answer;
#endif

	switch (showNoticeBox(NK_YES_NO | NK_WARNING, FILE_NAME_NEXT, (char far *)whichFile(window), notSavedAsk, 0L)) {
	case ANSWER_YES:
#ifdef TC101
		answer = saveEditor(window) != DONE ? SAVE_DONE : SAVE_STAY;
#else
		if (saveEditor(window) != DONE) answer = SAVE_DONE;
		else answer = SAVE_STAY;
#endif
		break;
	case ANSWER_NO:
#ifdef TC101
		if (trackedLines) *(int far *)MK_FP(trackedLines, 0) = 0;
		endTracking(window);
		clearChanged(window);
		restoreBreakpointLines(window);
#else
		answer = SAVE_NOT;
#endif
		break;
	case ANSWER_CANCEL:
		answer = SAVE_STAY;
	}
	return answer;
}

/* before the text of WINDOW goes away: asks when it cannot simply be dropped. Returns 0 when it must stay */
int offerSave(windowHandle window)
{
#ifndef TC101
	int answer;

#endif
	if (!mayDrop(window) && !closingAll) {
#ifdef TC101
		return askSaving(window);
#else
		if ((answer = askSaving(window)) == SAVE_STAY) return 0;
		if (answer == SAVE_NOT) forgetChanges(window);
#endif
	}
	return 1;
}

/* the last line of the screen says "Loading" or "Saving" and the name; TEXT has room for that */
#ifdef BC30
#define END_OF(text)	(char far *)((char _ss *)text + STRING_LENGTH(text))
#else
#define END_OF(text)	text + STRING_LENGTH(text)
#endif
#define SHOW_FILE_STATUS(text, title, name) \
	((statusItem far *)farAddress(fileStatus))->text = text; \
	STRING_COPY(text, OVR_ENSURE_IMAGE_LOADED(title)); \
	shortPath(name, END_OF(text), STATUS_WIDTH - STRING_LENGTH(text)); \
	statusText = fileStatus; \
	refreshStatus(-1)

/* puts a file into EDITED_WINDOW in the place of the text that is there. -1: the user keeps that; 0: NAME is empty, or an error */
static int replaceText(register char *name)
{
	statusItem far *status;
	char text[STATUS_WIDTH];
	register int result = 0;

	if (!offerSave(EDITED_WINDOW)) return -1;
	freeTheText(EDITED_WINDOW);
	if (*name == 0) return 0;
	status = statusText;
	if (CATCH_ERROR()) {
		statusText = status;
		refreshStatus(-1);
		--catchDepth;
		return 0;
	}
	SHOW_FILE_STATUS(text, loadingTitle, name);
	result = loadTheFile(EDITED_WINDOW, name);
	statusText = status;
	refreshStatus(-1);
	--catchDepth;
	if (result == NOT_READ) {
		showFatal(fileReadError, 0);
		return 0;
	}
	return 1;
}

static void backupName(char *name, char *to)
{
	splitName(name);
	copyText(pathSuffix, backupExtension);
	joinName(to);
}

/* the file on the disk first gets the ending .BAK, when the option says so, and its name back when the new one cannot be written.
   Returns 1 when the text is written, else 0 after a message */
int saveUnder(windowHandle window, register char *name)
{
	const char far *message;
	statusItem far *status;
	char backup[PATH_SIZE];
	char text[STATUS_WIDTH];
	register int result;

	status = statusText;
	SHOW_FILE_STATUS(text, savingTitle, name);
	if (*name == 0) message = noFileName;
	else if (fileAttributes(name) & FA_RDONLY) message = fileReadOnly;
	else {
		if (createBackups) {
			backupName(name, backup);
			deleteFile(backup);
			renameFile(backup, name);
		}
		result = writeEditorFile(window, name);
		if (result == WRITE_CREATE) message = fileCreationError;
		else if (result == WRITE_FULL) message = fileWriteError;
		else if (result == WRITE_CLOSE) message = fileCloseError;
		else {
			clearChanged(window);
			statusText = status;
			refreshStatus(-1);
			return 1;
		}
		if (createBackups) {
			deleteFile(name);
			renameFile(name, backup);
		}
	}
	statusText = status;
	refreshStatus(-1);
	showFatal(message, 0);
	return 0;
}

/* makes PATH the current directory, and its drive the current one; a drive alone only that. Returns 0 when done, 1 when PATH is empty,
   2 when there is no such drive or directory */
int setDirectory(register char *path)
{
	while (*path == ' ') path++;
	if (*path == 0) return 1;
	if (!(splitName(path) & (HAS_EXTENSION | HAS_NAME | HAS_DIRECTORY))) return selectDrive(*path) ? 2 : 0;
	if (selectDirectory(path) == 0) {
		if (*path && path[1] == ':') selectDrive(*path);
	} else return 2;
	return 0;
}

/* the file NAME into EDITED_WINDOW in place of its text. Returns 1; or 0: the directory is not valid, the user keeps the old text, NAME
   is empty or the file cannot be read */
int loadNewFile(REGISTER_20 char *name)
{
	int parts;
#ifdef TC101
	register int active;
#else
	int active;
#endif
	char path[PATH_SIZE];
	register int loaded;

	copyText(path, name);
	parts = completeName(path, 0, 0, 0);
	if (!(parts & IS_COMPLETE)) {
		showFatal(invalidDirectory, 0);
		return 0;
	}
	if ((loaded = replaceText(name)) <= 0) return 0;
	if (loaded == 0) {		/* never: the line above should have < 0. An empty NAME was to become NONAME00 here */
		currentDirectory(0, path);
		newNoName(path + STRING_LENGTH(path));
		loaded = 1;
	} else STRING_COPY(path, name);
	endTracking(EDITED_WINDOW);
	active = barActive;		/* no effect: nothing is called in between */
	barActive = 0;
	barActive = active;
	return loaded;
}

/* the same, and shows it: in the top editor window, or in a new window when none is open */
int openFileInTopWindow(char *name)
{
	unsigned page;

	if (!loadNewFile(name)) return 0;
	if (kindIsOpen(EDITOR_WINDOW)) putWindowOnTop(topOfKind(EDITOR_WINDOW));
	else {
		page = makeNewWindow(EDITOR_WINDOW);
		EDITOR_RECORD(EDITED_WINDOW)->page = page;
		showPage(1);
	}
	writeEditorTitle(EDITED_WINDOW, editorColours[ACTIVE_TITLE]);
	updateScreen(EDITED_WINDOW);
	return 1;
}

/* a name of newNoName(), without its ending */
static int isNoName(register char *name)
{
	register int i;

	for (i = 0; name[i] == "NONAME00"[i] && i < 8; i++);
	if (i == 8 || name[i] >= '0' && name[i] <= '9' && (namesUsed + 9) / 10 >= 7 - i) return 1;
	return 0;
}

/* saves the text of WINDOW under its name; for a NONAME file with the usual ending the user gives a name first. Returns 1 when it is
   saved, else DONE */
int saveEditor(windowHandle window)
{
	char path[PATH_SIZE];
	register int result = DONE;

	splitName(whichFile(window));
	copyText(path, whichFile(window));
	if (isNoName(pathName) && compareTexts(pathSuffix, dottedExtension) == 0) {
		if (runFileDialog(path, path, dottedExtension, &saveFileDialog) == -1) return result;
		if (fileExists(path) && !mayOverwrite(path)) return result;
		fullPath(path, path);
#ifdef TC101
	}
#else
	} else if (!mayOverwriteChanged(path)) return result;
#endif
	if (saveUnder(window, path)) {
		if (trackedLines) refreshMovedLines();
		if (compareTexts(whichFile(window), path)) {
			nameEditor(window, path);
			SET_KNOWN_FILE_TIME(path, FILE_TIME(path));
			writeEditorTitle(window, editorColours[ACTIVE_TITLE]);
		}
		return 1;
	}
	return result;
}

/* opens the file NAME, with NEWWINDOW in a window of its own; but a NONAME file without a line gives its window to the new file.
   Returns 1 when it is open, else DONE */
int openEditor(char *name, register int newWindow)
{
	windowHandle old;
	unsigned page;
	register int result = DONE;

	if (newWindow) {
		if (atMostEditors()) return DONE;
		splitName(whichFile(EDITED_WINDOW));
		if (!(restoring | 0) /* match: as an int */ && isNoName(pathName) && CallEditor(EDITED_WINDOW, ED_COUNT_LINES_COMMAND) == 0) newWindow = 0;
		else {
			old = EDITED_WINDOW;
			makeEditorRecord(&EDITED_WINDOW);
		}
	}
	if (loadNewFile(name) != 1) {
		result = DONE;
		if (newWindow) {
			dropTextWindow(EDITED_WINDOW);
			EDITED_WINDOW = old;
		}
	} else {
		result = 1;
		if (newWindow) {
			makeInactive(activeWindow);
			page = putOnScreen(addWindow(EDITOR_WINDOW));
			EDITOR_RECORD(EDITED_WINDOW)->page = page;
			showLastWindow();
		} else writeEditorTitle(EDITED_WINDOW, editorColours[ACTIVE_TITLE]);
	}
	return result;
}

#define NAME_FIELD	((inputField far *)farAddress(&nameField))

/* offers the last pattern that the user has typed, or that of the usual ending.  When there are former inputs and none is a
   pattern, the loop ends with 0 and the oldest name stays in PATH; the usual ending comes only when there are none */
int askOpening(void)
{
	int result = DONE;
#ifdef BC30
	int hasPlace;
#endif
	char path[PATH_SIZE];
	register int count = -1;
	register int answer;

	if (NAME_FIELD->historyTexts) {
		count = blockSize(NAME_FIELD->historyStarts) / sizeof(int);
		while (count) {
			fetchHistoryItem(path, &nameField, --count);
			if (findAnyOf(path, "?*")) break;
		}
	}
	if (count < 0) formatInto(path, "*%s", (char far *)dottedExtension);
#ifdef BC30
	hasPlace = splitName(path) & (HAS_DIRECTORY | HAS_DRIVE) ? 1 : 0;
	splitName(openDirectory);
	if (hasPlace) pathDrive[0] = pathDirectory[0] = 0;
	joinInto(openDirectory, pathDrive, pathDirectory, "*", dottedExtension);
#else
#define openDirectory	dottedExtension
#endif
	if ((answer = runFileDialog(path, path, openDirectory, &openFileDialog)) != -1) {
		capitals(path);
#ifdef BC30
		splitName(path);
		pathName[0] = pathSuffix[0] = 0;
		joinName(openDirectory);
#endif
		if (EDITED_WINDOW == 0) answer = FILE_OPEN_NEW;
		return openEditor(path, answer == FILE_OPEN_NEW);
	}
	return result;
}

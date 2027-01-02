/* target: ovr150 */
/* opts: -mm -p -Y -O -Z -d -y */
/* in 3.0: 25 at 0000 */
/* FILEBOX.C: the dialogs that ask for a file (runFileDialog) and for a directory (askDirectory): what they list, and
   what their fields and buttons do. The records of the dialogs are in FILEDLG.C.

   The list of files (CK_FILES) stands in several columns: first the files that match the filter, then the directories,
   both in the order of their names. This file draws it and runs it. The tree in the other dialog is an ordinary list box
   for which this file writes the lines: "Drives", the root, each directory on the way to the current one, and then the
   directories in it. After Enter on "Drives" the letters of the drives stand there instead.

   Both lists are read by one function, readLists(), into two blocks of the heap with a struct foundFile for each line. */
#include <dos.h>
#include "RTL.H"
#include "IDEMAIN.H"
#include "HANDLES.H"
#include "HEAPPOOL.H"
#include "FILENAME.H"
#include "FILES.H"
#include "SORT.H"
#include "SCREEN.H"
#include "VIDEO.H"
#include "KEYS.H"
#include "MOUSE.H"
#include "CATCH.H"
#include "ENABLE.H"
#include "IDEWIN.H"
#include "MENUCMDS.H"
#include "MENUS.H"
#include "IDETEXT.H"
#include "DIALOG.H"
#include "DIALOGS.H"
#include "DLGFUNCS.H"
#include "NOTICE.H"
#include "FILEBOX.H"
#include "EDBUFFER.H"
#include "COMPILER.H"
#include "VERSION.H"

/* what DOS tells about a file. This is the end of the record that it fills, from offset 15h on */
struct foundFile {
	unsigned char attributes;
	unsigned second : 5, minute : 6, hour : 5;	/* the second is halved */
	unsigned day : 5, month : 4, year : 7;		/* from 1980 on */
	unsigned long size;
	char name[13];
};
struct searchRecord {
	char reserved[21];		/* DOS's own */
	struct foundFile found;
};
#define DIRECTORY	0x10		/* attributes */
#define WHOLE_NAME	(HAS_DRIVE | HAS_DIRECTORY | HAS_NAME | HAS_EXTENSION)

#define TITLE_SIZE	14		/* "FILENAME.EXT" */
#define NAME_LETTERS	8
#define EXTENSION_LETTERS 4		/* with the dot */
#define LARGEST_SIZE	99999999	/* that has room in the dialog */

/* the list of files: a column is as wide as a name with a blank, a slash and an arrow; a line stands between two columns */
#define COLUMN_WIDTH	15
#define COLUMN_STEP	(COLUMN_WIDTH + 1)
#define MOST_ROWS	26

/* the record of a control or a list, wherever it is */
#define PANE(list)	RECORD(listPane, list)

#define DC_FRAME	0x09		/* dialogColours: lines inside a list */
#define TYPED		(-1)		/* keyOf(): a character */

#ifdef BC30
#define TEXT_AREA	far		/* 3.0 has the texts of this file in a data segment of their own */
#define DRIVE_NAME_SIZE	3
#define TYPED_DIRECTORY_SIZE 79
#else
#define TEXT_AREA
#define DRIVE_NAME_SIZE	DRIVE_SIZE
#define TYPED_DIRECTORY_SIZE PATH_SIZE
#endif

int compareFiles(void far *a, void far *b);
static void near goToChosen(void);

static char TEXT_AREA driveLetters[28] = "ABCDEFGHIJKLMNOPQRSTUVWXYZ";	/* listDrives() leaves only those that exist */
static int (far *fileOrder)(void far *a, void far *b) = compareFiles;
static char TEXT_AREA dateFormat[] = " %s %u,%u";
static int wasInvalid = 0;		/* takePathName() has just put the old directory back */

/* ---- the dialog that is open */
static char *resultPath;		/* where the caller wants the name */
static char TEXT_AREA enteredName[PATH_SIZE];	/* the text of the input field */
static inputField far *inputWithFileName;	/* the input field */
static listBox far *fileList;		/* the list of files, or 0 */
static listBox far *dirList;		/* the tree, or 0 */
static int inChdir;			/* it is the dialog for a directory */
static char *dirBefore;			/* there: where the button Revert goes back to */
static int usedLast;			/* which control had the keys last */
#define FILES_USED	1
#define TREE_USED	2
#define NAME_USED	3
static int nameWrong;			/* the user has typed a directory that does not exist */

/* ---- the name that was typed last, taken apart. What a new one leaves out comes from here */
static char TEXT_AREA askedDriveName[DRIVE_NAME_SIZE];
static char TEXT_AREA isDir[TYPED_DIRECTORY_SIZE];
static char TEXT_AREA givenNamePattern[NAME_SIZE];
static char TEXT_AREA endingPattern[EXTENSION_SIZE];
static int typedBits;			/* HAS_ */
static char TEXT_AREA standardName[NAME_SIZE];	/* when the user types only a directory */
static char TEXT_AREA standardExt[EXTENSION_SIZE];
static char TEXT_AREA shownDir[PATH_SIZE];	/* drive and directory, with a slash at the end */
static char TEXT_AREA lastPath[PATH_SIZE];	/* what the lists were read with */

/* ---- the lists */
static unsigned fileRecords;		/* handle: the files, and behind them the directories */
static int filesFound;			/* both */
static int directoriesAt;		/* number of the first directory */
static unsigned listedDirs;		/* handle: the lines of the tree */
static int numberInTree;
static int directoryLineNumber;		/* how many lines lead to the current directory: its own is the last of them */
static int drivesShown;			/* the tree shows the drives; meanwhile */
#ifndef TC101
static int keptTreeLine;		/* this keeps directoryLineNumber */
#endif

/* ---- the window of the list of files */
static int currentEntry;		/* the file that the bar is on */
static int topFileShown;		/* the first one that shows */
static int oldTop;
static int rowsInWindow;
static int numberShown;		/* as many have room */

/* ---- the user types the beginning of a name in the list */
static char TEXT_AREA soughtName[TITLE_SIZE];	/* it, filled up with question marks */
static int letterCount;
static int searchingGoesOn;		/* the last key was part of it */

static struct foundFile far * near fileAt(int number)
{
	return (struct foundFile far *)handleAddress(fileRecords) + number;
}

static struct foundFile far * near directoryAt(int number)
{
	return (struct foundFile far *)handleAddress(listedDirs) + number;
}

#ifdef BC30
/* by DOS: makes DRIVE the current one, from 0 on; returns the number of drives */
static int near useDrive(char drive)
{
	_DL = drive;
	_AH = 0x0E;
	DOS_CALL();
	_AH = 0;
	return _AX;
}

static int near driveInUse(void)
{
	_AH = 0x19;
	DOS_CALL();
	_AH = 0;
	return _AX;
}

/* makes the list of the drives, with the bar on the current one; returns their number. A drive is there when DOS can
   make it the current one */
static int near listDrives(void)
{
	unsigned drive;
	int before;
	char letter[2];

	letter[1] = driveLetters[0] = 0;
	before = driveInUse();
	for (drive = 0; drive <= 25; drive++) {
		useDrive(drive);
		if (driveInUse() == drive) {
			letter[0] = drive + 'A';
			joinText(driveLetters, letter);
			if (*shownDir == letter[0]) directoryLineNumber = PANE(dirList)->current = textLength(driveLetters) + 1;
		}
	}
	useDrive(before);
	return textLength(driveLetters);
}
#else
/* makes the list of the drives, with the bar on the current one; returns their number. A and B are always in it */
static int near listDrives(void)
{
	int drive;
	char letter[2];

	letter[1] = driveLetters[2] = 0;
	for (drive = 3; drive <= 26; drive++) {
		_AH = 0x36;		/* the room on the drive: FFFFh when there is none */
		_DL = drive;
		DOS_CALL();
		if (_AX != 0xFFFF) {
			letter[0] = drive + 'A' - 1;
			joinText(driveLetters, letter);
			if (letter[0] == *shownDir) directoryLineNumber = PANE(dirList)->current = textLength(driveLetters) + 1;
		}
	}
	return textLength(driveLetters);
}
#endif

/* the function of the tree: draws a line, which is indented as deep as the directory lies. Which button Enter presses
   depends on whether the tree has the keys. Gives nothing back, though the record of the list wants an int.
   The text has room for 80 characters, but the loop puts the 0 behind them.
   bug (read, not run): that is one byte after the end of the array */
void listTreeLine(void far *list, int line, int event)
{
	int i;
	int last;			/* the line of the current directory, from 0 on */
	int count;
	register char *to;
	char far *branch;
	int how;
	char text[PATH_SIZE];

	for (to = text, i = PATH_SIZE; i != 0; i--) *to++ = ' ';
	*to = 0;
	count = PANE(list)->count;
	to = text + 1;
	if (drivesShown) last = 0;
	else last = directoryLineNumber - 1;
	if (--line == 0) *to = 0;
	else {
		if (last + 1 >= line) {
			branch = lastBranch;
			to += (line - 1) * 2;
		} else {
			branch = lastBranchShort;
			to += last * 2 + 1;
		}
		STRING_COPY(to, OVR_ENSURE_IMAGE_LOADED(branch));
		if (count - 1 > line) {		/* another line follows: the branch goes on */
			if (line <= last) to[2] = 0xC2;
			else if (last + 1 == line) to[1] = 0xC2;
			else *to = 0xC3;
		}
	}
	if (drivesShown) {
#ifdef BC30
		char letter[2];

		if (line) {
#else
		if (line) {
			char letter[2];

#endif
			letter[1] = 0;
			letter[0] = driveLetters[line - 1];
			joinText(text, letter);
		} else STRING_APPEND(text, drivesText);
	} else STRING_APPEND(text, directoryAt(line)->name);
	how = event;
	if (++line == directoryLineNumber) {
		if (!(how & (CD_ACTIVE | CD_DISABLED))) how = how & ~CD_KIND | CD_SECOND;
	} else if (how & CD_SECOND) how = how & ~CD_KIND | CD_NORMAL;
	displayListText(list, text, line, how);
	if ((event & (CD_BEGIN | CD_ACTIVE)) == (CD_BEGIN | CD_ACTIVE)) {
		int page;

		usedLast = TREE_USED;
		page = currentPage();
		usePage(OF(RECORD(dialog, theDialog)->record, page));
		setButtonForEnter(&changeDirChdir);
		usePage(page);
	} else if ((event & (CD_END | CD_SECOND)) == (CD_END | CD_SECOND)) {
		int page;

		page = currentPage();
		usePage(OF(RECORD(dialog, theDialog)->record, page));
		setButtonForEnter(&changeDirOk);
		usePage(page);
	}
}

static void near freeLists(void)
{
	if (fileRecords) {
		freeHandle(fileRecords);
		fileRecords = 0;
	}
	if (listedDirs) {
		freeHandle(listedDirs);
		listedDirs = 0;
	}
}

static void near beginLists(void)
{
	freeLists();
	fileRecords = allocHandle(0);
	listedDirs = allocHandle(0);
}

/* the order for sortRecords(): files before directories, and names that begin with a dot at the end */
int compareFiles(void far *a, void far *b)
{
	struct foundFile far *first;
	char far *firstName;
	char far *secondName;
	unsigned char c, d;
	int difference;

	first = farAddress(a);
	if ((difference = (first->attributes & DIRECTORY) - (((struct foundFile far *)b)->attributes & DIRECTORY)) != 0) return difference;
	firstName = first->name;
	secondName = ((struct foundFile far *)b)->name;
	if (*firstName == '.') return 1;
	if (*secondName == '.') return -1;
	while (c = *firstName++, (d = *secondName++) != 0 && c == d);
	return c - d;
}

/* ---- names and patterns
   Two parts of names, the eight characters or the extension, both filled up with blanks. 0 when NAME matches */
static int near comparePart(register char *name, register char *pattern)
{
	int difference;

	while (*name && *pattern) {
		if (*pattern == '?') {
			if (*name == ' ') break;
			name++;
			pattern++;
		} else {
			if ((difference = *name - *pattern) != 0) return difference;
			name++;
			pattern++;
		}
	}
	return 0;
}

/* takes the name in PATH apart into eight and four characters, with question marks for a star. Returns 1 when it had
   an extension */
static int near fillParts(char *path, register char *name, register char *extension)
{
	int left;
	int hasExtension;
	char fill;

	if (!(hasExtension = splitPath(path, 0, 0, name, extension) & HAS_EXTENSION ? 1 : 0)) copyText(extension, ".");
	for (left = NAME_LETTERS; *name && *name != '*'; left--) name++;
	fill = *name ? '?' : ' ';
	while (left--) *name++ = fill;
	*name = 0;
	for (left = EXTENSION_LETTERS; *extension && *extension != '*'; left--) extension++;
	fill = *extension ? '?' : ' ';
	while (left--) *extension++ = fill;
	*extension = 0;
	return hasExtension;
}

/* 0 when NAME matches PATTERN, else which one comes first. The extension of a pattern that has none counts only when
   STRICT is set. A name without an extension gets a dot at its end.
   match: the result of comparePart() stays in _AX; through a variable it is copied */
static int near compareWithPattern(REGISTER_20 char *name, char *pattern, int strict)
{
	char nameLetters[NAME_LETTERS + 1], extension[EXTENSION_SIZE];
	char patternLetters[NAME_LETTERS + 1], patternExtension[EXTENSION_SIZE];
	int hasExtension;

	if (!fillParts(name, nameLetters, extension)) joinText(name, ".");
	hasExtension = fillParts(pattern, patternLetters, patternExtension);
	if ((_AX = comparePart(nameLetters, patternLetters)) != 0) return _AX;
	if (strict || hasExtension) return comparePart(extension, patternExtension);
	return 0;
}

/* 0 when the filter lets the file through */
static int near compareWithFilter(char *name)
{
	char pattern[TITLE_SIZE];

	joinInto(pattern, 0, 0, givenNamePattern, endingPattern);
	return compareWithPattern(name, pattern, 1);
}

/* the number of the first file that begins with TYPED, or -1. Small letters look for a directory */
static int near findTyped(char *typed)
{
	int end;
	int difference;
	char pattern[20];
	char name[TITLE_SIZE];
	register int i;

	copyText(pattern, typed);
	capitals(pattern);
	if (IS_LOWER(*typed)) {
		i = directoriesAt;
		end = filesFound;
	} else {
		i = 0;
		end = directoriesAt;
	}
	if (*typed == '.') return filesFound - 1;	/* ".." is the last one */
	for (; i < end; i++) {
		STRING_COPY(name, fileAt(i)->name);
		difference = compareWithPattern(name, pattern, 0);
		if (difference == 0) return i;
		if (difference > 0) return -1;
	}
	return -1;
}

/* ---- the parts of the name. PARTS is a sum of HAS_
   From FILENAME.C's pathDrive to pathSuffix */
static void near keepParts(register int parts)
{
#ifdef BC30
	if (parts & HAS_DRIVE) {
		if (!*pathDrive) *pathDrive = currentDrive() + 'A';	/* bug (read, not run): it is a letter already */
		copyText(askedDriveName, pathDrive);
	}
	if (parts & HAS_DIRECTORY) {
		if (!*pathDirectory) {
			char current[PATH_SIZE];

			currentDirectory(*askedDriveName, current);
			splitPath(current, 0, pathDirectory, 0, 0);
		}
		copyText(isDir, pathDirectory);
	}
#else
	if (parts & HAS_DRIVE) copyText(askedDriveName, pathDrive);
	if (parts & HAS_DIRECTORY) copyText(isDir, pathDirectory);
#endif
	if (parts & HAS_NAME) copyText(givenNamePattern, pathName);
	if (parts & HAS_EXTENSION) copyText(endingPattern, pathSuffix);
}

/* and back */
static void near giveParts(register int parts)
{
	if ((parts & HAS_DRIVE) && *askedDriveName) copyText(pathDrive, askedDriveName);
	if ((parts & HAS_DIRECTORY) && *isDir) copyText(pathDirectory, isDir);
	if ((parts & HAS_NAME) && *givenNamePattern) copyText(pathName, givenNamePattern);
	if ((parts & HAS_EXTENSION) && *endingPattern) copyText(pathSuffix, endingPattern);
}

static void near joinParts(register char *to, register int parts)
{
	*to = 0;
	if ((parts & HAS_DRIVE) && *askedDriveName) joinText(to, askedDriveName);
	if ((parts & HAS_DIRECTORY) && *isDir) joinText(to, isDir);
	if ((parts & HAS_NAME) && *givenNamePattern) joinText(to, givenNamePattern);
	if ((parts & HAS_EXTENSION) && *endingPattern) joinText(to, endingPattern);
}

/* ---- reading the lists */
static void near emptyLists(void)
{
	listPane far *tree;
	listPane far *files;

	numberInTree = filesFound = topFileShown = currentEntry = 0;
	if (dirList) {
		tree = farAddress(dirList);
		tree->top = tree->current = tree->shift = 0;
	}
	if (fileList) {
		files = farAddress(fileList);
		files->top = files->current = files->shift = 0;
	}
}

/* reads the chosen directory; stops when there is no memory */
static void near readDirectory(void)
{
	struct foundFile far *entry;
	char next;
	register char *name;
	void far *oldDta;
	char pattern[PATH_SIZE];
	struct searchRecord dta;
	register int directories;

	joinInto(pattern, askedDriveName, isDir, "*", ".*");
	GET_DTA(&oldDta);
	SET_DTA(&dta);
	directories = next = 0;
	name = dta.found.name;
	if (!CATCH_ERROR()) {
#ifdef BC30
		if (isDir[1]) {			/* all but the root have "..", whether DOS finds it or not */
			dta.found.attributes = DIRECTORY;
			copyText(dta.found.name, "..");
			if (resizeHandle(fileRecords, (filesFound + 1) * sizeof(struct foundFile))) goto done;
			RTL_MEMMOVE(fileAt(filesFound++), &dta.found, sizeof(struct foundFile));
			directories++;
		}
#endif
		while (FIND_FILE(pattern, next, DIRECTORY) == 0) {
			next = 1;
			if (dta.found.attributes & DIRECTORY) {
#ifdef BC30
				if (*name == '.') continue;
#else
				if (*name == '.' && name[1] != '.') continue;
#endif
				if (resizeHandle(fileRecords, (filesFound + 1) * sizeof(struct foundFile))) break;
				RTL_MEMMOVE(fileAt(filesFound++), &dta.found, sizeof(struct foundFile));
				directories++;
#ifndef BC30
				if (*name == '.') continue;
#endif
				if (resizeHandle(listedDirs, (numberInTree + 1) * sizeof(struct foundFile))) break;
				entry = directoryAt(numberInTree++);
				RTL_MEMMOVE(entry, &dta.found, sizeof(struct foundFile));
			} else if (compareWithFilter(name) == 0) {
				if (resizeHandle(fileRecords, (filesFound + 1) * sizeof(struct foundFile))) break;
				RTL_MEMMOVE(fileAt(filesFound++), &dta.found, sizeof(struct foundFile));
			}
		}
	}
#ifdef BC30
done:
#endif
	directoriesAt = filesFound - directories;
	SET_DTA(oldDta);
	catchDepth--;
}

/* fills both lists for the parts that keepParts() has. When they are the same as before it does nothing, except for the
   drives A and B, where the disk can be another one. Returns filesFound */
static int near readLists(void)
{
	register char *end;
	register char *part;
	struct foundFile far *entry;
	caption far *title;
	listPane far *tree;
	char path[PATH_SIZE];

	if (!(typedBits & IS_COMPLETE)) {
		showFatal(invalidDirectory, 0L);
		selectThisControl(inputWithFileName);
	} else {
		if (!CATCH_ERROR()) {
			joinParts(path, WHOLE_NAME);
			if (compareTexts(path, lastPath) != 0 || *lastPath < 'C') {
				copyText(lastPath, path);
				emptyLists();
				numberInTree++;
				beginLists();
				title = farAddress(&pathTitle);
				STRING_COPY((char far *)farAddress(title->text) + 1, path);
				copyText(path, shownDir);
				if (resizeHandle(listedDirs, sizeof(struct foundFile))) goto done;
				entry = directoryAt(0);
				STRING_COPY(entry->name, drivesText);
				part = path;
				do {		/* a line for each directory in the path */
					if ((end = findCharacter(part, slash)) == 0) break;
					*end = 0;
					if (resizeHandle(listedDirs, (numberInTree + 1) * sizeof(struct foundFile))) goto done;
					entry = directoryAt(numberInTree);
					STRING_COPY(entry->name, part);
					if (numberInTree++ == 1) STRING_APPEND(entry->name, &slash);
					part = end + 1;
				} while (end);
				directoryLineNumber = numberInTree;
				if (!SET_JUMP(&catches[catchDepth])) readDirectory();
				if (dirList) {
					tree = farAddress(dirList);
					tree->current = directoryLineNumber;
					tree->count = numberInTree;
				}
				if (fileList) PANE(fileList)->count = filesFound;
				if (filesFound > 0)
					sortRecords(filesFound, ADDRESS(fileRecords, 0), sizeof(struct foundFile), fileOrder);
			}
		}
done:
		catchDepth--;
	}
	return filesFound;
}

/* ---- drawing the list of files */

/* keeps the bar on a file, and the column that it is in on the screen */
static void near keepInRange(void)
{
	if (currentEntry < 0) currentEntry = 0;
	else if (filesFound && currentEntry >= filesFound) currentEntry = filesFound - 1;
	if (currentEntry < topFileShown) topFileShown = currentEntry / rowsInWindow * rowsInWindow;
	else while (topFileShown + numberShown - 1 < currentEntry) topFileShown += rowsInWindow;
	if (topFileShown < 0) topFileShown = 0;
}

/* as " 9:05pm" */
static void near writeTime(char far *to, unsigned hour, unsigned minute)
{
	char half[10];

	STRING_COPY(half, OVR_ENSURE_IMAGE_LOADED(amText));
	if (hour >= 12) {
		*half = 'p';
		hour -= hour == 12 ? 0 : 12;
	} else if (hour == 0) hour = 12;
	formatInto(farAddress(to), "%2u:%02u%s", hour, minute, (char far *)half);
}

/* as " Jan 24,1990", without the blank before a day of two digits */
static void near writeDate(char far *to, unsigned month, unsigned day, unsigned year)
{
	char name[20];

	while (month > 12) month--;
	STRING_COPY(name, OVR_ENSURE_IMAGE_LOADED(monthNames[month - 1]));
	formatInto(farAddress(to), dateFormat + (day > 9 ? 1 : 0), (char far *)name, day, year + 1980);
}

/* the path of the file that the bar is on; nothing when there is none */
void copyFileName(char *to)
{
	if (filesFound && currentEntry < filesFound) STRING_APPEND(STRING_COPY(to, shownDir), fileAt(currentEntry)->name);
}

/* draws one file. EVENT, here and below: CD_ */
static void near drawFile(int number, int event)
{
	register char *to;
	int i;
	int left, right, row;
	int isDirectory;
	char far *name;
	char colour;
	char cells[COLUMN_WIDTH * 2];	/* character and colour in turn */

	if (filesFound == 0) event = CD_DISABLED;
	switch (event & CD_KIND) {
	case CD_ACTIVE:
		colour = dialogColours[DC_LIST_ACTIVE];
		break;
	case CD_NORMAL:
		colour = dialogColours[DC_LIST];
		break;
	case CD_SECOND:
		colour = dialogColours[DC_LIST_SECOND];
		break;
	case CD_DISABLED:
		colour = dialogColours[DC_LIST_GREY];
		break;
	}
	for (to = cells, i = 0; i < COLUMN_WIDTH; i++, to += 2) {
		*to = ' ';
		to[1] = colour;
	}
	isDirectory = 0;
	if (filesFound && number < filesFound) {
		isDirectory = fileAt(number)->attributes & DIRECTORY;
		name = fileAt(number)->name;
	} else if (number == 0) name = OVR_ENSURE_IMAGE_LOADED(noFiles);
	else name = emptyText;
	for (to = cells + 2; *name; name++) {
		*to = *name;
		to += 2;
	}
	if (isDirectory) *to = slash;
	left = (number - topFileShown) / rowsInWindow * COLUMN_WIDTH + 1;
	left += left / COLUMN_STEP;		/* the lines between the columns */
	right = left + COLUMN_WIDTH - 1;
	row = (number - topFileShown) % rowsInWindow + 1;
	writeCells(left, row, right, row, cells, 0);
	if (ideScreen.colours != 1) {		/* without colours arrows show where the bar is */
		switch (event & CD_KIND) {
		case CD_ACTIVE:
			writeInColour(left, row, "\xAF", dialogColours[DC_LIST]);
			writeInColour(right, row, "\xAE", dialogColours[DC_LIST]);
			break;
		case CD_SECOND:
			writeInColour(left, row, "\x1A", colour);
			writeInColour(right, row, "\x1B", colour);
			break;
		}
	}
	if (event & (CD_ACTIVE | CD_SECOND)) {
		if (event & CD_ACTIVE) {
			moveCursor(left + letterCount + 1, row);
			setCursor(cursorShape(CURSOR_LINE));
		} else setCursor(cursorShape(CURSOR_HIDDEN));
	}
}

/* draws one file, and below the list what is known about it */
static void near showFile(void far *list, int number, int event)
{
	struct foundFile far *entry;
	unsigned long size;
	char text[20];

	if (filesFound) {
		drawFile(number, event);
		event = CD_NORMAL;
		STRING_COPY(text, fileAt(number)->name);
		STRING_COPY((char far *)farAddress(RECORD(caption, &filenameExtTitle)->text) + 1, text);
		writeDate(RECORD(caption, &fileDateTitle)->text, (entry = fileAt(number))->month, entry->day, entry->year);
		writeTime(RECORD(caption, &fileTimeTitle)->text, (entry = fileAt(number))->hour, entry->minute);
		if (number < directoriesAt) {
			size = fileAt(number)->size;
			while (size > LARGEST_SIZE) size--;
			formatInto(text, "%9lu", size);
		} else copyText(text, directoryText);
		STRING_COPY(farAddress(RECORD(caption, &fileSizeTitle)->text), text);
	} else {
		*text = 0;
		event = CD_DISABLED;
		STRING_COPY((char far *)farAddress(RECORD(caption, &filenameExtTitle)->text) + 1, text);
		STRING_COPY(farAddress(RECORD(caption, &fileTimeTitle)->text), text);
		STRING_COPY(farAddress(RECORD(caption, &fileDateTitle)->text), text);
		STRING_COPY(farAddress(RECORD(caption, &fileSizeTitle)->text), text);
	}
	usePage(OF(RECORD(dialog, theDialog)->record, page));
	putInformationLine(&pathTitle, event);
	putInformationLine(&filenameExtTitle, event);
	putInformationLine(&fileTimeTitle, event);
	putInformationLine(&fileDateTitle, event);
	putInformationLine(&fileSizeTitle, event);
	usePage(OF(PANE(list)->record, page));
}

static void near drawAllFiles(void far *list, int event)
{
	char *to;
	int width;
	int bottom;
	int how;
	char line[MOST_ROWS];
	register int number;

	for (to = line, number = rowsInWindow; number; number--) *to++ = '\xB3';	/* the line between the two columns */
	drawFrameText(COLUMN_STEP, 1, COLUMN_STEP, rowsInWindow, line, dialogColours[DC_FRAME]);
	bottom = PANE(list)->window.height + 1;
	width = PANE(list)->window.width;
	for (number = topFileShown; topFileShown + numberShown > number; number++) {
		how = event;
		if (event == CD_ACTIVE) how = number == currentEntry ? CD_ACTIVE : CD_NORMAL;
		else if (event == CD_NORMAL) how = number == currentEntry ? CD_SECOND : CD_NORMAL;
		drawFile(number, how);
	}
	showFile(list, currentEntry, event);
	if (filesFound && PANE(list)->window.flags & HAS_ACROSS_BAR) {
		drawLowerScrollBar(activeWindow);
		changeAcrossSlider(activeWindow, partAt(0, filesFound / rowsInWindow, currentEntry / rowsInWindow));
		drawFrameText(1, bottom, 1, bottom, " ", dialogColours[DC_FRAME]);
		drawFrameText(width, bottom, width, bottom, " ", dialogColours[DC_FRAME]);
	}
}

static void near openFileList(void far *list, register int event)
{
	listPane far *pane;
	char borderColour, colour;

	pane = farAddress(list);
	rowsInWindow = pane->window.height;
	numberShown = pane->window.width / COLUMN_WIDTH * rowsInWindow;
	topFileShown = pane->top;
	currentEntry = pane->current;
	keepInRange();
	borderColour = dialogColours[DC_BORDER];
	colour = dialogColours[DC_INPUT];
	openWindowForList(list, borderColour, colour, event);
	displayTitle(PANE(list)->title, event);
	drawAllFiles(list, event & CD_DISABLED ? event : event & ~CD_KIND | CD_LEFT & ~CD_END | CD_BEGIN);
}

/* the functions of CK_FILES: draw it, */
void putFileRows(void far *list, int event)
{
	openFileList(list, event);
	showFile(list, currentEntry, CD_SECOND);
	endListPane(list, 0);
}

/* ---- moving the bar */
static void near toFirstFile(void)
{
	topFileShown = currentEntry = 0;
}

static void near toLastFile(void)
{
	register int rest;

	rest = filesFound % numberShown;
	if (filesFound > 0) {
		currentEntry = filesFound - 1;
		topFileShown = filesFound - (rest ? (rest > rowsInWindow ? rest : rest + rowsInWindow) : filesFound);
	}
}

static void near toLeftColumn(void)
{
	if (currentEntry - rowsInWindow >= 0) {
		currentEntry -= rowsInWindow;
		if (currentEntry < topFileShown) topFileShown -= rowsInWindow;
	}
}

/* the same for the mouse, when it leaves the list */
static void near dragLeft(void)
{
	if (currentEntry - rowsInWindow >= 0) {
		currentEntry -= rowsInWindow;
		if (currentEntry < topFileShown) topFileShown -= rowsInWindow;
	}
}

static void near toSlider(void)
{
	currentEntry = sliderAt(1, filesFound, lastKey->at);
}

static void near toRightColumn(void)
{
	if (currentEntry + rowsInWindow < filesFound) {
		if ((currentEntry += rowsInWindow) >= topFileShown + numberShown) topFileShown += rowsInWindow;
	} else if (currentEntry + 1 < filesFound) toLastFile();
}

static void near dragRight(void)
{
	if (currentEntry + rowsInWindow < filesFound) {
		if ((currentEntry += rowsInWindow) >= topFileShown + numberShown) topFileShown += rowsInWindow;
	}
}

static void near toPageBefore(void)
{
	if ((currentEntry -= numberShown) > 0) topFileShown -= numberShown;
	else toFirstFile();
}

static void near toNextPage(void)
{
	if (filesFound) {
		currentEntry += numberShown;
		if (currentEntry < filesFound) topFileShown += numberShown;
		else toLastFile();
	}
}

/* adds a character to the text that is searched, or takes the last one away. Gives the number of the file that begins
   with it; a character for which there is none is taken away again */
static int near searchFile(int meaning, int key)
{
	register char *end;
	int found;
	register int left;

	searchingGoesOn++;
	switch (meaning) {
	case TYPED:
		if (letterCount < TITLE_SIZE - 2) {
			if (letterCount == 2 && *soughtName == '.') return currentEntry;
			if (key == '.' && letterCount < NAME_LETTERS + 1) copyText(soughtName + letterCount++, ".???");
			else {
				soughtName[letterCount] = key;
				letterCount++;
			}
			if ((found = findTyped(soughtName)) >= 0) return found;
		} else return currentEntry;
		/* fall through */
	case BACKSPACE:
		if (letterCount) {
			if (*(end = soughtName + --letterCount) == '.') {
				left = NAME_LETTERS - (end - soughtName);
				while (left--) *end++ = '?';
				copyText(end, ".???");
			} else *end = '?';
		} else return currentEntry;
		break;
	default:
		copyText(soughtName, anyFileName);
		letterCount = 0;
		return -1;
	}
	return findTyped(soughtName);
}

/* the button of the mouse is down: the bar follows it until it goes up. Returns the file that had the bar before, or -1
   when the mouse was not on another one */
static int near barFollowsMouse(void far *list)
{
	struct page far *at;
	unsigned place;
	unsigned column;
	unsigned leftEdge, rightEdge;
	int moved;
	int before;
	int meaning;
	register int wait;
	register int number;

	watchMoves(1);
	before = -1;
	at = pageRecord();
	leftEdge = at->outerLeft + 1;
	rightEdge = leftEdge + PANE(list)->window.width;
	moved = 1;
	for (;;) {
		wait = 0;
		if (moved) {
			if (isInWindow(lastKey->at)) {
				moved = 0;
				place = placeInPage(lastKey->at);
				number = topFileShown + ROW_OF(place) + (COLUMN_OF(place) - 1) / COLUMN_STEP * rowsInWindow - 1;
				if (number >= filesFound || COLUMN_OF(place) == COLUMN_STEP) {
					number = currentEntry;
					before = -1;
				} else before = currentEntry;
				if (number != currentEntry) {
					drawFile(currentEntry, CD_NORMAL);
					currentEntry = number;
				}
			} else {
				column = COLUMN_OF(lastKey->at);
				if (column <= leftEdge) {
					dragLeft();
					wait = 200;
				} else if (column >= rightEdge) {
					dragRight();
					wait = 200;
				}
			}
			keepInRange();
			if (topFileShown != oldTop) {
				drawAllFiles(list, CD_NORMAL);
				oldTop = topFileShown;
			}
			showFile(list, currentEntry, CD_ACTIVE);
			if (wait) pause(wait);
		}
		useHelpAndHint(PANE(list)->help, PANE(list)->hint);
		if (!PEEK_KEY()) continue;
		if ((meaning = keyOf(READ_KEY())) == MOUSE_UP) {
			watchMoves(0);
			return before;
		}
		if (meaning != MOUSE_MOVED) continue;
		drawFile(currentEntry, CD_NORMAL);
		moved = 1;
	}
}

/* ... find out whether the mouse was pressed in it, */
int hitsFileRows(void far *list, unsigned column, unsigned row)
{
	return insideAnyList(list, column, row);
}

/* the keys of the list, until one leaves it; returns the meaning of that */
static int near runFileKeys(void far *list)
{
	int key;
	register int meaning;
	register int number;

	oldTop = topFileShown;
	searchingGoesOn = 0;
	for (;;) {
		if (!searchingGoesOn) {
			copyText(soughtName, anyFileName);
			letterCount = 0;
		}
		searchingGoesOn = 0;
		showFile(list, currentEntry, CD_ACTIVE);
		useHelpAndHint(PANE(list)->help, PANE(list)->hint);
		meaning = keyOf(key = nextInput());
		drawFile(currentEntry, CD_NORMAL);
		switch (meaning) {
		case MOUSE_DOWN:
		case MOUSE_TWICE:
			if (isInWindow(lastKey->at)) {
				if (barFollowsMouse(list) < 0) break;
				if (meaning != MOUSE_TWICE) break;
				meaning = ENTER;
				drawFile(currentEntry, CD_SECOND);
				list = farAddress(list);
				((listPane far *)list)->top = topFileShown;
				((listPane far *)list)->current = currentEntry;
				return meaning;
			}
			drawFile(currentEntry, CD_SECOND);
			list = farAddress(list);
			((listPane far *)list)->top = topFileShown;
			((listPane far *)list)->current = currentEntry;
			return meaning;
		case COLUMN_LEFT:
			toLeftColumn();
			break;
		case COLUMN_RIGHT:
			toRightColumn();
			break;
		case WORD_LEFT:
		case PAGE_UP:
		case PAGE_LEFT:
			toPageBefore();
			break;
		case LINE_UP:
			currentEntry--;
			break;
		case LINE_DOWN:
			currentEntry++;
			break;
		case WORD_RIGHT:
		case PAGE_DOWN:
		case PAGE_RIGHT:
			toNextPage();
			break;
		case LEFT_END:
			currentEntry = topFileShown;
			break;
		case FIRST_LINE:
			toFirstFile();
			break;
		case RIGHT_END:
			currentEntry = topFileShown + numberShown - 1;
			break;
		case LAST_LINE:
			toLastFile();
			break;
		case BACKSPACE:
			if ((number = searchFile(meaning, key)) >= 0) currentEntry = number;
			break;
		case ACROSS_BAR_DRAGGED:
			toSlider();
			break;
		case TYPED:
			if (letterKnownHere(altCharacter(key))) goto leave;
			if (!(key &= 0xFF)) break;
			if (key <= ' ') break;
			if (findCharacter(";,+<>|\"[]", key)) break;
			if (lastKey->shifts & EITHER_SHIFT) {	/* a directory */
				key = TOLOWER(key);
				if (key == '>') key = '.';
				if (key == '.') {
					if (isDir[1] == 0) break;		/* the root has no ".." */
					if (*soughtName == '?' && letterCount == 0 || *soughtName == '.' && letterCount == 1) {
						soughtName[letterCount] = key;
						letterCount++;
						currentEntry = number = filesFound - 1;
						searchingGoesOn++;
						break;
					}
				}
			} else key = RTL_TOUPPER(key);
			if ((number = searchFile(meaning, key)) >= 0) currentEntry = number;
			break;
		default:
leave:
			drawFile(currentEntry, CD_SECOND);
			list = farAddress(list);
			((listPane far *)list)->top = topFileShown;
			((listPane far *)list)->current = currentEntry;
			return meaning;
		}
		keepInRange();
		if (topFileShown == oldTop) continue;
		drawAllFiles(list, CD_NORMAL);
		oldTop = topFileShown;
	}
}

/* ... and let it have the keys. Enter puts the file's name into the input field */
int operateFileRows(void far *list)
{
	register int meaning;

	openFileList(list, CD_ACTIVE);
	usedLast = FILES_USED;
	meaning = runFileKeys(list);
	if (filesFound && currentEntry >= 0 && meaning == ENTER) {
		joinParts(enteredName, HAS_DRIVE | HAS_DIRECTORY);
		STRING_APPEND(enteredName, fileAt(currentEntry)->name);
	}
	displayTitle(PANE(list)->title, CD_NORMAL);
	endListPane(list, 0);
	return meaning;
}

/* ---- begins a dialog: the name FROM, or the current directory; what it leaves out comes from USUAL, a pattern, or is "*" and
   the extension of the language. Fills enteredName and the lists. Returns 0 when that fails */
static int near beginName(char *to, register char *from, REGISTER_20 char *usual)
{
	REGISTER_101 int done;

	done = 0;
	*standardName = 0;
	*standardExt = 0;
	*lastPath = 0;
	resultPath = to;
	emptyLists();
	if (!CATCH_ERROR()) {
		if (usual) {
#ifdef BC30
			typedBits = splitPath(usual, pathDrive, pathDirectory, standardName, standardExt);
#else
			typedBits = splitPath(usual, 0, 0, standardName, standardExt);
#endif
			if (!(typedBits & HAS_NAME)) copyText(standardName, "*");
			if (!(typedBits & HAS_EXTENSION)) copyText(standardExt, dottedExtension);
#ifdef BC30
			if (typedBits & (HAS_DRIVE | HAS_DIRECTORY)) joinInto(shownDir, pathDrive, pathDirectory, 0, 0);
			else currentDirectory(0, shownDir);
		} else currentDirectory(0, shownDir);
#else
		}
		currentDirectory(0, shownDir);
#endif
		if (from) copyText(resultPath, from);
		copyText(enteredName, resultPath);
		typedBits = completeName(enteredName, shownDir, standardName, standardExt);
		if (!(typedBits & IS_COMPLETE)) {	/* the name without its directory */
			if (*pathName) joinText(copyText(enteredName, pathName), pathSuffix);
			else *enteredName = 0;
			typedBits = completeName(enteredName, shownDir, standardName, standardExt);
			copyText(resultPath, enteredName);
			if (from) copyText(from, enteredName);
		}
		currentDirectory(*pathDrive, shownDir);
		if (typedBits & HAS_DIRECTORY) wholeDirectory(pathDrive, pathDirectory, shownDir);
		keepParts(WHOLE_NAME);
		joinParts(shownDir, HAS_DRIVE | HAS_DIRECTORY);
		if (!SET_JUMP(&catches[catchDepth])) {
			readLists();
			done = 1;
		}
		copyText(soughtName, anyFileName);
		if (from) copyText(enteredName, from);
	}
	catchDepth--;
	return done;
}

int runFileDialog(char *to, char *from, char *usual, dialog far *which)
{
	inputField far *field;
	int count;
	register int answer;
	register int i;

	answer = ANSWER_LEFT;
	drivesShown = 0;
	if (CATCH_ERROR()) goto left;
	dirList = 0;
	fileList = &filesList;
	{
		int state;		/* 1 is no CS_ value: nothing tests it */

		state = (disabledCommands & 1L << CB_SOURCE) == 0 ? 1 : CS_GREY;
		RECORD(button, &openFileReplace)->head.state = state;
	}
	if (!beginName(to, from, usual)) goto left;
	count = RECORD(dialog, which)->count;
	for (i = 0; i < count; i++) {
		control far *at;

		at = RECORD(control, RECORD(dialog, which)->controls) + i;
		if (at->kind == CK_INPUT) {
			field = farAddress(inputWithFileName = at->record);
			break;
		}
	}
	if (i == count) {
		answer = ANSWER_LEFT;
		goto done;
	}
	field->text = enteredName;
	field->size = PATH_SIZE;
	if (SET_JUMP(&catches[catchDepth])) {
		answer = ANSWER_LEFT;
		goto done;
	}
	answer = showDialog(which);
	if (answer == 0 || answer == ANSWER_LEFT) {
left:
		answer = ANSWER_LEFT;
	}
done:
	freeLists();
	catchDepth--;
	return answer;
}

/* ---- the functions that the records of the dialogs name */

/* draws nothing: showFile() writes the lines about the file whenever the bar moves */
void showFileInfoLater(void far *control, int event)
{
}

/* the user has typed a name: reads the lists for it */
static void near takeTyped(void)
{
	char path[PATH_SIZE];
	register int length;

	if (inChdir) {
		length = STRING_LENGTH(enteredName);
		if (length > 2 && enteredName[length - 1] != slash) joinText(enteredName, &slash);
	}
	typedBits = completeName(enteredName, inChdir ? shownDir : 0, standardName, standardExt);
#ifndef TC101
	if (!(typedBits & IS_COMPLETE)) {
		showFatal(invalidDirectory, 0L);
		nameWrong = 1;
		return;
	}
#endif
	if (typedBits & HAS_DRIVE) {
		if (*enteredName != *shownDir) currentDirectory(*enteredName, shownDir);
	} else currentDirectory(0, shownDir);
	wholeDirectory(pathDrive, pathDirectory, shownDir);
	joinName(path);
	typedBits = completeName(path, shownDir, standardName, standardExt);
	if (!(typedBits & IS_COMPLETE)) {
		showFatal(invalidDirectory, 0L);
		nameWrong = 1;
		return;
	}
	keepParts(typedBits);
	joinParts(shownDir, HAS_DRIVE | HAS_DIRECTORY);
	typedBits |= HAS_NAME | HAS_EXTENSION;
	keepParts(HAS_NAME | HAS_EXTENSION);
	giveParts(WHOLE_NAME);
	readLists();
	if (inChdir) goToChosen();
	paintControls();
}

/* the input field: when it is left for a control other than Help, the name counts */
int checkFile(void far *field, register int key, int event)
{
#ifdef BC30
	int wasWrong;

#endif
	if (event & CD_END) {
#ifdef BC30
		wasWrong = nameWrong;
#endif
		nameWrong = 0;
		usedLast = NAME_USED;
		if (CATCH_ERROR()) {
			catchDepth--;
			return ESCAPE;
		}
		switch (key) {
		case MOUSE_TWICE:
			key = ENTER;
			takeTyped();
			break;
		case (int)PRESSED_OUTSIDE:
		case MOUSE_DOWN: {
			unsigned at;
			int indexBefore, index;
			int kind;

			if (pageAt(lastKey->at, &at) == pageOfCursor()) {
				indexBefore = currentIndex;
				kind = findClickedControl(at) - 1;
				index = currentIndex;
				currentIndex = indexBefore;
				if (kind == CK_BUTTON
					&& (RECORD(control, RECORD(dialog, theDialog)->controls) + index)->record != &openFileHelp) {
					takeTyped();
					break;
				}
#ifdef BC30
				if (wasWrong) break;
#endif
			}
			break;
		}
		case ENTER:
		case TAB_KEY:
		case BACK_TAB:
			takeTyped();
			break;
		default:
			if (letterKnownHere(altCharacter(lastKey->key))) takeTyped();
			break;
		}
		catchDepth--;
	}
	return key;
}

/* Enter in the tree: goes to the directory or drive under the bar, or shows the drives. 0 when nothing has changed */
#ifdef BC30
/* In 3.0 the drives stay when the one that was chosen cannot be read.
   bug (read, not run): for the line of the current directory the result is what was on the stack */
int enterTreeLine(void)
{
	listPane far *tree;
	int changed;
	int count;
	register int line;
	register int i;

	splitPath(enteredName, 0, 0, pathName, pathSuffix);
	keepParts(HAS_NAME | HAS_EXTENSION);
	tree = farAddress(dirList);
	if ((line = tree->current) == 1) {
		if (!drivesShown) keptTreeLine = directoryLineNumber;
		changed = 1;
showDrives:
		count = listDrives() + 1;
		tree = farAddress(dirList);
		tree->count = count;
		tree->top = 0;
		drivesShown = 1;
	} else if (drivesShown || line != directoryLineNumber) {
		if (line--) {
			if (CATCH_ERROR()) {
				catchDepth--;
				changed = 0;
				goto showDrives;
			}
			if (drivesShown) {
				currentDirectory(driveLetters[line - 1], shownDir);
				tree = farAddress(dirList);
				tree->current = directoryLineNumber = keptTreeLine;
				tree->count = numberInTree;
			} else {
				STRING_COPY(shownDir, directoryAt(1)->name);
				for (i = 2; i <= line; i++)
					if (directoryLineNumber - 1 >= i || i == line)
						STRING_APPEND(STRING_APPEND(shownDir, directoryAt(i)->name), &slash);
			}
			keepParts(splitPath(shownDir, pathDrive, pathDirectory, 0, 0));
			readLists();
			drivesShown = 0;
			catchDepth--;
		}
		changed = 1;
	}
	return changed;
}
#else
int enterTreeLine(void)
{
	listPane far *tree;
	int count;
	register int line;
	register int i;

	splitPath(enteredName, 0, 0, pathName, pathSuffix);
	keepParts(HAS_NAME | HAS_EXTENSION);
	tree = farAddress(dirList);
	if ((line = tree->current) == 1) {
#ifndef TC101
		if (!drivesShown) keptTreeLine = directoryLineNumber;
#endif
		count = listDrives() + 1;
		tree = farAddress(dirList);
		tree->count = count;
		tree->top = 0;
		drivesShown = 1;
		return 1;
	}
	if (drivesShown || line != directoryLineNumber) {
		if (line--) {
			if (CATCH_ERROR()) {
				catchDepth--;
				return 0;
			}
			if (drivesShown) {
#ifndef TC101
				tree = farAddress(dirList);
				tree->current = directoryLineNumber = keptTreeLine;
				tree->count = numberInTree;
#endif
				currentDirectory(driveLetters[line - 1], shownDir);
			} else {
				STRING_COPY(shownDir, directoryAt(1)->name);
				for (i = 2; i <= line; i++)
					if (directoryLineNumber - 1 >= i || i == line)
						STRING_APPEND(STRING_APPEND(shownDir, directoryAt(i)->name), &slash);
			}
			keepParts(splitPath(shownDir, pathDrive, pathDirectory, 0, 0));
			readLists();
			drivesShown = 0;
			catchDepth--;
			return 1;
		}
		return 1;
	}
	return 0;
}
#endif

/* what all buttons but Cancel do first. The dialog ends only when a file is chosen; then this gives FILE_REPLACE, and
   else 0: a directory or a pattern has been read */
int obeyChoice(void)
{
	switch (usedLast) {
	case TREE_USED:
		if (enterTreeLine() > 0) {
			goToChosen();
			paintControls();
		}
		break;
	case NAME_USED:
		if ((typedBits & (IS_COMPLETE | HAS_WILDCARD)) != IS_COMPLETE) {
			if (fileList && (typedBits & IS_COMPLETE)) selectThisControl(fileList);
			(void)0;		/* match: a statement without code. Without one here the compiler leaves a second jump */
			return 0;
		}
		giveParts(typedBits);
		joinParts(resultPath, typedBits);
		return FILE_REPLACE;
	default:
		if (filesFound) {
#ifdef BC30
			splitName(lastPath);
#endif
			keepParts(HAS_NAME | HAS_EXTENSION);
			if (fileAt(currentEntry)->attributes & DIRECTORY) {
				STRING_APPEND(STRING_COPY(pathDirectory, fileAt(currentEntry)->name), &slash);
#ifdef BC30
				joinParts(shownDir, HAS_DRIVE | HAS_DIRECTORY);
#endif
				wholeDirectory(0, pathDirectory, shownDir);
				keepParts(HAS_DIRECTORY);
				joinParts(shownDir, HAS_DRIVE | HAS_DIRECTORY);
				joinParts(enteredName, WHOLE_NAME);
				if (CATCH_ERROR()) {
					catchDepth--;
					return 0;
				}
				readLists();
				paintControls();
				catchDepth--;
				return 0;
			} else {
				joinInto(resultPath, askedDriveName, isDir, 0, 0);
				STRING_APPEND(resultPath, fileAt(currentEntry)->name);
				return FILE_REPLACE;
			}
		} else if ((typedBits & (IS_COMPLETE | HAS_WILDCARD)) == IS_COMPLETE) {
			keepParts(typedBits);
			joinInto(resultPath, askedDriveName, isDir, 0, 0);
			joinText(joinText(resultPath, givenNamePattern), endingPattern);
			return FILE_REPLACE;
		}
	}
	return 0;
}

int pressedReplace(void)
{
	setButtonForEnter(&openFileOpen);
	return obeyChoice();
}

int pressedOpen(void)
{
	int answer;

	return (answer = pressedReplace()) > 0 ? FILE_OPEN_NEW : answer;
}

int pressedOkWithFile(void)
{
	int answer;

	return (answer = obeyChoice()) > 0 ? ANSWER_OK : answer;
}

/* ---- the dialog for a directory: makes the chosen one the current one of DOS, and shows it */
static void near goToChosen(void)
{
	register int length;

	joinParts(enteredName, HAS_DRIVE | HAS_DIRECTORY);
	if ((length = textLength(enteredName)) > 3) enteredName[length - 1] = 0;
	copyText(resultPath, enteredName);
	switch (setDirectory(resultPath)) {
	case 1:
		break;
	case 2:
		showFatal(pathNotFound, 0L);
		break;
	default:
		copyText(chosenDirectory, resultPath);
	}
}

int pressedChdirButton(void)
{
	obeyChoice();
	selectThisControl(&directoryTreeList);
	return 0;
}

int pressedOkForChdir(void)
{
	pressedChdirButton();
	return ANSWER_OK;
}

int revertPressed(void)
{
	if (!CATCH_ERROR()) {
		beginName(enteredName, dirBefore, "");
		goToChosen();
		selectThisControl(&directoryTreeList);
		usedLast = TREE_USED;
		paintControls();
	}
	catchDepth--;
	return 0;
}

void askDirectory(REGISTER_20 char *path)
{
	inputField far *field;
	char before[PATH_SIZE];

	dirBefore = before;
	inChdir = 1;
	drivesShown = 0;
	fileList = 0;
	dirList = &directoryTreeList;
	usedLast = 0;
	field = farAddress(&directoryNameField);
	field->text = enteredName;
	field->size = 69;		/* the longest path that DOS allows, and a 0 (inferred) */
	beginName(path, path, "");
	goToChosen();
	copyText(dirBefore, enteredName);
	showDialog(&changeDirDialog);
	inChdir = 0;
}

static void near showTyped(void)
{
	beginName(enteredName, enteredName, "");
	goToChosen();
	RECORD(dialog, theDialog)->marked = &changeDirOk;
	paintControls();
}

/* the input field of that dialog. After a directory that does not exist the current one comes back, and the user stays in
   the field */
int takePathName(void far *field, register int key, register int event)
{
	if (event & CD_BEGIN) setButtonForEnter(&changeDirOk);
	else if (!(event & CD_END))
		return key;
	else {
		key = checkFile(field, key, event);
		if (nameWrong) {
			copyText(enteredName, ".");
			showTyped();
			key = -1;
			wasInvalid = 1;
		} else if (!wasInvalid) showTyped();
		else wasInvalid = 0;
	}
	return key;
}

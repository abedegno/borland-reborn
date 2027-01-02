/* target: ovr139 */
/* opts: -mm -p -Y -O -Z -d -y */
/* in 3.0: 17 at 0000 */
/* opts in 3.0: -y */
/* PROJFILE.C: loads and saves the configuration (TCCONFIG.TC), the project (.PRJ) and its desktop (.DSK), and opens and closes projects.
   The form of the files is in PROJFILE.H. A file is read and written through one buffer, of which only one can be in use. A check sum over
   the options tells whether there is something to save */
#include <dos.h>
#include <stdio.h>
#include "RTL.H"
#include "HEAP.H"
#include "OVL.H"
#include "HEAPPOOL.H"
#include "HANDLES.H"
#include "CATCH.H"
#include "FILENAME.H"
#include "FILES.H"
#include "NOTICE.H"
#include "COLOURS.H"
#include "OPTIONS.H"
#include "VIDEO.H"
#include "KEYS.H"
#include "STATLINE.H"
#include "TEXTLIST.H"
#include "IDEWIN.H"
#include "SAVEDWIN.H"
#include "MENUCMDS.H"
#include "TRANSFER.H"
#include "IDEMAIN.H"
#include "EDITOR.H"
#include "EDITCMDS.H"
#include "FILEBOX.H"
#include "BREAKS.H"
#include "DIALOGS.H"
#include "SHORTNAM.H"
#include "WATCH.H"
#include "PROJFILE.H"
#include "EDBUFFER.H"
#include "DEBUGGER.H"
#include "MENUS.H"
#include "PROJWIN.H"
#include "MAINLOOP.H"
#include "VERSION.H"

#define BUFFER_SIZE	4096
#define POLYNOMIAL	0x8404		/* of the check sum */
#define HEAD_SIZE	(2 * sizeof(int))	/* of a section or an option */
#define OUTPUT_LIST	(-16)		/* as the handle of a file: the list movedBlockText */
#define SAME_VERSION	1
#ifdef BC30
#define SAVE_ANYWAY	|| askSavingNotes()
#else
#define SAVE_ANYWAY
#endif
#define OTHER_VERSION	2

/* the former inputs of a field in the file, before the two blocks */
struct historyHead { int count; unsigned startsSize, textsSize; };

/* the start of each file; see PRJFILE.H */
extern char fileMark[];
#define MARK_SIZE	7
extern int projectVersion;
extern char projectFileTitle[];
extern int contextVersion;
extern char contextTitle[];
extern int configVersion;
extern char configTitle[];

extern void OVR_NEW_DATA(void far *image, unsigned size);

#ifdef BC30
#define noNameChosen	keepsProject		/* set also when the user stops at a changed text: the old project stays */
char defaultProject = 1;
#else
char defaultProject;
#endif
char timesOfClosing;				/* how deep commandCloseProject() is at work: it can call itself through openProject() */
unsigned check;
int contextFile;				/* the file that is read or written */
char anyProjectLoaded;
#ifdef BC30
char desktopRead;
#endif
#ifndef TC101
int noNameChosen;
char pchFileName[PATH_SIZE];
#endif
unsigned buffer;				/* handle, or 0 */
unsigned placeInBuffer;
char configurationFile[PATH_SIZE];
int oldProjectCheck;				/* check sums of what is in the files */
char contextDesktopName[PATH_SIZE];
unsigned bufferLimit;				/* up to where it is filled; when a file is written: its size, or 0 before the first byte */
int freeFlag;					/* match: nothing uses these two bytes */
int sumOfConfig;
int screenSmallLetters;
#ifdef TC101
char *currentName;				/* for the messages */
#else
char far *currentName;				/* for the messages */
#endif

/* ---- check sum */

/* takes one byte into check */
static void near addToCheck(char c)
{
	int i = 8;

	check = (unsigned char)c ^ check;
	while (i--)
		if (check & 1) check = check >> 1 ^ POLYNOMIAL;
		else check = check >> 1;
}

/* the check sum of what the user can change in a list: the options, the transfer programs and the date of the project. The other sections
   are not in it */
static int near checkOfList(register struct section *list)
{
	unsigned size;
	char *p;
	char far *data;
	register struct option *option;

	check = 0;
	for (; list->id != END_OF_LIST; list++)
		switch (list->id) {
		case IDE_OPTIONS:
		case PROJECT_OPTIONS:
			for (option = (struct option *)list->data; option->id != END_OF_LIST; option++) {
				size = option->size;
				p = option->data;
				while (size--) addToCheck(*p++);
			}
			break;
		case TRANSFER_ITEMS:
#ifdef BC30
		case COLOUR_TABLES:
#endif
		case PROJECT_DATE:
			if (list->data != 0) {
				size = farBlockSize(list->data);
				data = farAddress(list->data);
				size -= FP_OFF(list->data);
				while (size--) addToCheck(*data++);
			}
			break;
		}
	return check;
}

/* ---- the file and its buffer */

/* returns the file, or a number below 0 */
static int near openContext(char *name, int mode)
{
	int file;

	if ((file = OPEN_FILE(name, mode)) > 0) {
		bufferLimit = placeInBuffer = 0;
		if (buffer == 0)
			if ((buffer = allocHandle(BUFFER_SIZE)) == NO_HANDLE) {
				buffer = 0;
				CLOSE_FILE(file);
				file = -1;
			}
	}
	return file;
}

/* frees the buffer and closes the file; what is still in the buffer is lost */
static void near closeContext(int file)
{
	if (buffer != 0) freeHandle(buffer);
	buffer = 0;
	CLOSE_FILE(file);
}

/* writes the rest of the buffer and closes the file */
static int near finishFile(int file)
{
	int good = writeFile(file, ADDRESS(buffer, 0), placeInBuffer) == placeInBuffer;

	closeContext(file);
	return good;
}

/* returns how many bytes there were */
static int near readBytes(int file, char far *to, register unsigned size)
{
	register unsigned count = bufferLimit - placeInBuffer;

	count = count > size ? size : count;
	size -= count;
	RTL_MEMMOVE(to, farAddress(ADDRESS(buffer, placeInBuffer)), count);
	placeInBuffer += count;
	if (placeInBuffer == bufferLimit) {
		bufferLimit = readFile(file, ADDRESS(buffer, 0), BUFFER_SIZE);
		if (bufferLimit == 0) return count;
		placeInBuffer = 0;
		return readBytes(file, to + count, size) + count;
	}
	return count;
}

/* leaves out the next bytes of a file that is read */
static void near skipBytes(int file, register unsigned size)
{
	if (bufferLimit - placeInBuffer > size) placeInBuffer += size;
	else {
		size -= bufferLimit - placeInBuffer;
		placeInBuffer = 0;
		bufferLimit = 0;
		seekFile(file, (long)size, SEEK_CUR);
	}
}

/* returns 0 when it fails; then the file is closed */
static int near writeBytes(int file, char far *from, register unsigned size)
{
	register unsigned count;

	if (buffer == 0) return 0;
	count = bufferLimit - placeInBuffer;
	count = count > size ? size : count;
	size -= count;
	RTL_MEMMOVE(farAddress(ADDRESS(buffer, placeInBuffer)), from, count);
	placeInBuffer += count;
	if (placeInBuffer == bufferLimit) {
		if (bufferLimit != 0) {
			if (writeFile(file, ADDRESS(buffer, 0), bufferLimit) != bufferLimit) {
				closeContext(file);
				return 0;
			}
		}
		else bufferLimit = BUFFER_SIZE;
		placeInBuffer = 0;
		return writeBytes(file, from + count, size);
	}
	return 1;
}

/* when the file is too short: a message, and back to the last CATCH_ERROR() */
static void near readAll(int file, char far *to, REGISTER_20 int size)
{
	if (readBytes(file, to, size) != size) {
		showFatal(unexpectedEnd, currentName);
		LONG_JUMP(&catches[catchDepth], 1);
	}
}

/* ---- reading */

/* the option with this number in the list that begins here, or 0 */
static struct option *near findOption(int id, register struct option *option)
{
	for (; option->id != END_OF_LIST; option++)
		if (option->id == id) return option;
	return 0;
}

/* the section with this number, or 0 */
static struct section *near findSection(int id, register struct section *list)
{
	for (; list->id != END_OF_LIST; list++)
		if (list->id == id) return list;
	return 0;
}

/* is it the right kind of file? Returns SAME_VERSION, OTHER_VERSION when the user takes a file with another minor version, or 0.
   1.01 does not look at the minor version */
static int near checkTitle(register int file, REGISTER_20 char *title, int version)
{
	int found;
	char text[82];

	readAll(file, text, textLength(title) + 1);
	if (compareTexts(text, title) == 0) {
		readAll(file, text, MARK_SIZE);
		if (compareTexts(text, fileMark) == 0) {
			readAll(file, (char far *)&found, sizeof(int));
#ifdef TC101
			if ((found & 0xFF00) == (version & 0xFF00)) return SAME_VERSION;
#else
			if ((found & 0xFF00) == (version & 0xFF00)) {
				if ((found & 0xFF) == (version & 0xFF)) return SAME_VERSION;
				if (showNoticeBox(NK_WARNING | NK_YES_NO, minorVersion, FILE_NAME_NEXT, currentName, useAnywayAsk, 0L) == ANSWER_YES) return OTHER_VERSION;
				return 0;
			}
#endif
		}
	}
	showFatal(invalidConfigFile, currentName);
	return 0;
}

/* leaves the file open when it returns something else than 0 */
static int near openForReading(register char *name, char *title, int version)
{
	register int result = 0;

	currentName = name;
	if (CATCH_ERROR()) {
		catchDepth--;
		return result;
	}
	contextFile = openContext(name, READ_ONLY);
	if (contextFile < 0) showFatal(cannotAccess, name);
#ifdef TC101
	else if (checkTitle(contextFile, title, version)) result = SAME_VERSION;
	else if (buffer != 0) closeContext(contextFile);
#else
	else if ((result = checkTitle(contextFile, title, version)) == 0 && buffer != 0) closeContext(contextFile);
#endif
	catchDepth--;
	return result;
}

/* an option that has grown gets zeros behind the old value; one that is not known is left out */
static int near readOptions(struct option *list)
{
	register struct option *option;
	struct { int id; unsigned size; } head;
	char *data;
	REGISTER_20 unsigned size;
#ifdef BC30
	register unsigned handle;
#endif

	if (list == 0) return 1;
	if (CATCH_ERROR()) {
		catchDepth--;
		return 0;
	}
	for (;;) {
		readAll(contextFile, (char far *)&head, HEAD_SIZE);
		if (head.id == END_OF_LIST) break;
		if ((option = findOption(head.id, list)) != 0) {
#ifdef BC30
			/* bug (read, not run): option->size is 0 as long as the option has not been written, and then nothing is read */
			if (option->id == SPARE_BLOCK) {
				handle = *(unsigned *)option->data = allocHandle(head.size);
				if (handle == NO_HANDLE) continue;
				RTL_MEMSET(data = fixHandle(handle), 0, size = option->size);
				if (head.size < size) size = head.size;
				readAll(contextFile, data, size);
				unfixHandle(handle);
				unlockHandle(handle);
			} else {
#endif
			RTL_MEMSET(data = option->data, 0, size = option->size);
			if (head.size < size) size = head.size;
			readAll(contextFile, data, size);
#ifdef BC30
			}
#endif
			skipBytes(contextFile, head.size - size);
		}
		else skipBytes(contextFile, head.size);
	}
	catchDepth--;
	return 1;
}

struct sectionHead { int id; unsigned size; };

/* the former inputs of a field: reads the section and gives the field of the list its two blocks. Without memory the field stays as it is */
static void near readHistory(struct sectionHead *head, struct section *section)
{
	register unsigned block;
	unsigned starts, texts;
	struct historyHead far *from;
	inputField far *field;

	if ((block = allocHandle(head->size)) == NO_HANDLE) return;
	from = fixHandle(block);
	readAll(contextFile, (char far *)from, head->size);
	if ((texts = allocHandle(from->textsSize)) != NO_HANDLE) {
		if ((starts = allocHandle(from->startsSize)) == NO_HANDLE) freeHandle(texts);
		else {
			field = farAddress(section->data);
			field->historyStarts = starts;
			field->historyTexts = texts;
			field->historyCount = from->count;
			RTL_MEMMOVE(handleAddress(starts), (char far *)from + sizeof(struct historyHead), from->startsSize);
			unlockHandle(starts);
			RTL_MEMMOVE(handleAddress(texts), (char far *)from + from->startsSize + sizeof(struct historyHead), from->textsSize);
			unlockHandle(texts);
			unfixHandle(block);
		}
	}
	freeHandle(block);
}

#ifdef BC30
/* In the desktop file the places of the windows are in ten thousandths of the screen, as another screen can have more lines */
#define ALL		10000
#define SCREEN_COLUMNS	80
#define LEFT_MOST	53		/* of the left side */
#define NARROWEST	25

static void near placeToFile(struct place far *place)
{
	place->left = (long)place->left * ALL / SCREEN_COLUMNS;
	place->top = (long)(place->top - 1) * ALL / (unsigned)ideScreen.rows;
	place->right = (long)place->right * ALL / SCREEN_COLUMNS;
	place->bottom = (long)(place->bottom - 1) * ALL / (unsigned)ideScreen.rows;
}

/* both places of each record of a list of SAVEDWIN.H */
static void near placesToFile(char far *list, unsigned size)
{
	struct saved far *record;
	struct place far *place;

	for (record = (struct saved far *)list; (char far *)record - list < size; FP_OFF(record) += record->size) {
		place = &record->view.unzoomed;
		placeToFile(place);
		place = &record->view.place;
		placeToFile(place);
	}
}

/* returns 0 when the window would not be on the screen */
static int near placeFromFile(struct place far *place)
{
	place->left = (long)place->left * SCREEN_COLUMNS / ALL;
	place->top = (long)place->top * (unsigned)ideScreen.rows / ALL + 1;
	place->right = (long)place->right * SCREEN_COLUMNS / ALL;
	place->bottom = (long)place->bottom * (unsigned)ideScreen.rows / ALL + 1;
	if (place->right == SCREEN_COLUMNS) place->right = SCREEN_COLUMNS - 1;
	if (place->left < 0 || place->left > LEFT_MOST || place->right > SCREEN_COLUMNS - 1 || place->top < 1
	 || place->top > ideScreen.rows - 4 || place->bottom > ideScreen.rows - 2) return 0;
	return 1;
}

/* moves a window onto the screen, and makes it smaller when it must be */
static void near moveOntoScreen(struct place far *place)
{
	register unsigned size, last;

	last = ideScreen.rows - 2;
	if (place->top < 1 || place->top > last) {
		size = place->bottom - place->top;
		if (size < 1) size = 1;
		if (size > last || place->top < 1) {
			place->top = 1;
			place->bottom = size < last ? size + 1 : last;
		} else {
			place->top = last - size;
			place->bottom = last;
		}
	} else if (place->bottom > last) {
		size = place->bottom - last;
		place->top = place->top - size;
		if (place->top < 1) place->top = 1;
		place->bottom = last;
	}
	if (place->left < 0 || place->left > SCREEN_COLUMNS - 1) {
		size = place->right - place->left;
		if (size < NARROWEST) size = NARROWEST;
		if (size > SCREEN_COLUMNS - 1 || place->left < 1) {
			place->left = 0;
			place->right = size < SCREEN_COLUMNS - 1 ? size + 1 : SCREEN_COLUMNS - 1;
		} else {
			place->left = SCREEN_COLUMNS - 1 - size;
			place->right = SCREEN_COLUMNS - 1;
		}
	} else if (place->right > last) {	/* bug (read, not run): the last line, and not the last column */
		size = place->right - (SCREEN_COLUMNS - 1);
		place->left = place->left - size;
		if (place->left < 0) place->left = 0;
		place->right = SCREEN_COLUMNS - 1;
	}
}

static void near placesFromFile(char far *list, unsigned size)
{
	struct saved far *record;
	struct place far *place, far *other;

	for (record = (struct saved far *)list; (char far *)record - list < size; FP_OFF(record) += record->size) {
		place = &record->view.place;
		if (!placeFromFile(place)) {
			moveOntoScreen(place);
			other = &record->view.unzoomed;
			RTL_MEMMOVE(other, place, sizeof(struct place));
		} else {
			place = &record->view.unzoomed;
			placeFromFile(place);
		}
		record->view.lines = screenSize;
		if (record->view.zoomed == 2) record->view.zoomed = 0;
		else if (record->view.zoomed == 1) ;	/* match: the value is looked at */
	}
}
#endif

/* reads one of the two lists of SAVEDWIN.H into a new block: 0 the closed windows, 1 those of the desktop */
static void near readSavedWindows(register struct sectionHead *head, REGISTER_20 int which)
{
	REGISTER_101 unsigned handle;
#ifdef BC30
	char far *list;
#endif

	sizeOfLists[which] = 0;
	if ((handle = savedHandle[which] = allocHandle(head->size)) != NO_HANDLE) {
#ifdef BC30
		readAll(contextFile, list = fixHandle(handle), head->size);
		placesFromFile(list, head->size);
#else
		readAll(contextFile, fixHandle(handle), head->size);
#endif
		sizeOfLists[which] = head->size;
		unfixHandle(handle);
		unlockHandle(handle);
	}
}

/* reads the sections of a list; others are left out.
   bug (read, not run), not in 3.0: a section that is not in the list is looked at before the test for 0, at DS:0000 (it does no harm: there is a 0) */
static int near readSections(struct section *list)
{
	register struct section *section;
	struct sectionHead head;
	REGISTER_20 unsigned size;
	char far *data;

	if (CATCH_ERROR()) {
		catchDepth--;
		return 0;
	}
next:
	readAll(contextFile, (char far *)&head, HEAD_SIZE);
	if (head.id != END_OF_LIST) {
		section = findSection(head.id, list);
#ifdef BC30
		if (section != 0 && IS_HISTORY(section->id)) {
			readHistory(&head, section);
			goto next;
		}
		if (section != 0)
#else
		if (IS_HISTORY(section->id)) readHistory(&head, section);
		else if (section != 0)
#endif
			switch (head.id) {
			case IDE_OPTIONS:
			case PROJECT_OPTIONS:
				readOptions((struct option *)section->data);
				goto next;
			case EDITOR_KEYS:
#ifdef BC30
			case ALTERNATE_KEYS:
#endif
			case TRANSFER_ITEMS:
			case COLOUR_TABLES:
			case PROJECT_DATE:
				OVR_NEW_DATA(section->data, head.size);
				readAll(contextFile, OVR_ENSURE_IMAGE_LOADED(section->data), head.size);
				goto next;
			case PROJECT_NOTES: {
				char far *place;
				unsigned block;
				if ((place = extendOutputList(&movedBlockText, head.size)) != 0) {
					block = FP_SEG(place);
					readAll(contextFile, (char far *)fixHandle(block) + FP_OFF(place), head.size);
					unfixHandle(block);
					unlockHandle(block);
				}
				goto next;
			}
			case PROJECT_ITEMS:
			case PROJECT_FILES:
			case PROJECT_TEXTS:
#ifdef BC30
			case SPARE_SECTION:
#endif
			case WINDOWS_OF_FILES: {
				unsigned handle = *(unsigned *)section->data = allocHandle(head.size);
				if (handle != NO_HANDLE) {
					readAll(contextFile, fixHandle(handle), head.size);
					unfixHandle(handle);
					unlockHandle(handle);
					if ((unsigned *)section->data == &projectItems) dropAllWindows();
					else if ((unsigned *)section->data == &desktopWindows) {
						restoreWindows();
						freeHandle(desktopWindows);
						desktopWindows = 0;
					}
				}
				goto next;
			}
			case CLOSED_WINDOWS:
				if (savedHandle[0] != 0 || savedHandle[1] != 0) dropLists(0);
				readSavedWindows(&head, 0);
				break;
			case DESKTOP_WINDOWS:
				if (savedHandle[1] != 0) dropLists(1);
				readSavedWindows(&head, 1);
				break;
			case CLIPBOARD_TEXT: {
				unsigned block;
				char far *place;
				if ((place = extendOutputList(&movedBlockText, head.size)) != 0) {
					block = FP_SEG(place);
					readAll(contextFile, (char far *)fixHandle(block) + FP_OFF(place), head.size);
					unfixHandle(block);
					unlockHandle(block);
				}
				goto next;
			}
#ifndef TC101
			case WATCH_TEXTS:
				resizeHandle(watchBlock, head.size);
				readAll(contextFile, handleAddress(watchBlock), head.size);
				watchTextsUsed = head.size;
				goto next;
			case WATCH_LIST: {
				unsigned length;
				readAll(contextFile, (char far *)&firstWatch, sizeof(int));
				readAll(contextFile, (char far *)&chosenWatch, sizeof(int));
				length = head.size - sizeof(int) - sizeof(int);
				lastWatch = length / sizeof(int);
				resizeHandle(watchIndex, length);
				readAll(contextFile, handleAddress(watchIndex), length);
				goto next;
			}
			case BREAKPOINT_LIST: {
				unsigned table = FP_SEG(breakArray);
				resizeHandle(table, head.size);
				readAll(contextFile, handleAddress(table), head.size);
				breakpointCount = (blockSize(table) - 2) / sizeof(struct breakpoint) - 1;
				goto next;
			}
#endif
			default:
				RTL_MEMSET(data = section->data, 0, size = section->size);
				if (head.size < size) size = head.size;
				readAll(contextFile, data, size);
				skipBytes(contextFile, head.size - size);
			}
		else {
			skipBytes(contextFile, head.size);
			goto next;		/* match: this one and the next; one is enough */
		}
		goto next;
	}
	catchDepth--;
	return 1;
}

/* ---- writing */

/* makes the file and writes its title, mark and version. 0 when it fails; the user has been told */
static int near createFile(REGISTER_20 char *name, REGISTER_20 char *title, int version)
{
	REGISTER_101 int length;

	currentName = name;
	if ((contextFile = openContext(name, NEW_FILE)) < 0) {
		showFatal(cannotCreate, currentName);
		return 0;
	}
	length = textLength(title) + 1;
	if (!writeBytes(contextFile, title, length) || !writeBytes(contextFile, fileMark, MARK_SIZE) ||
	    !writeBytes(contextFile, (char far *)&version, sizeof(int))) {
		closeContext(contextFile);
		return 0;
	}
	return 1;
}

/* the size of the section, with its end */
static int near sizeOfOptions(register struct option *option)
{
	register int size = 0;

	for (;;) {
		size = option->size + size + HEAD_SIZE;
		if (option->id == END_OF_LIST) return size;
		option++;
	}
}

/* returns 1 when it fails; then the file is deleted */
static int near writeOptions(register struct option *option)
{
	register int failed = 0;
#ifdef BC30
	register unsigned handle;
	char far *data;
#endif

	for (; !failed; option++)
#ifdef BC30
		if (option->id != END_OF_LIST) {
			if (option->id == SPARE_BLOCK) {
				handle = *(unsigned *)option->data;
				if (handle == 0) continue;
				option->size = blockSize(handle);
				data = handleAddress(handle);
			} else data = option->data;
			failed = !writeBytes(contextFile, (char far *)option, HEAD_SIZE) || !writeBytes(contextFile, option->data, option->size);
		}
#else
		if (option->id != END_OF_LIST)
			failed = !writeBytes(contextFile, (char far *)option, HEAD_SIZE) || !writeBytes(contextFile, option->data, option->size);
#endif
		else {
			failed = !writeBytes(contextFile, (char far *)option, HEAD_SIZE);
			break;
		}
	if (failed) {
		showFatal(cannotWriteTo, currentName);
		deleteFile(currentName);
	}
	return failed;
}

/* returns -1 when it fails */
static int near writeHistory(REGISTER_20 struct section *section)
{
	REGISTER_101 unsigned starts;
	register unsigned texts;
	int good;
	struct historyHead head;
	inputField far *field;

	field = farAddress(section->data);
	texts = field->historyTexts;
	starts = field->historyStarts;
	head.count = field->historyCount;
	if (texts != 0) {
		head.textsSize = blockSize(texts);
		head.startsSize = blockSize(starts);
		section->size = head.textsSize + head.startsSize + sizeof(struct historyHead);
		if (!writeBytes(contextFile, (char far *)section, HEAD_SIZE)) return -1;
		if (!writeBytes(contextFile, (char far *)&head, sizeof(struct historyHead))) return -1;
		good = writeBytes(contextFile, fixHandle(starts), head.startsSize);
		unfixHandle(starts);
		unlockHandle(starts);
		if (!good) return -1;
		good = writeBytes(contextFile, fixHandle(texts), head.textsSize);
		unfixHandle(texts);
		unlockHandle(texts);
		if (!good) return -1;
	}
	return 0;
}

#define WRITE_HEAD()		writeBytes(contextFile, (char far *)section, HEAD_SIZE)
#define WRITE_DATA(data)	writeBytes(contextFile, data, section->size)

/* writes the sections of a list and closes the file. Returns 0 when it fails; then the file is deleted */
static int near writeSections(struct section *section)
{
	register int failed = 0;

	for (; !failed; section++) {
		if (section->id == END_OF_LIST) {
			failed = !WRITE_HEAD();
			break;
		}
		if (IS_HISTORY(section->id)) {
#ifdef TC101
			failed = writeHistory(section);
#else
			if (saveHistories) failed = writeHistory(section);
#endif
		}
		else switch (section->id) {
		case IDE_OPTIONS:
		case PROJECT_OPTIONS:
			section->size = sizeOfOptions((struct option *)section->data);
			failed = !WRITE_HEAD() || writeOptions((struct option *)section->data);
			break;
		case COLOUR_TABLES:
			section->size = (FP_OFF(colourTables[1]) - FP_OFF(colourTables[0])) * 3;
			failed = !WRITE_HEAD() || !WRITE_DATA(OVR_ENSURE_IMAGE_LOADED(section->data));
			break;
		case EDITOR_KEYS:
#ifdef BC30
		case ALTERNATE_KEYS:
#endif
		case TRANSFER_ITEMS:
		case PROJECT_DATE:
			section->size = imageSize(section->data);
			failed = !WRITE_HEAD() || !WRITE_DATA(OVR_ENSURE_IMAGE_LOADED(section->data));
			break;
		case PROJECT_NOTES:
			if (projectNotes != 0 && CallEditor(projectNotes, ED_COUNT_LINES_COMMAND)) {
				int text;
				char far *data;
				int block;

				movedBlockText = 0;
				CallEditor(projectNotes, ED_WRITE_TEXT_FILE, OUTPUT_LIST);
				text = movedBlockText;
				while (!failed && text != 0) {
					block = text;
					data = detachFirstBlock(&text);
					section->size = blockSize(block) - FP_OFF(data);
					data = (char far *)fixHandle(block) + FP_OFF(data);
					failed = !WRITE_HEAD() || !WRITE_DATA(data);
					freeHandle(block);
				}
				if ((movedBlockText = text) != 0) clearOutputList(&movedBlockText);
			}
			break;
		case PROJECT_ITEMS:
		case PROJECT_FILES:
		case PROJECT_TEXTS:
		case WINDOWS_OF_FILES:
			if ((unsigned *)section->data == &desktopWindows) packWindows();
			if (*(unsigned *)section->data != 0) {
				section->size = blockSize(*(unsigned *)section->data);
				failed = !WRITE_HEAD() || !WRITE_DATA(fixHandle(*(unsigned *)section->data));
				unfixHandle(*(unsigned *)section->data);
				unlockHandle(*(unsigned *)section->data);
			}
			break;
		case CLOSED_WINDOWS:
			if (savedHandle[0] != 0 && sizeOfLists[0] != 0) {
#ifdef BC30
				char far *list;

#endif
				section->size = sizeOfLists[0];
				failed = !WRITE_HEAD();
				if (!failed) {
#ifdef BC30
					list = fixHandle(savedHandle[0]);
					placesToFile(list, section->size);
					failed = !WRITE_DATA(list);
					placesFromFile(list, section->size);
#else
					failed = !WRITE_DATA(fixHandle(savedHandle[0]));
#endif
					unfixHandle(savedHandle[0]);
					unlockHandle(savedHandle[0]);
				}
			}
			break;
#ifdef BC30
		case SPARE_SECTION: {
			register unsigned handle;
			char far *data;

			handle = *(unsigned far *)section->data;
			if (handle != 0) {
				section->size = blockSize(handle);
				data = handleAddress(handle);
				failed = !WRITE_HEAD() || !WRITE_DATA(data);
			}
			break;
		}
#endif
		case DESKTOP_WINDOWS:
			if (savedHandle[1] != 0 && sizeOfLists[1] != 0) {
#ifdef BC30
				char far *list;

#endif
				section->size = sizeOfLists[1];
				failed = !WRITE_HEAD();
				if (!failed) {
#ifdef BC30
					list = fixHandle(savedHandle[1]);
					placesToFile(list, section->size);
					failed = !WRITE_DATA(list);
					placesFromFile(list, section->size);
#else
					failed = !WRITE_DATA(fixHandle(savedHandle[1]));
#endif
					unfixHandle(savedHandle[1]);
					unlockHandle(savedHandle[1]);
				}
			}
			break;
		case CLIPBOARD_TEXT:
#ifdef TC101
			if (CallEditor(clipboardEditor, ED_COUNT_LINES_COMMAND)) {
#else
			if (CallEditor(clipboardEditor, ED_COUNT_LINES_COMMAND) && saveClipboard) {
#endif
				int text;
				char far *data;
				int block;

				movedBlockText = 0;
				CallEditor(clipboardEditor, ED_WRITE_TEXT_FILE, OUTPUT_LIST);
				text = movedBlockText;
				while (!failed && text != 0) {
					block = text;
					data = detachFirstBlock(&text);
					section->size = blockSize(block) - FP_OFF(data);
					data = (char far *)fixHandle(block) + FP_OFF(data);
					failed = !WRITE_HEAD() || !WRITE_DATA(data);
					freeHandle(block);
				}
				if ((movedBlockText = text) != 0) clearOutputList(&movedBlockText);
			}
			break;
#ifndef TC101
		case WATCH_TEXTS: {
			char far *data;

			if (!saveWatches) break;
			data = handleAddress(watchBlock);
			section->size = blockSize(watchBlock);
			failed = !WRITE_HEAD() || !WRITE_DATA(data);
			break;
		}
		case WATCH_LIST: {
			char far *data;
			unsigned size;

			if (!saveWatches) break;
			data = handleAddress(watchIndex);
			size = blockSize(watchIndex);
			section->size = size + 2 * sizeof(int);
			failed = !WRITE_HEAD() || !writeBytes(contextFile, (char far *)&firstWatch, sizeof(int)) ||
				 !writeBytes(contextFile, (char far *)&chosenWatch, sizeof(int)) || !writeBytes(contextFile, data, size);
			break;
		}
		case BREAKPOINT_LIST: {
			char far *data;

			if (!saveBreakpoints) break;
			data = handleAddress(FP_SEG(breakArray));
			section->size = (breakpointCount + 1) * sizeof(struct breakpoint) + 2;
			failed = !WRITE_HEAD() || !WRITE_DATA(data);
			break;
		}
#endif
		default:
			failed = !WRITE_HEAD() || !WRITE_DATA(section->data);
			break;
		}
	}
	if (!finishFile(contextFile) || failed) {
		showFatal(cannotWriteTo, currentName);
		deleteFile(currentName);
		return 0;
	}
	return 1;
}

/* ---- the configuration */

/* what has to be done when the options are new ones */
void applyNewValues(void)
{
	takeOptions();
	screenSmallLetters = 0;
	_DX = ideScreen.adapter;		/* match: the original has the value in DX too; setRightButton() changes it only later */
	if (screenSize > USUAL_ROWS && _DX & (VA_EGA | VA_VGA)) {
		screenSmallLetters = 1;
		if (_DX & VA_EGA) screenSize = EGA_ROWS;
		else screenSize = VGA_ROWS;
	}
	else screenSize = USUAL_ROWS;
	setRightButton(rightButtonDoes);
}

/* has the data of a list another check sum? */
int listUnequal(struct section *list, int sum)
{
	return checkOfList(list) != sum;
}

/* the list of a file: 0 is the configuration, or PROJECT_LIST, DESKTOP_LIST */
static struct section *near listOfFile(register int number)
{
	register int i = 0;

	while (number > 0) {
		if (sections[i].id == END_OF_LIST) number--;
		i++;
	}
	return &sections[i];
}

/* has the project other options than its file, another list of files, or changed notes? */
int projectChangesToSave(void)
{
	return listUnequal(listOfFile(PROJECT_LIST), oldProjectCheck) || mustSaveProject || readState(projectNotes) & TEXT_MODIFIED;
}

/* bug (seen by running): returns an unset number when the file cannot be made: at the end the IDE leaves without asking, though the
   options are not saved */
int saveConfig(void)
{
	REGISTER_101 int good;

	statusText = savingConfigStatus;
	refreshStatus(-1);
	if (createFile(configurationFile, configTitle, configVersion))
		if ((good = writeSections(sections)) == 1) sumOfConfig = checkOfList(sections);
	return good;
}

#ifdef TC101
/* the file in the current directory, or else the one beside TC.EXE */
int readConfigurationFromFile(void)
{
	register int good;

	if (fileExists("TCCONFIG.TC")) fullPath(configurationFile, "TCCONFIG.TC");
	else STRING_APPEND(STRING_COPY(configurationFile, systemPath), "TCCONFIG.TC");
	if (!fileExists(configurationFile)) return 0;
	statusText = loadingConfigStatus;
	refreshStatus(-1);
	if (!(good = openForReading(configurationFile, configTitle, configVersion))) return good;
	if ((good = readSections(sections)) == 1) sumOfConfig = checkOfList(sections);
	closeContext(contextFile);
	return good;
}
#else
/* the file in the current directory, or else the one beside BC.EXE */
int readConfigurationFromFile(void)
{
	register int opened;
	register int good = 0;

	if (fileExists("TCCONFIG.TC")) fullPath(configurationFile, "TCCONFIG.TC");
	else STRING_APPEND(STRING_COPY(configurationFile, systemPath), "TCCONFIG.TC");
	if (!fileExists(configurationFile)) return 0;
	statusText = loadingConfigStatus;
	refreshStatus(-1);
	if ((opened = openForReading(configurationFile, configTitle, configVersion)) != 0) {
		if ((good = readSections(sections)) != 0)
			if (opened != OTHER_VERSION) sumOfConfig = checkOfList(sections);
			else sumOfConfig = opened;		/* so that it is saved */
		closeContext(contextFile);
	}
	return opened && good;
}
#endif

/* ---- the desktop */

/* the name of a project with .DSK */
static void near desktopNameOf(char *to, char *name)
{
	splitName(name);
	copyText(pathSuffix, ".DSK");
	joinName(to);
}

#ifdef TC101
/* first makes the records of the windows that are open; closeWindows: then closes them */
void saveDesktopFile(int closeWindows)
{
	keepAll(0);
	if (*projectName != 0) {
		statusText = savingDesktopStatus;
		refreshStatus(-1);
		if (createFile(contextDesktopName, contextTitle, contextVersion)) writeSections(listOfFile(DESKTOP_LIST));
		if (closeWindows) keepAll(1);
	}
}
#else
/* windowsToo: first makes the records of the windows that are open; closeWindows: then closes them */
void saveDesktopFile(int closeWindows, register int windowsToo)
{
	if (windowsToo) keepAll(0);
	if (*projectName != 0) {
		statusText = savingDesktopStatus;
		refreshStatus(-1);
		if (createFile(contextDesktopName, contextTitle, contextVersion)) writeSections(listOfFile(DESKTOP_LIST));
		if (closeWindows && windowsToo) keepAll(1);
	}
}
#endif

/* before the project `name` is opened: the windows go only when it has a desktop of its own */
static void near leaveDesktop(register char *name)
{
	char found = 0;
	char desktop[PATH_SIZE];

	if (*name != 0) {
		desktopNameOf(desktop, name);
		if (fileExists(desktop))
			if (openForReading(desktop, contextTitle, contextVersion)) {
				found = 1;
				closeContext(contextFile);
			}
#ifdef TC101
		saveDesktopFile(found);
#else
		saveDesktopFile(found, 1);
#endif
		dropLists(1);
	}
}

/* ---- the project */

/* writes the project file when a project is open and it has something to save. Always DONE */
int saveProject(void)
{
	if (*projectName != 0 && projectChangesToSave()) {
		statusText = savingProjectStatus;
		refreshStatus(-1);
		if (createFile(projectName, projectFileTitle, projectVersion)) {
			packWholeProject();
			if (writeSections(listOfFile(PROJECT_LIST)) == 1) {
				oldProjectCheck = checkOfList(listOfFile(PROJECT_LIST));
				mustSaveProject = 0;
			}
		}
	}
	return DONE;
}

/* reads the desktop file NAME when there is one: the lists of windows, the former inputs, the watches and breakpoints, and the text of the
   clipboard with the place of its window. In 3.0 returns 0 when there is none, else 1 */
#ifdef BC30
int readDesktopOf(char *name)
#else
void readDesktopOf(REGISTER_20 char *name)
#endif
{
	struct saved far *record;
	struct windowState state;

	statusText = loadingDesktopStatus;
	refreshStatus(-1);
#ifdef BC30
	if (fileExists(name) && openForReading(name, contextTitle, contextVersion)) {
#else
	if (!fileExists(name)) return;
	if (!openForReading(name, contextTitle, contextVersion)) return;
#endif
	readSections(listOfFile(DESKTOP_LIST));
	if (movedBlockText != 0) {
		CallEditor(clipboardEditor, ED_LOAD_TEXT_FILE, OUTPUT_LIST);
		clearOutputList(&movedBlockText);
		if ((record = getRecord(1, EDITOR_WINDOW, SAVED_CLIPBOARD)) != 0) {
			RTL_MEMMOVE(&state, farAddress(ADDRESS(FP_SEG(record), FP_OFF(record) + sizeof(struct saved))), sizeof(struct windowState));
			applyToWindow(clipboardEditor, &state);
			saveWindow(clipboardEditor);
		}
	}
	closeContext(contextFile);
#ifdef BC30
	return 1;
	}
	return 0;
#endif
}

#define NOT_OPENED	0		/* what openProject() has done */
#define OPENED		1
#define STOPPED_BY_USER		2		/* at the question about a text that has changed */

/* closes the project that is open, and opens this one, or a new one when there is no such file. A name with * or ? goes
   through the file dialog first. Returns DONE when the user leaves that dialog, the command of reopenAllKept() when the project is read, else -1.
   bug (read, not run): when the user leaves the dialog, *result is not set: see loadProjectByName() */
#ifdef TC101
static int near openProject(register char *path, register int *result)	/* the name is a whole one here: commandOpenProject() */
{
	char desktop[PATH_SIZE];
#else
static int near openProject(char *name, register int *result)
{
	int version;
	char desktop[PATH_SIZE], path[PATH_SIZE];
#ifdef BC30
	int answer;
#endif

	if (splitName(copyText(path, name)) & HAS_WILDCARD)
		if (runFileDialog(path, path, ".PRJ", &openProjectDialog) == -1) {
			noNameChosen = 1;
			return DONE;
		}
#endif
#ifdef BC30
	splitName(path);
	if (STRING_COMPARE_NOCASE(pathSuffix, ".DPR") == 0) defaultProject = 1;
#endif
	if (*projectName != 0 && autoSaveDesktop && !saveEditorsTexts(0)) {
		*result = STOPPED_BY_USER;
#ifdef BC30
		noNameChosen = 1;
#endif
		return -1;
	}
	programReset();
	*result = OPENED;
	if (*projectName != 0) {
		packWholeProject();
#ifdef TC101
		saveProject();
#else
		if (autoSaveProject SAVE_ANYWAY) saveProject();
#endif
		if (autoSaveDesktop) leaveDesktop(path);
		closeAllPools();
	}
#ifndef TC101
	commandRemoveWatches();
	deleteAllBreaks();
#endif
	fullPath(projectName, path);
	splitName(projectName);
#ifndef TC101
	STRING_COPY(pathSuffix, ".SYM");
	joinName(pchFileName);
#endif
	STRING_COPY(pathSuffix, ".DSK");
	STRING_APPEND(STRING_COPY(desktop, pathName), pathSuffix);
	if (defaultProject)
		if (fileExists(desktop)) fullPath(contextDesktopName, desktop);
		else STRING_APPEND(STRING_COPY(contextDesktopName, systemPath), desktop);
	else joinName(contextDesktopName);
	if (fileExists(path)) {
		statusText = loadingProjectStatus;
		refreshStatus(-1);
#ifdef TC101
		if (openForReading(path, projectFileTitle, projectVersion)) {
#else
		if ((version = openForReading(path, projectFileTitle, projectVersion)) != 0) {
#endif
			movedBlockText = 0;
			if (readSections(listOfFile(PROJECT_LIST))) {
#ifdef BC30
				anyProjectLoaded = 1;
				startNotes(movedBlockText != 0);
				closeContext(contextFile);
				desktopRead = readDesktopOf(contextDesktopName);
#else
				startNotes(movedBlockText != 0);
				nameResults();
				closeContext(contextFile);
				readDesktopOf(contextDesktopName);
#endif
				oldProjectCheck = checkOfList(listOfFile(PROJECT_LIST));
#ifdef TC101
				mustSaveProject = 0;
#else
				mustSaveProject = version == OTHER_VERSION;
				if (mustSaveProject) {
					findATranslator("R~esource Compiler", 0);
					findATranslator("~Import Librarian", 0);
				}
#endif
#ifndef BC30
				anyProjectLoaded = 1;
#endif
				countInstalledPrograms();
				updateMenuTitles();
#ifdef BC30
				return desktopRead ? reopenAllKept() : PART_PROJECT;
#else
				return reopenAllKept();
#endif
			}
		}
		*projectName = 0;
		commandCloseProject();
		*result = NOT_OPENED;
#ifdef BC30
		answer = DONE;
#endif
	}
#ifdef BC30
	else {
		mustSaveProject = 1;
		anyProjectLoaded = !defaultProject;
		answer = PART_PROJECT;
	}
	startNotes(movedBlockText != 0);
	return answer;
#else
	else mustSaveProject = 1;
	startNotes(movedBlockText != 0);
	return -1;
#endif
}

/* a project with a name of its own; goes to its directory.
   bug (seen by running): when the user leaves the dialog of Project|Open project, defaultProject stays 0 though no project may be open: F9 makes
   TCDEF.EXE then. bug (read, not run): result has what the stack had, and with a 1 there the IDE goes to the directory of the project
   that is still open */
int loadProjectByName(char *name)
{
#ifdef TC101
	register int command;
	int result;
#elif defined(BC30)
	int wasDefault, result;
	register int command;
#else
	int command, result;
#endif
	char directory[PATH_SIZE];

#ifdef BC30
	wasDefault = defaultProject;
#endif
	defaultProject = 0;
	command = openProject(name, &result);
#ifdef BC30
	if (noNameChosen) defaultProject = wasDefault;
	else
#endif
	if (result == OPENED) {
#ifdef TC101
		splitName(name);
#else
		splitName(projectName);
#endif
		STRING_APPEND(STRING_COPY(directory, pathDrive), pathDirectory);
		setDirectory(directory);
	}
	return command;
}

/* without a project the IDE has TCDEF.DPR for one.
   bug (seen by running): a call from openProject(), when that file is not good, only takes 1 from timesOfClosing, so after the end it is -1 and the command does
   nothing more than this */
int commandCloseProject(void)
{
	register int command = DONE;
	int result;
	char name[PATH_SIZE];

	if (!(int)timesOfClosing) {
		timesOfClosing++;
		closeMenus(-1);
		if (fileExists("TCDEF.DPR")) fullPath(name, "TCDEF.DPR");
		else STRING_APPEND(STRING_COPY(name, systemPath), "TCDEF.DPR");
		defaultProject = 1;
		command = openProject(name, &result);
#ifdef BC30
		if (command == -1) {
			defaultProject = 0;
			timesOfClosing--;
			return DONE;
		}
		applyNewValues();
#endif
		if (result != STOPPED_BY_USER) {
			defaultProject = 1;
			showProjectAgain();
		}
	}
	else defaultProject = 1;
	timesOfClosing--;
	return command;
}

/* Project|Open project */
int commandOpenProject(void)
{
#ifdef BC30
	int command;

#endif
#ifdef TC101
	char name[PATH_SIZE];

	copyText(name, "*.PRJ");
	if (runFileDialog(name, name, ".PRJ", &openProjectDialog) == -1) return DONE;
	loadProjectByName(name);
#else
	noNameChosen = 0;
#ifdef BC30
	command =
#endif
	loadProjectByName("*.PRJ");
	if (noNameChosen) return DONE;
#endif
	applyNewValues();
	showProjectAgain();
#ifdef BC30
	return command;
#else
	return PART_PROJECT;
#endif
}

/* ---- all of them */

/* saves what the options of Auto save name: the project, the texts of the editor (with ASK_FOR_FILES the user is asked for each that has changed), the desktop with
   SAVE_DESKTOP, and the configuration when it has changed. -1: the user has stopped it */
#ifdef TC101
int saveFilesAndDesktop(register int how)
#else
int saveFilesAndDesktop(register int how, int windowsToo)
#endif
{
	if (autoSaveProject SAVE_ANYWAY) saveProject();
	if (how & ASK_FOR_FILES || autoSaveFiles)
		if (!saveEditorsTexts(how & ASK_FOR_FILES ? 0 : 1)) return -1;
#ifdef TC101
	if (how & SAVE_DESKTOP && autoSaveDesktop) saveDesktopFile(0);
#else
	if (how & SAVE_DESKTOP && autoSaveDesktop) saveDesktopFile(0, windowsToo);
#endif
	if (autoSaveEnvironment && listUnequal(sections, sumOfConfig) && !saveConfig()) {
		if (showNoticeBox(NK_ERROR | NK_YES_NO, configSaveError, continueAsk, 0L) != ANSWER_YES) return -1;
		sumOfConfig = checkOfList(sections);
	}
	return 0;
}

/* ---- former inputs */

/* frees the former inputs of one field */
static void near dropHistory(inputField far *field)
{
	register unsigned texts, starts;
	inputField far *p;

	p = farAddress(field);
	texts = p->historyTexts;
	starts = p->historyStarts;
	p->historyCount = 0;
	p->historyTexts = 0;
	p->historyStarts = 0;
	if (texts != 0) freeHandle(texts);
	if (starts != 0) freeHandle(starts);
}

/* of all fields that the desktop file keeps, and of two that it does not keep */
void dropHistories(void)
{
	register struct section *section;
	register int id;

	for (section = listOfFile(DESKTOP_LIST); (id = section->id) != END_OF_LIST; section++)
		if (IS_HISTORY(id)) dropHistory((inputField far *)section->data);
	dropHistory(&enterNewLineNumberField);
	dropHistory(&directoryNameField);
}

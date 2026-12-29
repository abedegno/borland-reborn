/* target: ovr139 */
/* opts: -mm -p -Y -O -Z -d -y */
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
#include "DIALOGS.H"
#include "SHORTNAM.H"
#include "PROJFILE.H"

#define BUFFER_SIZE	4096
#define POLYNOMIAL	0x8404		/* of the check sum */
#define READ_ONLY	0
#define NEW_FILE	3
#define HEAD_SIZE	(2 * sizeof(int))	/* of a section or an option */
#define OUTPUT_LIST	(-16)		/* as the handle of a file: the list outputText */
#define SAME_VERSION	1
#define OTHER_VERSION	2

/* the former inputs of a field in the file, before the two blocks */
struct historyHead { int count; unsigned textsSize, startsSize; };

struct breakpointRecord { char data[357]; };

/* the start of each file; see PRJFILE.H */
extern char fileMark[];				/* DS:002E */
#define MARK_SIZE	7
extern int projectVersion;			/* DS:0035 */
extern char projectFileTitle[];			/* DS:0037 */
extern int contextVersion;			/* DS:004E */
extern char contextTitle[];			/* DS:0050 */
extern int configVersion;			/* DS:0067 */
extern char configTitle[];			/* DS:0069 */

extern unsigned breakpointTable;		/* DS:8D72 */
extern int breakpointCount;			/* DS:8D78 */
extern int watchTextsUsed;			/* DS:A588 */
extern int currentWatch;			/* DS:A58A */
extern int watchCount;				/* DS:A58C */
extern unsigned watchTexts, watchStarts;	/* DS:A58E A590 */
extern int firstWatch;				/* DS:2ABC */

extern unsigned imageSize(void far *image);			/* 0AAB:0015 */
extern void OVR_NEW_DATA(void far *image, unsigned size);
extern void refreshStatus(int how);				/* 03FF:02B1: draws the last line when statusText is another one */
extern void openNotes(int withText);				/* 11F4:0C81 */
extern int saveEditors(int unasked);				/* 11F4:2B92: 0 when the user stops it */
extern int editorFlags(windowHandle window);			/* 120A:0602 */
#define TEXT_CHANGED	1
extern int runFileDialog(char *to, char *pattern, char *extension, void far *dialog);	/* 11EC:1C3F */
extern int goToDirectory(char *path);				/* 1219:0462 */
extern void readTransfers(void);				/* 12AB:0300 */
extern void updateMenuTitles(void);				/* 12AB:0010 */
extern void deleteAllBreaks(void);				/* 1197:0165 */
extern void restoreDebugger(void);				/* 11C2:04E8 */
extern void closeMenus(int level);				/* 124A:1912 */
extern void showProjectWindow(void);				/* 125F:031C */
extern void C45_LONGJUMP(void far *frame, int result);

char projectOpen;
char timesOfClosing;				/* commandCloseProject() is at work */
unsigned check;
int contextFile;				/* the file that is read or written */
char anyProjectLoaded;
int noNameChosen;
char pchFileName[80];
unsigned buffer;				/* handle, or 0 */
unsigned placeInBuffer;
char configurationFile[80];
int oldProjectCheck;				/* check sums of what is in the files */
char contextDesktopName[80];
unsigned bufferLimit;				/* up to where it is filled; when a file is written: its size, or 0 before the first byte */
int freeFlag;					/* match: nothing uses these two bytes */
int sumOfConfig;
int screenSmallLetters;
char far *currentName;				/* for the messages */

/* ---- check sum */

static void near addToCheck(char c)
{
	int i = 8;

	check = (unsigned char)c ^ check;
	while (i--)
		if (check & 1) check = check >> 1 ^ POLYNOMIAL;
		else check = check >> 1;
}

static int near checkOfList(register struct section *list)
{
	register struct option *option;
	unsigned size;
	char *p;
	char far *data;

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
static void near readAll(int file, char far *to, register int size)
{
	if (readBytes(file, to, size) != size) {
		showFatal(unexpectedEnd, currentName);
		C45_LONGJUMP(&catches[catchDepth], 1);
	}
}

/* ---- reading */

static struct option *near findOption(int id, register struct option *option)
{
	for (; option->id != END_OF_LIST; option++)
		if (option->id == id) return option;
	return 0;
}

static struct section *near findSection(int id, register struct section *list)
{
	for (; list->id != END_OF_LIST; list++)
		if (list->id == id) return list;
	return 0;
}

/* is it the right kind of file? Returns SAME_VERSION, OTHER_VERSION when the user takes a file with another minor version, or 0 */
static int near checkTitle(register int file, register char *title, int version)
{
	int found;
	char text[82];

	readAll(file, text, textLength(title) + 1);
	if (compareTexts(text, title) == 0) {
		readAll(file, text, MARK_SIZE);
		if (compareTexts(text, fileMark) == 0) {
			readAll(file, (char far *)&found, sizeof(int));
			if ((found & 0xFF00) == (version & 0xFF00)) {
				if ((found & 0xFF) == (version & 0xFF)) return SAME_VERSION;
				if (showNoticeBox(NK_WARNING | NK_YES_NO, minorVersion, FILE_NAME_NEXT, currentName, useAnywayAsk, 0L) == ANSWER_YES) return OTHER_VERSION;
				return 0;
			}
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
	else if ((result = checkTitle(contextFile, title, version)) == 0 && buffer != 0) closeContext(contextFile);
	catchDepth--;
	return result;
}

/* an option that has grown gets zeros behind the old value; one that is not known is left out */
static int near readOptions(struct option *list)
{
	struct { int id; unsigned size; } head;
	char *data;
	register struct option *option;
	register unsigned size;

	if (list == 0) return 1;
	if (CATCH_ERROR()) {
		catchDepth--;
		return 0;
	}
	for (;;) {
		readAll(contextFile, (char far *)&head, HEAD_SIZE);
		if (head.id == END_OF_LIST) break;
		if ((option = findOption(head.id, list)) != 0) {
			RTL_MEMSET(data = option->data, 0, size = option->size);
			if (head.size < size) size = head.size;
			readAll(contextFile, data, size);
			skipBytes(contextFile, head.size - size);
		}
		else skipBytes(contextFile, head.size);
	}
	catchDepth--;
	return 1;
}

struct sectionHead { int id; unsigned size; };

static void near readHistory(struct sectionHead *head, struct section *section)
{
	register unsigned block;
	unsigned texts, starts;
	struct historyHead far *from;
	inputField far *field;

	if ((block = allocHandle(head->size)) == NO_HANDLE) return;
	from = lockHandle(block);
	readAll(contextFile, (char far *)from, head->size);
	if ((starts = allocHandle(from->startsSize)) != NO_HANDLE) {
		if ((texts = allocHandle(from->textsSize)) == NO_HANDLE) freeHandle(starts);
		else {
			field = farAddress(section->data);
			field->historyTexts = texts;
			field->historyStarts = starts;
			field->historyCount = from->count;
			RTL_MEMMOVE(handleAddress(texts), (char far *)from + sizeof(struct historyHead), from->textsSize);
			unlockHandle(texts);
			RTL_MEMMOVE(handleAddress(starts), (char far *)from + from->textsSize + sizeof(struct historyHead), from->startsSize);
			unlockHandle(starts);
			unfixHandle(block);
		}
	}
	freeHandle(block);
}

static void near readSavedWindows(register struct sectionHead *head, register int which)
{
	unsigned handle;

	savedSize[which] = 0;
	if ((handle = savedHandle[which] = allocHandle(head->size)) != NO_HANDLE) {
		readAll(contextFile, lockHandle(handle), head->size);
		savedSize[which] = head->size;
		unfixHandle(handle);
		unlockHandle(handle);
	}
}

/* reads the sections of a list; others are left out.
   bug: a section that is not in the list is looked at before the test for 0, at DS:0000 (only read; it does no harm: there is a 0) */
static int near readSections(struct section *list)
{
	struct sectionHead head;
	char far *data;
	register struct section *section;
	register unsigned size;

	if (CATCH_ERROR()) {
		catchDepth--;
		return 0;
	}
next:
	readAll(contextFile, (char far *)&head, HEAD_SIZE);
	if (head.id != END_OF_LIST) {
		section = findSection(head.id, list);
		if (IS_HISTORY(section->id)) readHistory(&head, section);
		else if (section != 0)
			switch (head.id) {
			case IDE_OPTIONS:
			case PROJECT_OPTIONS:
				readOptions((struct option *)section->data);
				goto next;
			case EDITOR_KEYS:
			case TRANSFER_ITEMS:
			case COLOUR_TABLES:
			case PROJECT_DATE:
				OVR_NEW_DATA(section->data, head.size);
				readAll(contextFile, OVR_ENSURE_IMAGE_LOADED(section->data), head.size);
				goto next;
			case PROJECT_NOTES: {
				char far *place;
				unsigned block;
				if ((place = extendOutputList(&outputText, head.size)) != 0) {
					block = FP_SEG(place);
					readAll(contextFile, (char far *)lockHandle(block) + FP_OFF(place), head.size);
					unfixHandle(block);
					unlockHandle(block);
				}
				goto next;
			}
			case PROJECT_ITEMS:
			case PROJECT_FILES:
			case PROJECT_TEXTS:
			case WINDOWS_OF_FILES: {
				unsigned handle = *(unsigned *)section->data = allocHandle(head.size);
				if (handle != NO_HANDLE) {
					readAll(contextFile, lockHandle(handle), head.size);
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
				if ((place = extendOutputList(&outputText, head.size)) != 0) {
					block = FP_SEG(place);
					readAll(contextFile, (char far *)lockHandle(block) + FP_OFF(place), head.size);
					unfixHandle(block);
					unlockHandle(block);
				}
				goto next;
			}
			case WATCH_TEXTS:
				resizeHandle(watchTexts, head.size);
				readAll(contextFile, handleAddress(watchTexts), head.size);
				watchTextsUsed = head.size;
				goto next;
			case WATCH_LIST: {
				unsigned length;
				readAll(contextFile, (char far *)&firstWatch, sizeof(int));
				readAll(contextFile, (char far *)&currentWatch, sizeof(int));
				length = head.size - sizeof(int) - sizeof(int);
				watchCount = length / sizeof(int);
				resizeHandle(watchStarts, length);
				readAll(contextFile, handleAddress(watchStarts), length);
				goto next;
			}
			case BREAKPOINT_LIST: {
				unsigned table = breakpointTable;
				resizeHandle(table, head.size);
				readAll(contextFile, handleAddress(table), head.size);
				breakpointCount = (blockSize(table) - 2) / sizeof(struct breakpointRecord) - 1;
				goto next;
			}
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

static int near createFile(register char *name, register char *title, int version)
{
	int length;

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

	for (; !failed; option++)
		if (option->id != END_OF_LIST)
			failed = !writeBytes(contextFile, (char far *)option, HEAD_SIZE) || !writeBytes(contextFile, option->data, option->size);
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
static int near writeHistory(register struct section *section)
{
	unsigned texts;
	register unsigned starts;
	int good;
	struct historyHead head;
	inputField far *field;

	field = farAddress(section->data);
	starts = field->historyStarts;
	texts = field->historyTexts;
	head.count = field->historyCount;
	if (starts != 0) {
		head.startsSize = blockSize(starts);
		head.textsSize = blockSize(texts);
		section->size = head.startsSize + head.textsSize + sizeof(struct historyHead);
		if (!writeBytes(contextFile, (char far *)section, HEAD_SIZE)) return -1;
		if (!writeBytes(contextFile, (char far *)&head, sizeof(struct historyHead))) return -1;
		good = writeBytes(contextFile, lockHandle(texts), head.textsSize);
		unfixHandle(texts);
		unlockHandle(texts);
		if (!good) return -1;
		good = writeBytes(contextFile, lockHandle(starts), head.startsSize);
		unfixHandle(starts);
		unlockHandle(starts);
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
			if (saveHistories) failed = writeHistory(section);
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
		case TRANSFER_ITEMS:
		case PROJECT_DATE:
			section->size = imageSize(section->data);
			failed = !WRITE_HEAD() || !WRITE_DATA(OVR_ENSURE_IMAGE_LOADED(section->data));
			break;
		case PROJECT_NOTES:
			if (notesEditor != 0 && CallEditor(notesEditor, ED_COUNT_LINES_COMMAND)) {
				int text;
				char far *data;
				int block;

				outputText = 0;
				CallEditor(notesEditor, ED_WRITE_TEXT_FILE, OUTPUT_LIST);
				text = outputText;
				while (!failed && text != 0) {
					block = text;
					data = detachFirstBlock(&text);
					section->size = blockSize(block) - FP_OFF(data);
					data = (char far *)lockHandle(block) + FP_OFF(data);
					failed = !WRITE_HEAD() || !WRITE_DATA(data);
					freeHandle(block);
				}
				if ((outputText = text) != 0) clearOutputList(&outputText);
			}
			break;
		case PROJECT_ITEMS:
		case PROJECT_FILES:
		case PROJECT_TEXTS:
		case WINDOWS_OF_FILES:
			if ((unsigned *)section->data == &desktopWindows) packWindows();
			if (*(unsigned *)section->data != 0) {
				section->size = blockSize(*(unsigned *)section->data);
				failed = !WRITE_HEAD() || !WRITE_DATA(lockHandle(*(unsigned *)section->data));
				unfixHandle(*(unsigned *)section->data);
				unlockHandle(*(unsigned *)section->data);
			}
			break;
		case CLOSED_WINDOWS:
			if (savedHandle[0] != 0 && savedSize[0] != 0) {
				section->size = savedSize[0];
				failed = !WRITE_HEAD();
				if (!failed) {
					failed = !WRITE_DATA(lockHandle(savedHandle[0]));
					unfixHandle(savedHandle[0]);
					unlockHandle(savedHandle[0]);
				}
			}
			break;
		case DESKTOP_WINDOWS:
			if (savedHandle[1] != 0 && savedSize[1] != 0) {
				section->size = savedSize[1];
				failed = !WRITE_HEAD();
				if (!failed) {
					failed = !WRITE_DATA(lockHandle(savedHandle[1]));
					unfixHandle(savedHandle[1]);
					unlockHandle(savedHandle[1]);
				}
			}
			break;
		case CLIPBOARD_TEXT:
			if (CallEditor(clipboardEditor, ED_COUNT_LINES_COMMAND) && saveClipboard) {
				int text;
				char far *data;
				int block;

				outputText = 0;
				CallEditor(clipboardEditor, ED_WRITE_TEXT_FILE, OUTPUT_LIST);
				text = outputText;
				while (!failed && text != 0) {
					block = text;
					data = detachFirstBlock(&text);
					section->size = blockSize(block) - FP_OFF(data);
					data = (char far *)lockHandle(block) + FP_OFF(data);
					failed = !WRITE_HEAD() || !WRITE_DATA(data);
					freeHandle(block);
				}
				if ((outputText = text) != 0) clearOutputList(&outputText);
			}
			break;
		case WATCH_TEXTS: {
			char far *data;

			if (!saveWatches) break;
			data = handleAddress(watchTexts);
			section->size = blockSize(watchTexts);
			failed = !WRITE_HEAD() || !WRITE_DATA(data);
			break;
		}
		case WATCH_LIST: {
			char far *data;
			unsigned size;

			if (!saveWatches) break;
			data = handleAddress(watchStarts);
			size = blockSize(watchStarts);
			section->size = size + 2 * sizeof(int);
			failed = !WRITE_HEAD() || !writeBytes(contextFile, (char far *)&firstWatch, sizeof(int)) ||
				 !writeBytes(contextFile, (char far *)&currentWatch, sizeof(int)) || !writeBytes(contextFile, data, size);
			break;
		}
		case BREAKPOINT_LIST: {
			char far *data;

			if (!saveBreakpoints) break;
			data = handleAddress(breakpointTable);
			section->size = (breakpointCount + 1) * sizeof(struct breakpointRecord) + 2;
			failed = !WRITE_HEAD() || !WRITE_DATA(data);
			break;
		}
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
	if (screenSize > 25 && _DX & (VA_EGA | VA_VGA)) {
		screenSmallLetters = 1;
		if (_DX & VA_EGA) screenSize = 43;
		else screenSize = 50;
	}
	else screenSize = 25;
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

int projectChangesToSave(void)
{
	return listUnequal(listOfFile(PROJECT_LIST), oldProjectCheck) || mustSaveProject || editorFlags(notesEditor) & TEXT_CHANGED;
}

/* bug: returns an unset number when the file cannot be made (only read) */
int saveConfig(void)
{
	int good;

	statusText = savingConfigStatus;
	refreshStatus(-1);
	if (createFile(configurationFile, configTitle, configVersion))
		if ((good = writeSections(sections)) == 1) sumOfConfig = checkOfList(sections);
	return good;
}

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

/* ---- the desktop */

static void near desktopNameOf(char *to, char *name)
{
	splitName(name);
	copyText(pathSuffix, ".DSK");
	joinName(to);
}

/* windowsToo: first makes the records of the windows that are open; closeWindows: then closes them */
void saveDesktopFile(int closeWindows, register int windowsToo)
{
	if (windowsToo) saveAll(0);
	if (*projectName != 0) {
		statusText = savingDesktopStatus;
		refreshStatus(-1);
		if (createFile(contextDesktopName, contextTitle, contextVersion)) writeSections(listOfFile(DESKTOP_LIST));
		if (closeWindows && windowsToo) saveAll(1);
	}
}

/* before the project `name` is opened: the windows go only when it has a desktop of its own */
static void near leaveDesktop(register char *name)
{
	char found = 0;
	char desktop[80];

	if (*name != 0) {
		desktopNameOf(desktop, name);
		if (fileExists(desktop))
			if (openForReading(desktop, contextTitle, contextVersion)) {
				found = 1;
				closeContext(contextFile);
			}
		saveDesktopFile(found, 1);
		dropLists(1);
	}
}

/* ---- the project */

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

void readDesktopOf(register char *name)
{
	struct saved far *record;
	struct windowState state;

	statusText = loadingDesktopStatus;
	refreshStatus(-1);
	if (!fileExists(name)) return;
	if (!openForReading(name, contextTitle, contextVersion)) return;
	readSections(listOfFile(DESKTOP_LIST));
	if (outputText != 0) {
		CallEditor(clipboardEditor, ED_LOAD_TEXT_FILE, OUTPUT_LIST);
		clearOutputList(&outputText);
		if ((record = getRecord(1, EDITOR_WINDOW, SAVED_CLIPBOARD)) != 0) {
			RTL_MEMMOVE(&state, farAddress(ADDRESS(FP_SEG(record), FP_OFF(record) + sizeof(struct saved))), sizeof(struct windowState));
			applyToWindow(clipboardEditor, &state);
			saveWindow(clipboardEditor);
		}
	}
	closeContext(contextFile);
}

#define NOT_OPENED	0		/* what openProject() has done */
#define OPENED		1
#define STOPPED		2		/* by the user */

/* closes the project that is open, and opens this one, or a new one when there is no such file. Returns a command */
static int near openProject(char *name, register int *result)
{
	int version;
	char desktop[80], path[80];

	if (splitName(copyText(path, name)) & HAS_WILDCARD)
		if (runFileDialog(path, path, ".PRJ", &openProjectDialog) == -1) {
			noNameChosen = 1;
			return DONE;
		}
	if (*projectName != 0 && autoSaveDesktop && !saveEditors(0)) {
		*result = STOPPED;
		return -1;
	}
	restoreDebugger();
	*result = OPENED;
	if (*projectName != 0) {
		packWholeProject();
		if (autoSaveProject) saveProject();
		if (autoSaveDesktop) leaveDesktop(path);
		closeAllPools();
	}
	commandRemoveWatches();
	deleteAllBreaks();
	fullPath(projectName, path);
	splitName(projectName);
	STRING_COPY(pathSuffix, ".SYM");
	joinName(pchFileName);
	STRING_COPY(pathSuffix, ".DSK");
	STRING_APPEND(STRING_COPY(desktop, pathName), pathSuffix);
	if (projectOpen)
		if (fileExists(desktop)) fullPath(contextDesktopName, desktop);
		else STRING_APPEND(STRING_COPY(contextDesktopName, systemPath), desktop);
	else joinName(contextDesktopName);
	if (fileExists(path)) {
		statusText = loadingProjectStatus;
		refreshStatus(-1);
		if ((version = openForReading(path, projectFileTitle, projectVersion)) != 0) {
			outputText = 0;
			if (readSections(listOfFile(PROJECT_LIST))) {
				openNotes(outputText != 0);
				nameResults();
				closeContext(contextFile);
				readDesktopOf(contextDesktopName);
				oldProjectCheck = checkOfList(listOfFile(PROJECT_LIST));
				mustSaveProject = version == OTHER_VERSION;
				if (mustSaveProject) {
					findATranslator("R~esource Compiler", 0);
					findATranslator("~Import Librarian", 0);
				}
				anyProjectLoaded = 1;
				readTransfers();
				updateMenuTitles();
				return reopenAllKept();
			}
		}
		*projectName = 0;
		commandCloseProject();
		*result = NOT_OPENED;
	}
	else mustSaveProject = 1;
	openNotes(outputText != 0);
	return -1;
}

/* a project with a name of its own; goes to its directory */
int loadProjectByName(char *name)
{
	int command, result;
	char directory[80];

	projectOpen = 0;
	command = openProject(name, &result);
	if (result == OPENED) {
		splitName(projectName);
		STRING_APPEND(STRING_COPY(directory, pathDrive), pathDirectory);
		goToDirectory(directory);
	}
	return command;
}

/* without a project the IDE has TCDEF.DPR for one.
   bug: a call from openProject(), when that file is not good, only takes 1 from timesOfClosing, so after the end it is -1 and the command does
   nothing more than this (only read) */
int commandCloseProject(void)
{
	register int command = DONE;
	int result;
	char name[80];

	if (!(int)timesOfClosing) {
		timesOfClosing++;
		closeMenus(-1);
		if (fileExists("TCDEF.DPR")) fullPath(name, "TCDEF.DPR");
		else STRING_APPEND(STRING_COPY(name, systemPath), "TCDEF.DPR");
		projectOpen = 1;
		command = openProject(name, &result);
		if (result != STOPPED) {
			projectOpen = 1;
			showProjectWindow();
		}
	}
	else projectOpen = 1;
	timesOfClosing--;
	return command;
}

int commandOpenProject(void)
{
	noNameChosen = 0;
	loadProjectByName("*.PRJ");
	if (noNameChosen) return DONE;
	applyNewValues();
	showProjectWindow();
	return 0x12;
}

/* ---- all of them */

int saveFilesAndDesktop(register int how, int windowsToo)
{
	if (autoSaveProject) saveProject();
	if (how & ASK_FOR_FILES || autoSaveFiles)
		if (!saveEditors(how & ASK_FOR_FILES ? 0 : 1)) return -1;
	if (how & SAVE_DESKTOP && autoSaveDesktop) saveDesktopFile(0, windowsToo);
	if (autoSaveEnvironment && listUnequal(sections, sumOfConfig) && !saveConfig()) {
		if (showNoticeBox(NK_ERROR | NK_YES_NO, configSaveError, continueAsk, 0L) != ANSWER_YES) return -1;
		sumOfConfig = checkOfList(sections);
	}
	return 0;
}

/* ---- former inputs */

static void near dropHistory(inputField far *field)
{
	register unsigned starts, texts;
	inputField far *p;

	p = farAddress(field);
	starts = p->historyStarts;
	texts = p->historyTexts;
	p->historyCount = 0;
	p->historyStarts = 0;
	p->historyTexts = 0;
	if (starts != 0) freeHandle(starts);
	if (texts != 0) freeHandle(texts);
}

void dropHistories(void)
{
	register struct section *section;
	register int id;

	for (section = listOfFile(DESKTOP_LIST); (id = section->id) != END_OF_LIST; section++)
		if (IS_HISTORY(id)) dropHistory((inputField far *)section->data);
	dropHistory(&enterNewLineNumberField);
	dropHistory(&directoryNameField);
}

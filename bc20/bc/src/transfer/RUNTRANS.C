/* target: ovr182 */
/* opts: -mm -p -Y -O -Z -d -y */
/* in 3.0: 56 at 0000 */
/* opts in 3.0: -y */
/* RUNTRANS.C: the transfer programs: the system menu's items for them, the macros of their command lines, how they run and what
   becomes of their output, and the dialogs of Options|Transfer.

   The output goes to a file, PIPE. $CAP EDIT shows that in an editor window. $CAP MSG() gives it to a filter, a program that reads it and
   writes to a second file, FILT, what the message window shall have: see runProgramOf() */
#include <dos.h>
#include "NAMES30.H"
#include "RTL.H"
#include "HANDLES.H"
#include "HEAPPOOL.H"
#include "FILENAME.H"
#include "FILES.H"
#include "IDETEXT.H"
#include "SCREEN.H"
#include "KEYS.H"
#include "EDITOR.H"
#include "NOTICE.H"
#include "TEXTS.H"
#include "OPTIONS.H"
#include "MESSAGE.H"
#include "PROJECT.H"
#include "BUILD.H"
#include "DIALOGS.H"
#include "DIALOG.H"
#include "IDEWIN.H"
#include "SAVEDWIN.H"
#include "MENUS.H"
#include "MENUCMDS.H"
#include "IDEMEM.H"
#include "IDEMAIN.H"
#include "TRANSFER.H"
#include "EDBUFFER.H"
#include "COMPILER.H"
#include "NUMTEXT.H"
#include "PARSENUM.H"
#include "SHORTNAM.H"
#include "PROJFILE.H"
#include "MSGWIN.H"
#include "MAINLOOP.H"
#include "VERSION.H"

#ifdef TC101
#define NEAR_20				/* a function that only 2.0 has made near */
#else
#define NEAR_20	near
#endif

#ifdef BC30
extern void OVR_NEW_DATA(void far *image, unsigned size);	/* room for other data of this size */
#endif
extern void OVR_STORE_DATA(void far *image, void far *from);	/* the data of an overlay becomes this block */
extern unsigned LOGICAL_COLUMN;		/* of a message, as LOGICAL_LINE and the next two */
#ifdef BC30
#include "COMPRUN.H"			/* for CURRENT_FILE_NAME and CURRENT_FILE_POOL */
#else
extern unsigned CURRENT_FILE_NAME;
extern unsigned far *CURRENT_FILE_POOL;
#endif
extern char far *INCLUDE_OPTION_TEXT_PTR;
extern char far * far pascal RTL_SEARCHPATH(char far *name);

#define MAX_PROGRAMS	16
#define MAX_ARGUMENTS	125			/* DOS takes no more */
#define TITLE_ROOM	40
#define LINE_ROOM	200

/* the record behind the last program begins with the word FFFF */
#define IS_LAST(program)	(*(int far *)&(program) == -1)
#define PROGRAMS	((transferProgram far *)OVR_ENSURE_IMAGE_LOADED(transferPrograms))
/* the bit of a key in keysUsed: its number in the dialog's group */
#define KEY_BIT(key)	(2 << (key) - SHIFT_F2)

#define IS_TEXT(name)	((name) != 0 && *(name) != 0)

/* runMode: what the macros ask for */
#define OUTPUT_TO_EDITOR	1		/* $CAP EDIT */
#define TO_MESSAGES	2		/* $CAP MSG(filter) */
#define NO_SWAP		4		/* $NOSWAP: the IDE's screen stays, with a window over it */
#define ASK_ARGUMENTS	8		/* $PROMPT */
#define FROM_MAKE	0x10		/* a translator: no window */
#define CONFIG_SAVED	0x20		/* $CONFIG: the program may change the configuration file */

#ifdef TC101
static char macroSign = '$';
#endif
int chosenProgram = 0;		/* the item of the menu, or the line of the dialog */
#ifndef TC101
static char pipeName[] = "$$PIPE$$.TC$";
static char filterOutput[] = "$$FILT$$.TC$";
#endif

/* match: public, and in the order that the linker's key gives their names */
char *promptPlace;		/* where $PROMPT stood */
int programHotKey;		/* in the dialog Modify/New: the key that is chosen now */
int kilobytesOfProgram;		/* $MEM(), or -1 */
int readAt;			/* place in fileBlock */
char gotMessages;		/* the last program has put something into the message window */
int transfersCount;		/* the programs, and one more */
#ifndef TC101
int forProjectItem;		/* names of files are those of the project's file that is being made */
#endif
int runMode;			/* OUTPUT_TO_EDITOR ... */
unsigned keysUsed;		/* KEY_BIT() of the keys that programs have */
unsigned fileBlock;		/* handle: what has been read of the filter's output */
char menuNames[MAX_PROGRAMS][41];	/* the texts of the menu; MENUS.C points to them, and to a 17th */
#ifndef TC101
char *macroNow;			/* the place in the line */
#endif
int keyFirst;			/* the key that the program had when the dialog Modify/New was opened */
transferProgram far *listEdited;	/* the copy, while the dialog is open. Its segment is a handle */
int pipeNumber;			/* the file that takes the output: of the program, then of the filter */
char filterFile[PATH_SIZE];	/* the name of the filter, then its whole path */
#ifndef TC101
int cutDepsToo;			/* CUT_DEPENDENCIES */
char macroText[16];		/* the name that is being compared */
#endif
int changedPrograms;		/* transfersCount for the copy */
#ifndef TC101
int lineTrouble;		/* the line has become too long, and the user knows */
int macroWidth;			/* letters of macroText */
#endif
long filterOffset;		/* the place in the filter's output for the next block */
#ifndef TC101
char *firstOfLine;		/* the start of the line that macroNow goes through */
#endif
int bufferSize;			/* bytes in fileBlock */
#ifndef TC101
int cutOutMacro;		/* CUT_MACROS */
#endif

/* where the copy is at this moment */
static transferProgram far *near copyNow(void)
{
	return (transferProgram far *)handleAddress(FP_SEG(listEdited));
}

/* the system menu as it is at this moment, and the item for a program. Before them come About, two commands for the desktop and a line */
#define SYSTEM_MENU	((menu far *)farAddress(&systemMenu))
#ifdef BC30
#define OWN_ITEMS	2		/* the two commands for the desktop have gone to other menus */
#else
#define OWN_ITEMS	4
#endif
#define ITEM_OF(program)	((menuItem far *)farAddress(SYSTEM_MENU->items))[(program) + OWN_ITEMS]

/* puts the programs into the system menu, SideKick before them when it is there */
void updateMenuTitles(void)
{
	int width, item, extra, length, last;
	char edge;
	register int i;
#ifdef BC30
	register char near *tilde;		/* match: menuNames is in DGROUP */
#else
	register char *tilde;
#endif

	item = 0;
	width = 15;
	last = transfersCount - 1;
	extra = last != 0;		/* the line before the programs: not without them (inferred) */
	if (sideKickSegment()) {
		STRING_COPY(menuNames[item++], OVR_ENSURE_IMAGE_LOADED(sideKick));
		ITEM_OF(0).letter = 'S';
		extra = 1;
	}
	for (i = 0; i <= last; i++, item++) {
		STRING_COPY(menuNames[item], PROGRAMS[i].title);
		if ((tilde = (char near *)findCharacter(menuNames[item], '~')) != 0) {
			copyText(tilde, tilde + 1);
			ITEM_OF(item).letter = *tilde;
		}
#ifndef TC101
		else ITEM_OF(item).letter = 0;
#endif
		if ((length = STRING_LENGTH(menuNames[item])) > width) width = length;
	}
	edge = SYSTEM_MENU->left + width + 3;
	SYSTEM_MENU->right = edge;
	SYSTEM_MENU->count = extra + item + OWN_ITEMS - 2;
	edge = SYSTEM_MENU->top + SYSTEM_MENU->count;
	SYSTEM_MENU->bottom = edge;
}

/* ---- the list, changed on a copy */

/* makes the copy, for the dialogs or for one new program */
void beginListEdit(void)
{
	register int size;

	size = imageSize(transferPrograms);
	listEdited = (transferProgram _seg *)allocOwnMemory(size);
	changedPrograms = transfersCount;
	RTL_MEMMOVE(copyNow(), PROGRAMS, size);
}

/* KEEP: the copy becomes the list. The copy is freed */
void finishListChanges(int keep)
{
#ifdef BC30
	register int size;
#endif

	if (!keep) {
		freeHandle(FP_SEG(listEdited));
		return;
	}
#ifdef BC30
	size = farBlockSize(listEdited);
	OVR_NEW_DATA(transferPrograms, size);
	RTL_MEMMOVE(PROGRAMS, farAddress(listEdited), size);
#else
	OVR_STORE_DATA(transferPrograms, listEdited);
#endif
	transfersCount = changedPrograms;
	freeHandle(FP_SEG(listEdited));
}

/* with the record behind the last program. Also finds out which keys are taken */
int countTransferList(transferProgram far *programs)
{
	register int i;
	int key;

	keysUsed = 0;
	for (i = 0; !IS_LAST(((transferProgram far *)farAddress(programs))[i]); i++)
		if ((key = ((transferProgram far *)farAddress(programs))[i].hotKey) != 0) keysUsed |= KEY_BIT(key);
	i++;
	return i;
}

/* counts the programs of the list after it has changed: transfersCount, and keysUsed */
void countInstalledPrograms(void)
{
#ifdef BC30
	transfersCount = countTransferList(PROGRAMS);
#else
	transfersCount = countTransferList(transferPrograms);
#endif
}

/* room for one more record in the copy, before the program AT */
static void NEAR_20 insertProgram(register int at)
{
	register int size;

	size = blockSize(FP_SEG(listEdited));
	resizeHandle(FP_SEG(listEdited), size + sizeof(transferProgram));
	RTL_MEMMOVE(&copyNow()[at + 1], &copyNow()[at], size - (int)&copyNow()[at]);
	changedPrograms++;
}

/* takes the program AT out of the copy; not the record behind the last one */
static void NEAR_20 removeProgram(register int at)
{
	register int size;

	if (!IS_LAST(copyNow()[at])) {
		size = blockSize(FP_SEG(listEdited));
		RTL_MEMMOVE(&copyNow()[at], &copyNow()[at + 1], size - (int)&copyNow()[at + 1]);
		resizeHandle(FP_SEG(listEdited), size - sizeof(transferProgram));
		changedPrograms--;
	}
}

#ifndef TC101
/* ---- the macros. macroNow goes through the line; each macro is cut out, and what it stands for put in */

static void near beginMacros(register int how)
{
	cutOutMacro = (how & CUT_MACROS) != 0;
	cutDepsToo = (how & CUT_DEPENDENCIES) != 0;
	forProjectItem = (how & OF_PROJECT) != 0;
	lineTrouble = 0;
}

#endif

/* 0 when they are equal; capitals and small letters are the same */
static int NEAR_20 lettersDiffer(REGISTER_20 char *a, REGISTER_20 char *b, REGISTER_101 int count)
{
	while (count != 0) {
		if (RTL_TOUPPER(*a) != RTL_TOUPPER(*b)) return 1;
		count--;
		a++;
		b++;
	}
	return 0;
}

#ifdef TC101
/* ---- the macros of 1.01: each is cut out where it stands, and what it stands for put in */

/* cuts so many letters at AT, and puts the text there */
static void replaceText(register char *at, register char *text, int cut)
{
	copyText(at, at + cut);
	RTL_MEMMOVE(at + textLength(text), at, textLength(at) + 1);
	RTL_MEMMOVE(at, text, textLength(text));
}

/* copies a macro's name from TEXTS.C, and returns TO */
static char *bringText(char *to, char far *from)
{
	STRING_COPY(to, from);
	return to;
}

#define MACRO_NAME(to, number)	bringText(to, ((char (far *)[MACRO_ROOM])OVR_ENSURE_IMAGE_LOADED(transferMacros))[number])

/* a number for nameFor() from the macro that is the argument of $DRIVE() and its like, without its $. ITS_NAME is for the name */
static int whichName(char *at, char *itsName)
{
	register int i;

	if (*at == macroSign) RTL_MEMMOVE(at, at + 1, STRING_LENGTH(at));
	else return -1;
	for (i = 0; i < 4 && lettersDiffer(at, MACRO_NAME(itsName, i), STRING_LENGTH(itsName)); i++) ;
	return i;
}

/* the whole path of a file: M_EDNAME, M_EXENAME, M_PRJNAME or M_ERRNAME; 0 when there is none. OF_ITEM: the edited file is that of the
   project's item that is being made. TO is only used when the name does not stand somewhere */
static char *nameFor(register char *to, int which, int ofItem)
{
	char source[PATH_SIZE];
	register char *name;

	switch (which) {
	case M_EDNAME:
		if (ofItem) {
			getCurrentFileName(to);
			name = to;
		} else name = whichFile(EDITED_WINDOW);
		break;
	case M_EXENAME:
		splitName(programSource(source));
		if (outputDirectory[0] != 0) STRING_APPEND(STRING_COPY(to, outputDirectory), &slash);
		else *to = 0;
		STRING_APPEND(STRING_APPEND(to, pathName), exeExtension);
		name = to;
		break;
	case M_PRJNAME:
		name = projectName;
		break;
	case M_ERRNAME:
		if (currentLine <= countedLines) {
			writeMessageAsText(currentLine);
			if (CURRENT_FILE_NAME) {
				STRING_COPY(to, ADDRESS(*CURRENT_FILE_POOL, CURRENT_FILE_NAME));
				name = to;
				break;
			}
		}
		name = 0;
		break;
	}
	if (IS_TEXT(name)) {
		fullPath(name, name);
		capitals(name);
	}
	return name;
}

#define CUT_MACRO()	replaceText(--at, "", STRING_LENGTH(word) + 1)

/* puts in what the macros of the line stand for, and sets runMode after them */
int expandMacrosIn(char *line, int ofItem)
{
	char number[6];
	int i;
	windowHandle window;
	char word[16], text[PATH_SIZE], source[PATH_SIZE];
	register char *at;
	register int macro;

	at = line;
	kilobytesOfProgram = -1;
	runMode = 0;
	while ((at = findCharacter(at, macroSign)) != 0) {
		at++;
		for (macro = 0; macro < M_MSG && lettersDiffer(at, MACRO_NAME(word, macro), STRING_LENGTH(word)); macro++) ;
		switch (macro) {
		case M_EDNAME:
		case M_EXENAME:
		case M_PRJNAME:
		case M_ERRNAME:
			replaceText(--at, nameFor(text, macro, ofItem), STRING_LENGTH(word) + 1);
			break;
		case M_NOSWAP:
			CUT_MACRO();
			runMode |= NO_SWAP;
			break;
		case M_LINE:
			unsignedText(EDITOR_RECORD(EDITED_WINDOW)->cursor.line, number);
			replaceText(--at, number, STRING_LENGTH(word) + 1);
			break;
		case M_COL:
			unsignedText(EDITOR_RECORD(EDITED_WINDOW)->cursor.column, number);
			replaceText(--at, number, STRING_LENGTH(word) + 1);
			break;
		case M_ERRLINE:
			number[0] = 0;
			if (currentLine <= countedLines) {
				writeMessageAsText(currentLine);
				unsignedText(LOGICAL_LINE, number);
			}
			replaceText(--at, number, STRING_LENGTH(word) + 1);
			break;
		case M_ERRCOL:
			number[0] = 0;
			if (currentLine <= countedLines) {
				writeMessageAsText(currentLine);
				unsignedText(LOGICAL_COLUMN, number);
			}
			replaceText(--at, number, STRING_LENGTH(word) + 1);
			break;
		case M_TASM:		/* "source,object"; the source is saved */
			CUT_MACRO();
			runMode |= NO_SWAP;
			runMode |= TO_MESSAGES;
			STRING_COPY(filterFile, "TASM2MSG");
			copyText(source, nameFor(source, M_EDNAME, ofItem));
			makeRelative(source);
			replaceText(at, source, 0);
			if (IS_TEXT(source)) {
				at += STRING_LENGTH(source);
				replaceText(at, ",", 0);
				at++;
				splitName(nameFor(text, M_EXENAME, ofItem));
				STRING_APPEND(STRING_COPY(text, pathDrive), pathDirectory);
				splitName(source);
				STRING_APPEND(STRING_APPEND(text, pathName), ".OBJ");
				makeRelative(text);
				replaceText(at, text, 0);
				at += STRING_LENGTH(text);
				if ((window = editorOfFile(source)) != 0 && hasModified(window)) saveEditor(window);
			}
			break;
		case M_SAVE:
			CUT_MACRO();
			while (*at == ' ') RTL_MEMMOVE(at, at + 1, STRING_LENGTH(at));
			for (i = M_ALL; i < MACRO_COUNT && lettersDiffer(at, MACRO_NAME(word, i), STRING_LENGTH(word)); i++) ;
			switch (i - M_ALL) {
			case M_ALL - M_ALL:
				replaceText(at, "", STRING_LENGTH(word));
				saveEditorsTexts(1);
				break;
			case M_CUR - M_ALL:
				replaceText(at, "", STRING_LENGTH(word));
				if (hasModified(EDITED_WINDOW)) saveEditor(EDITED_WINDOW);
				break;
			case M_SAVE_PROMPT - M_ALL:
				replaceText(at, "", STRING_LENGTH(word));
				keepChanged = 1;
				saveEditorsTexts(0);
				keepChanged = 0;
				break;
			}
			break;
		case M_CONFIG:		/* saves the options; the name of their file is put in */
			saveConfig();
			STRING_COPY(text, "TCCONFIG.TC");
			if (!fileExists(text)) STRING_APPEND(STRING_COPY(text, systemPath), "TCCONFIG.TC");
			replaceText(--at, text, STRING_LENGTH(word) + 1);
			runMode |= CONFIG_SAVED;
			break;
		case M_DRIVE:
			CUT_MACRO();
			splitName(nameFor(text, whichName(at, word), ofItem));
			replaceText(at, pathDrive, STRING_LENGTH(word) + 1);
			break;
		case M_DIR:
			CUT_MACRO();
			splitName(nameFor(text, whichName(at, word), ofItem));
			replaceText(at, pathDirectory, STRING_LENGTH(word) + 1);
			break;
		case M_NAME:
			CUT_MACRO();
			splitName(nameFor(text, whichName(at, word), ofItem));
			replaceText(at, pathName, STRING_LENGTH(word) + 1);
			break;
		case M_EXT:
			CUT_MACRO();
			splitName(nameFor(text, whichName(at, word), ofItem));
			replaceText(at, pathSuffix, STRING_LENGTH(word) + 1);
			break;
		case M_PROMPT:
			CUT_MACRO();
			promptPlace = at;
			runMode |= ASK_ARGUMENTS;
			break;
		case M_MEM:
			CUT_MACRO();
			if ((i = findCharacter(at, ')') - at) < 0) i = 0;
			RTL_STRNCPY(word, at, i);
			word[i] = 0;
			replaceText(at, "", i + 1);
			if ((kilobytesOfProgram = parseWord(word, &i)) == 0) kilobytesOfProgram = -1;
			break;
		case M_CAP:
			CUT_MACRO();
			while (*at == ' ') RTL_MEMMOVE(at, at + 1, STRING_LENGTH(at));
			for (i = M_MSG; i < M_ALL && lettersDiffer(at, MACRO_NAME(word, i), STRING_LENGTH(word)); i++) ;
			switch (i - M_MSG) {
			case M_MSG - M_MSG:
				replaceText(at, "", STRING_LENGTH(word));
				filterFile[0] = 0;
				while (*at != ')' && *at != 0) {
					STRING_APPEND_N(filterFile, at, 1);
					RTL_MEMMOVE(at, at + 1, STRING_LENGTH(at));
				}
				if (*at != 0) {
					runMode |= TO_MESSAGES;
					RTL_MEMMOVE(at, at + 1, STRING_LENGTH(at));
				}
				break;
			case M_EDIT - M_MSG:
				replaceText(at, "", STRING_LENGTH(word));
				runMode |= OUTPUT_TO_EDITOR;
				break;
			}
			break;
		}
	}
	return 1;
}
#else
/* copies a text from an overlay with data, and returns TO */
static char *NEAR_20 bringText(register char *to, char far *from)
{
	STRING_COPY(to, OVR_ENSURE_IMAGE_LOADED(from));
	return to;
}

/* cuts so many letters at macroNow, and puts the text there; macroNow goes behind it */
static void near replaceMacro(register char *text, int cut)
{
	int rest, whole;
	register int size;

	if (lineTrouble) return;
	if (cut != 0) copyText(macroNow, macroNow + cut);
	rest = textLength(macroNow);
	size = textLength(text);
	whole = textLength(firstOfLine) + size;
	if (whole + 1 >= LINE_ROOM) {
		showFatal(commandLineTooLong, 0L);
		lineTrouble = 1;
		return;
	}
	RTL_MEMMOVE(macroNow + size, macroNow, rest + 1);
	RTL_MEMMOVE(macroNow, text, size);
	macroNow += size;
}

static void near insertText(char *text)
{
	replaceMacro(text, 0);
}

static void near skipBlanks(void)
{
	while (IS_BLANK(*macroNow)) RTL_MEMMOVE(macroNow, macroNow + 1, STRING_LENGTH(macroNow));
}

/* up to the ) */
static void near cutArgument(void)
{
	char *end;
	register int size;

	size = (end = findCharacter(macroNow, ')')) != 0 ? end - macroNow + 1 : textLength(macroNow);
	replaceMacro("", size);
}

/* the number of the macro that stands at macroNow, with or without its $, or -1. With cutOutMacro it is cut out, else macroNow stays
   on it; where no macro stands macroNow goes one letter on. TABLE: transferMacros, or the words that can follow one of them */
static int near takeMacro(macroName far *table)
{
	register int number, dollar;
	macroName far *p;

	dollar = *macroNow == '$';
	p = OVR_ENSURE_IMAGE_LOADED(table);
	while ((number = p->number) != -1) {
		macroWidth = textLength(bringText(macroText, p++->name));
		if (!lettersDiffer(macroNow + dollar, macroText, macroWidth)) break;
	}
	if (number == -1) macroNow++;
	else if (cutOutMacro) replaceMacro("", macroWidth + dollar);
	return number;
}

/* which file nameFor() names */
#define EDITED_NAME	0
#define PROGRAM_NAME	1
#define PROJECT_NAME	2
#define MESSAGE_NAME	3
#define OUTPUT_NAME	4		/* what is made from the edited file */
#define CONFIG_NAME	M_CONFIG

/* empty when there is none. A whole path, except for OUTPUT_NAME */
static char *near nameFor(register char *to, register int which)
{
	char source[PATH_SIZE];

	switch (which) {
	case EDITED_NAME:
		if (forProjectItem) getCurrentFileName(to);
		else copyText(to, whichFile(EDITED_WINDOW));
		break;
	case PROGRAM_NAME:
#ifdef BC30
		programSource(to);		/* in 3.0 this is the program itself */
#else
		splitName(programSource(to));
		if (outputDirectory[0] != 0) joinText(copyText(to, outputDirectory), &slash);
		else *to = 0;
		joinText(to, pathName);
		joinText(to, outputKind & OUTPUT_DLL ? dllExtension : exeExtension);
#endif
		break;
	case PROJECT_NAME:
		copyText(to, projectName);
		break;
	case MESSAGE_NAME:
#ifdef BC30
		*to = 0;
		if (currentLine <= countedLines) {
			writeMessageAsText(currentLine);
			if (CURRENT_FILE_NAME) STRING_COPY(to, ADDRESS(*CURRENT_FILE_POOL, (unsigned)CURRENT_FILE_NAME));
		}
#else
		if (currentLine <= countedLines) {
			writeMessageAsText(currentLine);
			if (CURRENT_FILE_NAME) STRING_COPY(to, ADDRESS(*CURRENT_FILE_POOL, CURRENT_FILE_NAME));
		} else *to = 0;
#endif
		break;
	case OUTPUT_NAME:
		if (forProjectItem) getCurrentFileName(source);
		else copyText(source, whichFile(EDITED_WINDOW));
		makeRelative(source);
		if (IS_TEXT(source)) {
			splitName(source);
			if (seekItem(source, to) < 0 || !*to) {
				if (STRING_COMPARE(pathSuffix, resourceExtension) != 0) outputName(to, pathName, objectExtension);
				else outputName(to, pathName, compiledResourceExtension);
			}
		} else *to = 0;
		break;
#ifdef BC30
	case CONFIG_NAME:
		STRING_COPY(to, "TCCONFIG.TC");
		if (!fileExists(to)) STRING_APPEND(STRING_COPY(to, systemPath), "TCCONFIG.TC");
		break;
#endif
	}
	if (*to != 0) {
		if (which != OUTPUT_NAME) fullPath(to, to);
		capitals(to);
	}
	return to;
}

static void near insertName(int which)
{
	char name[PATH_SIZE + 2];

	insertText(nameFor(name, which));
}

/* $WRITEMSG(): the messages go to a file.
   bug (read, not run): each line is ended with line feed and carriage return, the wrong way round, so every line but the first begins
   with a carriage return */
static void near writeMessages(register char *name)
{
	int file;
	register int i;

	if ((file = OPEN_FILE(name, NEW_FILE)) < 0) {
		showFatal(cannotCreate, name);
		return;
	}
	for (i = 1; i <= countedLines; i++) {
		writeMessageAsText(i);
		if (writeFile(file, TOKEN_TEXT_BUFFER, STRING_LENGTH(TOKEN_TEXT_BUFFER)) < 0) {
			showFatal(cannotWriteTo, name);
			break;
		}
		if (writeFile(file, "\n\r", 2) < 0) {
			showFatal(cannotWriteTo, name);
			break;
		}
	}
	CLOSE_FILE(file);
}

/* the argument behind a macro, up to the ), goes out of the line. Gives 0 when it does not fit */
static int near takeArgument(char *to, unsigned size)
{
	register char *end;
	register int fits = 1;

	skipBlanks();
	end = findCharacter(macroNow, ')');
	if (end != 0) *end++ = 0;
	if (textLength(macroNow) < size) copyText(to, macroNow);
	else fits = 0;
	if (end != 0) copyText(macroNow, end);
	else *macroNow = 0;
	return fits;
}

/* $DRIVE(), $DIR(), $NAME() and $EXT(): the argument is a macro for a name */
static void near insertPart(int part)
{
	char name[PATH_SIZE + 2];
	register char *text;

	switch (part) {
	case HAS_DRIVE:
		text = pathDrive;
		break;
	case HAS_DIRECTORY:
		text = pathDirectory;
		break;
	case HAS_NAME:
		text = pathName;
		break;
	case HAS_EXTENSION:
		text = pathSuffix;
		break;
	}
	if (*macroNow == '$') {
		splitName(nameFor(name, takeMacro(transferMacros)));
		cutArgument();
		insertText(text);
	}
}

/* ---- a function for each macro, in the order of transferMacros */

static void near doEdName(void)
{
	insertName(EDITED_NAME);
}

static void near doExeName(void)
{
	insertName(PROGRAM_NAME);
}

static void near doPrjName(void)
{
	insertName(PROJECT_NAME);
}

static void near doErrName(void)
{
	insertName(MESSAGE_NAME);
}

static void near doOutName(void)
{
	insertName(OUTPUT_NAME);
}

static void near doNoSwap(void)
{
	runMode |= NO_SWAP;
}

static void near doLine(void)
{
	char number[6];

	number[0] = 0;
	if (EDITED_WINDOW) unsignedText(EDITOR_RECORD(EDITED_WINDOW)->cursor.line, number);
	insertText(number);
}

static void near doColumn(void)
{
	char number[6];

	number[0] = 0;
	if (EDITED_WINDOW) unsignedText(EDITOR_RECORD(EDITED_WINDOW)->cursor.column, number);
	insertText(number);
}

static void near doErrLine(void)
{
	char number[6];

	number[0] = 0;
	if (currentLine <= countedLines) {
		writeMessageAsText(currentLine);
		unsignedText(LOGICAL_LINE, number);
	}
	insertText(number);
}

static void near doErrColumn(void)
{
	char number[6];

	number[0] = 0;
	if (currentLine <= countedLines) {
		writeMessageAsText(currentLine);
		unsignedText(LOGICAL_COLUMN, number);
	}
	insertText(number);
}

/* "source,object"; the source is saved */
static void near doTasm(void)
{
	windowHandle window;
	char source[PATH_SIZE], object[PATH_SIZE + 2];

	runMode |= NO_SWAP | TO_MESSAGES;
	STRING_COPY(filterFile, "TASM2MSG");
	nameFor(source, EDITED_NAME);
	makeRelative(source);
	insertText(source);
	if (IS_TEXT(source)) {
		insertText(",");
		splitName(source);
		if (isListed()) objectNameOf(object, pathName);
		else if (seekItem(source, object) < 0 || !object[0]) outputName(object, pathName, objectExtension);
		insertText(object);
		if ((window = editorOfFile(source)) != 0 && hasModified(window)) saveEditor(window);
	}
}

static void near doSave(void)
{
	skipBlanks();
	switch (takeMacro(saveMacros)) {
	case M_ALL:
		saveEditorsTexts(1);
		break;
	case M_CUR:
		if (hasModified(EDITED_WINDOW)) saveEditor(EDITED_WINDOW);
		break;
	case M_PROMPT:
		keepChanged = 1;
		saveEditorsTexts(0);
		keepChanged = 0;
		break;
	}
}

#ifdef BC30
/* saves the options, and puts in the name of their file */
static void near doConfig(void)
{
	saveConfig();
	runMode |= CONFIG_SAVED;
	insertName(CONFIG_NAME);
}
#else
/* saves the options. The name of the file is found, and then not used */
static void near doConfig(void)
{
	char name[PATH_SIZE + 2];

	saveConfig();
	STRING_COPY(name, "TCCONFIG.TC");
	if (!fileExists(name)) STRING_APPEND(STRING_COPY(name, systemPath), "TCCONFIG.TC");
	runMode |= CONFIG_SAVED;
}
#endif

static void near doDrive(void)
{
	insertPart(HAS_DRIVE);
}

static void near doDirectory(void)
{
	insertPart(HAS_DIRECTORY);
}

static void near doName(void)
{
	insertPart(HAS_NAME);
}

static void near doExtension(void)
{
	insertPart(HAS_EXTENSION);
}

static void near doPrompt(void)
{
	promptPlace = macroNow;
	runMode |= ASK_ARGUMENTS;
}

static void near doMemory(void)
{
	int ok;
	char number[20];

	if (!takeArgument(number, sizeof number) || (kilobytesOfProgram = parseWord(number, &ok)) == 0) kilobytesOfProgram = -1;
}

static void near doCapture(void)
{
	skipBlanks();
	switch (takeMacro(captureMacros)) {
	case M_MSG:
		if (takeArgument(filterFile, sizeof filterFile)) runMode |= TO_MESSAGES;
		break;
	case M_EDIT:
		runMode |= OUTPUT_TO_EDITOR;
		break;
	}
}

/* for the resource compiler: it translates a source, or puts the resources of the project into the program */
static void near doRc(int last)
{
	windowHandle window;
#ifdef BC30
	char text[PATH_SIZE + 2];
#else
	char text[142];
#endif

	runMode |= NO_SWAP | TO_MESSAGES;
	STRING_COPY(filterFile, "RC2MSG");
	if (resourceWanted) {
		insertText("-R ");
#ifdef BC30
		if (includeDirectories[0] != 0) {
			insertText("-I");
			insertText(includeDirectories);
			insertText(" ");
		}
#else
		STRING_COPY(text, INCLUDE_OPTION_TEXT_PTR);
		if (text[0] != 0) {
			insertText("-I");
			joinText(text, " ");
			insertText(text);
		}
#endif
		if (resText[0] == 0) {
			nameFor(text, EDITED_NAME);
			makeRelative(text);
			splitName(text);
			resourceNameOf(resText, pathName);
		}
		insertText("-FO ");
		makeRelative(resText);
		insertText(resText);
		insertText(" ");
		nameFor(text, EDITED_NAME);
		makeRelative(text);
		insertText(text);
		if ((window = editorOfFile(text)) != 0 && hasModified(window)) saveEditor(window);
	} else {
		if (resText[0] == 0) {
			locateItemWithEnding(compiledResourceExtension, resText, 0L);
			if (resText[0] == 0) {
				locateItemWithEnding(resourceExtension, text, resText);
				if (text[0] != 0 && resText[0] == 0) {
					splitName(text);
					outputName(resText, pathName, compiledResourceExtension);
				}
			}
		}
		if (resText[0] != 0) {
			makeRelative(resText);
			insertText(resText);
			insertText(" ");
		}
		nameFor(text, PROGRAM_NAME);
		makeRelative(text);
		insertText(text);
	}
	if (last) {
		resourceWanted = 0;
		resText[0] = 0;
	}
}

#ifdef BC30
/* for the librarian, which makes the program when it is a library: "library @_TC_.RSP". The file with the names is from makeExe() */
static void near doTlib(void)
{
	char library[PATH_SIZE + 2];

	runMode |= NO_SWAP | TO_MESSAGES;
	STRING_COPY(filterFile, "IMPL2MSG");
	nameFor(library, PROGRAM_NAME);
	makeRelative(library);
	insertText(library);
	insertText(" @_TC_.RSP");
}
#endif

static void near doInclude(void)
{
	insertText(includeDirectories);
}

static void near doLibraries(void)
{
	insertText(libraryDirectories);
}

static void near doDefines(void)
{
	insertText(definesText);
}

/* $DEP() is for the make (BUILD.C), the program does not get it */
static void near doDependencies(void)
{
	if (cutDepsToo) cutArgument();
}

static void near doWriteMessages(void)
{
	char name[PATH_SIZE];

	skipBlanks();
	if (takeArgument(name, sizeof name)) writeMessages(name);
}

/* for the import librarian: "library source". The source is the DLL or the project's module definition file. Gives 0 when that is missing */
static int near doImplib(int last)
{
	char program[PATH_SIZE], library[PATH_SIZE + 2];

	runMode |= NO_SWAP | TO_MESSAGES;
	STRING_COPY(filterFile, "IMPL2MSG");
	nameFor(library, PROGRAM_NAME);
	makeRelative(library);
	copyText(program, library);
	splitName(library);
	copyText(pathSuffix, libraryExtension);
	joinName(library);
	joinText(library, " ");
	insertText(library);
	if (importLibraryKind == LIBRARY_FROM_DLL) insertText(program);
	else if (importLibraryKind == LIBRARY_FROM_DEF) {
		if (defText[0] == 0 && locateItemWithEnding(definitionExtension, defText, 0L) == -1) {
			showFatal(implibNeedsDef, 0L);
			return 0;
		}
		makeRelative(defText);
		insertText(defText);
	}
	if (last) defText[0] = 0;
	return 1;
}

/* puts in what the macros of the line stand for, and sets runMode after them. LAST: the names that were noted for the resource compiler
   or the librarian are not needed again. Gives 0 when the line is of no use */
int expandMacrosIn(char *line, int how, register int last)
{
	int number;

	firstOfLine = macroNow = line;
	kilobytesOfProgram = -1;
	beginMacros(how);
	while ((macroNow = findCharacter(macroNow, '$')) != 0 && !lineTrouble) {
		if ((number = takeMacro(transferMacros)) == -1) continue;
		switch (number) {
		case M_EDNAME: doEdName(); break;
		case M_EXENAME: doExeName(); break;
		case M_PRJNAME: doPrjName(); break;
		case M_ERRNAME: doErrName(); break;
		case M_OUTNAME: doOutName(); break;
		case M_NOSWAP: doNoSwap(); break;
		case M_LINE: doLine(); break;
		case M_COL: doColumn(); break;
		case M_ERRLINE: doErrLine(); break;
		case M_ERRCOL: doErrColumn(); break;
		case M_TASM: doTasm(); break;
		case M_SAVE: doSave(); break;
		case M_CONFIG: doConfig(); break;
		case M_DRIVE: doDrive(); break;
		case M_DIR: doDirectory(); break;
		case M_NAME: doName(); break;
		case M_EXT: doExtension(); break;
		case M_PROMPT: doPrompt(); break;
		case M_MEM: doMemory(); break;
		case M_CAP: doCapture(); break;
		case M_RC: doRc(last); continue;
#ifdef BC30
		case M_TLIB: doTlib(); break;
#endif
		case M_INC: doInclude(); break;
		case M_LIB: doLibraries(); break;
		case M_DEF: doDefines(); break;
		case M_DEP: doDependencies(); break;
		case M_WRITEMSG: doWriteMessages(); break;
		case M_IMPLIB:
			if (!doImplib(last)) return 0;
			break;
		}
	}
	return !lineTrouble;
}

#endif

/* ---- what the filter has written, from pipeNumber through a buffer */
#define READ_SIZE	4096
#define NOTHING_LEFT	0x7F

/* the next byte of the filter's output, or NOTHING_LEFT */
static char NEAR_20 nextByte(void)
{
	if (readAt < bufferSize) return ((char _seg *)handleAddress(fileBlock))[readAt++];
	readAt = 0;
	seekFile(pipeNumber, filterOffset, 0);
	filterOffset += READ_SIZE;
	if ((bufferSize = readFile(pipeNumber, ADDRESS(fileBlock, 0), READ_SIZE)) > 0) return nextByte();
	return NOTHING_LEFT;
}

/* a text of the filter's output, up to its 0.
   bug (read, not run): of a text with SIZE letters or more, SIZE + 1 letters are taken and a 0 is put behind them: two bytes more than
   SIZE. And the byte behind the 0 of a shorter text is cleared too, which for SIZE - 1 letters lies behind the caller's SIZE bytes */
static void NEAR_20 readText(register char *to, REGISTER_20 int size)
{
	while ((*to++ = nextByte()) != 0 && size-- != 0) ;
	if (*to != 0) *to = 0;
}

/* ---- where a program is */

/* puts the directory before the name; 0 when it is not found */
static int NEAR_20 findProgram(register char *name)
{
	char far *found;

	if ((found = RTL_SEARCHPATH(name)) != 0) {
		while (*found != 0) {
			if ((*name = *found++) == '/') *name = slash;
			name++;
		}
		*name = 0;
		return 1;
	}
	return 0;
}

/* finds a .COM, .EXE or .BAT file; for the last the program is COMMAND.COM */
static int NEAR_20 completeProgram(register char *name, REGISTER_20 char *arguments)
{
#ifdef TC101
	char line[80] = "/c ", given[PATH_SIZE];

	STRING_COPY(given, name);
	splitName(name);
	if (!(int)pathSuffix[0]) {
#else
	int parts;
	char line[84], given[PATH_SIZE];

	STRING_COPY(given, name);
	parts = splitName(name);
	if (!(parts & HAS_EXTENSION)) {
#endif
		STRING_APPEND(name, ".COM");
		if (findProgram(name)) return 1;
		STRING_COPY(pathSuffix, ".EXE");
		joinName(name);
		if (findProgram(name)) return 1;
		STRING_COPY(pathSuffix, ".BAT");
		joinName(name);
	}
	if (findProgram(name)) {
		capitals(pathSuffix);
		if (STRING_COMPARE(pathSuffix, ".BAT") == 0) {
#ifdef TC101
			STRING_COPY(arguments, STRING_APPEND(STRING_APPEND(STRING_APPEND(line, name), " "), arguments));
#else
			formatInto(line, "/c %s %s", (char far *)name, (char far *)arguments);
			copyText(arguments, line);
#endif
			STRING_COPY(name, RTL_GETENV(comspecName));
			if (findProgram(name)) return 1;
		} else return 1;
	}
	STRING_COPY(name, given);
	return 0;
}

/* ---- programs by their titles */

void removeTitleTilde(register char *title)
{
	while ((title = findCharacter(title, '~')) != 0) copyText(title, title + 1);
}

/* the number among the translators only, or NOT_THERE */
int numberByTitle(char *title)
{
	char wanted[TITLE_ROOM], other[TITLE_ROOM];
	register int i, number;

	STRING_COPY(wanted, title);
	removeTitleTilde(wanted);
	i = 0;
	number = 0;
	for (; !IS_LAST(PROGRAMS[i]); i++)
		if (PROGRAMS[i].kind & TRANSLATOR) {
			STRING_COPY(other, PROGRAMS[i].title);
			removeTitleTilde(other);
			if (STRING_COMPARE(wanted, other) == 0) return number;
			number++;
		}
	return NOT_THERE;
}

#ifdef TC101
/* the number of the program with this title, a translator, or NOT_THERE */
static int translatorIn(char *title)
{
	char wanted[TITLE_ROOM], other[TITLE_ROOM];
	register int i;

	STRING_COPY(wanted, title);
	removeTitleTilde(wanted);
	for (i = 0; !IS_LAST(PROGRAMS[i]); i++)
		if (PROGRAMS[i].kind & TRANSLATOR) {
			STRING_COPY(other, PROGRAMS[i].title);
			removeTitleTilde(other);
			if (STRING_COMPARE(wanted, other) == 0) return i;
		}
	return NOT_THERE;
}
#else
/* the number of the translator with this title among PROGRAMS, or NOT_THERE */
static int far translatorIn(char *title, transferProgram far *programs)
{
	char wanted[TITLE_ROOM], other[TITLE_ROOM];
	register int i;

	STRING_COPY(wanted, title);
	removeTitleTilde(wanted);
	for (i = 0; !IS_LAST(((transferProgram far *)OVR_ENSURE_IMAGE_LOADED(programs))[i]); i++)
		if (((transferProgram far *)OVR_ENSURE_IMAGE_LOADED(programs))[i].kind & TRANSLATOR) {
			STRING_COPY(other, ((transferProgram far *)OVR_ENSURE_IMAGE_LOADED(programs))[i].title);
			removeTitleTilde(other);
			if (STRING_COMPARE(wanted, other) == 0) return i;
		}
	return NOT_THERE;
}

static int far translatorInMenu(char *title)
{
	return translatorIn(title, transferPrograms);
}

/* The number of a translator among the programs, or NOT_THERE. One that the user has taken out of the menu is put back from
   defaultTranslators, behind the others, if there is room; ASK: only when he agrees */
int findATranslator(register char *title, int ask)
{
	int number;
	transferProgram far *from;
	transferProgram program;
	char question[90];
	register int count;

	if ((number = translatorInMenu(title)) != NOT_THERE) return number;
	if ((number = translatorIn(title, defaultTranslators)) == NOT_THERE) return NOT_THERE;
	if ((count = countTransferList(transferPrograms)) == MAX_PROGRAMS) return NOT_THERE;
	count--;
	if (ask) {
		STRING_COPY(question, title);
		removeTitleTilde(question);
		STRING_APPEND(question, OVR_ENSURE_IMAGE_LOADED(notInstalledAsk));
#ifdef BC30
		if (showNoticeBox(NK_YES_OR_NO, (char far *)question, 0L) == ANSWER_NO) return NOT_THERE;
#else
		switch (showNoticeBox(NK_YES_NO, (char far *)question, 0L)) {
		case ANSWER_CANCEL:
		case ANSWER_NO:
			return NOT_THERE;
		}
#endif
	}
	beginListEdit();
	insertProgram(count);
	from = OVR_ENSURE_IMAGE_LOADED(defaultTranslators);
	program = from[number];
	RTL_MEMMOVE(&copyNow()[count], &program, sizeof program);
	finishListChanges(1);
	return count;
}

#endif

/* ---- running one */
#ifdef TC101
static char pipeName[] = "$$PIPE$$.TC$";
static char filterOutput[] = "$$FILT$$.TC$";
#endif

/* DOS's files 0, 1 and 2 are changed for others, and get back what they were */
#define INPUT	0
#define OUTPUT	1
#define ERRORS	2

/* another number for the same file of DOS */
static int NEAR_20 sameFileAgain(int file)
{
	_AH = 0x45;
	_BX = file;
	return DOS_CALL();
}

static void NEAR_20 makeItThe(int which, int file)
{
	_BX = file;
	_CX = which;
	_AH = 0x46;
	DOS_CALL();
}
#define PUT_BACK(which, copy)	makeItThe(which, copy); CLOSE_FILE(copy)

/* the filter's output begins with this word. Then come: 0 and the name of a file; or 1, line and column as words, and a message */
#define FILTER_MARK	"BI#PIP#OK"
#define FILE_NAME_FOLLOWS	0
#define MESSAGE_FOLLOWS	1
#define FILTER_KILOBYTES	64		/* the memory that a filter gets, as $MEM() gives it for a program */

#ifdef BC30
#define NO_ARGUMENTS	emptyText
#else
#define NO_ARGUMENTS	0
#endif

#define RUNNING_WINDOW	1		/* struct box, IDEWIN.H */
#define CLOSE_RUNNING_WINDOW \
	if (runMode & NO_SWAP && !(runMode & FROM_MAKE)) { \
		dropOpenBox(RUNNING_WINDOW); \
		usePage(page); \
	}

#ifdef BC30
#define FORGET_MESSAGES()	forgetMessages(program + FIRST_PROGRAM, line)
#define NAME_OF_FILE		path
#define SEGMENT_OF_PATH		_SS
#else
#define FORGET_MESSAGES()	forgetMessages(program + FIRST_PROGRAM, keepOldMessages ? (char far *)line : 0L)
#define NAME_OF_FILE		(unsigned)path
#define SEGMENT_OF_PATH		_DS
#endif

#define NEXT_WORD()	((unsigned char)nextByte() + ((unsigned char)nextByte() << 8))

/* its exit code, or below 0 when it did not run. ARGUMENTS 0: those of the program's record */
#ifdef TC101
static int runProgramOf(int program, char *arguments, int mode, int ofItem)	/* MODE: 0 or FROM_MAKE */
#else
static int near runProgramOf(int program, char *arguments, int how)
#endif
{
	int result;
	char kind;
	int input, pipe;
	int number, width;	/* flags for runProgram() and width of the window; later line and column of a message */
	int page;
	unsigned segment;
	char far *parts[2];
	int captured;
	char line[LINE_ROOM], path[PATH_SIZE], text[128];
	register int output, errors;

	captured = gotMessages = 0;
#ifndef TC101
	macroNow = line;
#endif
	parts[0] = text;
	parts[1] = 0;
	if (IS_LAST(PROGRAMS[program])) return -1;
	STRING_COPY(path, PROGRAMS[program].path);
	if (arguments == 0) STRING_COPY(line, PROGRAMS[program].commandLine);
#ifdef TC101
	else STRING_COPY(line, arguments);
#else
	else copyText(line, arguments);
#endif
#ifdef TC101
	if (!expandMacrosIn(line, ofItem)) return -1;
#else
	if (!expandMacrosIn(line, how, 1)) return -1;
#endif
	if (STRING_LENGTH(line) > MAX_ARGUMENTS) {
		showFatal(commandLineTooLong, 0L);
		return -1;
	}
#ifdef TC101
	runMode |= mode;
#endif
	if (!completeProgram(path, line)) {
		showFatal(executableMissing, path);
		return -1;
	}
	/* with a .BAT file as the filter this spoils the line of the program */
	if (runMode & TO_MESSAGES && !completeProgram(filterFile, line)) {
		showFatal(filterMissing, filterFile);
		return -1;
	}
	if (runMode & ASK_ARGUMENTS) {
		((inputField far *)farAddress(&enterProgramParametersField))->text = promptPlace;
		if (showDialog(&parametersDialog) == -1) return -1;
	}
	if (runMode & (OUTPUT_TO_EDITOR | TO_MESSAGES)) {
		output = sameFileAgain(OUTPUT);
		errors = sameFileAgain(ERRORS);
		if ((pipeNumber = OPEN_FILE(pipeName, NEW_FILE)) < 0) {
			CLOSE_FILE(output);
			CLOSE_FILE(errors);
			showFatal(cannotOpenTemporary, filterFile);	/* bug (read, not run): names the wrong file; it means pipeName */
			return -1;
		}
		makeItThe(OUTPUT, pipeNumber);
		makeItThe(ERRORS, pipeNumber);
		captured = 1;
	}
	number = RUN_NOW;
	if (runMode & NO_SWAP) {
		number |= SAME_SCREEN;
		if (!(runMode & FROM_MAKE)) {
			char *tilde;

			page = currentPage();
			STRING_COPY(text, "Running ");
			STRING_COPY(text + 8, PROGRAMS[program].title);
			if ((tilde = findCharacter(text, '~')) != 0) copyText(tilde, tilde + 1);
			width = STRING_LENGTH(text) < 40 ? 40 : STRING_LENGTH(text) + 2;
			fitListWindow(RUNNING_WINDOW, 20, 5, &width, 3, " Transfer ");
			writeAt((width - STRING_LENGTH(text) + 1) >> 1, 2, text);
		}
	}
	if ((result = runProgram(path, line, number, kilobytesOfProgram)) >= 0) {
		if (runMode & (OUTPUT_TO_EDITOR | TO_MESSAGES)) {
			if (runMode & OUTPUT_TO_EDITOR) {
				PUT_BACK(OUTPUT, output);
				PUT_BACK(ERRORS, errors);
				if (programOutputWindow == 0) {
					if (!atMostEditors()) {
						unsigned shown;

						makeEditorRecord(&programOutputWindow);
						seekFile(pipeNumber, 0L, 0);
						CallEditor(programOutputWindow, ED_LOAD_TEXT_FILE, pipeNumber);
						EDITED_WINDOW = programOutputWindow;
						if (windowCount) makeInactive(activeWindow);
						specialText = SAVED_OUTPUT;
						shown = putOnScreen(addWindow(0));
						EDITOR_RECORD(EDITED_WINDOW)->page = shown;
						specialText = 0;
						showLastWindow();
					}
				} else {
					seekFile(pipeNumber, 0L, 0);
					CallEditor(programOutputWindow, ED_LOAD_TEXT_FILE, pipeNumber);
					EDITED_WINDOW = programOutputWindow;
				}
#ifdef TC101
				EDITOR_RECORD(EDITED_WINDOW)->cursor.column = 1;
				EDITOR_RECORD(EDITED_WINDOW)->cursor.line = 1;
				EDITOR_RECORD(EDITED_WINDOW)->corner.line = 1;
				EDITOR_RECORD(EDITED_WINDOW)->corner.column = 1;
#else
				CallEditor(EDITED_WINDOW, ED_HOME_CURSOR);
#endif
				CallEditor(EDITED_WINDOW, ED_FULL_PAINT_SCREEN);
				CLOSE_FILE(pipeNumber);
				deleteFile(pipeName);
				CLOSE_RUNNING_WINDOW;
				if (runMode & CONFIG_SAVED) readConfigurationFromFile();
				checkNewerFiles();
				return result;
			} else {
				input = sameFileAgain(INPUT);
				pipe = pipeNumber;
				if ((pipeNumber = OPEN_FILE(filterOutput, NEW_FILE)) < 0) {
					PUT_BACK(INPUT, input);
					PUT_BACK(OUTPUT, output);
					PUT_BACK(ERRORS, errors);
					CLOSE_FILE(pipe);
					deleteFile(pipeName);
					showFatal(cannotOpenTemporary, filterOutput);
					if (runMode & CONFIG_SAVED) readConfigurationFromFile();
					checkNewerFiles();
					return -1;
				}
				makeItThe(INPUT, pipe);
				makeItThe(OUTPUT, pipeNumber);
				seekFile(INPUT, 0L, 0);
				if (runProgram(filterFile, NO_ARGUMENTS, RUN_NOW | SAME_SCREEN, FILTER_KILOBYTES) >= 0) {
					int first;

					PUT_BACK(INPUT, input);
					PUT_BACK(OUTPUT, output);
					PUT_BACK(ERRORS, errors);
					CLOSE_FILE(pipe);
					deleteFile(pipeName);
					FORGET_MESSAGES();
					segment = SEGMENT_OF_PATH;
					CURRENT_FILE_NAME = NAME_OF_FILE;
					CURRENT_FILE_POOL = &segment;
					gotMessages = 1;
					first = addHeader(program + FIRST_PROGRAM, line) ? countedLines + 1 : 0;
					CURRENT_FILE_NAME = 0;
					CURRENT_FILE_POOL = 0;
					fileBlock = allocHandle(READ_SIZE);
					filterOffset = 0;
					bufferSize = 0;
					readAt = READ_SIZE;
					readText(text, sizeof text);
					if (compareLetters(text, FILTER_MARK, 10) == 0) {
						while ((kind = nextByte()) != NOTHING_LEFT) {
							if (kind == FILE_NAME_FOLLOWS) {
								readText(path, sizeof path);
								capitals(path);
#ifdef BC30
								makeRelative(path);
#endif
							} else if (kind == MESSAGE_FOLLOWS) {
								number = NEXT_WORD();
								width = NEXT_WORD();
								readText(text, sizeof text);
#ifndef TC101
								if (path[0] != 0)
#endif
								{
									CURRENT_FILE_NAME = NAME_OF_FILE;
									CURRENT_FILE_POOL = &segment;
								}
								putMessage(parts, program + FIRST_PROGRAM, 0L, number, width);
								CURRENT_FILE_NAME = 0;
								CURRENT_FILE_POOL = 0;
							}
						}
					}
					freeHandle(fileBlock);
					CLOSE_FILE(pipeNumber);
					deleteFile(filterOutput);
					CLOSE_RUNNING_WINDOW;
					if (runMode & CONFIG_SAVED) readConfigurationFromFile();
					checkNewerFiles();
					if (first) currentLine = first > countedLines ? countedLines : first;
					return result;
				}
				PUT_BACK(INPUT, input);
				PUT_BACK(OUTPUT, output);
				PUT_BACK(ERRORS, errors);
				CLOSE_FILE(pipe);
				deleteFile(pipeName);
				CLOSE_FILE(pipeNumber);
				deleteFile(filterOutput);
				CLOSE_RUNNING_WINDOW;
				if (runMode & CONFIG_SAVED) readConfigurationFromFile();
			}
			checkNewerFiles();
			return result;
		}
	} else if (captured) {
		CLOSE_RUNNING_WINDOW;
		PUT_BACK(OUTPUT, output);
		PUT_BACK(ERRORS, errors);
		CLOSE_FILE(pipeNumber);
		deleteFile(pipeName);
	}
	if (runMode & CONFIG_SAVED) readConfigurationFromFile();
	checkNewerFiles();
	return result;
}

/* ---- for others */

#ifdef TC101
/* the translator with this title, for the make: its exit code, or NOT_THERE */
int startTranslator(char *title, char *line)
{
	register int program;

	if ((program = translatorIn(title)) == NOT_THERE) return NOT_THERE;
	return runProgramOf(program, line, FROM_MAKE, 1);
}
#else
/* where the macro stood in the text: the text behind it, or 0. HOW: with CUT_MACROS it is cut out */
char *findMacroInText(char *text, int wanted, int how)
{
	int number;

	macroNow = text;
	beginMacros(how);
	while ((macroNow = findCharacter(macroNow, '$')) != 0) {
		if ((number = takeMacro(transferMacros)) == -1) continue;
		if (number == wanted) return macroNow;
	}
	return 0;
}

/* a translator, for the make */
int startTranslator(int program, char *line)
{
	runMode = FROM_MAKE;
	return runProgramOf(program, line, CUT_MACROS | CUT_DEPENDENCIES | OF_PROJECT);
}

#endif

/* runs chosenProgram with the command line of its record. Gives the next command: DONE, or the message window when the program
   has left messages */
int runCurrentProgram(void)
{
#ifdef TC101
	runProgramOf(chosenProgram, 0, 0, 0);
#else
#ifdef BC30
	if (!keepOldMessages) startMessages(keepOldMessages);
#endif
	runMode = 0;
	runProgramOf(chosenProgram, 0, CUT_MACROS | CUT_DEPENDENCIES);
#endif
	if (gotMessages) return PART_MESSAGES;		/* the message window is the next to work in */
	return DONE;
}

/* the program that was chosen in the menu, or SideKick. Gives the next command */
static int near runMenuItem(void)
{
	closeMenus(-1);
	if (chosenProgram > transfersCount) return STAY;
	if (sideKickSegment()) chosenProgram--;
	if (chosenProgram == -1) {
		popUpSideKick();
		return DONE;
	}
	return runCurrentProgram();
}

/* an item of the system menu below the line */
int commandRunTransfer(void)
{
	chosenProgram = ((menu far *)farAddress(menuNow))->current - 1 - (OWN_ITEMS - 1u);	/* match: the line, and the others; unsigned, or both numbers become one */
	return runMenuItem();
}

/* runs the program with this hot key, if there is one. Gives the next command, as runCurrentProgram() */
int runProgramByKey(int key)
{
	for (chosenProgram = 0; chosenProgram < transfersCount; chosenProgram++)
		if (PROGRAMS[chosenProgram].hotKey == key) return runCurrentProgram();
	return DONE;
}

/* ---- the dialogs. In the list line 1 is program 0 */

#define NEW_ANSWER	0x1001		/* of the button New */
#define MODIFY_ANSWER	1		/* of the button Modify */

#define OFF	8			/* a bit of CS_DISABLED */

/* the keys that other programs have cannot be chosen */
static void near showFreeKeys(int taken)
{
	choice far *key;
	unsigned count;
	register unsigned i;
	register int bit;

#ifdef BC30
	count = alternateKeys ? ((radioGroup far *)farAddress(&alternateHotKeyGroup))->count
		: ((radioGroup far *)farAddress(&hotKeyGroup))->count;
#else
	count = ((radioGroup far *)farAddress(&hotKeyGroup))->count;
#endif
	bit = 2;
	for (i = 1; i < count; i++) {
#ifdef BC30
		key = alternateKeys ? &((choice far *)farAddress(((radioGroup far *)farAddress(&alternateHotKeyGroup))->choices))[i]
			: &((choice far *)farAddress(((radioGroup far *)farAddress(&hotKeyGroup))->choices))[i];
#else
		key = &((choice far *)farAddress(((radioGroup far *)farAddress(&hotKeyGroup))->choices))[i];
#endif
		if (taken & bit) key->head.state = OFF;
		else key->head.state = 1;	/* not known: why it is not 0 */
		bit = bit << 1;
	}
}

/* The button Edit of Options|Transfer: the dialog Modify/New for chosenProgram, which may be the empty line behind the last one.
   Modify changes the program, New puts another one before it */
int pressedEditProgram(void)
{
	int answer;
	char kind; unsigned count; char title[TITLE_ROOM], path[PATH_SIZE], line[LINE_ROOM];
	register int taken, room;

	if (!IS_LAST(copyNow()[chosenProgram])) {
		STRING_COPY(title, copyNow()[chosenProgram].title);
		STRING_COPY(path, copyNow()[chosenProgram].path);
		STRING_COPY(line, copyNow()[chosenProgram].commandLine);
		programHotKey = copyNow()[chosenProgram].hotKey;
		kind = copyNow()[chosenProgram].kind;
	} else {
		kind = title[0] = path[0] = line[0] = 0;
		programHotKey = 0;
	}
	keyFirst = programHotKey;
	taken = keysUsed;
	if (programHotKey) taken &= ~KEY_BIT(programHotKey);
	showFreeKeys(taken);
	((inputField far *)farAddress(&programTitleField))->text = title;
	((inputField far *)farAddress(&programTitleField))->size = sizeof title;
	((inputField far *)farAddress(&programPathField))->text = path;
	((inputField far *)farAddress(&programPathField))->size = sizeof path;
	((inputField far *)farAddress(&commandLineField))->text = line;
	((inputField far *)farAddress(&commandLineField))->size = sizeof line;
#ifdef BC30
	((checkBox far *)farAddress(transferEditBoxes))->variable = &kind;
	room = countTransferList(listEdited) < MAX_PROGRAMS;
	if (alternateKeys) {
		((radioGroup far *)farAddress(&alternateHotKeyGroup))->variable = &programHotKey;
		((radioGroup far *)farAddress(&alternateHotKeyGroup))->size = sizeof programHotKey;
		((button far *)farAddress(&alternateEditNew))->head.state = room ? 0 : OFF;
		((dialog far *)farAddress(&alternateEditDialog))->standard = room ? &alternateEditNew : &alternateEditModify;
	} else {
		((radioGroup far *)farAddress(&hotKeyGroup))->variable = &programHotKey;
		((radioGroup far *)farAddress(&hotKeyGroup))->size = sizeof programHotKey;
		((button far *)farAddress(&transferEditNew))->head.state = room ? 0 : OFF;
		((dialog far *)farAddress(&transferEditDialog))->standard = room ? &transferEditNew : &transferEditModify;
	}
	if (alternateKeys) answer = showDialog(&alternateEditDialog);
	else answer = showDialog(&transferEditDialog);
	if (answer != -1) {
#else
	((radioGroup far *)farAddress(&hotKeyGroup))->variable = &programHotKey;
	((radioGroup far *)farAddress(&hotKeyGroup))->size = sizeof programHotKey;
	((checkBox far *)farAddress(transferEditBoxes))->variable = &kind;
	room = countTransferList(listEdited) < MAX_PROGRAMS;
	((button far *)farAddress(&transferEditNew))->head.state = room ? 0 : OFF;
	((dialog far *)farAddress(&transferEditDialog))->standard = room ? &transferEditNew : &transferEditModify;
	if ((answer = showDialog(&transferEditDialog)) != -1) {
#endif
		switch (answer) {
		case NEW_ANSWER:
			if (room) insertProgram(chosenProgram);
			else return 0;
			break;
		case MODIFY_ANSWER:
			if (IS_LAST(copyNow()[chosenProgram])) insertProgram(chosenProgram);
			break;
		default:
			return 0;
		}
		STRING_COPY(copyNow()[chosenProgram].title, title);
		STRING_COPY(copyNow()[chosenProgram].path, path);
		STRING_COPY(copyNow()[chosenProgram].commandLine, line);
		copyNow()[chosenProgram].kind = kind;
		copyNow()[chosenProgram].hotKey = programHotKey;
		if (programHotKey) keysUsed = taken | KEY_BIT(programHotKey);
	}
	count = countTransferList(listEdited);
	((listBox far *)farAddress(&programTitlesList))->pane.count = count < MAX_PROGRAMS ? count : MAX_PROGRAMS - 1;
	paintControls();
	return 0;
}

/* the button Delete: chosenProgram leaves the copy, and its key is free again */
int pressedDeleteProgram(void)
{
	int key, count;

	if ((key = copyNow()[chosenProgram].hotKey) != 0) keysUsed &= ~KEY_BIT(key);
	removeProgram(chosenProgram);
	count = countTransferList(listEdited);
	((listBox far *)farAddress(&programTitlesList))->pane.count = count;
#ifndef TC101
	selectThisControl(&programTitlesList);
#endif
	paintControls();
	return 0;
}

/* New makes a second program beside the one that was opened: it must not keep that one's hot key */
int pressedTransferNew(void)
{
	if (programHotKey && programHotKey == keyFirst) {
		showFatal(redefineHotKey, 0L);
		return 0;
	}
	return NEW_ANSWER;
}

int pressedModifyTransfer(void)
{
	return MODIFY_ANSWER;
}

/* the user stays in the field when splitName() finds no part of a name in the path */
int verifyProgramPath(void far *field, register int key, int event)
{
	char path[PATH_SIZE];

	if (!(event & CD_END)) return key;
	STRING_COPY(path, ((inputField far *)farAddress(field))->text);
	if (path[0] != 0 && !splitName(path)) key = 0;
	return key;
}

/* draws a line of the list of titles; the line with the bar becomes chosenProgram */
void showPrograms(void far *list, register int line, REGISTER_20 int event)
{
	char title[TITLE_ROOM];

	if (event & CD_ACTIVE) chosenProgram = line - 1;
	title[0] = 0;
	if (!IS_LAST(copyNow()[line - 1])) STRING_COPY(title, copyNow()[line - 1].title);
	displayListText(list, title, line, event);
}

/* ---- the translators, for the dialog of a project's file; NUMBER counts only them */

int howManyTranslators(void)
{
	register int i, count;

	count = i = 0;
	for (; !IS_LAST(PROGRAMS[i]); i++)
		if (PROGRAMS[i].kind & TRANSLATOR) count++;
	return count;
}

/* TO is not changed when there are fewer translators; so the next */
void copyTranslatorsTitle(int number, char *to)
{
	register int i, count;

	count = i = 0;
	for (; !IS_LAST(PROGRAMS[i]); i++)
		if (PROGRAMS[i].kind & TRANSLATOR) {
			if (count == number) {
				STRING_COPY(to, PROGRAMS[i].title);
				break;
			}
			count++;
		}
}

/* the command line of the translator, which is what an item of the project has as its options when it has none of its own */
void copyTranslatorsOptions(int number, char far *to)
{
	register int i, count;

	count = i = 0;
	for (; !IS_LAST(PROGRAMS[i]); i++)
		if (PROGRAMS[i].kind & TRANSLATOR) {
			if (count == number) {
				STRING_COPY(to, PROGRAMS[i].commandLine);
				break;
			}
			count++;
		}
}

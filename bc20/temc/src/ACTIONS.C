/* ACTIONS.C: what TEMC does for each rule of the grammar: the symbols, the macros and the keys, and
 * the command table that is made of them (see CONFIG.H). The parser calls the act...
 * functions. */
/* opts: -mc -N -d -K -O -Z -G -y */
/* opts101: -mc -d -K -O -Z -G */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>
#include "TEMC.H"
#include "CONFIG.H"

#ifdef TC101
/* match: names for the order of 1.01's data; see TEMC.H */
#define messageText	message
#define notUsedInt	idleFlag
#define keyPrefix	modifier
#define argBlock	arguments
#define symbolHeads	hashChains
#define inTable	currentTable
#define openNames	pushedNames
#define namesEnd	tableEndPos
#define spareAllocation	secondBuffer
#define commands	commandBuffer
#define tableDir	outDirectory
#define keysOfTable	firstKeyInTable
#define nameTable	knownListText
#define codePool	macroCodesPool
#define argumentBytes	parameterBytes
#endif

/* the types of SYMBOL */
#define UNDEFINED	0
#define EDITOR		1	/* a command of the editor: code is its code */
#define MACRO		2	/* code is where its codes are in codePool */

typedef struct symbol {
#ifdef TC101
	char *name;
#else
	int name;		/* offset in nameTable */
#endif
	int type;
	unsigned code;
	struct symbol *next;	/* with the same hash */
} SYMBOL;

typedef struct key {
	char key;		/* a character, or the second byte of an extended key */
	char table;		/* the table of the keys that can follow, or 0 */
	char modifier;		/* NEXT_ */
	char keep;		/* from the old file: the script can change it */
	SYMBOL *macro;
	struct key *next;	/* in the same table */
} KEY;

/* keyPrefix */
#define PLAIN	0
#define SHIFT	1
#define CTRL	2
#define ALT	3

#define NTABLES		10	/* tables 0 and 1, and 8 for the keys that start a sequence */

/* the sizes of the buffers; grow() makes them larger. 1.0x has no grow(). */
unsigned nameSpace = 0x400;
unsigned codeSpace = 0x1000;
unsigned nameStackSpace = 20;
unsigned paramSpace = 0x100;
unsigned commandSpace = 0x400;
int unusedSize = 0x1000;
int spareSize = 0x400;

char msgInvalidKey[] = "Invalid key.";
char msgKeyRedefined[] = "Redefinition of key.";
char msgMacroRedefined[] = "Redefinition of macro '%s'.";
char msgTooMany[] = "Too many commands in block.";
char msgParams[] = "Parameters to a macro call illegal";
char msgUndefined[] = "Undefined symbol '%s'.";
char msgHotKey[] = "Redefiniton of environment hot key.";
#ifdef TC101
char msgAfterReturn[] = "Cannot have two \"SetReturnCode\" macros in the same key binding or macro.";
#else
char msgAfterReturn[] = "Commands after a \"SetReturnCode\" macro.";
#endif

char lastTable = 1;		/* the highest table; in actGoal(), the number of tables */

#ifdef TC101
/* for each code of the old file, the bytes that belong to it; -1 for a text. SetReturnCode is
 * counted in, LiteralChar (OP_LITERAL) is not */
char operandBytes[89] = {
	0, 0, 1, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
	0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, -1
};
#endif

/* a macro that leaves the editor with a command of the environment */
#define RETURN(n) { OP_RETURN, (n) & 0xFF, ((n) >> 8) & 0xFF, OP_END }
#ifdef TC101
#include "NAMES101.H"
#else
char returnMacros[58][4] = {
	RETURN(CMD_EXIT), RETURN(CMD_WRITE_BLOCK), RETURN(CMD_READ_BLOCK),
	RETURN(CMD_GET_FIND_STRING), RETURN(CMD_REPEAT_SEARCH), RETURN(CMD_REPLACE),
	RETURN(CMD_WORD_HELP), RETURN(CMD_PRINT_BLOCK), RETURN(CMD_SAVE_FILE), RETURN(CMD_QUIT),
	RETURN(CMD_NEXT_WINDOW), RETURN(CMD_HELP), RETURN(CMD_LAST_HELP), RETURN(CMD_ZOOM_WINDOW),
	RETURN(CMD_MENU), RETURN(CMD_CLOSE_WINDOW), RETURN(CMD_OPEN_FILE), RETURN(CMD_NEXT_ERROR),
	RETURN(CMD_PREV_ERROR), RETURN(CMD_COMPILE_FILE), RETURN(CMD_MAKE_PROJECT),
	RETURN(CMD_VIEW_USER_SCREEN), RETURN(CMD_RUN_PROGRAM), RETURN(CMD_TRACE), RETURN(CMD_STEP),
	RETURN(CMD_RUN_TO_HERE), RETURN(CMD_MODIFY), RETURN(CMD_SET_BREAKPOINT),
	RETURN(CMD_ADD_WATCH), RETURN(CMD_RESET_PROGRAM), RETURN(CMD_VIEW_CALL_STACK),
	RETURN(CMD_INSPECT), RETURN(CMD_GOTO_WINDOW1), RETURN(CMD_GOTO_WINDOW2),
	RETURN(CMD_GOTO_WINDOW3), RETURN(CMD_GOTO_WINDOW4), RETURN(CMD_GOTO_WINDOW5),
	RETURN(CMD_GOTO_WINDOW6), RETURN(CMD_GOTO_WINDOW7), RETURN(CMD_GOTO_WINDOW8),
	RETURN(CMD_GOTO_WINDOW9), RETURN(CMD_WINDOW_LIST), RETURN(CMD_80), RETURN(CMD_SYSTEM_MENU),
	RETURN(CMD_FILE_MENU), RETURN(CMD_EDIT_MENU), RETURN(CMD_SEARCH_MENU),
	RETURN(CMD_RUN_MENU), RETURN(CMD_COMPILE_MENU), RETURN(CMD_DEBUG_MENU),
	RETURN(CMD_OPTIONS_MENU), RETURN(CMD_WINDOW_MENU), RETURN(CMD_HELP_MENU),
	RETURN(CMD_CLIP_CUT), RETURN(CMD_CLIP_PASTE), RETURN(CMD_CLIP_COPY),
	RETURN(CMD_CLIP_CLEAR), RETURN(CMD_CLIP_SHOW)
};

/* what PREDEF.value stands for in a MACRO. No name has 42. */
char *macros[58] = {
	returnMacros[0], returnMacros[1], returnMacros[2], returnMacros[3], returnMacros[4],
	returnMacros[5], returnMacros[6], returnMacros[7], returnMacros[8], returnMacros[9],
	returnMacros[10], returnMacros[11], returnMacros[12], returnMacros[13], returnMacros[14],
	returnMacros[15], returnMacros[16], returnMacros[17], returnMacros[18], returnMacros[19],
	returnMacros[20], returnMacros[21], returnMacros[22], returnMacros[23], returnMacros[24],
	returnMacros[25], returnMacros[26], returnMacros[27], returnMacros[28], returnMacros[29],
	returnMacros[30], returnMacros[31], returnMacros[32], returnMacros[33], returnMacros[34],
	returnMacros[35], returnMacros[36], returnMacros[37], returnMacros[38], returnMacros[39],
	returnMacros[40], returnMacros[41], returnMacros[42], returnMacros[43], returnMacros[44],
	returnMacros[45], returnMacros[46], returnMacros[47], returnMacros[48], returnMacros[49],
	returnMacros[50], returnMacros[51], returnMacros[52], returnMacros[53], returnMacros[54],
	returnMacros[55], returnMacros[56], returnMacros[57]
};

typedef struct {
	char *name;
	int type;
	int value;		/* EDITOR: the code; MACRO: index in macros */
} PREDEF;

/* the names that a script can use without defining them */
PREDEF predefined[] = {
	{ "FullPaintScreen", EDITOR, 8 },
	{ "PaintScreen", EDITOR, 9 },
	{ "SmartRefreshScreen", EDITOR, 10 },
	{ "CursorRight", EDITOR, 17 },
	{ "CursorLeft", EDITOR, 18 },
	{ "CursorCharRight", EDITOR, 19 },
	{ "CursorCharLeft", EDITOR, 20 },
	{ "CursorUp", EDITOR, 21 },
	{ "CursorDown", EDITOR, 22 },
	{ "WordLeft", EDITOR, 23 },
	{ "WordRight", EDITOR, 24 },
	{ "ScrollScreenUp", EDITOR, 25 },
	{ "ScrollScreenDown", EDITOR, 26 },
	{ "PageScreenUp", EDITOR, 27 },
	{ "PageScreenDown", EDITOR, 28 },
	{ "LeftOfLine", EDITOR, 29 },
	{ "RightOfLine", EDITOR, 30 },
	{ "TopOfScreen", EDITOR, 31 },
	{ "BottomOfScreen", EDITOR, 32 },
	{ "HomeCursor", EDITOR, 33 },
	{ "EndCursor", EDITOR, 34 },
	{ "ToggleInsert", EDITOR, 35 },
	{ "SetInsertMode", EDITOR, 36 },
	{ "DeleteLine", EDITOR, 37 },
	{ "DeleteToEOL", EDITOR, 38 },
	{ "DeleteWord", EDITOR, 39 },
	{ "DeleteChar", EDITOR, 40 },
	{ "BackspaceDelete", EDITOR, 41 },
	{ "SetBlockBeg", EDITOR, 42 },
	{ "SetBlockEnd", EDITOR, 43 },
	{ "HighlightBlock", EDITOR, 44 },
	{ "ToggleHideBlock", EDITOR, 45 },
	{ "MoveToBlockBeg", EDITOR, 46 },
	{ "MoveToBlockEnd", EDITOR, 47 },
	{ "CopyBlock", EDITOR, 48 },
	{ "MoveBlock", EDITOR, 49 },
	{ "DeleteBlock", EDITOR, 50 },
	{ "SetPrevPos", EDITOR, 51 },
	{ "SwapPrevPos", EDITOR, 52 },
	{ "MoveToPrevPos", EDITOR, 53 },
	{ "MoveToMark", EDITOR, 54 },
	{ "SetMark", EDITOR, 55 },
	{ "InsertText", EDITOR, 56 },
	{ "LiteralChar", EDITOR, 57 },
	{ "FixCursorPos", EDITOR, 61 },
	{ "FixScreenPos", EDITOR, 62 },
	{ "CenterFixScreenPos", EDITOR, 63 },
	{ "SetTempPos", EDITOR, 65 },
	{ "MoveToTempPos", EDITOR, 66 },
	{ "IndentBlock", EDITOR, 69 },
	{ "OutdentBlock", EDITOR, 70 },
	{ "ToggleAutoIndent", EDITOR, 71 },
	{ "SetAutoIndent", EDITOR, 72 },
	{ "ToggleAutoOutdent", EDITOR, 73 },
	{ "SetAutoOutdent", EDITOR, 74 },
	{ "RightOfWord", EDITOR, 75 },
	{ "MatchPairForward", EDITOR, 76 },
	{ "MatchPairBackward", EDITOR, 77 },
	{ "HideBlock", EDITOR, 78 },
	{ "SetTabbingMode", EDITOR, 79 },
	{ "ToggleTabbingMode", EDITOR, 80 },
	{ "SetOptimalFillMode", EDITOR, 81 },
	{ "ToggleOptimalFillMode", EDITOR, 82 },
	{ "SmartTab", EDITOR, 83 },
	{ "CursorSwitchedRight", EDITOR, 84 },
	{ "CursorSwitchedLeft", EDITOR, 85 },
	{ "PageUp", EDITOR, 86 },
	{ "PageDown", EDITOR, 87 },
	{ "ToggleCursorThroughTabMode", EDITOR, 89 },
	{ "SetCursorThroughTabMode", EDITOR, 90 },
	{ "UnDo", EDITOR, 91 },
	{ "ReDo", EDITOR, 92 },
	{ "MarkBufModified", EDITOR, 95 },
	{ "MarkBufUnModified", EDITOR, 96 },
	{ "Exit", MACRO, 0 },
	{ "WriteBlock", MACRO, 1 },
	{ "ReadBlock", MACRO, 2 },
	{ "GetFindString", MACRO, 3 },
	{ "RepeatSearch", MACRO, 4 },
	{ "Replace", MACRO, 5 },
	{ "WordHelp", MACRO, 6 },
	{ "PrintBlock", MACRO, 7 },
	{ "SaveFile", MACRO, 8 },
	{ "Quit", MACRO, 9 },
	{ "NextWindow", MACRO, 10 },
	{ "Help", MACRO, 11 },
	{ "LastHelp", MACRO, 12 },
	{ "ZoomWindow", MACRO, 13 },
	{ "Menu", MACRO, 14 },
	{ "CloseWindow", MACRO, 15 },
	{ "OpenFile", MACRO, 16 },
	{ "NextError", MACRO, 17 },
	{ "PrevError", MACRO, 18 },
	{ "CompileFile", MACRO, 19 },
	{ "MakeProject", MACRO, 20 },
	{ "ViewUserScreen", MACRO, 21 },
	{ "RunProgram", MACRO, 22 },
	{ "Trace", MACRO, 23 },
	{ "Step", MACRO, 24 },
	{ "RunToHere", MACRO, 25 },
	{ "Modify", MACRO, 26 },
	{ "SetBreakpoint", MACRO, 27 },
	{ "AddWatch", MACRO, 28 },
	{ "ResetProgram", MACRO, 29 },
	{ "ViewCallStack", MACRO, 30 },
	{ "Inspect", MACRO, 31 },
	{ "GotoWindow1", MACRO, 32 },
	{ "GotoWindow2", MACRO, 33 },
	{ "GotoWindow3", MACRO, 34 },
	{ "GotoWindow4", MACRO, 35 },
	{ "GotoWindow5", MACRO, 36 },
	{ "GotoWindow6", MACRO, 37 },
	{ "GotoWindow7", MACRO, 38 },
	{ "GotoWindow8", MACRO, 39 },
	{ "GotoWindow9", MACRO, 40 },
	{ "WindowList", MACRO, 41 },
	{ "SystemMenu", MACRO, 43 },
	{ "FileMenu", MACRO, 44 },
	{ "EditMenu", MACRO, 45 },
	{ "SearchMenu", MACRO, 46 },
	{ "RunMenu", MACRO, 47 },
	{ "CompileMenu", MACRO, 48 },
	{ "DebugMenu", MACRO, 49 },
	{ "OptionsMenu", MACRO, 50 },
	{ "WindowMenu", MACRO, 51 },
	{ "HelpMenu", MACRO, 52 },
	{ "ClipCut", MACRO, 53 },
	{ "ClipPaste", MACRO, 54 },
	{ "ClipCopy", MACRO, 55 },
	{ "ClipClear", MACRO, 56 },
	{ "ClipShow", MACRO, 57 },
	{ NULL, 0, 0 }
};
#endif

void loadConfig(char *file);

/* match: BCC places these by a hash of the name, so the names keep the order of the original's
 * data. */
char messageText[80];		/* makeMessage()'s result */
char *commands;			/* the codes of the macro that is being read */
#ifdef TC101
char *commandPtr;		/* their end; in actGoal(), the end of what it has put together */
#endif
char *unusedBuffer;		/* allocated, never used */
unsigned argumentBytes;		/* bytes in argBlock */
char *codePool;			/* the codes of all macros; SYMBOL.code is an offset in it */
int notUsedInt;
#ifdef TC101
char **openNames;		/* stack of the names whose rule is not complete yet */
char **openNamesNext;		/* after the last one */
#else
int *openNames;			/* stack of the names whose rule is not complete yet */
#endif
KEY *curKey;			/* the key that was read last */
#ifndef TC101
int stackDepth;			/* names in openNames */
#endif
DIRENTRY tableDir[NTABLES];
#ifdef TC100
char outBuffer[1000];		/* the codes as they go into the file */
#else
char outBuffer[8192];		/* the codes as they go into the file */
#endif
char nextKind;			/* NEXT_ of the key that is being read */
#ifdef TC101
char *namesEnd;			/* end of the names in nameTable */
#else
int namesEnd;			/* end of the names in nameTable */
#endif
int keyPrefix;			/* PLAIN, SHIFT, CTRL or ALT, of the key that is being read */
char *nameTable;		/* the names of the symbols, one after the other */
#ifndef TC101
unsigned cmdLength;		/* bytes in commands */
#endif
SYMBOL *symbolHeads[256];	/* the symbols, by hashName() */
unsigned macrosBytes;		/* bytes in codePool */
char *argBlock;			/* the parameters of the command that is being read */
char inTable;			/* the table where findKey() looks */
KEY *keysOfTable[NTABLES];
char *spareAllocation;		/* allocated, never used */
#ifdef TC101
char *unusedNext;		/* the same address */
char **unusedNames;		/* a second stack as large as openNames, never used */
char **spareNameTop;
char **otherStackEnd;

void report(char *kind, char *msg, char *start, char *end);

/* the end of the program if a buffer is too small */
#define NEED(buf, size, need) \
	if ((need) > size) { \
		report("Error", "Script too complex", "", ""); \
		exit(1); \
	}

#define cmdLength	(commandPtr - commands)
#define HAVE_COMMANDS	(commandPtr != commands)
#define CLEAR_COMMANDS	commandPtr = commands
#define ADD_COMMAND	*commandPtr++
#define NEXT_COMMAND	*commandPtr
#define NAME(n)		(n)
#else
void grow(char **buf, unsigned *size, unsigned need);

#define NEED(buf, size, need)	grow(&buf, &size, need);
#define HAVE_COMMANDS	(cmdLength != 0)
#define CLEAR_COMMANDS	cmdLength = 0
#define ADD_COMMAND	commands[cmdLength++]
#define NEXT_COMMAND	commands[cmdLength]
#define NAME(n)		(nameTable + (n))
#endif

/* Makes a message; a %s in msg is arg in capitals. Returns NULL if arg is empty.
 * bug: 1.01 does not look for a NULL in arg, though many calls have one. It then takes whatever text
 * is at address 0, the interrupt vectors. That does no harm, as those messages have no %s.
 * bug: messageText has 80 bytes, whatever the length of arg. After an undefined name of 150 letters the
 * program ends without printing anything. */
char *makeMessage(char *msg, char *arg)
{
	char *upper;

#ifndef TC101
	if (arg == NULL)
		strcpy(messageText, msg);
	else {
#endif
		if (*arg == 0)
			return NULL;
		if ((upper = strdup(arg)) == NULL)
			upper = arg;
		else
			strupr(upper);
		sprintf(messageText, msg, upper);
		if (arg != upper)
			free(upper);
#ifndef TC101
	}
#endif
	return messageText;
}

/* the same for capitals and small letters */
int hashName(char *name)
{
	int sum = 0;

	while (*name) {
		sum += *name | 0x20;
		name++;
	}
	return sum & 0xFF;
}

#ifdef TC101
#define NO_MEMORY	fprintf(stderr, "Out of memory!\n")
#else
#define NO_MEMORY	error("Out of memory!", NULL, NULL)
#endif

/* malloc(), or the end of the program */
void *allocate(int size)
{
	void *p;

	if ((p = malloc(size)) == NULL) {
		NO_MEMORY;
		exit(1);
	}
	return p;
}

/* realloc(), or the end of the program */
void *reallocate(void *old, int size)
{
	void *p;

	if ((p = realloc(old, size)) == NULL) {
		NO_MEMORY;
		exit(1);
	}
	return p;
}

#ifdef TC101
/* Adds a macro to codePool, and returns where it is; or 0, if it has a second OP_RETURN.
 * bug: it takes any 3 for an OP_RETURN, also one that is a parameter. */
int storeMacro(int length, char *code)
{
	unsigned start;
	unsigned i;
	int returns = 0;

	NEED(codePool, codeSpace, macrosBytes + length)
	start = macrosBytes;
	do {
		codePool[macrosBytes++] = *code++;
	} while (--length);
	for (i = start; i < macrosBytes; i++) {
		if (codePool[i] == OP_RETURN) {
			if (returns)
				return 0;
			returns++;
			i += 2;
		}
	}
	return start;
}

#ifndef TC100
/* Returns the length of a macro, with its OP_END.
 * bug: a parameter that the script does not give is not noticed, and a number counts as one byte,
 * but actNumber() stores two. See codeLength() below, 2.0's. */
int macroLength(char *code)
{
	int n = 0;

	while (code[n] != OP_END) {
		switch (code[n]) {
		case OP_RETURN:
			n += 2;
			break;
		case OP_INSERT:
			do
				n++;
			while (code[n]);
			break;
		case OP_MOVEMARK:
		case OP_SETMARK:
		case OP_LITERAL:
			n++;
			break;
		}
		n++;
	}
	return n + 1;
}
#endif

/* Sets up the buffers and the predefined symbols, and loads the keys of the old file. */
int initActions(void)
{
	char *code;
#ifdef TC100
	int h;
#endif
	SYMBOL *first;
	SECHEAD head;
	char *old;
	int status;
#ifdef TC100
	int n;
#endif
	unsigned i;
#ifndef TC100
	int h;
#endif

	codePool = allocate(codeSpace);
	commands = allocate(commandSpace);
	commandPtr = commands;
	for (i = 0; i < NPREDEFINED; i++) {
		h = hashName(predefined[i].name);
		first = symbolHeads[h];
		symbolHeads[h] = &predefined[i];
		predefined[i].next = first;
		if (predefined[i].type == MACRO) {
			code = macros[predefined[i].code];
#ifdef TC100
			for (n = 0; code[n] != OP_END; n++) {
				switch (code[n]) {
				case OP_RETURN:
					n += 2;
					break;
				case OP_INSERT:
					do
						n++;
					while (code[n]);
					break;
				case OP_MOVEMARK:
				case OP_SETMARK:
					n++;
					break;
				}
			}
			predefined[i].code = storeMacro(n + 1, code);
#else
			predefined[i].code = storeMacro(macroLength(code), code);
#endif
		}
	}
	nameTable = allocate(nameSpace);
	namesEnd = nameTable;
	unusedNames = allocate(nameStackSpace * sizeof(char *));
	spareNameTop = unusedNames;
	otherStackEnd = spareNameTop + nameStackSpace;
	openNames = allocate(nameStackSpace * sizeof(char *));
	openNamesNext = openNames;
	argBlock = allocate(paramSpace);
	unusedBuffer = allocate(unusedSize);
	spareAllocation = allocate(spareSize);
	unusedNext = spareAllocation;
	while ((char)hotKeys->command != (char)CMD_OPEN_FILE)
		hotKeys++;
	head.id = SEC_KEYS;
	if ((old = readSection(configName, head, &status)) == NULL) {
		if (status == CFG_FORMAT) {
			fprintf(stderr, "\nInvalid config file.\n");
			exit(1);
		} else
			warning("Creating new editor command table.");
	} else
		loadConfig(old);
	return 0;
}

/* Adds a name to nameTable, unless it is there, and returns it. The first letter is stored as a
 * small one, so that memchr() finds it.
 * bug: the check of the size comes when p is NULL, so it never finds the table too small. */
char *addName(char *name)
{
	char *p;

	p = nameTable;
	while ((p = memchr(p, *name | 0x20, namesEnd - p)) != NULL) {
		if (stricmp(name, p) == 0)
			return p;
		p++;
	}
	NEED(nameTable, nameSpace, strlen(name) + (p - nameTable) + 1)
	p = namesEnd;
	namesEnd += strlen(name) + 1;
	strcpy(p, name);
	if (*p)
		*p |= 0x20;
	return p;
}

#else

/* Makes the buffer *buf larger if its size is less than need. */
void grow(char **buf, unsigned *size, unsigned need)
{
	if (*size < need) {
		*size += need;
		*buf = reallocate(*buf, *size);
	}
}

/* Returns the length of one code with what belongs to it.
 * bug: a parameter that the script does not give is not noticed. "InsertText;" and "MoveToMark;" take
 * the OP_END, and the macro runs on into the next one.
 * bug: a number counts as one byte here, but actNumber() stores two. The second is then a code of
 * its own: MoveToMark(768) gives msgAfterReturn, as 3 is OP_RETURN. A parameter of a command that
 * is not here is read as codes too, so SetInsertMode(1) ends the macro. */
int codeLength(char *code)
{
	int n = 1;

	switch (*code) {
	case OP_RETURN:
		return 3;
	case OP_INSERT:
		for (n++; code[n]; n++)
			;
		break;
	case OP_TABLE:
	case OP_MOVEMARK:
	case OP_SETMARK:
	case OP_LITERAL:
		return 2;
	}
	return n;
}

/* Returns the length of a macro, with its OP_END. */
int macroLength(char *code)
{
	int n = 0;

	while (code[n] != OP_END)
		n += codeLength(code + n);
	return n + 1;
}

/* Adds a macro to codePool, and returns where it is; or 0, if anything follows an OP_RETURN. (0 is
 * also the place of the first macro; that is a predefined one, for which nobody asks.) */
int storeMacro(unsigned length, char *code)
{
	unsigned start;
	unsigned i;

	grow(&codePool, &codeSpace, macrosBytes + length);
	start = macrosBytes;
	do {
		codePool[macrosBytes] = *code++;
		macrosBytes++;
	} while (--length);
	for (i = start; i < macrosBytes; i += codeLength(codePool + i))
		if (codePool[i] == OP_RETURN && codePool[i + 3] != OP_END)
			return 0;
	return start;
}

/* Adds a name to nameTable, unless it is there, and returns its offset. The first letter is stored
 * as a small one, so that memchr() finds it. */
int addName(char *name)
{
	int end = namesEnd;
	char *p;

	p = nameTable;
	while ((p = memchr(p, *name | 0x20, end - (p - nameTable))) != NULL) {
		if (stricmp(name, p) == 0)
			return p - nameTable;
		p++;
	}
	grow(&nameTable, &nameSpace, end + strlen(name) + 1);
	p = nameTable + end;
	namesEnd = end + strlen(name) + 1;
	strcpy(p, name);
	if (*p)
		*p |= 0x20;
	return end;
}

#endif

/* Finds a symbol, whatever its case, or makes a new one that is UNDEFINED. */
SYMBOL *findSymbol(char *name)
{
	int h;
	SYMBOL *first, *s;

	for (first = s = symbolHeads[h = hashName(name)]; s != NULL; s = s->next)
		if (stricmp(name, NAME(s->name)) == 0)
			return s;
	s = allocate(sizeof(SYMBOL));
	s->name = addName(name);
	s->next = first;
	s->code = 0;
	s->type = UNDEFINED;
	symbolHeads[h] = s;
	return s;
}

#ifndef TC101
/* Sets up the buffers and the predefined symbols, and loads the keys of the old file. */
int initActions(void)
{
	SYMBOL *s;
	PREDEF *p;
	char *old;
	int status;
	SECHEAD head;

	codePool = allocate(codeSpace);
	commands = allocate(commandSpace);
	cmdLength = 0;
	nameTable = allocate(nameSpace);
	*nameTable = 0;
	namesEnd = 1;
	openNames = allocate(nameStackSpace * sizeof(int));
	stackDepth = 0;
	argBlock = allocate(paramSpace);
	unusedBuffer = allocate(unusedSize);
	spareAllocation = allocate(spareSize);
	for (p = predefined; p->name != NULL; p++) {
		s = findSymbol(p->name);
		if ((s->type = p->type) == MACRO) {
			char *code;	/* match: declared here, as BCC needs it for the same code */

			code = macros[p->value];
			s->code = storeMacro(macroLength(code), code);
		} else
			s->code = p->value;
	}
	while (hotKeys->command != CMD_OPEN_FILE)
		hotKeys++;
	head.id = SEC_KEYS;
	status = CFG_OK;
	old = NULL;
	if (createNew)
		old = NULL;
	else
		old = readSection(configName, head.id, &status);
	if (old == NULL) {
		if (status == CFG_FORMAT) {
			fprintf(stderr, "\nInvalid config file.\n");
			exit(1);
		} else
			warning("Creating new editor command table.");
	} else
		loadConfig(old);
	return 0;
}

#endif

/* Makes a symbol without a name, for the macro of a key. */
SYMBOL *newSymbol(void)
{
	SYMBOL *s;

	s = allocate(sizeof(SYMBOL));
	s->name = 0;
	s->next = NULL;
	s->code = 0;
	s->type = UNDEFINED;
	return s;
}

#ifdef TC101
/* Puts a name on the stack openNames.
 * The check adds the size of a pointer to the number of names, so it stops at 16 names, though there is
 * room for 20. */
void pushName(char *name)
{
	NEED(openNames, nameStackSpace, openNamesNext - openNames + sizeof(char *))
	*openNamesNext++ = addName(name);
}

/* Takes one off; NULL if there is none. */
char *popName(void)
{
	if (--openNamesNext < openNames) {
		openNamesNext++;
		return NULL;
	}
	return *openNamesNext;
}
#else
/* Puts a name on the stack openNames. */
void pushName(char *name)
{
	grow((char **)&openNames, &nameStackSpace, (stackDepth + 1) * sizeof(int));
	openNames[stackDepth++] = addName(name);
}

/* Takes one off, and returns its offset in nameTable; 0, an empty name, if there is none. */
int popName(void)
{
	if (stackDepth != 0)
		return openNames[--stackDepth];
	return 0;
}
#endif

/* KeySpecifier: Key */
char *actPlain(void)
{
	keyPrefix = PLAIN;
	return NULL;
}

/* KeyModifier: CTRL - */
char *actCtrl(void)
{
	keyPrefix = CTRL;
	return NULL;
}

/* KeyModifier: SHIFT - */
char *actShift(void)
{
	keyPrefix = SHIFT;
	return NULL;
}

/* KeyModifier: ALT - */
char *actAlt(void)
{
	keyPrefix = ALT;
	return NULL;
}

/* extended codes of keys */
#define KEY_CTRL_2	3		/* Ctrl-2 and Ctrl-@ */
#define KEY_F1		0x3B
#define KEY_SHIFT_F1	0x54
#define KEY_CTRL_F1	0x5E
#define KEY_ALT_F1	0x68
#define KEY_ALT_1	0x78
#define KEY_ALT_0	0x81
#define KEY_ALT_MINUS	0x82
#define KEY_ALT_EQUALS	0x83

/* the extended codes of Alt-A to Alt-Z */
char altCodes[26] = {
	0x1E, 0x30, 0x2E, 0x20, 0x12, 0x21, 0x22, 0x23, 0x17, 0x24, 0x25, 0x26, 0x32,
	0x31, 0x18, 0x19, 0x10, 0x13, 0x1F, 0x14, 0x16, 0x2F, 0x11, 0x2D, 0x15, 0x2C
};

/* the keys with a name: their codes alone, with Ctrl and with Alt (0 if there is none), and
 * whether those are extended codes. TEMC has 9 for tab as an extended code. */
#ifdef TC101
#define NKEYNAMES	16	/* without an Alt column */
struct {
	char *name;
	char plain, ctrl, extended;
} keyNames[NKEYNAMES] = {
	{ "home", 0x47, 0x77, 1 },
	{ "end", 0x4F, 0x75, 1 },
	{ "pgup", 0x49, 0x84, 1 },
	{ "pgdn", 0x51, 0x76, 1 },
	{ "lfar", 0x4B, 0x73, 1 },
	{ "rgar", 0x4D, 0x74, 1 },
	{ "upar", 0x48, 0x00, 1 },
	{ "dnar", 0x50, 0x00, 1 },
	{ "ins", 0x52, 0x00, 1 },
	{ "del", 0x53, 0x00, 1 },
	{ "enter", 0x0D, 0x00, 0 },
	{ "return", 0x0D, 0x00, 0 },
	{ "bksp", 0x08, 0x7F, 0 },
	{ "tab", 0x09, 0x00, 0 },
	{ "bktab", 0x0F, 0x00, 1 },
	{ "esc", 0x1B, 0x00, 0 }
};
#else
#define NKEYNAMES	21
struct {
	char *name;
	char plain, ctrl, alt, extended;
} keyNames[NKEYNAMES] = {
	{ "home", 0x47, 0x77, 0x00, 1 },
	{ "end", 0x4F, 0x75, 0x00, 1 },
	{ "pgup", 0x49, 0x84, 0x00, 1 },
	{ "pgdn", 0x51, 0x76, 0x00, 1 },
	{ "lfar", 0x4B, 0x73, 0x00, 1 },
	{ "rgar", 0x4D, 0x74, 0x00, 1 },
	{ "upar", 0x48, 0x00, 0x00, 1 },
	{ "dnar", 0x50, 0x00, 0x00, 1 },
	{ "ins", 0x52, 0x00, 0x00, 1 },
	{ "del", 0x53, 0x00, 0x00, 1 },
	{ "enter", 0x0D, 0x00, 0x00, 0 },
	{ "return", 0x0D, 0x00, 0x00, 0 },
	{ "bksp", 0x0E, 0x7F, 0x1B, 1 },
	{ "tab", 0x09, 0x00, 0x00, 1 },
	{ "bktab", 0x0F, 0x00, 0x00, 1 },
	{ "esc", 0x1B, 0x00, 0x00, 0 },
	{ "star", 0x37, 0x00, 0x00, 1 },
	{ "minus", 0x4A, 0x00, 0x00, 1 },
	{ "plus", 0x4E, 0x00, 0x00, 1 },
	{ "space", 0x20, 0x00, 0x00, 0 },
	{ "prtsc", 0x00, 0x72, 0x00, 1 }
};
#endif

/* Returns the code of the key that was read last, with keyPrefix, and whether it is an extended one;
 * 0 if there is no such key. With Shift there are only the function keys: a character is taken as it
 * is written, and a key with a name is an invalid one, "Shift-Ins" too.
 * A key's name stays cut off with a zero byte; the scanner is past that place already. */
int keyCode(int *extended)
{
#ifdef TC101
	char *end;
	char c;
#else
	char c;
	char *end;
#endif
	unsigned n;
	int i;

	c = *acceptedStart;
	*extended = 0;
	if (acceptedUpTo - acceptedStart == 1) {
		if (isalpha(c)) {
			if (keyPrefix == CTRL)
				return (c & ~0x20) - '@';
			if (keyPrefix == ALT) {
				*extended = 1;
				return altCodes[(c & ~0x20) - 'A'];
			}
			return c;
		}
		if (isdigit(c)) {
			if (keyPrefix == ALT) {
				*extended = 1;
				if (c > '0')
					return c + (KEY_ALT_1 - '1');
				return KEY_ALT_0;
			}
			if (keyPrefix == CTRL) {
#ifndef TC101
				if (c == '2') {
					*extended = 1;
					return KEY_CTRL_2;
				}
				if (c == '6')
					return '^' - '@';
#endif
				return 0;
			}
#ifdef TC101
			goto character;		/* match: a return makes an extra jump */
#else
			return c;
#endif
		}
		if (keyPrefix == CTRL) {
#ifndef TC101
			if (strchr("[\\]^", c))
				return (c & ~0x20) - '@';
			if (c == '@') {
				*extended = 1;
				return KEY_CTRL_2;
			}
#endif
			return 0;
		}
		if (keyPrefix == ALT) {
#ifndef TC101
			if (c == '=') {
				*extended = 1;
				return KEY_ALT_EQUALS;
			}
			if (c == '-') {
				*extended = 1;
				return KEY_ALT_MINUS;
			}
#endif
			return 0;
		}
character:
		return c;
	}
	/* F1 to F10 */
	if ((c == 'f' || c == 'F') && (n = strtoul(acceptedStart + 1, &end, 10)) != 0
			&& end == acceptedUpTo && n <= 10) {
		*extended = 1;
#ifdef TC100
		/* bug: the two are exchanged. Ctrl-F1 gives the code of Alt-F1. */
		if (keyPrefix == CTRL)
			return n + (KEY_ALT_F1 - 1);
		if (keyPrefix == ALT)
			return n + (KEY_CTRL_F1 - 1);
#else
		if (keyPrefix == CTRL)
			return n + (KEY_CTRL_F1 - 1);
		if (keyPrefix == ALT)
			return n + (KEY_ALT_F1 - 1);
#endif
		if (keyPrefix == SHIFT)
			return n + (KEY_SHIFT_F1 - 1);
		return n + (KEY_F1 - 1);
	}
	for (i = 0; i < NKEYNAMES; i++) {
		*acceptedUpTo = 0;
		if (stricmp(acceptedStart, keyNames[i].name) == 0) {
			if (keyNames[i].extended)
				*extended = 1;
			if (keyPrefix == CTRL)
				return keyNames[i].ctrl;
			if (keyPrefix == PLAIN)
				return keyNames[i].plain;
#ifndef TC101
			if (keyPrefix == ALT)
				return keyNames[i].alt;
			return 0;
#endif
		}
	}
	return 0;
}

/* Finds a key in the table inTable, or adds it, and makes it curKey. If it starts a sequence, inTable
 * becomes its table. Returns NULL if the script has given the key before.
 * bug: a key from the old file keeps its mark, so the script can give it twice, without a message;
 * the last one counts.
 * bug: a key that starts a sequence is always accepted. "Ctrl-Q+B : ...; Ctrl-Q : ...;" gives
 * Ctrl-Q the new macro, and nothing leads to its table any more. */
KEY *findKey(int key)
{
	KEY *k;

	for (k = keysOfTable[inTable]; k != NULL; k = k->next) {
		if (k->key == key) {
			if (k->table) {
				inTable = k->table;
				goto found;
			}
			if (k->keep)
				goto found;
			return NULL;
		}
	}
	k = allocate(sizeof(KEY));
	k->key = key;
	k->table = 0;
	k->modifier = 0;
	k->keep = 0;
	k->macro = NULL;
	k->next = keysOfTable[inTable];
	keysOfTable[inTable] = k;
found:
	curKey = k;
	return k;
}

/* Warns if the environment has a command for the key; for extended keys only. */
void checkHotKey(int key, int extended)
{
	int i;
#ifdef TC101
	int mask;		/* 1.01 seems to have looked for characters, too */

	if (extended) {
		key <<= 8;
		mask = 0xFF00;
	} else
		mask = 0xFF;
#endif

	if (extended) {
#ifndef TC101
		key <<= 8;
#endif
		for (i = 0; hotKeys[i].key != 0; i++)
#ifdef TC101
			if ((hotKeys[i].key & mask) == key) {
#else
			if (hotKeys[i].key == key) {
#endif
				warning(msgHotKey);
				break;
			}
	}
}

/* 1 when the next key can be the first of a sequence */
int checkFirst = 1;

/* KeySequence: KeySpecifier */
char *actFirstKey(void)
{
	int extended;
	int key;

	nextKind = NEXT_PLAIN;
	if ((key = keyCode(&extended)) == 0)
		return makeMessage(msgInvalidKey, NULL);
	if (checkFirst)
		checkHotKey(key, extended);
	inTable = extended;
	if (findKey(key) == NULL)
		return msgKeyRedefined;
	return NULL;
}

/* the macro of a key that starts a sequence; newTable() puts the table in */
char tableSwitch[] = { OP_TABLE, 0, OP_END, 0 };

/* Makes a table for the keys that can follow curKey, and its macro.
 * bug: there is room for NTABLES tables, and no check. A ninth key that starts a sequence spoils the
 * table: tableDir runs into outBuffer, and keysOfTable into spareAllocation and nameBuffer. */
void newTable(void)
{
	SYMBOL *s;

	s = newSymbol();
	s->type = MACRO;
	tableSwitch[1] = ++lastTable;
	s->code = storeMacro(4, tableSwitch);
	inTable = lastTable;
	curKey->table = inTable;
	curKey->macro = s;
}

/* KeySequence: KeySequence + KeySpecifier. Extended keys cannot follow another. */
char *actNextKey(void)
{
	int extended;
	int key;

	checkFirst = 0;
	if ((key = keyCode(&extended)) == 0)
		return makeMessage(msgInvalidKey, NULL);
	checkHotKey(key, extended);
	if (extended)
		return makeMessage(msgInvalidKey, NULL);
	if (!curKey->table)
		newTable();
	if (findKey(key) == NULL)
		return makeMessage(msgKeyRedefined, NULL);
	curKey->modifier = nextKind;
	nextKind = NEXT_PLAIN;
	return NULL;
}

/* KeySequence: KeySequence + ^ KeySpecifier */
char *actNextCtrl(void)
{
	nextKind = NEXT_CTRL;
	return actNextKey();
}

#ifndef TC101
/* KeySequence: KeySequence + @ KeySpecifier */
char *actNextAt(void)
{
	nextKind = NEXT_AT;
	return actNextKey();
}
#endif

/* ScriptItem: KeyAssignment. Gives the key the macro in commands.
 * bug: after msgAfterReturn, commands is not emptied, here and in actMacro(). Each key after that adds
 * to it and gives the same error. */
char *actAssign(void)
{
	checkFirst = 1;
	if (HAVE_COMMANDS) {
		NEED(commands, commandSpace, cmdLength + 2)
		ADD_COMMAND = OP_END;
		NEXT_COMMAND = 0;
		curKey->macro = newSymbol();
		curKey->macro->type = MACRO;
		if ((curKey->macro->code = storeMacro(cmdLength, commands)) == 0)
			return msgAfterReturn;
		CLEAR_COMMANDS;
	} else
		return makeMessage("Nothing defined", NULL);
	return NULL;
}

/* CommandName: <identifier> */
char *actName(void)
{
	char c;

	c = *acceptedUpTo;
	*acceptedUpTo = 0;
	pushName(acceptedStart);
	*acceptedUpTo = c;
	return NULL;
}

/* Param: <number>: adds it to argBlock, low byte first */
char *actNumber(void)
{
	int n;

	n = atoi(acceptedStart);
	NEED(argBlock, paramSpace, argumentBytes + 2)
	argBlock[argumentBytes++] = n & 0xFF;
	argBlock[argumentBytes++] = n >> 8;
	return NULL;
}

/* Param: <string>: adds it to argBlock, with its zero byte. The escapes are those of C, but \n is a
 * carriage return, as \r is. */
char *actString(void)
{
#ifdef TC101
	char c;
	char *p;
#else
	char *p;
	int c;
	int tooBig = 0;
#endif

	p = acceptedStart;
	for (p = acceptedStart + 1; p < acceptedUpTo - 1; p++) {
		if (*p == '\\') {
			int i;

			switch (*++p) {
			case 'a': c = 7; break;
			case 'b': c = 8; break;
			case 'f': c = 0xC; break;
			case 'n': c = 0xD; break;
			case 'r': c = 0xD; break;
			case 't': c = 9; break;
			case 'v': c = 0xB; break;
			case '0': case '1': case '2': case '3':
			case '4': case '5': case '6': case '7':
				i = 0;
				c = 0;
				while (i++ < 3 && isdigit(*p) && *p < '8') {
					c = (c << 3) + (*p - '0');
					p++;
				}
				p--;
				break;
			case 'x':
				c = 0;
				while (isxdigit(*++p)) {
					if (isalpha(*p)) {
						if (isupper(*p))
							c = (c << 4) + (*p - 'A' + 10);
						else
							c = (c << 4) + (*p - 'a' + 10);
					} else
						c = (c << 4) + (*p - '0');
				}
				p--;
				break;
			default:
				c = *p;
				break;
			}
			NEED(argBlock, paramSpace, argumentBytes + 2)
#ifndef TC101
			if (c > 0xFF) {
				tooBig = 1;
				c = c & 0xFF;
			}
#endif
			argBlock[argumentBytes++] = c;
		} else {
			NEED(argBlock, paramSpace, argumentBytes + 2)
			argBlock[argumentBytes++] = *p;
		}
	}
	argBlock[argumentBytes++] = 0;
#ifndef TC101	/* it uses the low byte, without a message */
	if (tooBig)
		return makeMessage("Numeric constant in string literal out of range", NULL);
#endif
	return NULL;
}

/* MacroCommand: CommandName ( ParamList ). Neither the number of the parameters nor their kind is
 * checked.
 * bug: a name that is not defined gives msgParams too. */
char *actCommandArgs(void)
{
	SYMBOL *s;
	int i;

	s = findSymbol(NAME(popName()));
	if (s->type == EDITOR) {
		NEED(commands, commandSpace, cmdLength + argumentBytes + 1)
		ADD_COMMAND = s->code;
		for (i = 0; i < argumentBytes; i++)
			ADD_COMMAND = argBlock[i];
		argumentBytes = 0;
	} else
		return makeMessage(msgParams, NULL);
	return NULL;
}

/* MacroCommand: CommandName. Adds the code, or for a macro all its codes but the OP_END.
 * bug: grow() comes after the byte is stored, so the first byte can be past the end. */
char *actCommand(void)
{
#ifdef TC101
	char *code;
	SYMBOL *s;
	char *name;
#else
	SYMBOL *s;
	char *name;
	unsigned from;
#endif
#ifndef TC100
	int n;
#endif

	s = findSymbol(name = NAME(popName()));
	if (s->type == EDITOR) {
		NEED(commands, commandSpace, cmdLength + 1)
		ADD_COMMAND = s->code;
	} else if (s->type == MACRO) {
#ifdef TC101
		code = codePool + s->code;
#ifdef TC100
		/* bug: a parameter with the value of OP_END ends the macro. Exit loses the second byte
		 * of its command, as the first one is 1. */
		while ((*commandPtr++ = *code++) != OP_END) {
#else
		for (n = macroLength(code); n; n--) {
			*commandPtr++ = *code++;
#endif
			NEED(commands, commandSpace, cmdLength + argumentBytes + 1)
		}
		commandPtr--;
#else
		from = s->code;
		for (n = macroLength(codePool + from); n; n--) {
			commands[cmdLength] = codePool[from];
			from++;
			cmdLength++;
			NEED(commands, commandSpace, cmdLength + argumentBytes + 1)
		}
		cmdLength--;
#endif
	} else if (s->type == UNDEFINED) {
		NEED(commands, commandSpace, cmdLength + argumentBytes + 1)
		ADD_COMMAND = OP_END;
		return makeMessage(msgUndefined, name);
	} else
		return "Unsupported command usage";
	return NULL;
}

/* MacroDefinition */
char *actMacro(void)
{
	SYMBOL *s;
	char *name;

	s = findSymbol(name = NAME(popName()));
	if (s->type != UNDEFINED) {
		CLEAR_COMMANDS;
		return makeMessage(msgMacroRedefined, name);
	}
	NEED(commands, commandSpace, cmdLength + argumentBytes + 1)
	ADD_COMMAND = OP_END;
	s->type = MACRO;
	if ((s->code = storeMacro(cmdLength, commands)) == 0)
		return msgAfterReturn;
	CLEAR_COMMANDS;
	return NULL;
}

/* Adds the keys of a table of the old file to the table inTable; offset is its DIRENTRY's. Goes
 * into the tables of the keys that start a sequence, which get new numbers. */
void loadTable(int offset, char *file)
{
	DIRENTRY dir;
	KEYENTRY *p;
	int table;
#ifdef TC101
	int n;
#endif

	memcpy(&dir, file + offset, sizeof dir);
	while (dir.count > 0) {
		p = (KEYENTRY *)(file + dir.offset);
		if (file[p->macro] == OP_TABLE) {
			findKey(p->key);
			table = inTable;
			newTable();
			loadTable(file[(p->macro + 1)] * sizeof(DIRENTRY) + sizeof(HEADER), file);
			inTable = table;
		} else {
			findKey(p->key);
			curKey->keep = 1;
			curKey->modifier = p->modifier;
#ifdef TC101
			/* bug: a char is never -1 here, as -K makes it unsigned. InsertText is taken
			 * for a command with 255 bytes, and what follows the macro in the file is taken
			 * with it, up to the next OP_END there. If there are two OP_RETURN in that,
			 * storeMacro() returns 0, and the key gets the first macro of all, Exit. */
			for (n = p->macro; file[n] != OP_END; n++) {
				if (operandBytes[file[n]] == -1) {
					while (file[n])
						n++;
				} else
					n += operandBytes[file[n]];
			}
#endif
			curKey->macro = newSymbol();
			curKey->macro->type = MACRO;
#ifdef TC101
			/* match: with ints, the two are loaded in the other order */
			curKey->macro->code = storeMacro((char near *)n - (char near *)p->macro + 1,
							file + p->macro);
#else
			curKey->macro->code = storeMacro(macroLength(file + p->macro), file + p->macro);
#endif
		}
		dir.count--;
		dir.offset += sizeof(KEYENTRY);
	}
}

/* The set word is digits, letters and '_'. */
HEADER header = { 0, 0, {
	0, 0, 0, 0, 0, 0, 0xFF, 0xC0, 0x7F, 0xFF, 0xFF, 0xE1, 0x7F, 0xFF, 0xFF, 0xE0
} };

PAIR pairs[8] = {
	{ 0, "/*", "*/" }, { 1, "(", ")" }, { 1, "[", "]" }, { 1, "{", "}" },
	{ 1, "<", ">" }, { 0, "\"", "\"" }, { 0, "'", "'" }, { 2 }
};

/* Loads the command table of the old file. */
void loadConfig(char *file)
{
	loadTable(sizeof(HEADER), file);
	inTable = 1;
	loadTable(sizeof(HEADER) + sizeof(DIRENTRY), file);
	inTable = 0;
#ifndef TC101
	memcpy(header.keys, file + 4 + sizeof header.word, sizeof header.keys);
#endif
}

/* Script: ScriptName ScriptItems. Makes the command table, and puts it into the configuration file if
 * there were no errors.
 * bug: outBuffer has 8192 bytes, and no check. A string of 9500 characters hangs the program. In 1.00
 * it has 1000 bytes; with more codes than that, the table is wrong, and there is no message. */
char *actGoal(void)
{
	KEY *k;
#ifdef TC101
#define out commandPtr
#else
	char *out;
#endif
	unsigned codeSize;
	unsigned codeStart;
	unsigned offset;
	int count;
#ifndef TC100
	int n;
#endif
	int t;

#ifdef TC101
	lastTable++;
#else
	lastTable = lastTable + 1;	/* match: ++ makes other code */
#endif
	for (k = keysOfTable[0]; k != NULL; k = k->next)
		header.keys[k->key / 8] |= 0x80 >> (k->key % 8);
	header.keys[0] |= 0x80;
#ifndef TC101
	header.keys[1] |= 0x80;
#endif
	header.keys[31] |= 1;
	out = outBuffer;
	codeStart = lastTable * sizeof(DIRENTRY) + sizeof(HEADER);
	for (t = 0; t < lastTable; t++) {
		for (k = keysOfTable[t], count = 0; k != NULL; k = k->next, count++) {
			if (k->macro != NULL && k->macro->type == MACRO) {
				char *from;

				from = codePool + k->macro->code;
				k->macro->code = codeStart + (out - outBuffer);
#ifdef TC100
				while ((*out++ = *from++) != OP_END)
					;
#else
				for (n = macroLength(from); n; n--)
					*out++ = *from++;
#endif
			}
		}
		tableDir[t].count = count;
	}

	/* where everything goes */
	codeSize = out - outBuffer;
	offset = codeStart + codeSize;
	for (t = 0; t < lastTable; t++) {
		tableDir[t].offset = offset;
		offset += tableDir[t].count * sizeof(KEYENTRY);
	}
	header.pairs = offset;
	header.size = offset + sizeof pairs;

	/* match: a block of its own, for the places of the variables on the stack */
	{
		SECHEAD head;
		char *image;
#ifdef TC100
		int n;
#endif
		int result;

		n = 0;
		head.id = SEC_KEYS;
		head.size = header.size;
		image = allocate(header.size);
		memcpy(image + n, &header, sizeof header);
		n += sizeof header;
		memcpy(image + n, tableDir, lastTable * sizeof(DIRENTRY));
		n += lastTable * sizeof(DIRENTRY);
		memcpy(image + n, outBuffer, codeSize);
		n += codeSize;
		out = image + n;
		for (t = 0; t < lastTable; t++) {
			for (k = keysOfTable[t]; k != NULL; k = k->next) {
				*out++ = k->key;
				*out++ = k->modifier;
				*out++ = k->macro->code & 0xFF;
				*out++ = k->macro->code >> 8;
			}
		}
		memcpy(out, pairs, sizeof pairs);
#ifdef TC101
		/* bug: writes the table after errors, too */
#define HEADER_OF_TABLE	head
#else
		if (errorsReported == 0)
#define HEADER_OF_TABLE	&head
#endif
		{
			if ((result = writeSection(configName, HEADER_OF_TABLE, image)) != CFG_OK) {
				switch (result) {
				case CFG_READ:
					return makeMessage("Invalid config file %s\n", configName);
				case CFG_WRITE:
					return makeMessage("Disk full updating config file %s\n", configName);
				case CFG_OPEN:
					return makeMessage("Illegal file name '%s'\n", configName);
				case CFG_NONE:
					break;
				default:
					return makeMessage("Internal error.", NULL);
				}
			}
		}
	}
	return NULL;
}

/* CONFIG.H: the configuration file (TCCONFIG.TC) of the Borland C++ 2.0 environment, and the
 * editor's command table in it, which is what TEMC makes.
 *
 * A configuration file is
 *
 *	0	"Turbo C Configuration File \x1a", with its zero byte (29 bytes)
 *	29	the mark 01 0D 12 17 01 1A 00 (7 bytes)
 *	36	the version (an int; 0B00h here, and any 0Bxxh is accepted;
 *		0A00h and 0Axxh in Turbo C++ 1.01)
 *	38	sections, one after the other
 *
 * and each section is a header (SECHEAD) and then size bytes of data. The section SEC_END,
 * which has no data, is the last. After the header of a section SEC_GROUP come sections of
 * its own, closed by their own SEC_END; TEMC copies those, and has no other use for them.
 *
 * The section SEC_KEYS is the command table. All offsets are from the start of its data:
 *
 *	HEADER		its size, where the pairs are, and two sets of characters
 *	DIRENTRY[]	the tables of keys: where each is, and how many keys it has
 *	codes		the macros, one after the other
 *	KEYENTRY[]	the keys of table 0, then those of table 1, and so on
 *	PAIR[8]		the characters that go together
 *
 * Table 0 has the keys that give a character, and table 1 the extended keys, by their second
 * byte. Each key that starts a sequence, such as Ctrl-K, has a table of its own for the keys
 * that can follow it. The section does not say how many tables there are; the codes of
 * table 0's and table 1's keys lead to the others.
 *
 * A macro is a run of bytes, closed by OP_END. Most codes are commands of the editor (see
 * predefined[] in ACTIONS.C) and stand alone; the others are the OP_ codes below. */

typedef struct {
	unsigned size;		/* of all the section's data */
	unsigned pairs;		/* offset of the PAIRs */
	char word[32];		/* set of the characters of a word: digits, letters and '_' */
	char keys[32];		/* set of the keys in table 0, and of 0, 8 and 255 */
} HEADER;			/* in a set, character 0 is the top bit of the first byte */

typedef struct {
	unsigned offset;
	unsigned count;
} DIRENTRY;

typedef struct {
	char key;
	char modifier;		/* of a key after the first: NEXT_, below */
	unsigned macro;		/* offset of its codes */
} KEYENTRY;

typedef struct {
	char kind;		/* 1 for brackets, 0 for comments and quotes, 2 at the end */
	char open[2];
	char close[2];
} PAIR;

#define NEXT_PLAIN	0	/* Ctrl-K+B */
#define NEXT_CTRL	1	/* Ctrl-K+^B */
#define NEXT_AT		2	/* Ctrl-K+@B */

#define OP_END		1	/* the end of the macro */
#define OP_TABLE	2	/* + table: read another key, and look it up in that table */
#define OP_RETURN	3	/* + int: leave the editor with this code, a command of the
				 * environment; OP_END must follow */
#ifdef TC101
#define OP_MOVEMARK	0x37	/* + number */
#define OP_SETMARK	0x38	/* + number */
#define OP_INSERT	0x39	/* + text, closed by a zero byte */
#define OP_LITERAL	0x3A	/* + number */
#else
#define OP_MOVEMARK	0x36
#define OP_SETMARK	0x37
#define OP_INSERT	0x38
#define OP_LITERAL	0x39
#endif

/* the commands of the environment that OP_RETURN can give; the names are those a script uses */
#define CMD_EXIT		1
#define CMD_WRITE_BLOCK		2
#define CMD_READ_BLOCK		3
#define CMD_GET_FIND_STRING	4
#define CMD_REPEAT_SEARCH	5
#define CMD_REPLACE		6
#define CMD_WORD_HELP		9
#define CMD_PRINT_BLOCK		11
#ifdef TC101
#define CMD_SAVE_FILE		(-113)
#else
#define CMD_SAVE_FILE		18
#endif
#define CMD_QUIT		(-126)
#define CMD_NEXT_WINDOW		(-125)
#define CMD_HELP		(-124)
#define CMD_LAST_HELP		(-123)
#define CMD_ZOOM_WINDOW		(-117)
#define CMD_MENU		(-116)
#define CMD_CLOSE_WINDOW	(-115)
#define CMD_OPEN_FILE		(-114)
#define CMD_NEXT_ERROR		(-112)
#define CMD_PREV_ERROR		(-111)
#define CMD_COMPILE_FILE	(-110)
#define CMD_MAKE_PROJECT	(-109)
#define CMD_VIEW_USER_SCREEN	(-108)
#define CMD_RUN_PROGRAM		(-107)
#define CMD_TRACE		(-106)
#define CMD_STEP		(-105)
#define CMD_RUN_TO_HERE		(-104)
#define CMD_MODIFY		(-102)
#define CMD_SET_BREAKPOINT	(-100)
#define CMD_ADD_WATCH		(-98)
#define CMD_RESET_PROGRAM	(-96)
#define CMD_VIEW_CALL_STACK	(-95)
#define CMD_INSPECT		(-94)
#define CMD_GOTO_WINDOW1	(-91)
#define CMD_GOTO_WINDOW2	(-90)
#define CMD_GOTO_WINDOW3	(-89)
#define CMD_GOTO_WINDOW4	(-88)
#define CMD_GOTO_WINDOW5	(-87)
#define CMD_GOTO_WINDOW6	(-86)
#define CMD_GOTO_WINDOW7	(-85)
#define CMD_GOTO_WINDOW8	(-84)
#define CMD_GOTO_WINDOW9	(-83)
#define CMD_WINDOW_LIST		(-82)
#define CMD_80			(-80)
#define CMD_SYSTEM_MENU		(-73)
#define CMD_FILE_MENU		(-72)
#define CMD_EDIT_MENU		(-71)
#define CMD_SEARCH_MENU		(-70)
#define CMD_RUN_MENU		(-69)
#define CMD_COMPILE_MENU	(-68)
#define CMD_DEBUG_MENU		(-67)
#define CMD_OPTIONS_MENU	(-65)
#define CMD_WINDOW_MENU		(-63)
#define CMD_HELP_MENU		(-62)
#define CMD_CLIP_CUT		(-61)
#define CMD_CLIP_PASTE		(-60)
#define CMD_CLIP_COPY		(-59)
#define CMD_CLIP_CLEAR		(-58)
#define CMD_CLIP_SHOW		(-57)

typedef struct {
	int id;
	unsigned size;
} SECHEAD;

#define SEC_GROUP	8
#define SEC_KEYS	9
#define SEC_END		(-1)

#ifdef TC101
#define CONFIG_VERSION	0xA00
#else
#define CONFIG_VERSION	0xB00
#endif

/* what the functions of CONFIG.C return, or put in *status */
#define CFG_OK		0
#define CFG_NONE	(-1)	/* came to SEC_END: there is no such section */
#define CFG_WRITE	(-2)	/* cannot write */
#define CFG_READ	(-3)	/* the file ends too early */
#define CFG_OPEN	(-4)	/* cannot open the file, or create the new one */
#define CFG_FORMAT	(-5)	/* not a configuration file of this version */

/* a key that the environment or the editor has a command for */
typedef struct {
	int key;		/* a character, or the code of an extended key * 256 */
	int command;
} HOTKEY;

extern HOTKEY *hotKeys;

extern char *configName;
extern char createNew;

/* how a section's header is passed: in 1.01 itself, in 2.0 its address, and for reading only the id */
#ifdef TC101
#define HEAD_ARG	SECHEAD section
#define HEAD		section
#define ID_ARG		SECHEAD section
#define WANTED		section.id
#else
#define HEAD_ARG	SECHEAD *section
#define HEAD		(*section)
#define ID_ARG		int id
#define WANTED		id
#endif

char *readSection(char *name, ID_ARG, int *status);
int writeSection(char *name, HEAD_ARG, char *data);
void createConfig(char *name);

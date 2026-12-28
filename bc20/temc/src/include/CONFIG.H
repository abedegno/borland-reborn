/* CONFIG.H: the configuration file (TCCONFIG.TC) of the Borland C++ 2.0 environment, and the
 * editor's command table in it, which is what TEMC makes.
 *
 * A configuration file is
 *
 *	0	"Turbo C Configuration File \x1a", with its zero byte (29 bytes)
 *	29	the mark 01 0D 12 17 01 1A 00 (7 bytes)
 *	36	the version (an int; 0B00h here, and any 0Bxxh is accepted)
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
#define OP_MOVEMARK	0x36	/* + number */
#define OP_SETMARK	0x37	/* + number */
#define OP_INSERT	0x38	/* + text, closed by a zero byte */
#define OP_LITERAL	0x39	/* + number */

typedef struct {
	int id;
	unsigned size;
} SECHEAD;

#define SEC_GROUP	8
#define SEC_KEYS	9
#define SEC_END		(-1)

#define CONFIG_VERSION	0xB00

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

char *readSection(char *name, int id, int *status);
int writeSection(char *name, SECHEAD *head, char *data);
void createConfig(char *name);

/* TRANSFER.H: the programs that the system menu starts, Options|Transfer. The list is section 10 of the configuration file */
#ifndef TRANSFER_H
#define TRANSFER_H
#include "FILENAME.H"

typedef struct transferProgram {	/* 323 bytes */
	char kind;			/* 1: a translator, for items of the project; -1 (with the title) after the last program */
	char title[40];			/* a ~ stands before the letter that chooses it */
	char path[PATH_SIZE];
	char commandLine[200];		/* with the macros of TEXTS.C */
	int hotKey;			/* SHIFT_F2 to SHIFT_F10, or 0 */
} transferProgram;
#define TRANSLATOR	1
#define LAST_PROGRAM	{ -1, "\xFF" }		/* the first word is FFFF */

/* numbers of the keys, as KEYTABLE.C gives them */
#define SHIFT_F2	(-56)
#define SHIFT_F3	(-55)
#define SHIFT_F4	(-54)
#define SHIFT_F5	(-53)
#define SHIFT_F6	(-52)
#define SHIFT_F7	(-51)
#define SHIFT_F8	(-50)
#define SHIFT_F9	(-49)
#define SHIFT_F10	(-48)

extern transferProgram far transferPrograms[];		/* 12DC:0000, TRANSFER.C */
extern transferProgram far defaultTranslators[];	/* 12DE:0000, TRANSLAT.C */

/* ---- TOOLS.C. match: in the order of the overlay's stub, whose key the linker makes from these names */
#define NOT_THERE	(-1)

/* what the functions for macros do with a line */
#define CUT_MACROS		1	/* else they stay, and what they stand for comes behind them */
#define CUT_DEPENDENCIES	2	/* $DEP() goes with its argument */
#define OF_PROJECT		4	/* the names are those of the project's file that is being made, not of the edited one */

extern void copyTranslatorsTitle(int number, char *to);	/* 2568 */
extern void beginListEdit(void);			/* 021C: makes the copy that the dialogs change */
extern int numberByTitle(char *title);		/* 1363: number among the translators, or NOT_THERE */
extern void readTransfers(void);			/* 0300: after transferPrograms has changed */
extern void addTransferOptions(int number, char far *to);	/* 25EA: the translator's command line */
extern int runProgramByKey(int key);			/* 1F4E: runs the program with this hot key */
extern void removeTitleTilde(char *title);			/* 133C */
extern int findATranslator(char *title, int ask);		/* 14E2: number of the program, or NOT_THERE */
extern int runCurrentProgram(void);			/* 1EC2 */
extern void finishListChanges(int keep);			/* 0261 */
extern char *findMacroInText(char *text, int number, int how);	/* 1E5A */
extern int expandMacrosIn(char *line, int how, int last);	/* 1018: 0 when the line is of no use */
extern int countTransferList(transferProgram far *programs);	/* 0294: with the record behind the last one */
extern int howManyTranslators(void);			/* 2513 */
extern void updateMenuTitles(void);			/* 0010 */
extern int startTranslator(int program, char *line);	/* 1EA8: its exit code */

extern int chosenProgram;		/* DS:2A04: the item of the menu, or the line of the dialog */
extern int transfersCount;		/* DS:A080: the programs, and one more */

/* the macros of the command line, TEXTS.C. Those that end in a ( have an argument */
typedef struct {
	char far *name;
	int number;			/* -1 after the last one */
} macroName;
/* their numbers */
#define M_EDNAME	0
#define M_EXENAME	1
#define M_PRJNAME	2
#define M_ERRNAME	3
#define M_OUTNAME	4
#define M_NOSWAP	5
#define M_LINE	6
#define M_COL	7
#define M_ERRLINE	8
#define M_ERRCOL	9
#define M_TASM	10
#define M_SAVE	11
#define M_CONFIG	12
#define M_DRIVE	13
#define M_DIR	14
#define M_NAME	15
#define M_EXT	16
#define M_PROMPT	17
#define M_MEM	18
#define M_CAP	19
#define M_RC	20
#define M_INC	21
#define M_LIB	22
#define M_DEF	23
#define M_DEP	24
#define M_WRITEMSG	25
#define M_IMPLIB	26
#define M_MSG	27
#define M_EDIT	28
#define M_ALL	29
#define M_CUR	30
extern macroName far transferMacros[];		/* 12A6:0000 */
extern macroName far saveMacros[];		/* 12A6:00C0 */
extern macroName far captureMacros[];		/* 12A6:00D8 */

#endif

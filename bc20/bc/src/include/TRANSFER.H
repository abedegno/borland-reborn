/* TRANSFER.H: the programs that the system menu starts, Options|Transfer. The list is section 10 of the configuration file */
#ifndef TRANSFER_H
#define TRANSFER_H
#include "FILENAME.H"
#include "STATLINE.H"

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
#define SHIFT_F2	(-56 + NEW_ORDERS)
#define SHIFT_F3	(-55 + NEW_ORDERS)
#define SHIFT_F4	(-54 + NEW_ORDERS)
#define SHIFT_F5	(-53 + NEW_ORDERS)
#define SHIFT_F6	(-52 + NEW_ORDERS)
#define SHIFT_F7	(-51 + NEW_ORDERS)
#define SHIFT_F8	(-50 + NEW_ORDERS)
#define SHIFT_F9	(-49 + NEW_ORDERS)
#define SHIFT_F10	(-48 + NEW_ORDERS)

extern transferProgram far transferPrograms[];		/* TRANSFER.C */
extern transferProgram far defaultTranslators[];	/* TRANSLAT.C */

/* ---- RUNTRANS.C. match: in the order of the overlay's stub, whose key the linker makes from these names */
#define NOT_THERE	(-1)

/* what the functions for macros do with a line */
#define CUT_MACROS		1	/* every caller gives it. Without it a macro stays, what it stands for comes before it, and the
					   search finds the same macro again (read, not run) */
#define CUT_DEPENDENCIES	2	/* $DEP() goes with its argument */
#define OF_PROJECT		4	/* the names are those of the project's file that is being made, not of the edited one */

extern void copyTranslatorsTitle(int number, char *to);
extern void beginListEdit(void);			/* makes the copy that the dialogs change */
extern int numberByTitle(char *title);		/* number among the translators, or NOT_THERE */
extern void countInstalledPrograms(void);			/* after transferPrograms has changed */
extern void copyTranslatorsOptions(int number, char far *to);	/* the translator's command line */
extern int runProgramByKey(int key);			/* runs the program with this hot key */
extern void removeTitleTilde(char *title);
extern int findATranslator(char *title, int ask);		/* number of the program, or NOT_THERE */
extern int runCurrentProgram(void);
extern void finishListChanges(int keep);
extern char *findMacroInText(char *text, int number, int how);
#ifdef TC101
extern int expandMacrosIn(char *line, int ofItem);
extern int startTranslator(char *title, char *line);	/* its exit code, or NOT_THERE */
#else
extern int expandMacrosIn(char *line, int how, int last);	/* 0 when the line is of no use */
#endif
extern int countTransferList(transferProgram far *programs);	/* with the record behind the last one */
extern int howManyTranslators(void);
extern void updateMenuTitles(void);
#ifndef TC101
extern int startTranslator(int program, char *line);	/* its exit code */
#endif

extern int chosenProgram;		/* the item of the menu, or the line of the dialog */
extern int transfersCount;		/* the programs, and one more */

/* the macros of the command line, TEXTS.C. Those that end in a ( have an argument */
#ifdef TC101
#define MACRO_ROOM	15		/* for the name of each */
extern char far transferMacros[][MACRO_ROOM];	/* in the order of their numbers */
#define M_EDNAME	0
#define M_EXENAME	1
#define M_PRJNAME	2
#define M_ERRNAME	3
#define M_NOSWAP	4
#define M_LINE	5
#define M_COL	6
#define M_ERRLINE	7
#define M_ERRCOL	8
#define M_TASM	9
#define M_SAVE	10
#define M_CONFIG	11
#define M_DRIVE	12
#define M_DIR	13
#define M_NAME	14
#define M_EXT	15
#define M_PROMPT	16
#define M_MEM	17
#define M_CAP	18
#define M_MSG	19			/* behind $CAP */
#define M_EDIT	20
#define M_ALL	21			/* behind $SAVE */
#define M_CUR	22
#define M_SAVE_PROMPT	23
#define MACRO_COUNT	24
#else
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
#ifdef BC30
#define M_RC	20
#define M_TLIB	21
#define M_INC	22
#define M_LIB	23
#define M_DEF	24
#define M_DEP	25
#define M_WRITEMSG	26
#define M_IMPLIB	27
#define M_MSG	28
#define M_EDIT	29
#define M_ALL	30
#define M_CUR	31
#else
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
#endif
extern macroName far transferMacros[];
extern macroName far saveMacros[];
extern macroName far captureMacros[];
#endif

#endif

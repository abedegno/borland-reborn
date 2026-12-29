/* TRANSFER.H: the programs that the system menu starts, Options|Transfer. The list is section 10 of the configuration file */
#ifndef TRANSFER_H
#define TRANSFER_H

typedef struct transferProgram {	/* 323 bytes */
	char kind;			/* 1: a translator, for items of the project; -1 (with the title) after the last program */
	char title[40];			/* a ~ stands before the letter that chooses it */
	char path[80];
	char commandLine[200];		/* with the macros of TEXTS.C */
	int hotKey;			/* SHIFT_F2 to SHIFT_F10, or 0 */
} transferProgram;
#define TRANSLATOR	1
#define LAST_PROGRAM	{ -1, "\xFF" }		/* the first word is FFFF */

/* numbers of the keys, as the table at DS:2452 gives them */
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

#define NOT_THERE	(-1)
extern int findTransfer(char *title, int look);		/* 12AB:14E2: number of the program, or NOT_THERE */
extern void dropTilde(char *title);			/* 12AB:133C */
extern int transferByTitle(char *title);		/* 12AB:1363: number in transferPrograms, or NOT_THERE */
extern void addTransferOptions(int number, char far *to);	/* 12AB:25EA */
extern void expandMacros(char *line, int kinds, int ask);	/* 12AB:1018: $NAME and the like */
extern int runTransfer(int program, char *line);	/* 12AB:1EA8: its exit code */

/* the macros of the command line, TEXTS.C. Those that end in a ( have an argument */
typedef struct {
	char far *name;
	int number;			/* -1 after the last one */
} macroName;
extern macroName far transferMacros[];		/* 12A6:0000 */
extern macroName far saveMacros[];		/* 12A6:00C0 */
extern macroName far captureMacros[];		/* 12A6:00D8 */

#endif

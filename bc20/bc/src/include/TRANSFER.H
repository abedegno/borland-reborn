/* TRANSFER.H: programs that the menu starts */
#ifndef TRANSFER_H
#define TRANSFER_H

struct transferProgram {		/* 323 bytes */
	char kind;
	char title[322];		/* "GREP~..."; the title ends at the '~' */
};
extern struct transferProgram far transferPrograms[];	/* 12DC:0000 */

#define NOT_THERE	(-1)
extern int findTransfer(char *title, int look);		/* 12AB:14E2: number of the program, or NOT_THERE */
extern void dropTilde(char *title);			/* 12AB:133C */
extern int transferByTitle(char *title);		/* 12AB:1363: number in transferPrograms, or NOT_THERE */
extern void addTransferOptions(int number, char far *to);	/* 12AB:25EA */
extern void expandMacros(char *line, int kinds, int ask);	/* 12AB:1018: $NAME and the like */
extern int runTransfer(int program, char *line);	/* 12AB:1EA8: its exit code */

#endif

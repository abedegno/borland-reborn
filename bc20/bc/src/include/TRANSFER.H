/* TRANSFER.H: programs that the menu starts */
#ifndef TRANSFER_H
#define TRANSFER_H

struct transferProgram {		/* 323 bytes */
	char kind;
	char title[322];		/* "GREP~..."; the title ends at the '~' */
};
extern struct transferProgram far transferPrograms[];	/* 12DC:0000 */

#endif

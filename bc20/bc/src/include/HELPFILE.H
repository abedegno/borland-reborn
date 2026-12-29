/* HELPFILE.H: the help file */
#ifndef HELPFILE_H
#define HELPFILE_H

extern unsigned readIndex(void);				/* 122A:0056 */

/* ---- HELPFILE.C */
extern int findInIndex(char far *word);
extern void showHelp(void);				/* 125A:0056: about helpNumber */

#endif

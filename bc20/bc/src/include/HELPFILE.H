/* HELPFILE.H: the help file */
#ifndef HELPFILE_H
#define HELPFILE_H

extern unsigned readIndex(void);

#ifdef BC30
/* 3.0 has three help files: TCHELP.TCH and those for ObjectWindows and Turbo Vision. Help|Active file chooses one */
#define HELP_FILES	3
extern char *helpFileNames[HELP_FILES];
extern int activeHelpFile;
#endif

/* ---- HELPFILE.C */
extern int findInIndex(char far *word);
extern void showHelp(void);				/* about helpNumber */

#endif

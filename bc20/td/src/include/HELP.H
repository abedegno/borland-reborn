/* HELP.H: the help (HELP.C, ovr156) */
#ifndef HELP_H
#define HELP_H

#include "WINDOWS.H"
#include "FILES.H"

void far pascal showHelp(int back);		/* on helpNumber, or with BACK the text that showed before */
int far previousHelpTopic(void);		/* the commands of the Help menu */
int far helpOnHelp(void);
int far helpIndexPage(void);
extern int far topicLengths[];			/* 8B2Ch: the help file's table, see HELP.C */
#define HELP_TOPICS	646

extern char helpActive;					/* 9DA3h */
extern readFile *helpFile;
extern unsigned subjectCount;
extern char helpLoaded;

#endif

/* HELP.H: the help (HELP.C) */
#ifndef HELP_H
#define HELP_H

#include "WINDOWS.H"
#include "FILES.H"

void far pascal showHelp(int back);		/* on helpId, or with BACK the text that showed before */
int far previousHelpTopic(void);		/* the commands of the Help menu */
int far helpOnHelp(void);
int far helpIndexPage(void);
extern int far topicLengths[];			/* the help file's table, see HELP.C */
#define HELP_TOPICS	646

#ifdef TD286		/* match: the names that put them in their places there, see HELP.C */
#define helpActive	helpIsActive
#define helpFile	topicReader
#endif
extern char helpActive;
extern readFile *helpFile;
extern unsigned subjectCount;
extern char helpLoaded;

#endif

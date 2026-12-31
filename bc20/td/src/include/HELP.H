/* HELP.H: the help (HELP.C) */
#ifndef HELP_H
#define HELP_H

#include "TDWNAMES.H"
#include "WINDOWS.H"
#include "FILES.H"

void far pascal showHelp(int back);		/* on helpId, or with BACK the text that showed before */
int far helpIndexPage(void);
int far previousHelpTopic(void);		/* the commands of the Help menu */
int far helpOnHelp(void);
#ifdef TDW
extern void far topicLengths(void);		/* match: a table, see below. TDW.EXE has relocations here that BCC writes
						   for the address of a far function only */
#define TOPIC_LENGTH(n)	((int far *)topicLengths)[n]
#else
extern int far topicLengths[];			/* the help file's table, see HELP.C */
#define TOPIC_LENGTH(n)	topicLengths[n]
#endif
#define HELP_TOPICS	BY_VERSION(646, 700)

#ifdef TD286		/* match: the names that put them in their places there, see HELP.C */
#define helpActive	helpIsActive
#define helpFile	topicReader
#endif
extern char helpActive;
extern readFile *helpFile;
extern unsigned subjectCount;
extern char helpLoaded;

#endif

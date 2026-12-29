/* EMS.H: expanded memory (EMS.C, and EMSERROR.C). Pages have 16 KB */
#ifndef EMS_H
#define EMS_H

#include "TDWNAMES.H"

#ifdef PROFILER
/* match: the order in memory shows that these four had other names in Turbo Profiler: there they come behind the
   other variables of EMS.C, and here in front of them */
#define ownPages		ourPagesUsed
#define td386HandlesEmsPages	tD386KeepsFrame
#define usedEms	emsUsedBeforeUs
#define emsDriverPresent	emsIsPresent
#endif

struct emsHandle {
	int handle, pages;
};
extern int ownPages, td386HandlesEmsPages, usedEms, emsDriverPresent, areaEmsHandle, undoEmsHandle;
#ifdef TD286
extern unsigned emsFrame;			/* its segment in real mode; emsSegment is a selector there */
#endif
extern unsigned emsSegment;
extern char emsDevice[];		/* EMSERROR.C */
extern char useEms;			/* the configuration allows it, and there is some */
extern char symbolPageCount, symbolsInEms;	/* for the symbol table */
extern int symbolsEms;
extern char savesInEms;		/* for what windows cover */
#ifdef TD286
#define historyInEms	ringInEms	/* match: the name that puts it in its place in HISTORY.C */
#endif
extern int historyInEms;		/* for the execution history */
int far findEms(void);
int far emsPagesInUse(void);
void far startEms(void);
int far emsPagesFree(void);
int far pascal emsForSymbols(int pages);
int far pascal emsForSavedAreas(int pages);
int far pascal emsForHistory(int pages);
void far saveEmsMap(void);
void far restoreEmsMap(void);
void far pascal mapPage(int handle, unsigned page, char framePage, unsigned char pages);
void far pascal freeEms(int handle, int ofProgram);
void far freeSymbolsEms(void);
void far freeHistoryEms(void);
void far freeSavedAreasEms(void);
void far emsError(void);		/* EMSERROR.C: does not return */
void far forgetSymbolPage(void);	/* SYMRECS.C: no page of the symbol table is in the frame */

#endif

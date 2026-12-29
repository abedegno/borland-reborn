/* EMS.H: expanded memory (EMS.C, seg005, and EMSERROR.C). Pages have 16 KB */
#ifndef EMS_H
#define EMS_H
#ifdef PROFILER
#include "OLDNAMES.H"
#endif

#ifdef PROFILER
/* match: the order in memory shows that these four had other names in Turbo Profiler: there they come behind the
   other variables of EMS.C, and here in front of them */
#define emsUsed		ourPagesUsed
#define monitorMapsEms	tD386KeepsFrame
#define firstEms	emsUsedBeforeUs
#define emsFound	emsIsPresent
#endif

struct emsHandle {
	int handle, pages;
};
extern int emsUsed, monitorMapsEms, firstEms, emsFound, savedEms, historyEms;
extern unsigned emsSegment;
extern char emsDevice[];		/* EMSERROR.C */
extern char useEms;			/* the configuration allows it, and there is some */
extern char symbolPages, symbolsInEms;	/* for the symbol table: ovr086 */
extern int symbolsEms;
extern char savesInEms;		/* for what windows cover: seg012 */
extern int historyInEms;			/* ovr108 */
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
void far forgetSymbolPage(void);	/* ovr086: no page of the symbol table is in the frame */

#endif

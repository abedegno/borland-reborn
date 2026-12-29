/* P4.H: the areas of the program that the profiler counts, and the symbols that they are made from: AREAS.C (ovr087), ROUTINES.C
   (ovr094), ROUTSYM.C (ovr096), ROUTCNT.C (ovr097) and MODLINES.C (ovr098).
   AREAS.H has the records of areas, counters and callers */
#ifndef P4_H
#define P4_H

#include "TD.H"
#include "AREAS.H"
#include "SYMBOLS.H"
#include "PASUNITS.H"

/* ---- the areas (AREALIST.C, seg011, allocates these). The names of what AREALIST.C and TIMES.C have are those of P2.H */
extern area far *areaList;			/* 8450h */
extern int far *areasByName;		/* 8464h: numbers of areas, from 0 */
extern counter far *counters;		/* 845Ah */
extern int areaTotal;			/* 846Ch */
extern int orderedCount;			/* 844Ah: how many are in areasByName; differs from areaTotal until sortAreas() */
extern int countedAreas;		/* 844Eh */
extern int mostAreas;		/* 846Ah */
extern char areasUnordered;		/* 8469h: areas have been added at the end, for sortAreas() */
extern char countersState;		/* 8461h */
#define COUNTERS_IN_STEP	0	/* counter n + 1 belongs to area n */
#define COUNTERS_MATCHED	1	/* each area knows the number of its own */
#define COUNTERS_OLD		2	/* assignCounters() has to look for them by address */
extern char allNoteCallers;		/* 8460h: all areas were told to note their callers, and new ones do it, too: */
extern char callersOption;		/* 8462h: in this way, CALLERS_ */
extern char callersFound;			/* 844Ch: an area was told so */
extern char callersWanted;		/* 4497h (seg008): the callers are noted */

/* ---- AREAS.C (ovr087) */
/* what createAreas(), discardTheAreas() and setAreaOptions() mean by a set of areas */
#define AREAS_ALL	1		/* all routines */
#define AREAS_ROUTINE	2		/* the one that begins at the address */
#define AREAS_MODULE	3		/* all routines of a module; the address has its number in the offset */
#define AREAS_LINE	4		/* the line that begins at the address */
#define AREAS_LINES	5		/* all lines of a module, as AREAS_MODULE */
#define AREAS_ROUTINE_LINES 6		/* all lines of the routine that the address is in */
#define AREAS_ADDRESS	7		/* one that begins at the address, whatever is there */
/* what setAreaOptions() changes */
#define OPTION_TIMING	0
#define OPTION_CALLERS	1
#define OPTION_ACTION	2

/* ---- ROUTINES.C (ovr094) and the small files, for each other */
extern int routineCount;		/* 864Ah: all routines of the program */
extern int globalRoutines;		/* 864Ch: those among the global symbols and, for Turbo Pascal, of all units */
extern unsigned far *globalModules;	/* 864Eh: the module of each global symbol; ovr129 allocates it */
extern address programEnd;		/* 8656h: behind the last segment that has symbols */
extern char routineText[NAME_SIZE];	/* 85F8h: for qualifiedNameWithUnit() */

/* AREAS.C (ovr087) */
int far pascal createAreas(char which, address *at, int file, int line);	/* 0921: 0: there was no room for all */
void far pascal discardTheAreas(char which, address *at);			/* 109C */
int far compareAreasByNumbers(int far *a, int far *b);			/* 0179 */
area far * far pascal areaAtPlace(int number);				/* 044F: from 0, by address */
area far * far pascal areaByName(int number);				/* 0422: from 0, by name */
void far pascal setAreaOptions(char which, address *at, char option, char value);	/* 04E2 */
void far pascal readCountsOfArea(long *calls, long *time, long *longest, long *longestCall, int ofArea);	/* 1256 */
void far pascal setCounterOfArea(long calls, long time, long longest, long longestCall, int ofArea);	/* 12EB */
void far sortAreas(void);						/* 021B: and finds their lengths */
int far pascal routineLines(address *at, int add);		/* 1174 */
int far * far pascal lookUpByName(area far *a);				/* 0139 */
int far pascal compareTwoNames(area far *a, area far *b);		/* 0000 */
void far assignCounters(void);						/* 030F */
int far compareCounters(counter far *a, counter far *b);		/* 02E0 */
void far pascal readCallersOf(int file, int ofArea);			/* 145E */
void far pascal saveCallersOf(int file, int ofArea);			/* 1374 */
int far pascal compareToCounters(address *at, counter far *c);		/* 02F6 */
int far pascal compareWithNumbered(area *a, int far *number);		/* 00EC */
int far compareAreaAddresses(area far *a, area far *b);			/* 0205 */
void far pascal dropArea(area far *a);				/* 0ED1 */

/* ROUTINES.C (ovr094). A routine is a symbol that isRoutine() knows */
int far pascal backToRoutine(address *at);				/* 0255 */
int far pascal symbolsInModule(int module);				/* 0802 */
int far segmentInMemory(int number);				/* 097A */
char * far pascal routineNameOf(int number, int unused);			/* 0C62 */
int far numberOfOverlays(void);					/* 0917 */
int far pascal compareSegmentsNumerically(unsigned segment, segmentRecord far *s);	/* 0882 */
int far numberOfGlobalNames(void);						/* 085C */
int far pascal procedureInUnit(int number);				/* 0BD3 */
int far countUnits(void);						/* 0D49 */
int far pascal moduleNumber(address *at);				/* 08E2 */
int far pascal unitSymbolCount(int unit);					/* 0842 */
unsigned far pascal lengthOfSegmentNumber(int number);				/* 0960 */
int far pascal symbolNumberWithName(int number);				/* 0BB6 */
char * far pascal qualifiedNameWithUnit(int number, int unused);			/* 0C7E */
int far pascal nextFunctionInAModule(int number, int module, int first);		/* 0AA0 */
int far pascal nextRoutineSymbolFrom(unsigned number, unsigned last, int first);		/* 09A2 */
int far pascal whichModuleHoldingSegment(unsigned segment);			/* 089B */
int far pascal precedingInAModule(int number, int module);		/* 0B92 */
unsigned far pascal distance(address far *from, address far *to);	/* 0552 */
char * far moduleNameSorted(int number);				/* 086C */
int far pascal previousRoutineFrom(unsigned number, unsigned first);			/* 0AEF */
int far pascal nextRoutineInTheNameOrder(unsigned number, unsigned last, int first);		/* 0A41 */
int far pascal previousGlobalByName(unsigned number, unsigned first);			/* 0B4A */
int far pascal addressText(address far *at, char *to, char what);	/* 07CF */
int far countModuleRecords(void);						/* 0864 */
int far lineCount(void);						/* 0D55 */
unsigned far pascal lengthOfCode(address far *at);			/* 075C */
unsigned far pascal lengthOfArea(area far * far *next, address far *at);	/* 06A2 */
int far pascal unitWithNumberedRoutine(int *number);				/* 0CF1 */

/* ROUTSYM.C (ovr096) */
symbol far * far pascal symbolInModule(int number, int module);		/* 0000 */
symbol far * far pascal routineInUnitAt(address *at);			/* 01B5 */
symbol far * far pascal routineInModuleAt(address *at);			/* 0175 */
symbol far * far pascal globalRoutineAt(address *at);			/* 004F */
symbol far * far pascal localSymbolInUnit(int number, int unit);		/* 0018 */
symbol far * far pascal procedureAt(address *at, int next);		/* 00A0 */

/* ROUTCNT.C (ovr097) */
void far findProgramEnd(void);						/* 015E */
void far countRoutines(void);						/* 018C */
int far pascal routinesInModule(int module);				/* 0062 */
void far findModules(void);						/* 0225 */
int far pascal countRoutinesInUnit(int unit);				/* 00D8 */

/* MODLINES.C (ovr098) */
int far pascal everyLineOfModule(int module, int add);			/* 007A */

/* ---- functions of other packages. A #define: the name in the object files is a placeholder */
#define isRoutine	ovr095_0000
#define routineAddress	ovr095_00B0
#define symbolInUnitAt	ovr132_014A
#define moduleOfSymbol	ovr132_0438
#define findNameOf	ovr090_0B0E
int far pascal isRoutine(symbol far *s);
int far pascal routineAddress(symbol far *s, address *to);	/* the same, and where it begins */
symbol far * far pascal symbolInUnitAt(address *at, scope far *s);
int far pascal moduleOfSymbol(int number);
char far pascal findNameOf(address *at, int *name, unsigned char *file, char what);	/* a NAME_ */
typedef int (far *farComparison)(void far *a, void far *b);
void far pascal farQuickSort(void far *array, int count, int size, farComparison compare);
int far pascal compareFarAddresses(address far *a, address far *b);
area far * far pascal findArea(address *at);
area far * far pascal areaAround(address *at);
area far * far pascal areaNotBefore(address *at);		/* the next one that begins, or 0 */
int far pascal setMostAreas(int n);
int far pascal areaNumber(area far *a);		/* from 1; 0 for none */
void far forgetAreas(void);
callerRecord * far pascal newPath(int size);	/* 0: no room */

/* shared functions that have no declaration in the headers of TD, or another one */
segmentRecord far * far pascal segmentRecordAt(int number);

#endif

/* ROUTINES.H: the routines and lines of the program, which areas are made from: ISROUT.C, ROUTINES.C, ROUTSYM.C,
   ROUTCNT.C and MODLINES.C */
#ifndef ROUTINES_H
#define ROUTINES_H

#include "AREAS.H"
#include "SYMBOLS.H"
#include "PASUNITS.H"

/* ---- ISROUT.C */
int far pascal isRoutine(symbol far *s);
int far pascal routineAddress(symbol far *s, address *to);	/* the same, and where it begins */

extern int routineCount;		/* all routines of the program */
extern int routineGlobals;		/* those among the global symbols and, for Turbo Pascal, of all units */
extern unsigned far *globalModules;	/* the module of each global symbol; allocated when the symbols are read */
extern address endOfCode;		/* behind the last segment that has symbols */
extern char routineText[NAME_SIZE];	/* for qualifiedNameWithUnit() */

/* ---- ROUTINES.C. A routine is a symbol that isRoutine() knows */
int far pascal backToRoutine(address *at);
int far pascal symbolsInModule(int module);
int far segmentInMemory(int number);
char * far pascal routineNameOf(int number, int unused);
int far numberOfOverlays(void);
int far pascal compareSegmentsNumerically(unsigned segment, segmentRecord far *s);
int far numberOfGlobalNames(void);
int far pascal procedureInUnit(int number);
int far countUnits(void);
int far pascal moduleNumber(address *at);
int far pascal unitSymbolCount(int unit);
unsigned far pascal lengthOfSegmentNumber(int number);
int far pascal numberOfGlobalByName(int place);
char * far pascal qualifiedNameWithUnit(int number, int unused);
int far pascal nextFunctionInAModule(int number, int module, int inclusive);
int far pascal nextRoutineSymbolFrom(unsigned number, unsigned last, int inclusive);
int far pascal whichModuleHoldingSegment(unsigned segment);
int far pascal precedingInAModule(int number, int module);
unsigned far pascal distance(address far *from, address far *to);
char * far moduleNameSorted(int number);
int far pascal previousRoutineFrom(unsigned number, unsigned first);
int far pascal nextRoutineInTheNameOrder(unsigned number, unsigned last, int inclusive);
int far pascal previousGlobalByName(unsigned number, unsigned first);
#ifdef OLD_ADDRESSTEXT
/* match: AREALIST.C, COLLECT.C and CALLWIN.C pass WHAT as an int: they were compiled without the types of the parameters */
int far pascal addressText();
#else
int far pascal addressText(address far *at, char *to, char what);	/* the name of what is there; WHAT: NAME_ */
#endif
int far countModuleRecords(void);
int far lineCount(void);
unsigned far pascal lengthOfCode(address far *at);
unsigned far pascal lengthOfArea(area far * far *next, address far *at);
int far pascal unitWithNumberedRoutine(int *number);

/* ---- ROUTSYM.C */
symbol far * far pascal symbolInModule(int number, int module);
symbol far * far pascal routineInUnitAt(address *at);
symbol far * far pascal routineInModuleAt(address *at);
symbol far * far pascal globalRoutineAt(address *at);
symbol far * far pascal localSymbolInUnit(int number, int unit);
symbol far * far pascal procedureAt(address *at, int next);

/* ---- ROUTCNT.C */
void far findProgramEnd(void);
void far countRoutines(void);
int far pascal routinesInModule(int module);
void far findModules(void);
int far pascal countRoutinesInUnit(int unit);

/* ---- MODLINES.C */
int far pascal everyLineOfModule(int module, int add);

#endif

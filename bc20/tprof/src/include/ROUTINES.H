/* ROUTINES.H: the routines and lines of the program, which areas are made from: ISROUT.C, ROUTINES.C, ROUTSYM.C,
   ROUTCNT.C and MODLINES.C */
#ifndef ROUTINES_H
#define ROUTINES_H

#include "AREAS.H"
#include "SYMBOLS.H"
#include "PASUNITS.H"

/* ---- ISROUT.C */
int far pascal routineAddress(symbol far *s, address *to);	/* the same, and where it begins */
int far pascal isRoutine(symbol far *s);

extern unsigned far *globalModules;	/* the module of each global symbol; allocated when the symbols are read */
extern int routineGlobals;		/* those among the global symbols and, for Turbo Pascal, of all units */
extern int routineCount;		/* all routines of the program */
#ifdef BC30
extern int parserTypes[];		/* as in EXPR.H; it has its place here */
#endif
extern address endOfCode;		/* behind the last segment that has symbols */
#ifdef BC30
extern int *routinesOfModules;		/* how many each module has */
extern int lastGlobalCount;		/* where globalRoutine() stands: this many-th routine ... */
extern int lastGlobal;			/* ... is this one, by name; 0: it has to start again */
extern int lastRoutineCount;		/* the same for routineOfModule() */
extern int lastRoutine;
extern int lastModule;
extern list *shownGlobals;		/* which global routines the Coverage window has: BLOCKS.C */
#endif
extern char routineText[NAME_SIZE];	/* for qualifiedNameWithUnit() */

/* ---- ROUTINES.C. A routine is a symbol that isRoutine() knows */
char * far pascal routineNameOf(int number, int unused);
char * far pascal qualifiedNameWithUnit(int number, int unused);
int far countUnits(void);
int far numberOfGlobalNames(void);
int far pascal unitSymbolCount(int unit);
int far pascal symbolsInModule(int module);
#ifdef OLD_ADDRESSTEXT
/* match: AREALIST.C, COLLECT.C and CALLWIN.C pass WHAT as an int: they were compiled without the types of the parameters */
int far pascal addressText();
#else
int far pascal addressText(address far *at, char *to, char what);	/* the name of what is there; WHAT: NAME_ */
#endif
unsigned far pascal lengthOfArea(area far * far *next, address far *at);
unsigned far pascal distance(address far *from, address far *to);
int far countModuleRecords(void);
int far pascal backToRoutine(address *at);
unsigned far pascal lengthOfCode(address far *at);
int far pascal whichModuleHoldingSegment(unsigned segment);
unsigned far pascal lengthOfSegmentNumber(int number);
int far segmentInMemory(int number);
int far numberOfOverlays(void);
char * far moduleNameSorted(int number);
int far pascal unitWithNumberedRoutine(int *number);
int far pascal nextRoutineSymbolFrom(unsigned number, unsigned last, int inclusive);
int far pascal nextFunctionInAModule(int number, int module, int inclusive);
int far pascal previousRoutineFrom(unsigned number, unsigned first);
int far pascal precedingInAModule(int number, int module);
int far pascal procedureInUnit(int number);
#ifdef BC30
int far pascal nextRoutineInTheNameOrder(unsigned number, int inclusive);
#else
int far pascal nextRoutineInTheNameOrder(unsigned number, unsigned last, int inclusive);
#endif
int far pascal previousGlobalByName(unsigned number, unsigned first);
int far pascal numberOfGlobalByName(int place);
int far lineCount(void);
int far pascal moduleNumber(address *at);
#ifdef BC30
int far globalRoutine(unsigned number);	/* the symbol that is routine NUMBER of the global symbols, by name */
int far routineOfModule(int module, unsigned number);	/* the symbol that is routine NUMBER of MODULE */
#endif
int far pascal compareSegmentsNumerically(unsigned segment, segmentRecord far *s);

/* ---- ROUTSYM.C */
symbol far * far pascal localSymbolInUnit(int number, int unit);
symbol far * far pascal symbolInModule(int number, int module);
symbol far * far pascal routineInModuleAt(address *at);
symbol far * far pascal globalRoutineAt(address *at);
symbol far * far pascal procedureAt(address *at, int next);
symbol far * far pascal routineInUnitAt(address *at);

/* ---- ROUTCNT.C */
void far countRoutines(void);
#ifdef BC30
int far countAllRoutines(void);		/* countRoutines() without the limits */
#endif
void far findProgramEnd(void);
void far findModules(void);
int far pascal routinesInModule(int module);
#ifdef BC30
void far forgetRoutineSearches(void);
#endif
int far pascal countRoutinesInUnit(int unit);

/* ---- MODLINES.C */
int far pascal everyLineOfModule(int module, int add);

#endif

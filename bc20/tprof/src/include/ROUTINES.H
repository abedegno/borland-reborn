/* ROUTINES.H: the routines and lines of the program, which areas are made from: ISROUT.C (ovr095), ROUTINES.C (ovr094), ROUTSYM.C (ovr096),
   ROUTCNT.C (ovr097) and MODLINES.C (ovr098) */
#ifndef ROUTINES_H
#define ROUTINES_H

#include "AREAS.H"
#include "SYMBOLS.H"
#include "PASUNITS.H"

/* ---- ISROUT.C (ovr095) */
int far pascal isRoutine(symbol far *s);
int far pascal routineAddress(symbol far *s, address *to);	/* the same, and where it begins */

extern int routineCount;		/* 864Ah: all routines of the program */
extern int routineGlobals;		/* 864Ch: those among the global symbols and, for Turbo Pascal, of all units */
extern unsigned far *globalModules;	/* 864Eh: the module of each global symbol; ovr129 allocates it */
extern address endOfCode;		/* 8656h: behind the last segment that has symbols */
extern char routineText[NAME_SIZE];	/* 85F8h: for qualifiedNameWithUnit() */

/* ---- ROUTINES.C (ovr094). A routine is a symbol that isRoutine() knows */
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
#ifdef OLD_ADDRESSTEXT
/* match: AREALIST.C, COLLECT.C and CALLWIN.C pass WHAT as an int: they were compiled without the types of the parameters */
int far pascal addressText();
#else
int far pascal addressText(address far *at, char *to, char what);	/* 07CF: the name of what is there; WHAT: NAME_ */
#endif
int far countModuleRecords(void);						/* 0864 */
int far lineCount(void);						/* 0D55 */
unsigned far pascal lengthOfCode(address far *at);			/* 075C */
unsigned far pascal lengthOfArea(area far * far *next, address far *at);	/* 06A2 */
int far pascal unitWithNumberedRoutine(int *number);				/* 0CF1 */

/* ---- ROUTSYM.C (ovr096) */
symbol far * far pascal symbolInModule(int number, int module);		/* 0000 */
symbol far * far pascal routineInUnitAt(address *at);			/* 01B5 */
symbol far * far pascal routineInModuleAt(address *at);			/* 0175 */
symbol far * far pascal globalRoutineAt(address *at);			/* 004F */
symbol far * far pascal localSymbolInUnit(int number, int unit);		/* 0018 */
symbol far * far pascal procedureAt(address *at, int next);		/* 00A0 */

/* ---- ROUTCNT.C (ovr097) */
void far findProgramEnd(void);						/* 015E */
void far countRoutines(void);						/* 018C */
int far pascal routinesInModule(int module);				/* 0062 */
void far findModules(void);						/* 0225 */
int far pascal countRoutinesInUnit(int unit);				/* 00D8 */

/* ---- MODLINES.C (ovr098) */
int far pascal everyLineOfModule(int module, int add);			/* 007A */

#endif

/* STARTUP.H: what is called once at the start (STARTUP.C, ovr129) */
#ifndef STARTUP_H
#define STARTUP_H
#ifdef PROFILER
#include "OLDNAMES.H"
#endif

void far checkNumberedCalls(void);
void far openHelpFile(void);
void far startWindows(void);
void far startSavedAreas(void);

/* the memory for what the windows cover, for COVERED.C */
extern unsigned areaSize;
extern void *keptInReserve;
extern unsigned char areaInReserve;
extern char blockPages;
extern unsigned blockStart, blockSegment;
extern unsigned limitOfBlock;
#define RESERVE		1400		/* bytes, given back so that the message has memory */

#endif

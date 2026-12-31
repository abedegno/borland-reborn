/* STARTUP.H: what is called once at the start (STARTUP.C) */
#ifndef STARTUP_H
#define STARTUP_H

void far startWindows(void);
void far startSavedAreas(void);
void far openHelpFile(void);
void far checkNumberedCalls(void);

/* the memory for what the windows cover, for CELLMEM.C */
#ifdef TD286		/* match: its compiler places them by their names, and only such ones give the order there */
#define areaSize	wholeBytes
#define blockAddress	areasStart
#define limitOfBlock	usedOffset
#endif
extern char blockPages;
extern unsigned areaSize;		/* bytes of the whole block, not of one area */
extern address blockAddress;		/* where the block begins. One variable, so that the two words stay together */
extern unsigned limitOfBlock;		/* the offset behind the last area in it: the next one goes there */
#ifdef BC30
#if !defined(TDW) || defined(PROFILER)	/* static in TDW.EXE */
extern int numberOfAreas;		/* used only in CELLMEM.C. match: declared here, it gets its address between its neighbours */
#endif
#endif
extern unsigned char areaInReserve;
extern void *keptInReserve;
#define RESERVE		1400		/* bytes, given back so that the message has memory */

#endif

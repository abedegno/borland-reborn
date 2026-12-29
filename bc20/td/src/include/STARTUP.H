/* STARTUP.H: what is called once at the start (STARTUP.C) */
#ifndef STARTUP_H
#define STARTUP_H

void far checkNumberedCalls(void);
void far openHelpFile(void);
void far startWindows(void);
void far startSavedAreas(void);

/* the memory for what the windows cover, for CELLMEM.C */
#ifdef TD286		/* match: its compiler places them by their names, and only such ones give the order there */
#define areaSize	wholeBytes
#define blockAddress	areasStart
#define limitOfBlock	usedOffset
#endif
extern unsigned areaSize;
extern void *keptInReserve;
extern unsigned char areaInReserve;
extern char blockPages;
extern address blockAddress;		/* where the block begins. One variable, so that the two words stay together */
extern unsigned limitOfBlock;
#define RESERVE		1400		/* bytes, given back so that the message has memory */

#endif

/* AREALIST.H: the list of all areas, their counters, and finding an area by its address: AREALIST.C (seg011) */
#ifndef AREALIST_H
#define AREALIST_H

#include "AREAS.H"

/* ---- AREALIST.C (seg011) */
#define MOST_AREAS	2515
extern unsigned probeSlots;		/* 8446h: the greatest power of two within hashSize */
extern char areaCharacter;		/* 8448h: what markOfArea() has found; ' ' for a line without area */
extern int orderedCount;		/* 844Ah: elements of areasByAddress[] that are in order, and that findArea() can find */
extern char anyCallersNoted;		/* 844Ch: an area was told to note its callers */
extern int countedAreas;		/* 844Eh: areas that runCounters[] has counters for */
extern area far *areasByAddress;	/* 8450h: in the order of their addresses */
extern int far *hashTable;		/* 8454h: numbers of areas from 1; 0: free */
extern unsigned hashSize;		/* 8458h */
extern unsigned probeStep;		/* 845Eh: see tryNext() */
extern counter far *runCounters;		/* 845Ah */
#define COUNTER_OF(a)	(&runCounters[(a)->counter])

int far newAreas(void);			/* 0003: memory for maxAreas of them. 0, or 2 when there is not enough */
void far clearHash(void);		/* 00E9 */
area far * far pascal areaFrom(address *at);	/* 01D2: the area that begins there, by hashTable; only in a run */
area far * far pascal findArea(address *at);	/* 0260: the same by the order. lastProbe comes near when there is none */
void far pascal paddedAreaName(char *to, area far *a);	/* 028A: exactly nameWidth characters */
void far pascal areaName(char *to, area far *a);	/* 02CC */
area far * far pascal areaAround(address *at);	/* 02ED: the area that it is in, or 0 */
void far plantAreas(void);		/* 03D9: puts an INT 3 where each area begins */
void far pascal plantAreasIn(unsigned segment);	/* 0470: only in an overlay that has come into memory */
void far liftAreas(void);		/* 04D9 */
void far pascal liftAreasIn(unsigned segment);	/* 0546 */
int far pascal setArea(address *at, int isAddress, int what);	/* 05AE */
#define SA_REMOVE	0
#define SA_ADD		1
#define SA_ALWAYS	2
#define SA_TOGGLE	-1
area far * far pascal areaNotBefore(address *at);	/* 0697: the first area that begins there or later, or 0 */
int far pascal setMostAreas(int most);	/* 0704: 1 when it is another number */
int far pascal areaNumber(area far *a);	/* 072E: from 1; 0 for 0 */
int far pascal placeByName(int far *element);	/* 075C: from 0 */
void far pascal markOfArea(area far *a);	/* 0789 */
int far hasCallers(void);		/* 07A6 */
void far redrawAreas(void);		/* 07AF: in all windows that show areas */
void far forgetAreas(void);		/* 07D8 */
void far emptyAreas(void);		/* 07ED: the same, but the counters stay until they are made anew */

#endif

/* AREALIST.H: the list of all areas, their counters, and finding an area by its address: AREALIST.C */
#ifndef AREALIST_H
#define AREALIST_H

#include "AREAS.H"

/* ---- AREALIST.C */
#define MOST_AREAS	2515
extern unsigned probeSlots;		/* the greatest power of two within hashSize */
extern char areaCharacter;		/* what markOfArea() has found; ' ' for a line without area. The windows put it before
					   the line, and behind it: */
#define AREA_ARROW	0x10		/* a character like an arrowhead */
extern int orderedCount;		/* elements of areasByAddress[] that are in order, and that findArea() can find */
extern char anyCallersNoted;		/* an area was told to note its callers */
extern int countedAreas;		/* areas that runCounters[] has counters for */
extern area far *areasByAddress;	/* in the order of their addresses */
extern int far *hashTable;		/* numbers of areas from 1; 0: free */
extern unsigned hashSize;
extern unsigned probeStep;		/* see tryNext() */
extern counter far *runCounters;
#define COUNTER_OF(a)	(&runCounters[(a)->counter])

int far newAreas(void);			/* memory for maxAreas of them. 0, or: */
#define NO_ROOM_FOR_AREAS 2
void far clearHash(void);
area far * far pascal areaFrom(address *at);	/* the area that begins there, by hashTable; only in a run */
area far * far pascal findArea(address *at);	/* the same by the order. lastProbe comes near when there is none */
void far pascal paddedAreaName(char *to, area far *a);	/* exactly nameWidth characters */
void far pascal areaName(char *to, area far *a);
area far * far pascal areaAround(address *at);	/* the area that it is in, or 0 */
void far plantAreas(void);		/* puts an INT 3 where each area begins */
void far pascal plantAreasIn(unsigned segment);	/* only in an overlay that has come into memory */
void far liftAreas(void);
void far pascal liftAreasIn(unsigned segment);
int far pascal setArea(address *at, int isAddress, int what);	/* asks for a change; see there for the answer */
#define SA_REMOVE	0		/* these three are the same as CH_ */
#define SA_ADD		1
#define SA_ALWAYS	2		/* sets newOption, whether there is an area or not */
#define SA_TOGGLE	-1
area far * far pascal areaNotBefore(address *at);	/* the first area that begins there or later, or 0 */
int far pascal setMostAreas(int most);	/* 1 when it is another number */
int far pascal areaNumber(area far *a);	/* from 1; 0 for 0 */
int far pascal placeByName(int far *element);	/* from 0 */
void far pascal markOfArea(area far *a);
int far hasCallers(void);
void far redrawAreas(void);		/* in all windows that show areas */
void far forgetAreas(void);
void far emptyAreas(void);		/* the same, but the counters stay until they are made anew */

#endif

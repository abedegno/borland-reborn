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
#ifdef BC30
int far plantAreas(void);		/* puts an INT 3 where each area begins; 0: there are too many */
int far plantedOne(void);		/* counts an INT 3; 0 when there is no more room for one in a Windows program */
#else
void far plantAreas(void);		/* puts an INT 3 where each area begins */
#endif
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
#ifdef BC30
int far pascal setMostWindowProcedures(int most);	/* the same for the areas that get messages of Windows */
#endif
int far pascal areaNumber(area far *a);	/* from 1; 0 for 0 */
int far pascal placeByName(int far *element);	/* from 0 */
void far pascal markOfArea(area far *a);
int far hasCallers(void);
void far redrawAreas(void);		/* in all windows that show areas */
void far forgetAreas(void);
#ifdef BC30
int far pascal saveBlockCounts(int file);	/* 1 when it went well. For readBlockCounts(): */
#define AR_BLOCK_COUNTS	0x2012		/* a byte, and at the end an empty one */
void far pascal readBlockCounts(int file);
void far moveAreas(unsigned number, unsigned selector, int unloaded);	/* the areas of a segment that has moved */
int far newMessageCounter(void);	/* a counter for one kind of message; 0: there are no more */
void far freeMessageCounter(int number);

/* ---- each symbol table of a Windows program has areas of its own */
typedef struct {
	int areaTotal, messageCounters, orderedCount;
	counter far *runCounters;
	int firstFree;
	area far *areasByAddress;
	int far *areasByName;
	int far *hashTable;
	unsigned hashSize, probeSlots;
	int countedAreas;
	unsigned char far *blockBytes;
	unsigned char far *blockCounts;
	unsigned far *blockOrder;
	int messageList;
} profile;
void far saveProfile(void);
profile * far newProfile(void);		/* the present one, saved in a record of its own */
void far useProfile(profile *p);	/* P can be 0 */
extern int messageCounters;		/* taken by newMessageCounter() that were never given back */
extern int mostWindowProcedures;	/* the counters for messages that there are */
#endif
void far emptyAreas(void);		/* the same, but the counters stay until they are made anew */

#endif

/* LINESCAN.H: the points where the debugger has to look while a line runs (LINESCAN.ASM, seg043) */
#ifndef LINESCAN_H
#define LINESCAN_H

#include "TD.H"

/* ---- LINESCAN.ASM (seg043): puts INT 3 at the instructions of a line where the debugger has to look, and at the places
   where the line can be left. Between them the program runs at full speed */
typedef struct {
	address at;
	unsigned char kept;		/* the byte that INT 3 has replaced */
	char kind;			/* POINT_ */
} scanPoint;
#define POINT_DS	0		/* reads or writes memory at DS, which may be the screen's */
#define POINT_ES	1
#define POINT_DS_ES	2
#define POINT_CALL	3
#define POINT_INT	4		/* the screen may be needed: interrupts and ports */
#define POINT_ODD	5		/* its effect has to be seen by running it alone */
#define POINT_EXIT	6		/* not a part of the line any more */
#define POINT_FAR_CALL	7		/* a call whose target is not known before */
#define POINT_FAR_JUMP	8		/* a jump or return, the same */
#define POINT_AGAIN	9		/* the start of the line: a loop */
#define MAP_WORDS	256
#define POINT_BYTES	256
void far startScan(char *map, int words, scanPoint *points, int bytes);
int far scanLine(unsigned segment, unsigned from, unsigned start, int length, int mode);	/* 0: too much for it */
void far moveScanPoints(unsigned from, unsigned to);
int far findScanPoint(unsigned segment, unsigned offset);	/* its kind or -1 */
void far putPointsIn(unsigned segment);		/* a segment has been loaded */
void far takePointsFrom(unsigned segment);	/* it goes away */
void far dropScanPoints(void);
void far allowScreen(void);			/* takes away the points that watch for the screen */
void far takeScanPoint(void);			/* the one that findScanPoint() has found */
void far putScanPoint(void);
void far addExit(unsigned segment, unsigned offset);
int far isInLine(unsigned segment, unsigned offset);
extern char startsPassed;		/* 9DBBh: POINT_AGAIN was reached */
extern char kindAtStart;		/* 9DBAh: what POINT_AGAIN has replaced, or -1 */
extern scanPoint scanPoints[];		/* 9B90h */

#endif

/* P2.H: the areas as a list (AREALIST.C, seg011), times and percentages as text, and the order of far arrays (TIMES.C, seg003), the start
   and the end of a run (RUNNING.C, seg004), and the commands of the main menu, the keys that work everywhere and the
   statistics files (MAINCMDS.C, ovr066 to ovr068). The records `area' and `counter' are in AREAS.H */
#ifndef P2_H
#define P2_H

#include "P1.H"
/* the placeholders of P1.H for functions that have their names here */
#undef areaFrom
#undef areaAround
#undef plantAreasIn
#undef liftAreasIn
#undef stopForUser
#include "SYMBOLS.H"
#include "WINDOWS.H"
#include "RUN.H"
#include "MESSAGES.H"


#define COUNTER_OF(a)	(&runCounters[(a)->counter])

/* ---- the profiler's kinds of windows (window.kind) */
#define W_INTERRUPTS	0x5F
#define W_OVERLAYS	0x60
#define W_CALLERS	0x61
#define W_AREAS		0x62
#define W_PROFILE	0x63		/* "Execution Profile". W_FILES is in ACTIVITY.H */

/* ---- AREALIST.C (seg011) */
#define MOST_AREAS	2515
extern unsigned probeSlots;		/* 8446h: the greatest power of two within hashSize */
extern char areaCharacter;			/* 8448h: what markOfArea() has found; ' ' for a line without area */
extern int orderedCount;		/* 844Ah: elements of areasByAddress[] that are in order, and that findArea() can find */
extern char anyCallersNoted;		/* 844Ch: ovr087_0471 has set CALLERS_ for some area (set from its argument) */
extern int countedAreas;		/* 844Eh: areas that runCounters[] has counters for */
extern area far *areasByAddress;			/* 8450h: in the order of their addresses */
extern int far *hashTable;		/* 8454h: numbers of areas from 1; 0: free */
extern unsigned hashSize;		/* 8458h */
extern unsigned probeStep;		/* 845Eh: see tryNext() */
extern char validCounters;		/* 8461h: CS_ */
#define CS_NONE		0
#define CS_VALID	1		/* they belong to areasByAddress[] */
#define CS_STALE	2		/* areas have come or gone since; assignCounters makes them anew */
extern int far *areasByName;		/* 8464h: numbers of areas from 0 */
extern char areasUnordered;		/* 8469h: ovr087_021B has to order them */
extern int maxAreas;			/* 846Ah */
extern int areaTotal;			/* 846Ch */
extern char programOverlaid;		/* 8476h: the program has overlays */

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

/* ---- TIMES.C (seg003) */
void far pascal showNewProgram(int isNew);		/* 0096: LOADUI.C of Turbo Debugger has one, too */
void far pascal farQuickSort(void far *array, int count, int size, farComparison compare);	/* 036E */
int far pascal compareFarAddresses(address far *a, address far *b);	/* 039F: below 0, 0, above 0 */
char * far percentage(unsigned long part, unsigned long whole);	/* 041A: " 12%". The text is static, as the next */
void far fillText(char *to, char c, int n);		/* 04A6: writes N times C, and a 0 */
char * far longTimeText(unsigned long time, int places);	/* 04CD: ticks as "n.nnn sec"; divides TIME by 10^PLACES */
char * far timeText(unsigned long time);		/* 064F */

/* ---- what a stop makes out of date, so that the windows find it anew */
extern char staleProfile;		/* 6E3Dh: the Execution Profile window's */
extern char staleOverlays;		/* 709Ch */
extern char staleCallers;		/* 70BEh. ACTIVITY.H has staleFiles and staleSums */

/* ---- RUNNING.C (seg004). RUN.H declares getPsp() 0004, setPsp() 0021, switchPsp() 004D, runProgram() 0197, stateText() 01B6,
   showStatus() 01DB and canRunFreely() 0472, which Turbo Debugger has too */
extern int runsWanted;			/* 155Ch: how often the program is to run */
extern int finishedRunTotal;			/* 6D62h */
extern char hasStartedProgram;			/* 6D6Ah: the program has been started, and has not ended yet */
extern char lastModeUsed;			/* 6E3Fh: profileMode when the program was let go on (MODE_) */
int far askToReload(void);		/* 0065: the program has ended; 1 when it is loaded again */
void far pascal setProfileMode(int mode);	/* 020D: MODE_; clears the counters */
void far pascal stopForUser(int state);	/* 0229: the program has stopped, PS_: shows the results; does not return */
int far runNumber(void);		/* 0442: of the present run, from 1 */
int far betweenRuns(void);		/* 044F: no run is unfinished (inferred; nothing calls it) */
void far forgetRun(void);		/* 048F */

/* ---- MAINCMDS.C (ovr066, ovr067 and ovr068). COMMANDS.H declares mainMenu, closeCurrentWindow() ovr067_047D, doHotKey() 034A,
   takeHotKey() 0147, moveFreely() 0099, kindOfHotKey() 0117 and showACpu() ovr066_087C; GETINFO.H showAbout() ovr066_003E */
extern int keyWaiting;			/* 6D06h: hotKey of Turbo Debugger; the order of the variables needs another name */
#define hotKey	keyWaiting
int far pascal addressOfThisWindow(window *w, address *to);	/* ovr067_0202: of what is selected in W: a CPU, Module, Routines, Areas or
							   Execution Profile window; 0 when there is none */
int far toggleAnAreaAtThisLine(void);	/* ovr067_033B */
void far resetTheCounters(void);	/* ovr067_049E: everything that was collected goes away */
int far clearAllCounters(void);		/* ovr067_058B: the same as a command: draws all windows, too */
int far changeToDirectory(char *name);	/* ovr066_0302: 0 when it worked */

#endif

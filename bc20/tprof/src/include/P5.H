/* P5.H: the Execution Profile window (PROFWIN.C, ovr079 and ovr080) */
#ifndef P5_H
#define P5_H

#include "ACTIVITY.H"
#include "P2.H"
#include "P4.H"
#include "LISTPANE.H"

/* what the window keeps in window.data */
typedef struct {
	listPane *lines;
	int shownAs;			/* SHOW_ */
	int sortedBy;			/* SORT_ */
	int filter;			/* FILTER_ */
	int module;			/* with FILTER_MODULE: number and name of the module */
	char *moduleName;
	list *shown;			/* the lines: numbers of areas from 1 in the order of addresses; with SHOW_MODULES of modules */
	list *unused;			/* nothing in the program sets it. It is disposed of with the window */
	int percentShown;		/* the time of all lines, of totalTime */
	unsigned long time;		/* sums of all lines */
	unsigned long calls;
	unsigned long mostTime;		/* the greatest of an area (or module): it has the longest bar */
	unsigned long mostCalls;
	unsigned long mostPerCall;
	unsigned long longest;
	unsigned timeScale;		/* per cent of the full length for the longest bars, with SHOW_BOTH */
	unsigned callScale;
} profileData;

#define SHOW_TIME	0
#define SHOW_COUNTS	1
#define SHOW_BOTH	2		/* two lines for each area: the counts and the time */
#define SHOW_PER_CALL	3
#define SHOW_LONGEST	4
#define SHOW_MODULES	5		/* the time of each module */
#define SORT_NAME	0
#define SORT_ADDRESS	1
#define SORT_FREQUENCY	2		/* by what is shown, the greatest first */
#define FILTER_ALL	0
#define FILTER_PARTIAL	1		/* areas were taken out with "Current" */
#define FILTER_MODULE	2

/* ---- ovr079 */
int far pascal newProfileWindow(place *size, int areaNumber, int height);	/* 0000: with a HEIGHT below 0 half the screen, else
										   SIZE or, for 0, the usual one. AREANUMBER is selected;
										   0: none */
int far openProfileWindow(place *size);		/* 011F */
int far pascal selectedAreaAddress(window *w, address *to);	/* 04C3: 0 when no area is selected */
void far pascal collectAreas(window *w);	/* 0926: makes the list anew */
void far refreshWholeProfile(window *w);	/* 0CC3: that, and shows it */
void far printTheWindow(window *w);		/* 10C3 */
/* ---- ovr080 */
unsigned long far averagePerCall(counter far *c);	/* 0275: in modes with a sampling timer, in hundredths of a tick */
void far pascal selectTheAreaNumber(window *w, int number);	/* 07D0 */
void far pascal selectAreaInProfile(area far *a);	/* 0830: in the window, if there is one, and the area was counted */
void far pascal drawProfilePane(window *w);	/* 0788 */

extern char lastModeUsed;		/* 6E3Fh. P2.H has its first name, modeOfRun */

/* ---- of other packages. The names in the object files are placeholders */
#define chooseModule	ovr073_046C
#define ticksInModule	ovr088_152F
#define compareModuleNames ovr129_08F8
#define openWindowOfKind seg041_0173
int far chooseModule(void);			/* the user picks one of a list: its number, or 0 */
unsigned long far ticksInModule(int number);	/* what countAtAddress() has counted. From 1 */
int far pascal compareModuleNames(int far *a, int far *b);
window * far pascal openWindowOfKind(int kind);	/* one that is not an icon, or 0 */
extern int moduleTotal;				/* 849Ch */
extern char profileWindowTitle[];		/* 19B7h: "Execution Profile" */

#endif

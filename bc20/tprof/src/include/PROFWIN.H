/* PROFWIN.H: the Execution Profile window: PROFWIN.C */
#ifndef PROFWIN_H
#define PROFWIN_H

#include "AREAS.H"
#include "LISTPANE.H"

/* what the window keeps in window.data */
typedef struct {
	listPane *lines;
	int shownAs;			/* SHOW_ */
	int sortedBy;			/* SORT_ */
	int filter;			/* FILTER_ */
#ifdef BC30
	int messages;			/* 1: the lines are for the messages of window procedures, not for areas; `shown' then has numbers of
					   counters */
#endif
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

/* ---- the window */
int far pascal newProfileWindow(place *size, int areaNumber, int height);	/* with a HEIGHT below 0 half the screen, else
										   SIZE or, for 0, the usual one. AREANUMBER is selected;
										   0: none */
int far openProfileWindow(place *size);
void far refreshWholeProfile(window *w);	/* that, and shows it */
void far printTheWindow(window *w);
int far pascal selectedAreaAddress(window *w, address *to);	/* 0 when no area is selected */
#if defined(BC30) && !defined(IN_PROFWIN)
void far emptyTheProfile(void);		/* the list of the window, if there is one */
#endif
/* ---- its panes */
void far pascal selectTheAreaNumber(window *w, int number);
void far pascal selectAreaInProfile(area far *a);	/* in the window, if there is one, and the area was counted */

extern char staleProfile;		/* the window has to find its lines anew */

#endif

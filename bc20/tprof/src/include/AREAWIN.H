/* AREAWIN.H: the areas that the user has asked for: the Areas window with its commands, and the files .tfa (AREAWIN.C).
   What an area is stands in AREAS.H, and AREAS.C makes them */
#ifndef AREAWIN_H
#define AREAWIN_H

#include "AREAS.H"
#include "DIALOG.H"

/* ---- the changes. All that the user has asked for is kept in the order of asking, and is carried out again when the program is
   loaded again. A file .tfa has the changes, and not the areas that they made */
typedef struct {
	address at;		/* where; for the areas of a module, its number is the offset */
	char what;		/* CH_ */
	char which;		/* AREAS_ */
	char option;		/* CH_OPTION: OPTION_ ... */
	char value;		/* ... and what it is set to: TIMING_, CALLERS_ or ACTION_ */
	char text[1];		/* the name of the module, or the place as text (setArea() makes it) */
} areaChange;
#define CH_REMOVE	0
#define CH_ADD		1
#define CH_OPTION	2
#define CH_ANY		-1	/* for cancelChangeOfArea() */

extern list *areasRequests;	/* of areaChange */
extern char areasTooMany;	/* createAreas() had no room for all of them; no more are made then */
/* the next change: newAreaChange() takes these from here */
extern char changeToDo;		/* CH_ */
extern char newOption;
extern char newValue;
extern char menuAdds;		/* CH_ADD: the menu of what to add is open; CH_REMOVE: that of what to remove */

/* ---- the commands */
int far doAll(void);				/* "All routines", "All areas" */
int far removeThisArea(window *w);		/* the selected one */
int far removeAreaMenu(void);
int far orderByName(void);
int far arrangeByPlace(void);
void far pascal printAreaList(window *w);
int far useAModule(void);			/* asks which */
int far useCombined(void);			/* this and useSeparate() change nothing: they say what the next change is */
int far askARoutine(void);			/* or removes the selected area */
int far useSeparate(void);
int far inspectAreaText(window *w);		/* in the Module window */
int far pascal compareTwoPlaces(address *a, address *b);	/* 0 when they are the same */
int far setStop(void);				/* these four are like useCombined(), for the action */
int far setNormal(void);
int far chooseEnable(void);
int far chooseDisable(void);
char * far sortingOrderText(void);
area far * far currentArea(window *w);		/* the selected one, or 0 */
int far setOptions(window *w);			/* "Area options" */
int far optionsBoxEvent(dialog *d, int item, int event, void *context, int key);
int far currentSort(window *w);
int far pickSortMenu(void);
int far runAreasMenu(void);

/* ---- the pane */
void far disposeAreaList(window *w);
char * far describeAreaLine(int n, void *data);	/* from 1 */
void far writeHeading(void);
int far areasWindowKey(window *w, int key);
void far showAreas(window *w, int what);
void far arrangeAreasWindow(window *w);
int far markAreaLine(window *w, int what);

/* ---- the changes and the window */
void far pascal carryOutChanges(int all);	/* all of them, on no areas; or only the last */
int far pascal makeAreasWindow(place *size);	/* 0 when there is no memory for it; SIZE can be 0 */
void far renewAreaWindow(window *w);
void far disposeOfAllAreas(void);		/* and of the changes */
int far countAreas(void);
int far pascal cancelChangeOfArea(address *at, char which, char what);
void far pascal requestAreasChange(char *text, address *at, char which, char what);	/* AREAS_, CH_ */
void far doTheChanges(int all);			/* carryOutChanges(), and shows the Areas window anew */
void far pascal toggleStops(area far *a);
#ifdef BC30
int far useAreaLimit(int most, int windowProcedures, int always);	/* 0 when there is no memory for so many. ALWAYS: makes all areas
							   anew, even when the numbers stay the same */
void far pascal makeWindowProcedure(area far *a);	/* the messages that come to it are counted; */
void far pascal makeUsualArea(area far *a);		/* they are not */
#else
int far useAreaLimit(int most);			/* 0 when there is no memory for so many */
#endif
int far applyOne(areaChange *c);		/* for forEach() */
void far pascal areaNormalAction(area far *a);
void far noteWholeStack(void);			/* the next change: all callers of the areas are noted */
int far pascal showInAreas(address *at);	/* opens the window at the area that AT is in; 0 when there is none */
void far startChanges(void);
void far pascal toggleAreaEnable(area far *a);
void far setCaller(void);			/* as noteWholeStack(), but one caller of each area */
int far pascal dropRequestsForModule(int module);	/* 1 when there were some */
void far pascal selectArea(window *w, area far *a);
void far pascal toggleTimingOfArea(area far *a);
void far wantNoStack(void);			/* as noteWholeStack(), but no callers */
void far pascal toggleDisableAtArea(area far *a);
int far pascal findSelected(window *w, address *to);	/* the address of the selected area; 0 when there is none */
void far pascal makeCombined(area far *a);
void far pascal addAreasOfModules(int what);	/* of all modules; CH_ */
void far pascal setSeparate(area far *a);
void far pascal newAreaChange(address *at, char which, char *text);	/* AT can be 0: then TEXT names a module, or WHICH is
							   AREAS_ALL */
void far pascal setNewOption(area far *a, int unused);	/* carries out the next change for an area */

/* ---- the files .tfa */
int far writeChange(areaChange *c, int file);	/* for forEach() */
int far loadAreas(void);			/* the program's file; 0 when it has none */
int far pascal writeAreaRecords(int file);	/* into a file .tfa or .tfs; 1 when it went well */
#ifdef BC30
int far pascal readAreasAndSettings(int file, int forTable);	/* 1 when something was wrong. FOR_TABLE: areasForTable() reads them for a
							   table of symbols that has just come */
#else
int far pascal readAreasAndSettings(int file);	/* 1 when something was wrong */
#endif
void far chooseFirstAreas(void);		/* for a program that has been loaded: its file, or a choice by its size */
#ifdef BC30
void far chooseUsualAreas(void);		/* that choice */
extern char readingForTable;			/* areasForTable() is reading a file */
#endif
void far saveAreasNow(void);			/* into the program's file */

#endif

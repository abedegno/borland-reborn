/* P3.H: the areas that the user has asked for: the Areas window with its commands, and the files .tfa (AREAWIN.C: ovr075 to ovr078).
   What an area is stands in AREAS.H, and AREAS.C makes them */
#ifndef P3_H
#define P3_H

#include "WINDOWS.H"
#include "ACTIVITY.H"
#include "P4.H"

/* ---- the changes. All that the user has asked for is kept in the order of asking, and is carried out again when the program is
   loaded again. A file .tfa has the changes, and not the areas that they made */
typedef struct {
	address at;		/* 00: where; for the areas of a module, its number is the offset */
	char what;		/* 04: CH_ */
	char which;		/* 05: AREAS_ (P4.H) */
	char option;		/* 06: CH_OPTION: OPTION_ (P4.H) ... */
	char value;		/* 07: ... and what it is set to: TIMING_, CALLERS_ or ACTION_ */
	char text[1];		/* 08: the name of the module, or the place as text. In memory it is empty where `at' was known */
} areaChange;
#define CH_REMOVE	0
#define CH_ADD		1
#define CH_OPTION	2
#define CH_ANY		-1	/* for cancelChangeOfArea() */

extern list *areasRequests;	/* 6E32h: of areaChange */
extern char areasTooMany;	/* 6E30h: createAreas() had no room for all of them; no more are made then */
/* the next change: newAreaChange() takes these from here */
extern char changeToDo;		/* 6E31h: CH_ */
extern char newOption;		/* 6E36h */
extern char newValue;		/* 6E35h */
extern char menuAdds;		/* 6E34h: the menu of what to add is open; 0: that of what to remove */

/* ---- the commands (ovr075) */
int far doAll(void);				/* 029C: "All routines", "All areas" */
int far removeThisArea(window *w);		/* 0223: the selected one */
int far removeAreaMenu(void);			/* 043C */
int far orderByName(void);			/* 0000 */
int far arrangeByPlace(void);			/* 001C */
void far pascal printAreaList(window *w);	/* 0118 */
int far useAModule(void);			/* 02BD: asks which */
int far useCombined(void);			/* 00A5: this and the next change nothing: they say what the next change is */
int far askARoutine(void);			/* 034F: or removes the selected area */
int far useSeparate(void);			/* 008E */
void far inspectAreaText(window *w);		/* 026B: in the Module window */
int far pascal compareTwoPlaces(address *a, address *b);	/* 01C6: 0 when they are the same */
int far setStop(void);				/* 00EA: these four are like useCombined(), for the action */
int far setNormal(void);			/* 0101 */
int far chooseEnable(void);			/* 00BC */
int far chooseDisable(void);			/* 00D3 */
char * far sortingSetting(void);		/* 0079 */
area far * far currentArea(window *w);		/* 01E9: the selected one, or 0 */
int far setOptions(window *w);			/* 05D0: "Area options" */
int far handleEvent(dialog *d, int item, int event, void *context, int key);	/* 045A */
int far currentSort(window *w);			/* 0038 */
int far pickSortMenu(void);			/* 0048 */
int far runAreasMenu(void);			/* 041E */

/* ---- the pane (ovr076) */
void far disposeAreaList(window *w);		/* 00BF */
char * far describeAreaLine(int n, void *data);	/* 0188: from 1 */
void far writeHeading(void);			/* 00DD */
int far areasWindowKey(window *w, int key);	/* 0037 */
void far showAreas(window *w, int what);	/* 0000 */
void far arrangeAreasWindow(window *w);		/* 0151 */
int far markArea(window *w, int what);		/* 0097 */

/* ---- the changes and the window (ovr077) */
void far pascal carryOutChanges(int all);	/* 0078: all of them, on no areas; or only the last */
int far pascal makeAreasWindow(place *size);	/* 026A: 0 when there is no memory for it; SIZE can be 0 */
void far renewAreaWindow(window *w);		/* 0120 */
void far disposeOfAllAreas(void);		/* 08F7: and of the changes */
int far countAreas(void);			/* 0262 */
int far pascal cancelChangeOfArea(address *at, char which, char what);	/* 0453 */
void far pascal requestAreasChange(char *text, address *at, char which, char what);	/* 05AB: AREAS_, CH_ */
void far doTheChanges(int all);			/* 05DF: carryOutChanges(), and shows the Areas window anew */
void far pascal toggleStops(area far *a);	/* 0754 */
int far useAreaLimit(int most);			/* 0605: 0 when there is no memory for so many */
int far applyOne(areaChange *c);		/* 0000: for forEach() */
void far pascal areaNormalAction(area far *a);	/* 0734 */
void far noteWholeStack(void);			/* 0437: the next change: all callers of the areas are noted */
int far pascal showInAreas(address *at);	/* 03BB: opens the window at the area that AT is in; 0 when there is none */
void far startChanges(void);			/* 090A */
void far pascal toggleAreaEnable(area far *a);	/* 081E */
void far setCaller(void);			/* 041B: as noteWholeStack(), but one caller of each area */
int far pascal dropRequestsForModule(int module);	/* 0547: 1 when there were some */
void far pascal selectArea(window *w, area far *a);	/* 036A */
void far pascal toggleTimingOfArea(area far *a);	/* 07A2 */
void far wantNoStack(void);			/* 0407: as noteWholeStack(), but no callers */
void far pascal toggleDisableAtArea(area far *a);	/* 086C */
int far pascal findSelected(window *w, address *to);	/* 08BA: the address of the selected area; 0 when there is none */
void far pascal makeCombined(area far *a);	/* 0805 */
void far pascal addAreasOfModules(int what);	/* 031E: of all modules; CH_ */
void far pascal setSeparate(area far *a);	/* 07E5 */
void far pascal newAreaChange(address *at, char which, char *text);	/* 0185: AT can be 0: then TEXT names a module, or WHICH is
							   AREAS_ALL */
void far pascal setNewOption(area far *a, int unused);	/* 06E5: carries out the next change for an area */

/* ---- the files .tfa (ovr078) */
int far writeChange(areaChange *c, int file);	/* 00D6: for forEach() */
int far loadAreas(void);			/* 0580: the program's file; 0 when it has none */
int far pascal writeAreaRecords(int file);	/* 01CE: into a file .tfa or .tfs; 1 when it went well */
int far pascal readAreasAndSettings(int file);	/* 050F: 1 when something was wrong */
void far chooseFirstAreas(void);		/* 0000: for a program that has been loaded: its file, or a choice by its size */
void far saveAreasNow(void);			/* 0201: into the program's file */

/* ---- functions of other packages. A #define: the name in the object files is a placeholder */
#define findOpenKind	seg041_0173	/* UNDOCLOS.C */
#define pointerAtCursor	ovr067_0202
#define loadThisProgram	ovr071_0741
#define loadItAgain	ovr071_0855
#define showAreaSource	ovr074_03CE
#define renewProfile	ovr079_0CC3
#define followData	ovr085_140C
#define findMainOf	ovr090_0921
#define textToPlace	ovr099_02F6
#define textToLine	ovr099_034D
window * far pascal findOpenKind(int kind);	/* as findKind(), but no icon */
int far pascal pointerAtCursor(window *w, address *at);	/* what W shows; 0 when that has no address */
void far loadThisProgram(char *name);		/* disposes of NAME */
int far loadItAgain(void);			/* 1 when it went well */
void far pascal showAreaSource(area far *a);
void far renewProfile(window *w);
void far followData(int always);
void far pascal findMainOf(address *at);	/* a C program: from its entry to main() */
int far pascal textToPlace(address *to, char *text, char complain);	/* 0 when it is wrong */
int far pascal textToLine(address *to, char *text);

/* TEXTS.C. The names of these are provisional */
extern char areasTitle[];		/* DS:197D: "Areas" */
extern char areasExtension[];		/* DS:18B5: ".tfa" */
extern char areasFileText[];		/* DS:171E: "Turbo Profiler areas file\032" */
extern char *timingTexts[];		/* DS:1A06: "Separate", "Combined" */
extern char normalText[];		/* DS:17DB: "Normal" */
extern char stopText[];			/* DS:17C7: "Stop" */
extern char enableText[];		/* DS:17CC: "Enable" */
extern char disableText[];		/* DS:17D3: "Disable" */
extern int nameWidth;			/* DS:5F64: columns for the name of an area */

#endif

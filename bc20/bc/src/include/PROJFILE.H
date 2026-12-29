/* PROJFILE.H: the configuration file, the project file and the desktop file (11A7, PROJFILE.C).

   All three have the same form: a title, seven bytes that are the same in all, a version, and then sections: an int with the number of the
   section, an int with the size of its data, and the data. The section END_OF_LIST has no data and is the last. The data of a section of
   options are again such a list. bc20/prjcnvt and prjcfg have the project file from the side of its converter */
#ifndef PROJFILE_H
#define PROJFILE_H
#include "PROJECT.H"

/* what the lists are made of. size is set when the file is written, but for data of a fixed size */
struct option { int id; int size; char *data; };
struct section { int id; unsigned size; char far *data; };
#define END_OF_LIST	(-1)

/* sections; what the data are when it is not a plain block */
#define IDE_OPTIONS	8		/* struct option[] */
#define EDITOR_KEYS	9		/* this one, the next two and PROJECT_DATE are in overlays */
#define TRANSFER_ITEMS	10
#define COLOUR_TABLES	11
#define PROJECT_OPTIONS	50		/* struct option[] */
#define PROJECT_DATE	51
#define PROJECT_NOTES	52		/* the text of an editor window */
#define PROJECT_ITEMS	53		/* a handle, and the next two */
#define PROJECT_FILES	54
#define PROJECT_TEXTS	55
#define WINDOWS_OF_FILES 100		/* a handle */
#define IS_HISTORY(id)	((id) > WINDOWS_OF_FILES && (id) < 200)	/* former inputs of a field of a dialog: inputField */
#define CLOSED_WINDOWS	500		/* the lists of SAVEDWIN.H */
#define DESKTOP_WINDOWS	501
#define CLIPBOARD_TEXT	502
#define WATCH_TEXTS	503
#define WATCH_LIST	504
#define BREAKPOINT_LIST	505

extern struct section sections[];		/* DS:054D: for the configuration, and behind their ends for the project and for the desktop */
#define DESKTOP_LIST	2			/* see listOfFile() */
#define PROJECT_LIST	1

extern char pchFileName[80];			/* DS:8D90: precompiled headers: the project's name with .SYM */
extern char withoutProject;			/* DS:8D86: none is open; projectName is then the file TCDEF.DPR */
extern char anyProjectLoaded;			/* DS:8D8C */
extern int screenSmallLetters;			/* DS:8E8C: more than 25 lines */

/* match: in the order of the overlay's stub */
extern void saveDesktopFile(int closeWindows, int windowsToo);	/* 11A7:14A9 */
extern void dropHistories(void);			/* 11A7:1B16 */
extern int saveFilesAndDesktop(int how, int windowsToo);	/* 11A7:1A17: -1 when the user stops it */
#define ASK_FOR_FILES	1	/* asks for each file that has changed; without it they are saved only if the option says so, unasked */
#define SAVE_DESKTOP	2
extern int commandOpenProject(void);			/* 11A7:19EC */
extern void applyNewValues(void);			/* 11A7:12AB */
extern int readConfigurationFromFile(void);		/* 11A7:13CA */
extern int loadProjectByName(char *name);		/* 11A7:190C */
extern int projectChangesToSave(void);			/* 11A7:1344 */
extern void readDesktopOf(char *name);			/* 11A7:15DB */
extern int listUnequal(struct section *list, int sum);	/* 11A7:12F7 */
extern int commandCloseProject(void);			/* 11A7:1961 */
extern int saveConfig(void);				/* 11A7:137D */
extern int saveProject(void);				/* 11A7:1574 */

#endif

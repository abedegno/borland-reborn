/* PROJFILE.H: the configuration file, the project file and the desktop file (PROJFILE.C).

   All three have the same form: a title, seven bytes that are the same in all, a version, and then sections: an int with the number of the
   section, an int with the size of its data, and the data. The section END_OF_LIST has no data and is the last. The data of a section of
   options are again such a list. bc20/prjcnvt and prjcfg have the project file from the side of its converter */
#ifndef PROJFILE_H
#define PROJFILE_H
#include "PROJECT.H"

/* what the lists are made of. size is set when the file is written, but for data of a fixed size */
struct option { int id; int size; void *data; };
struct section { int id; unsigned size; void far *data; };
#define END_OF_LIST	(-1)

/* sections; what the data are when it is not a plain block */
#define IDE_OPTIONS	8		/* struct option[] */
#define EDITOR_KEYS	9		/* this one, the next two and PROJECT_DATE are in overlays */
#define TRANSFER_ITEMS	10
#define COLOUR_TABLES	11
#ifdef BC30
#define CUA_KEYS	12		/* the keys for the command set CUA; EDITOR_KEYS are Alternate's */
#endif
#define PROJECT_OPTIONS	50		/* struct option[] */
#define PROJECT_DATE	51
#define PROJECT_NOTES	52		/* the text of an editor window */
#define PROJECT_ITEMS	53		/* the block of a handle, and the next three: projectItems */
#define PROJECT_FILES	54		/* knownFiles: the files that were read, and which of them each item depends on */
#define PROJECT_TEXTS	55		/* itemTexts */
#define WINDOWS_OF_FILES 100		/* desktopWindows */
#define IS_HISTORY(id)	((id) > WINDOWS_OF_FILES && (id) < 200)	/* former inputs of a field of a dialog: inputField */
#define CLOSED_WINDOWS	500		/* the lists of SAVEDWIN.H */
#define DESKTOP_WINDOWS	501
#define CLIPBOARD_TEXT	502
#define WATCH_TEXTS	503
#define WATCH_LIST	504
#define BREAKPOINT_LIST	505
#ifdef BC30
/* an option of IDE_OPTIONS and a section of the desktop whose data is a block, for its handle. Nothing else in the IDE uses them */
#define SPARE_BLOCK	3008
#define SPARE_SECTION	507
extern int spareBlock, spareSection;		/* the handles */
#endif

extern struct section sections[];		/* for the configuration, and behind their ends for the project and for the desktop */
#define DESKTOP_LIST	2			/* see listOfFile() */
#define PROJECT_LIST	1

extern char pchFileName[PATH_SIZE];			/* precompiled headers: the project's name with .SYM */
extern char defaultProject;			/* none is open; projectName is then the file TCDEF.DPR */
extern char anyProjectLoaded;			/* a project file has been read */
#ifdef BC30
extern char desktopRead;			/* the desktop file, too */
extern int noNameChosen;
#endif
extern int screenSmallLetters;			/* more than 25 lines */

/* match: in the order of the overlay's stub */
#ifdef TC101
extern void saveDesktopFile(int closeWindows);
extern int saveFilesAndDesktop(int how);		/* -1 when the user stops it */
#else
extern void saveDesktopFile(int closeWindows, int windowsToo);
#endif
extern void dropHistories(void);
#ifndef TC101
extern int saveFilesAndDesktop(int how, int windowsToo);	/* -1 when the user stops it */
#endif
#define ASK_FOR_FILES	1	/* asks for each file that has changed; without it they are saved only if the option says so, unasked */
#define SAVE_DESKTOP	2
extern void applyNewValues(void);
extern int readConfigurationFromFile(void);
extern int loadProjectByName(char *name);
extern int projectChangesToSave(void);
#ifdef BC30
extern int readDesktopOf(char *name);
#else
extern void readDesktopOf(char *name);
#endif
extern int listUnequal(struct section *list, int sum);
extern int saveConfig(void);
extern int saveProject(void);

#endif

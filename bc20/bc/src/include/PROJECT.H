/* PROJECT.H: the project: its files, and what these depend on (PROJITEM.C) */
#ifndef PROJECT_H
#define PROJECT_H
#include "EDITOR.H"
#include "FILENAME.H"

/* the texts of a file, and its window: numbers in places[] */
#define ITEM_OPTIONS	0		/* command line options */
#define ITEM_TRANSLATOR	1		/* title of the program that makes it; empty: the compiler */
#define ITEM_OUTPUT	2		/* the file that is made; empty: the usual name */
#define ITEM_WINDOW	3		/* struct windowState */
#define ITEM_PLACES	4

/* flags of a file */
#define ITEM_HIDDEN	0x0001		/* not in the project window; goes when the project is saved */
#define ITEM_OVERLAY	0x0008		/* this one and the next three: Project|Local options */
#define OWN_OPTIONS	0x0010		/* the options are not those that its translator has in Options|Transfer */
#define NO_DEBUG_INFO	0x0020
#define NOT_LINKED	0x0040
#define ITEM_LAST	0x8000		/* the record behind the last file */

#define UNKNOWN		(-1L)		/* a time or a size */

/* what both records of a file begin with. The project file has it too (section 35h; bc20/prjcnvt, PRJFILE.H) */
#ifdef BC30
#define ITEM_LINES	unsigned
#else
#define ITEM_LINES	int
#endif
#define ITEM_HEAD \
	int flags; \
	int dependencies;		/* place in knownFiles, 0: none */ \
	long made;			/* time of the last make */ \
	long codeSize, dataSize;	/* that the compiler has reported */ \
	ITEM_LINES lines; \
	int unknown;			/* 0 before the file is made; nothing else is seen to use it */ \
	char name[PATH_SIZE]

/* a file as the list has it. places[]: in itemTexts, and the last one in itemWindows; 0: none */
struct projectItem {
	ITEM_HEAD;
	int places[ITEM_PLACES];
};
/* the same with the texts themselves */
struct projectFile {
	ITEM_HEAD;
	char options[128];
	char translator[40];
	char output[PATH_SIZE];
	struct windowState window;
};

/* what updateItem() changes when the file is in the list already */
#define SET_WINDOW		0x0001
#define SET_TEXTS		0x0002
#define SET_FLAGS		0x0004
#define SET_DEPENDENCIES	0x0008

extern unsigned itemTexts;			/* handles */
extern unsigned itemWindows;
extern unsigned desktopWindows;			/* windows for the desktop file; see packWindows() */
extern int currentItem;				/* or one of the next three */
#define NOT_BEGUN	(-1)
#define EDITED_FILE	(-2)			/* no project: the file in the editor on top */
#define NO_CURRENT_ITEM		(-3)
extern unsigned knownFiles;			/* handle of the pool with the files that were read, and with the lists of what each item depends on */
extern char mustSaveProject;			/* the files or what is kept of them are not as the project file has them */
#ifdef BC30
extern unsigned newDependencies;		/* of the file that is being compiled */
#else
extern int newDependencies;			/* of the file that is being compiled */
#endif
extern unsigned projectItems;			/* handle of the array of struct projectItem, or 0 */
extern char projectName[];			/* empty when there is none */

/* match: in the order of the overlay's stub. The linker takes these names by a key, and two with the same key as they are declared */
extern int condenseWindowState(struct projectFile far *file);
extern void setNewEntry(struct projectFile far *from, int item);
#ifdef BC30
/* In 3.0 numbers, places and sizes have no sign. The pools are in POOLS.C. 0 from putIntoData() and not 0 from growInPool() is: no room */
extern unsigned putIntoData(unsigned *pool, void far *data, unsigned size);
extern void releaseData(unsigned pool, unsigned place);
#else
extern int putIntoData(unsigned *pool, void far *data, int size);
extern void releaseData(unsigned pool, int place);
#endif
extern void takeOutAFile(int item);
extern void closeCompilation(int good);
extern int locateItemWithEnding(char *ending, char far *name, char far *output);
extern long getListChange(void);
extern void packWindows(void);
#ifdef BC30
extern int appendToFileList(unsigned place, unsigned file, long time);	/* not 0: no room */
#else
extern void appendToFileList(int place, int file, long time);
#endif
extern void setCurrentItem(char *name);
#ifdef BC30
extern unsigned findEmptySlot(unsigned pool, unsigned offset);
#else
extern int findEmptySlot(unsigned pool, int offset);
#endif
extern int fileListSize(void);
extern void beginItemList(void);
#ifdef BC30
extern unsigned nextItemToMake(char *name);
extern int findResourceItem(void);			/* the number of a file .RES or .RC in the project, or -1 */
#else
extern int nextItemToMake(char *name);
#endif
#ifdef BC30
extern void readObjectFile(char *object, unsigned *list);
#else
extern void readObjectFile(char *object, int *list);
#endif
#ifdef BC30
extern int growInPool(unsigned pool, unsigned place, unsigned size, unsigned oldSize);
extern int nextUsedInPool(unsigned pool, unsigned *number);
#else
extern void growInPool(unsigned pool, int place, int size, int oldSize);
extern int nextUsedInPool(unsigned pool, int *number);
#endif
extern void reducePoolRoom(unsigned pool);
extern void setNamedWindow(char *name, struct windowState *state);
extern void renewItemText(unsigned *pool, int item, int which, void far *text, int size);
extern void fillItemRecord(struct projectFile far *from, int item);
extern void packWholeProject(void);
extern void deleteListOfItem(int item);
extern void newWindowState(struct windowState far *state);
extern void getTheTextOfItem(unsigned pool, int item, int which, char far *to, int size);
extern int isListed(void);
extern void readProjectFile(int item, struct projectFile far *to);
extern void removeAllLists(void);
extern void getLocalOptions(char *to);
extern void restoreWindows(void);
extern void dropResults(int sizesToo);
#ifdef BC30
extern unsigned offsetInPool(unsigned pool, unsigned place);
#else
extern int offsetInPool(unsigned pool, int place);
#endif
extern int currentFlagsOfItem(void);
extern void getCurrentFileName(char *name);
extern void replaceWindowOfItem(int item, struct windowState far *state);
extern int countOfFiles(void);
extern void dropTimesOfFiles(void);
extern void fetchCurrentOutput(char *to);
extern int isItOutdated(char *object, long made);
extern void translatorOfItem(char *to);
extern void dropAllWindows(void);
#ifdef BC30
extern int noteDependency(unsigned *place, char *name, long now, long time);	/* not 0: no room, and the list is lost */
#else
extern void noteDependency(int *place, char *name, long now, long time);
#endif
extern int countListFiles(int place);
extern int updateItem(struct projectFile far *file, int item, int what);
#ifdef BC30
extern unsigned popLowestOffset(unsigned pool);
#else
extern int popLowestOffset(unsigned pool);
#endif
extern void stopMaking(void);
#ifdef TC101
extern void restoreWindowState(char far *record);
#endif
extern int loadItemByNumber(struct projectFile far *to, int item);
#ifdef BC30
extern int nthShownItem(struct projectFile far *to, unsigned n);
#else
extern int nthShownItem(struct projectFile far *to, int n);
#endif
#ifdef TC101
extern int seekItem(char far *name);
#define ITEM_NUMBER(name)	seekItem(name)
#else
#ifdef BC30
extern unsigned seekItem(char far *name, char far *output);
#else
extern int seekItem(char far *name, char far *output);
#endif
#define ITEM_NUMBER(name)	seekItem(name, 0L)	/* when the output is not wanted */
#endif
#ifdef BC30
extern unsigned pushPlace(unsigned pool, unsigned offset);
#else
extern int pushPlace(unsigned pool, int offset);
#endif
extern int whereInList(int place, char *name);
extern int isListChangedSince(int place, long made);
extern void closeAllPools(void);
extern void applyToWindow(windowHandle window, struct windowState far *from);
#ifdef BC30
extern void shiftAllPlaces(unsigned pool, unsigned from, long distance);
#else
extern void shiftAllPlaces(unsigned pool, unsigned from, int distance);
#endif
extern void copyStateOfWindow(windowHandle window, struct windowState far *state);
extern void forgetUnusedRecords(void);
#ifdef BC30
extern int nthFileOfList(int place, unsigned n, char *to);
#else
extern int nthFileOfList(int place, int n, char *to);
#endif
extern int searchFile(char *name);
extern void showKeptState(windowHandle window);
extern void saveWindow(windowHandle window);
extern int findNextItem(int *item);

#endif

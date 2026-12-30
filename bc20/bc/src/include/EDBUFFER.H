/* EDBUFFER.H: the files that are open in the editor, loading and saving them (EDFILE.C, EDBUFFER.C, SAVEFILE.C) */
#ifndef EDBUFFER_H
#define EDBUFFER_H
#include "EDITOR.H"
#include "FILENAME.H"
#include "HEAPPOOL.H"

/* A file that is open. Several windows may show it: they have the same text. The records are in a pool of PROJECT.H, so
   there are two kinds of far pointers to them. Both have the handle of the pool for their segment; the offset is that of the
   record, or, in a fileNumber, its number in the pool, which stays the same when records move */
struct openFile {
	int number;			/* the pool's */
	unsigned far *text;		/* as in struct editorWindow */
	long time;			/* of the text: a change makes it new (FILETIME.C) */
#ifndef TC101
	long timeOnDisk;		/* when the file was read, written, or last asked about */
#endif
	char name[PATH_SIZE];			/* with drive and directory; the record ends with the name */
};
typedef void far *fileNumber;
#define FILE_RECORD(file)	((struct openFile far *)farAddress(file))	/* with HANDLES.H */

#ifdef TC101
#define OPEN_FILE_AT(segment, offset)	ADDRESS(segment, (unsigned)(offset))
#else
#define OPEN_FILE_AT(segment, offset)	MK_FP(segment, offset)
#endif

/* the records of the windows are one behind the other, from offset 0 of the block editRecords */
#define FIRST_WINDOW()	((struct editorWindow far *)MK_FP(FP_SEG(handleAddress(editRecords)), 0))
#define NEXT_WINDOW(w)	((char far *)(w) += EDITOR_STATE_SIZE)

/* the text of a window. The word that text points to is below 1000h while the text is swapped out */
#define TEXT(text)	((struct editorText far *)MK_FP(*(text), 0))

/* match: here and below in the order of the overlay's stub. The linker takes these names by a key */

/* ---- EDFILE.C */
#ifdef TC101
#define lastBlockFile	blockFileName		/* in EDFILE.C there, for its place in _BSS */
#endif
extern int closingAll;			/* above 0 while all windows are closed */
extern int namesUsed;			/* by newNoName() */
extern int keyIsWaiting(void);		/* for the engine, which then stops painting */
extern int inEditor(char far *name);	/* 0: no window has the file; else -2 less the number of the first one that has it */
extern struct openFile far *findFileRecord(char *name);	/* or 0 */
extern unsigned far *takeEditMemory(unsigned size);	/* for the engine: the word with the segment of a new block, or 0 */
extern void initEditorFiles(void);
extern long editorFileTime(char far *name);	/* -1: it is not open */
extern void setTextTime(char far *name, long time);
extern void placeEditCursor(int column, int line);	/* column 0 hides it */
extern void dropBlock(unsigned far *block);	/* one of takeEditMemory() */

/* ---- EDBUFFER.C */
extern int printBlock(void);
#ifdef TC101
extern int printWhole(void);
#else
extern void printWhole(void);
#endif
extern fileNumber recordOfEditor(windowHandle window);	/* or 0 */
struct window;				/* IDEWIN.H */
extern struct window near *windowOfEditor(windowHandle window);	/* or 0 */
extern void endTracking(windowHandle window);	/* the lines that messages and breakpoints name are not followed any more */
extern int goToPlace(char far *name, unsigned line);	/* opens the file; line 0: where it was. 0: not possible */
extern void freeTheText(windowHandle window);	/* unless another window shows it */
extern void markExecutionLine(void);		/* where the program has stopped, if the window on top has that file */
#ifndef TC101
extern int mayOverwriteChanged(char *name);	/* asks when the file on the disk is not the one that was read */
#endif
extern void wordInText(windowHandle window, char *to, char *letters, unsigned size);	/* the word at the cursor */
extern void dropRecordOfFile(windowHandle window);
extern char charFrom(windowHandle window, int n);	/* the nth character from the engine's temporary place on, blanks counted once; 0: the text ends */
extern int openToRead(void);			/* asks for the name. The file, or -1 */
#ifndef TC101
extern void stepAgain(windowHandle window);	/* Redo */
#endif
extern void clearRunBar(void);
extern int openNewFile(void);			/* asks for the name to write a block to. The file, or -1 */
extern int mayDrop(windowHandle window);	/* nothing is lost: it is not changed, or another window shows it */
extern windowHandle editorOfFile(char *name);	/* or 0 */
extern int openInEditor(char *name);		/* in a window that has it, or in a new one. 0: not possible */
extern windowHandle editorOfScreen(unsigned page);	/* or 0 */
extern void newNoName(char far *to);		/* NONAME00.CPP and so on */
#ifdef TC101
extern void revokeStep(windowHandle window);	/* Restore line */
#else
extern void revokeStep(windowHandle window);	/* Undo */
#endif
extern windowHandle otherOfWindow(windowHandle window);	/* another window with the same text, or 0 */
extern int atMostEditors(void);			/* 1, and a message, when there can be no more */
extern struct window near *placeForDisplay(unsigned page);	/* the window with that page, or 0 */
extern void checkNewerFiles(void);		/* asks whether to read again what has changed on the disk */
extern int hasModified(windowHandle window);	/* the text of a file is not saved */
extern int readState(windowHandle window);	/* .status of the text, or 0 */
extern void setStatus(windowHandle window, int status);
extern unsigned allocOwnMemory(unsigned size);	/* a handle: a block that stays when a compilation ends */
extern int nameOfText(windowHandle window, char *to);	/* 0, and an empty name, when it has no file */
extern struct window near *placeBelowText(void);
extern void addNewFileEntry(char *name, unsigned far *text);
extern windowHandle findTopmost(void);		/* the first window with a file, or 0 */

/* ---- SAVEFILE.C */
extern char dottedExtension[];			/* .CPP, or what the user has chosen */
extern int setDirectory(char *path);		/* 0; 1: PATH is empty; 2: there is none */
extern int offerSave(windowHandle window);	/* 0: the window has to stay */
extern int openFileInTopWindow(char *name);	/* 0: not possible */
extern void findDefaultPath(char *given, char *usual, char *to);
extern int askSaving(windowHandle window);	/* SAVE_: */
#define SAVE_STAY	0			/* the user stops, or it could not be saved */
#define SAVE_DONE	1
#ifndef TC101
#define SAVE_NOT	2
#endif
extern int askOpening(void);			/* the command File|Open */
extern int loadNewFile(char *name);		/* into EDITED_WINDOW. 0: not possible */
#ifndef TC101
extern void forgetChanges(windowHandle window);
#endif
extern int openEditor(char *name, int newWindow);	/* 1, or DONE when that is not possible */
extern int saveUnder(windowHandle window, char *name);	/* 0: it was not possible, and a message says why */
extern int saveEditor(windowHandle window);	/* asks for a name when it has none yet. 1, or DONE when it is not saved */

#endif

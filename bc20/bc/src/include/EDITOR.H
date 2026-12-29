/* EDITOR.H: the editor */
#ifndef EDITOR_H
#define EDITOR_H

typedef void far *windowHandle;		/* an editor window: its handle is the segment */

#include "EDITCMDS.H"

struct textPlace { int column, line; };
#define MARKS	4		/* of the ten marks of a window, those that the project keeps */

/* where a window stands in its text; the project keeps it for a file that is closed */
struct windowState {
	struct textPlace cursor, corner;
	struct textPlace marks[MARKS];
	struct textPlace blockStart, blockEnd;
	int blockHidden;		/* 0 or BLOCK_HIDDEN */
};
#define BLOCK_HIDDEN	0x0008

/* EDWINDOW and EDITDATA in EDIT.INC explain the members of these two */
struct editorWindow {
	unsigned page;
	unsigned far *keyTable;		/* the word that has the segment of the table in EDITKEYS.ASM */
	int columns, rows;
	int paintedTop, paintedLeft;
	char textColour, blockColour, runColour[2];
	int redraw;
	int flags;			/* BLOCK_HIDDEN and the other options */
	int tabSize;
	unsigned far *text;		/* the word that has the segment of its struct editorText */
	char repaintFrom, repaintTo, rowLength[50];
	void far *errorRoutine;
	struct textPlace corner, cursor;	/* corner: what the window shows at the top left */
	struct textPlace previous;		/* ED_MOVE_TO_PREV_POS goes there */
	struct textPlace blockStart, blockEnd;
	struct textPlace temporary, saved;
	struct textPlace marks[10];
};
struct editorText {
	struct editorWindow window;	/* a copy, while the engine works */
	char status, blockBreaks;
	int runLine, paintLine, textSize;
	unsigned far *tracked;		/* 0 or the segment of the lines to keep right, see MESSAGE.C */
	unsigned far *coloured;
	char unused[32];
	long position;			/* where the next ED_FILE_READ takes the text */
};
#define EDITOR_RECORD(window)	((struct editorWindow far *)farAddress(window))	/* with HANDLES.H */

extern int cdecl CallEditor(windowHandle window, int command, ...);	/* 1639:0010: the ED_ commands of EDITCMDS.H. 0, or -1: could not be done,
										-2: an error, or a command for the IDE */

/* ---- 120A: the texts that are open */
extern void selectEditor(windowHandle window);		/* 120A:0000 */
extern windowHandle editorOfPage(unsigned page);	/* 120A:08B1 */
extern int wordInEditor(windowHandle window, char *to, char *letters, int size);	/* 120A:0B7E */
extern windowHandle editorOnTop(void);			/* 120A:01FB */
extern int openInEditor(char *name);			/* 120A:040C */
extern unsigned allocCleared(unsigned size);		/* 120A:087D */

extern windowHandle editorOfFile(char *name);		/* 120A:0333: a window that shows the file, or 0 */
extern int noMoreEditors(void);				/* 120A:02D7: 1, and a message, when there are too many */
extern int isTextChanged(windowHandle window);		/* 120A:0FF1: a file that must be saved */
extern void askForChangedFiles(void);			/* 120A:1174: asks for each file that is newer on the disk */

/* ---- 1219: files */
extern int saveEditor(windowHandle window);		/* 1219:0646 */

/* ---- 11F4: their windows */
extern void frameEditor(windowHandle window, int active);	/* 11F4:0833 */
extern void editorTitle(windowHandle window, char colour);	/* 11F4:0AA0 */
extern void dropEditor(windowHandle window);			/* 11F4:046F */
extern void insertOutput(char far *text);			/* 11F4:0D17 */
extern char *WINDOW_FILE_NAME(windowHandle window);		/* 11F4:3150 */

extern void newEditor(windowHandle far *window);	/* 11F4:030A */
extern int saveEditors(int all);			/* 11F4:2B92: 0: asks for each file */
extern char staysChanged;		/* DS:94F6: a file that the user does not want to save still counts as changed */

extern unsigned editorStates;		/* DS:94DE: segment of what 1639 keeps for the windows; a windowHandle points to one */
#define EDITOR_STATE_SIZE	152

extern int outputText;			/* DS:94EA: handle of the text that insertOutput() takes */
extern windowHandle EDITED_WINDOW;	/* DS:21BE */
extern windowHandle clipboardEditor;	/* DS:21BA: the menu command Show clipboard opens it */
extern windowHandle notesEditor;	/* DS:947A: the project's notes, by the command of that name */
extern windowHandle transferEditor;	/* DS:94E6: what a transfer program wrote (inferred), or 0 */
extern int leaveToEditor;		/* DS:21C2 */

#endif

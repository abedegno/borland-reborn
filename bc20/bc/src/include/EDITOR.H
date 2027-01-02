/* EDITOR.H: the editor */
#ifndef EDITOR_H
#define EDITOR_H

typedef void far *windowHandle;		/* an editor window: its handle is the segment */

#include "EDITCMDS.H"

struct textPlace { unsigned column, line; };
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
	unsigned columns, rows;
	int paintedTop, paintedLeft;
	char textColour, blockColour, runColour[2];
	int redraw;
	int flags;			/* BLOCK_HIDDEN and the other options */
	int tabSize;
	unsigned far *text;		/* the word that has the segment of its struct editorText */
	char repaintFrom, repaintTo, rowLength[50];
#ifdef TC101
	int restoreLength;		/* for ED_RESTORE_LINE */
	unsigned far *restoreText;
#endif
	void far *errorRoutine;
#ifdef BC30
	int macroPlace;			/* not 0: a macro has given the IDE a command, and goes on with ED_CONTINUE_MACRO */
#endif
	struct textPlace corner, cursor;	/* corner: what the window shows at the top left */
	struct textPlace previous;		/* ED_MOVE_TO_PREV_POS goes there */
	struct textPlace blockStart, blockEnd;
	struct textPlace temporary, saved;
#ifdef TC101
	struct textPlace restoreStart, restoreEnd;
#endif
	struct textPlace marks[10];
};
struct editorText {
	struct editorWindow window;	/* a copy, while the engine works */
	char status, blockBreaks;
	int runLine, paintLine, textSize;
	unsigned far *tracked;		/* 0 or the segment of the lines to keep right, see MESSAGE.C */
	unsigned far *coloured;
	char unused[10];
	int foundColumn;		/* the other end of what ED_SEARCH has found; NOTHING_FOUND */
#ifdef TC101
	char alsoUnused[12];
#elif defined(BC30)
	char alsoUnused[18];
#else
	char alsoUnused[20];
#endif
	long position;			/* where the next ED_FILE_READ takes the text */
};
#define EDITOR_RECORD(window)	((struct editorWindow far *)farAddress(window))	/* with HANDLES.H */

extern int cdecl CallEditor(windowHandle window, int command, ...);	/* the ED_ commands of EDITCMDS.H. 0, or -1: could not be done,
										-2: an error, or a command for the IDE */

#define NOTHING_FOUND	0xFFFF
/* editorText.status */
#define TEXT_MODIFIED	1
#define JUST_MODIFIED	2		/* since noteChanges() has looked */
#define DO_NOT_SAVE	0x20		/* only in saveEditorsTexts() */
/* editorWindow.flags, and textFlags; EDIT.INC has them all */
#define OVERWRITE_MODE	0x0001
#define AUTO_INDENT	0x0002
#define TAB_MODE	0x0004
/* BLOCK_HIDDEN		0x0008 */
#define AUTO_OUTDENT	0x0020
#define KEEP_PLACES	0x0080
#define OPTIMAL_FILL	0x0100
#define CURSOR_IN_TABS	0x0200
#define NO_UNDO		0x0040
#define GROUP_UNDO	0x0400
#define REPLACE_BLOCK	0x1000
#ifdef BC30
#define OVERWRITE_BLOCK	0x2000
#define SHOW_SYNTAX	0x4000		/* nothing sets it */
#endif
/* editorWindow.redraw */
#define DRAW_LINE	4
#define DRAW_ANY	0x3C		/* this one and the others that draw */

/* ---- their windows, EDITWIN.C. In the order of the overlay's stub: the linker takes these names by a key */
extern void editorToVariables(void);			/* the options, for the dialog Editor options */
extern int getFixedName(windowHandle window, char *to);	/* the title of a text that is no file; 0: it is a file */
extern void measureFrame(windowHandle window);		/* columns and rows from the window on the screen */
extern int findInEditor(windowHandle window);		/* Search|Find */
extern void openEditorWindow(struct window near *w);	/* windowKind.open */
extern void refreshEditor(windowHandle window);		/* shows the cursor, and the lines that have changed */
extern int beginReplacing(windowHandle window);		/* Search|Replace */
extern void dialogToEditor(void);			/* the options back, and into each window */
extern void openClipboardText(void);
extern int readEditorPart(int file, void far *to, unsigned size);	/* for ED_READ_BLOCK and its like: from a file, or FROM_LIST */
extern void redrawInactive(windowHandle window);
extern int doKeys(windowHandle window);			/* until a command is not the editor's */
extern int workEdit(windowHandle window);		/* the user works in the window; gives the command that ended it */
extern void redrawUppermost(windowHandle window);
extern void eraseSelected(windowHandle window);		/* Edit|Clear */
extern void cutSelectedText(windowHandle window);	/* Edit|Cut */
extern void lineNumberDialog(windowHandle window);	/* Search|Go to line number */
extern void copyPart(windowHandle window);		/* Edit|Copy */
extern void makeEditorRecord(windowHandle far *window);	/* a new one, without a text */
#ifdef BC30
extern int askSavingNotes(void);			/* the notes have changed, and the user wants to save them */
#endif
extern int saveEditorsTexts(int all);			/* 0: asks for each file; gives 0 when the user cancels */
extern int writeTextPart(int file, void far *from, unsigned size);
extern void dropTextWindow(windowHandle window);
extern void pasteFromClipboard(windowHandle window);	/* Edit|Paste */
extern int loadTheFile(windowHandle window, char *name);
extern int writeEditorFile(windowHandle window, char *name);	/* 0, or WRITE_ */
#define WRITE_CREATE	1		/* the file cannot be made */
#define WRITE_FULL	2		/* the disk is full */
#define WRITE_CLOSE	3		/* for closing it; writeEditorFile() never gives this */
extern void writeEditorTitle(windowHandle window, char colour);
extern char *whichFile(windowHandle window);		/* its name, in a buffer of EDITWIN.C */
#ifdef BC30
extern int runKey(windowHandle window, unsigned *place, int editorKey, int key);
#else
extern int runKey(windowHandle window, unsigned *place, int key);
#endif
extern void startNotes(int load);			/* the project's notes, empty or from movedBlockText */
extern void clearChanged(windowHandle window);		/* the text counts as saved */
extern void showScrolled(windowHandle window);		/* after corner has changed */
extern void updateScreen(windowHandle window);		/* what differs from the screen */
extern void showPosition(windowHandle window, int active);	/* line and column in the frame, and the sliders */
extern void toEndOfClipboard(windowHandle window);		/* movedBlockText at the end of the clipboard */
extern void setTabSizes(void);				/* tabSize into each window */
extern void nameEditor(windowHandle window, char *name);
extern void searchLoop(windowHandle window);		/* Search again, too */
extern void paintBehind(windowHandle window);		/* updateScreen() for a window that is not the active one */
extern void paintEditor(windowHandle window);		/* all of it */
extern void updateAnyWindow(windowHandle window);	/* and the cursor stays where it is */
extern void callAtSize(windowHandle window, int command);	/* CallEditor() when the window may have another size now */

extern unsigned editRecords;		/* handle of the windows' records, one struct editorWindow behind the other */
#define EDITOR_STATE_SIZE	sizeof(struct editorWindow)
/* values of editorWindow.page that are no page */
#define NOT_SHOWN	0
#define HAS_NO_WINDOW	0xFFFE		/* only a text: the clipboard, the notes */
#define LAST_RECORD	0xFFFF

extern int movedBlockText;		/* a text on its way from a window to another (TEXTLIST.H) */
#define FROM_LIST	0xFFF0		/* instead of a file, for the ED_ commands that read or write: movedBlockText */
extern windowHandle EDITED_WINDOW;
extern windowHandle clipboardEditor;	/* the menu command Show clipboard opens it */
extern windowHandle projectNotes;	/* the project's notes, by the command of that name */
extern windowHandle programOutputWindow;	/* what a transfer program wrote (inferred), or 0 */
extern int leaveToEditor;		/* the editor shows the message of the bar in its last line, until a key is pressed */
extern char keepChanged;		/* a file that the user does not want to save still counts as changed */
extern int updating;			/* keyIsWaiting() says no: the painting is not broken off */
extern unsigned textFlags;		/* the flags of a new window */
extern unsigned openFilePool;		/* the pool of the struct openFile of EDBUFFER.H */

#endif

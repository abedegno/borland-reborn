/* EDITOR.H: the editor */
#ifndef EDITOR_H
#define EDITOR_H

typedef void far *windowHandle;		/* an editor window: its handle is the segment */

struct textPlace { int column, line; };
struct textMark { int line, column; };
#define MARKS	4

/* where a window stands in its text; the project keeps it for a file that is closed */
struct windowState {
	struct textPlace cursor, corner;
	struct textMark marks[MARKS];
	struct textPlace blockStart, blockEnd;
	int blockHidden;		/* 0 or BLOCK_HIDDEN */
};
#define BLOCK_HIDDEN	0x0008

struct editorWindow {
	unsigned page;
	char unused[18];
	int flags;			/* BLOCK_HIDDEN */
	char unused2[2];
	unsigned far *text;		/* segment and offset of the segment that has the text */
	char unused3[56];
	struct textPlace corner, cursor;	/* corner: what the window shows at the top left (inferred) */
	int column, line;
	struct textPlace blockStart, blockEnd;
	char unused4[8];
	struct textMark marks[MARKS];
};
struct editorText {
	char unused[160];
	unsigned far *tracked;		/* 0 or the segment of the lines to keep right, see MESSAGE.C */
	char unused2[36];
	long position;			/* where the next FILE_READ takes the text */
};
#define EDITOR_RECORD(window)	((struct editorWindow far *)farAddress(window))	/* with HANDLES.H */

/* orders for an editor window */
#define SHOW_PLACE	0xFF35		/* the line and column in its record have changed */
#define GO_TO_PLACE	0xFF61		/* int line, int column */
#define REDRAW_WINDOW	0xFF3F
#define REDRAW_CURSOR	0xFF08
#define FILE_SEEK	0xFF3A		/* these four treat the text as an open file: long place, int from */
#define FILE_READ	0xFF3B		/* unsigned far *segment, unsigned offset, unsigned size */
#define FILE_OPEN	0xFF5D		/* 0, or it cannot */
#define FILE_CLOSE	0xFF5E
extern int cdecl orderWindow(windowHandle window, int order, ...);	/* 1639:0010 */

/* ---- 120A: the texts that are open */
extern void selectEditor(windowHandle window);		/* 120A:0000 */
extern windowHandle editorOfPage(unsigned page);	/* 120A:08B1 */
extern int wordInEditor(windowHandle window, char *to, char *letters, int size);	/* 120A:0B7E */
extern windowHandle editorOnTop(void);			/* 120A:01FB */
extern int openInEditor(char *name);			/* 120A:040C */
extern unsigned allocCleared(unsigned size);		/* 120A:087D */

/* ---- 11F4: their windows */
extern void frameEditor(windowHandle window, int active);	/* 11F4:0833 */
extern void editorTitle(windowHandle window, char colour);	/* 11F4:0AA0 */
extern void dropEditor(windowHandle window);			/* 11F4:046F */
extern void insertOutput(char far *text);			/* 11F4:0D17 */
extern char *WINDOW_FILE_NAME(windowHandle window);		/* 11F4:3150 */

extern unsigned editorStates;		/* DS:94DE: segment of what 1639 keeps for the windows; a windowHandle points to one */
#define EDITOR_STATE_SIZE	152

extern int outputText;			/* DS:94EA: handle of the text that insertOutput() takes */
extern windowHandle EDITED_WINDOW;	/* DS:21BE */
extern windowHandle outputEditor;	/* DS:21BA (inferred) */
extern windowHandle helpEditor;		/* DS:947A (inferred) */
extern int leaveToEditor;		/* DS:21C2 */

#endif

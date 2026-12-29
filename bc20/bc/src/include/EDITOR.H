/* EDITOR.H: the editor */
#ifndef EDITOR_H
#define EDITOR_H

typedef void far *windowHandle;		/* an editor window: its handle is the segment */

struct editorWindow {
	unsigned page;
	char unused[22];
	unsigned far *text;		/* segment and offset of the segment that has the text */
	char unused2[64];
	int column, line;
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
#define REDRAW_WINDOW	0xFF3F
#define REDRAW_CURSOR	0xFF08
#define FILE_SEEK	0xFF3A		/* these four treat the text as an open file: long place, int from */
#define FILE_READ	0xFF3B		/* unsigned far *segment, unsigned offset, unsigned size */
#define FILE_OPEN	0xFF5D		/* 0, or it cannot */
#define FILE_CLOSE	0xFF5E
extern int cdecl orderWindow(windowHandle window, int order, ...);	/* 1639:0010 */

/* ---- 120A: the texts that are open */
extern void selectEditor(windowHandle window);		/* 120A:0000 */
extern windowHandle editorOnTop(void);			/* 120A:01FB */
extern int openInEditor(char *name);			/* 120A:040C */
extern unsigned allocCleared(unsigned size);		/* 120A:087D */

/* ---- 11F4: their windows */
extern void frameEditor(windowHandle window, int active);	/* 11F4:0833 */
extern void insertOutput(char far *text);			/* 11F4:0D17 */
extern char *WINDOW_FILE_NAME(windowHandle window);		/* 11F4:3150 */

extern unsigned editorStates;		/* DS:94DE: segment of what 1639 keeps for the windows; a windowHandle points to one */
#define EDITOR_STATE_SIZE	152

extern int outputText;			/* DS:94EA: handle of the text that insertOutput() takes */
extern int leaveToEditor;		/* DS:21C2 */

#endif

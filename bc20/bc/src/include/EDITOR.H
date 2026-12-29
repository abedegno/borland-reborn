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
};
#define EDITOR_RECORD(window)	((struct editorWindow far *)farAddress(window))	/* with HANDLES.H */

/* orders for an editor window */
#define SHOW_PLACE	0xFF35		/* the line and column in its record have changed */
#define REDRAW_WINDOW	0xFF3F
#define REDRAW_CURSOR	0xFF08
extern void cdecl orderWindow(windowHandle window, int order);	/* 1639:0010 */

/* ---- 120A: the texts that are open */
extern void selectEditor(windowHandle window);		/* 120A:0000 */
extern windowHandle editorOnTop(void);			/* 120A:01FB */
extern int openInEditor(char *name);			/* 120A:040C */
extern unsigned allocCleared(unsigned size);		/* 120A:087D */

/* ---- 11F4: their windows */
extern void frameEditor(windowHandle window, int active);	/* 11F4:0833 */
extern void insertOutput(char far *text);			/* 11F4:0D17 */
extern char *WINDOW_FILE_NAME(windowHandle window);		/* 11F4:3150 */

extern int outputText;			/* DS:94EA: handle of the text that insertOutput() takes */
extern int leaveToEditor;		/* DS:21C2 */

#endif

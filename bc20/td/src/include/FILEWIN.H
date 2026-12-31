/* FILEWIN.H: the File window (FILEWIN.C) */
#ifndef FILEWIN_H
#define FILEWIN_H

#include "FILEVIEW.H"

#ifdef BC30
void far showFileTitle(window *w);				/* as much of the name as the frame has room for */
#endif
char * far askFileToView(void);
int far pascal newFileWindow(char *name, place *size);			/* SIZE may be 0; 1 when it is open */
char * far pascal shownFile(window *w);					/* of a File window */
fileView * far viewOfFileWindow(window *w);
void far viewAnotherFile(char *name);					/* in the current window */
#ifdef BC30
void far pascal openFileAt(char *name, long position);		/* a new window; NAME is a block, and is kept */
#endif
void far openItsFile(window *w);					/* again */
int far jumpToLine(window *w);
int far findText(window *w);
void far editThisFile(window *w);
int far changeDisplayMode(void);
int far repeatSearch(window *w);
int far chooseOtherFile(void);
char * far displayAs(void);

void far pascal dropFileLines(window *w);
void far closeFileView(window *w);
void far drawFile(window *w, int what);
int far useFileKey(window *w, int key);
int far markFileLine(window *w, int what);
#ifdef BC30
void far clipFile(window *w, int what);				/* PC_ */
#endif
void far fileWindowClosed(window *w);
#ifdef PROFILER
int far chooseFileColour(window *w, int line);
#endif
void far arrangeFile(window *w);

#endif

/* FILEWIN.H: the File window (FILEWIN.C) */
#ifndef FILEWIN_H
#define FILEWIN_H

#include "FILEVIEW.H"

int far pascal newFileWindow(char *name, place *size);			/* SIZE may be 0; 1 when it is open */
void far arrangeFile(window *w);
void far viewAnotherFile(char *name);					/* in the current window */
fileView * far viewOfFileWindow(window *w);
char * far displayAs(void);
char * far askFileToView(void);
void far openItsFile(window *w);					/* again */
void far editThisFile(window *w);
int far findText(window *w);
int far jumpToLine(window *w);
int far chooseOtherFile(void);
int far repeatSearch(window *w);
int far changeDisplayMode(void);

void far fileWindowClosed(window *w);
void far pascal dropFileLines(window *w);
int far useFileKey(window *w, int key);
void far closeFileView(window *w);
void far drawFile(window *w, int what);
#ifdef BC30
void far clipFile(window *w, int what);				/* PC_ */
void far showFileTitle(window *w);				/* as much of the name as the frame has room for */
void far pascal openFileAt(char *name, long position);		/* a new window; NAME is a block, and is kept */
#endif
#ifdef PROFILER
int far chooseFileColour(window *w, int line);
#endif
int far markFileLine(window *w, int what);
char * far pascal shownFile(window *w);					/* of a File window */

#endif

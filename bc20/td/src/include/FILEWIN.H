/* FILEWIN.H: the File window (FILEWIN.C, ovr124 and ovr125) */
#ifndef FILEWIN_H
#define FILEWIN_H

#include "FILEVIEW.H"

int far pascal newFileWindow(char *name, place *size);			/* 01BC: SIZE may be 0; 1 when it is open */
void far arrangeFile(window *w);					/* 0000 */
void far viewAnotherFile(char *name);					/* 022B: in the current window */
fileView * far viewOfFileWindow(window *w);				/* 0389 */
char * far displayAs(void);						/* 02BE */
char * far askFileToView(void);						/* 001E */
void far openItsFile(window *w);					/* 0398: again */
void far editThisFile(window *w);					/* 0338 */
int far findText(window *w);						/* 02FC */
int far jumpToLine(window *w);					/* 02DF */
int far chooseOtherFile(void);						/* 026A */
int far repeatSearch(window *w);					/* 031C */
int far changeDisplayMode(void);					/* 0283 */

void far fileWindowClosed(window *w);					/* ovr125_007A */
void far pascal dropFileLines(window *w);				/* ovr125_00A1 */
int far useFileKey(window *w, int key);					/* ovr125_0044 */
void far closeFileView(window *w);					/* ovr125_0000 */
void far drawFile(window *w, int what);					/* ovr125_001F */
#ifdef PROFILER
int far chooseFileColour(window *w, int line);				/* ovr141_00A1 */
#endif
int far markFileLine(window *w, int what);				/* ovr125_005F */
char * far pascal shownFile(window *w);					/* ovr124_0377: of a File window */

#endif

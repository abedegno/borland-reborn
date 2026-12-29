/* FILEBOX.H: asking for a file or a directory (FILEBOX.C) */
#ifndef FILEBOX_H
#define FILEBOX_H
#include "DIALOG.H"

/* One of the dialogs of FILEDLG.C with a list of files. It begins with the name FROM; what that leaves out comes from USUAL,
   a pattern (0: nothing). The name goes to TO, 80 bytes. Returns the button: ANSWER_OK, ANSWER_LEFT, or in openFileDialog */
extern int runFileDialog(char *to, char *from, char *usual, dialog far *which);
#define FILE_OPEN_NEW	0x1001		/* Open: into a window of its own */
#define FILE_REPLACE	0x1002		/* Replace: into the editor window that is active */

/* lets the user change the current directory; PATH has it, and gets the new one */
extern void askDirectory(char *path);

/* TO gets the path of the file that the bar in the list is on; for "Add item" of the project */
extern void copyFileName(char *to);

/* the functions of the list, CK_FILES, for the dialogs' runner */
extern int hitsFileRows(void far *list, unsigned column, unsigned row);
extern int operateFileRows(void far *list);
extern void putFileRows(void far *list, int event);

#endif

/* PRINT.H: printing the windows, on the printer or into a file: PRINT.C */
#ifndef PRINT_H
#define PRINT_H

#include "WINDOWS.H"

extern int printFailed;		/* writing has failed: nothing more is printed */
void far printLine(char *format, ...);	/* a line that is as wide as the paper at most */
#define PRINTED_LINE	258		/* room for the text of a line, with its end; the paper has 256 columns at most */
void far putALine(char *line);		/* the same without a format */
int far paperWide(void);
int far choosePrn(window *w);
int far choosePrintToFile(window *w);
void far endPrinting(void);
char * far columnsAsText(void);
char * far pageLengthText(void);
char * far printerOrFileText(void);
int far printWindows(window *w);	/* the commands of the menus */
int far printAllModules(window *w);
int far askPrinterOptions(window *w);
int far openPrinter(void);		/* or the file. 0: no */

/* what bars and lines are made of on paper, by printsGraphics */
extern char printedTimeBars[];
extern char printedBars[];
extern char printedLines[];

#endif

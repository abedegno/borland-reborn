/* PRINT.H: printing the windows, on the printer or into a file: PRINT.C (ovr070) */
#ifndef PRINT_H
#define PRINT_H

#include "WINDOWS.H"

extern int printFailed;		/* 6D24h: writing has failed: nothing more is printed */
void far printLine(char *format, ...);	/* 01CC: a line that is as wide as the paper at most */
void far putALine(char *line);		/* 0245: the same without a format */
int far paperWide(void);		/* 0291 */
int far openPrinter(void);		/* 02DC: or the file. 0: no */
void far endPrinting(void);		/* 0299 */
int far printWindows(window *w);	/* 041D: the commands of the menus */
int far printAllModules(window *w);	/* 0428 */
int far choosePrn(window *w);	/* 0434 */
int far choosePrintToFile(window *w);	/* 044A */
char * far columnsAsText(void);		/* 048C */
char * far pageLengthText(void);		/* 04A8 */
char * far printerOrFileText(void);		/* 04C4 */
int far askPrinterOptions(window *w);	/* 06B7 */

/* what bars and lines are made of on paper, by printsGraphics */
extern char printedTimeBars[];		/* DS:1356 */
extern char printedBars[];		/* DS:1358 */
extern char printedLines[];		/* DS:135A */

#endif

/* NOTICE.H: windows with a message (1254) */
#ifndef NOTICE_H
#define NOTICE_H

extern void showFatal(char far *title, char far *text);	/* 1254:005B: the title may be 0 */

/* ---- 12A6: the texts of the IDE */
extern char far illegalFileName[];		/* 12A6:0701: "Illegal file name: " */

#endif

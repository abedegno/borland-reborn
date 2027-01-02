/* NOTICE.H: messages and questions in a window (NOTICE.C) */
#ifndef NOTICE_H
#define NOTICE_H
#include "TEXTS.H"

extern void showFatal(char far *title, char far *text);	/* a window with OK; one of the two may be 0 */
extern int mayOverwrite(char *name);			/* asks before a file is written over */

/* The parts of the text, far pointers, and 0L after them.  FILE_NAME_NEXT among them: the pointer after it is a file's
   name, which is made shorter when it is long.  Gives an answer.  While the IDE has no windows the same goes as lines to
   the screen, and the user types a letter */
extern int cdecl showNoticeBox(int kind, ...);
extern int cdecl showNoticeOver(int kind, int keepMenus, ...);	/* KEEPMENUS: the open menus stay */
#ifdef BC30
#define FILE_NAME_NEXT	((char far *)0xFFFFFFFFL)
#else
#define FILE_NAME_NEXT	((char far *)(char near *)0xFFFF)
#endif

/* a kind: the buttons, and the word before the text */
#define NK_BUTTONS	0x0F
#define NK_RETRY	2		/* Retry and Cancel */
#ifdef BC30
#define NK_YES_OR_NO	4		/* Yes and No */
#endif
#define NK_YES_NO	5		/* Yes, No and Cancel */
#define NK_CANCEL	6		/* Cancel; any other number too */
#define NK_ENTER	8		/* Enter and Cancel */
#define NK_WORD		0xF0
#define NK_INFORMATION	0x00
#define NK_WARNING	0x20
#define NK_ERROR	0x40

/* the answers */
#define ANSWER_CANCEL	(-1)
#define ANSWER_ABORT	3		/* only from the keyboard, and none of the texts offers it */
#define ANSWER_RETRY	4
#define ANSWER_YES	6
#define ANSWER_NO	7
#define ANSWER_ENTER	9

#endif

/* _EASYWIN.H: EasyWin, the window that shows what a program for DOS writes to its terminal (Borland C++ 3.0) */
#ifndef ___EASYWIN_H
#define ___EASYWIN_H

#include <windows.h>

#ifdef __cplusplus
extern "C" {
#endif

extern HANDLE __hInstance;              /* EasyWin's copies of WinMain's arguments */
extern HANDLE __hPrev;
extern int __cmdShow;

/* What a program may change before the window opens */
extern POINT _WindowOrg;                /* its place and size, CW_USEDEFAULT for Windows' choice */
extern POINT _WindowSize;
extern POINT _ScreenSize;               /* the text's columns and lines */
extern POINT _Cursor;                   /* from 0 */
extern POINT _Origin;                   /* the character in the window's top left corner */
extern char *_InactiveTitle;            /* a format for the title after the program's end */
extern BOOL _AutoTracking;              /* the window scrolls to the cursor when text is written */
extern BOOL _CheckEOF;                  /* Ctrl-Z ends the input */
extern BOOL _CheckBreak;                /* Ctrl-C and closing the window end the program */
extern char _WindowTitle[80];

void _DoneEasyWin(void);
void _WriteBuf(char *buffer, WORD count);
void _WriteChar(char ch);
BOOL _KeyPressed(void);
int _ReadKey(void);
int _ReadBuf(char *buffer, WORD count);
void gotoxy(int x, int y);
int wherex(void);
int wherey(void);
void clrscr(void);
void clreol(void);
void _CursorTo(int x, int y);
void _ScrollTo(int x, int y);
void _TrackCursor(void);

/* what _read() and _write() call for a terminal: WCFNCPTR.C */
extern int (*__ReadBufFPtr)(char *buffer, WORD count);
extern void (*__WriteBufFPtr)(char *buffer, WORD count);

#ifdef __cplusplus
}

void __InitEasyWin(void);               /* opens the window, if it is not there yet */
long FAR PASCAL _EasyWinProc(HWND window, WORD message, WORD wParam, LONG lParam);
void far __ExitEasyWin(void);            /* keeps the window until the user closes it */
void __CreateEasyWin(void);             /* registers the window's class and takes over read() and write() */
#endif

#endif

/* WINAPI.H: the functions of Windows that the debugger calls itself. WINDOWS.H cannot be read here, for the debugger has a header of
   that name; the names and types are Windows's */
#ifndef WINAPI_H
#define WINAPI_H

typedef unsigned HANDLE;
typedef int (far pascal *FARPROC)();

typedef struct {
	int x, y;
} POINT;
#define LOWORD(l)	((unsigned)(l))
#define HIWORD(l)	((unsigned)(((unsigned long)(l) >> 16) & 0xFFFF))
#define MAKELONG(a, b)	((long)(((unsigned)(a)) | ((unsigned long)((unsigned)(b))) << 16))

/* KERNEL */
int far pascal GetVersion(void);
long far pascal GetWinFlags(void);
#define WF_STANDARD	0x10
#define WF_ENHANCED	0x20
#define WF_LARGEFRAME	0x100
#define WF_SMALLFRAME	0x200
int far pascal SetErrorMode(int mode);			/* the mode before */
#define SEM_FAILCRITICALERRORS	1		/* a critical error of DOS fails, and Windows shows no box for it */
HANDLE far pascal LoadLibrary(char far *name);		/* less than 32 after an error */
void far pascal FreeLibrary(HANDLE library);
FARPROC far pascal GetProcAddress(HANDLE module, char far *name);
HANDLE far pascal GetModuleHandle(char far *name);
int far pascal GetModuleFileName(HANDLE module, char far *to, int size);
int far pascal GetModuleUsage(HANDLE module);
HANDLE far pascal GlobalAlloc(unsigned flags, unsigned long size);
#define GMEM_MOVEABLE	2
#define GMEM_ZEROINIT	0x40
#define GMEM_NOT_BANKED	0x1000
char far * far pascal GlobalLock(HANDLE memory);
int far pascal GlobalUnlock(HANDLE memory);
HANDLE far pascal GlobalFree(HANDLE memory);
long far pascal GlobalHandle(unsigned segment);		/* the low word is the handle */
long far pascal GlobalCompact(unsigned long wanted);
unsigned far pascal WinExec(char far *line, int show);	/* less than 32 after an error */
#define SW_HIDE		0
long far pascal GetFreeSpace(unsigned flags);
int far pascal GetProfileInt(char far *section, char far *key, int otherwise);		/* from WIN.INI */
int far pascal GetProfileString(char far *section, char far *key, char far *otherwise, char far *to, int size);
unsigned far pascal LocalCompact(unsigned wanted);
HANDLE far pascal LocalAlloc(unsigned flags, unsigned size);
#define LMEM_NOCOMPACT	0x10
#define LMEM_ZEROINIT	0x40
char * far pascal LocalLock(HANDLE memory);
unsigned far pascal LocalSize(HANDLE memory);
/* Not functions: the offset of each is the selector of a segment of the first megabyte. That they were declared as functions shows in
   the relocations of 3.0, where TLINK 5.0 writes those of a variable another way */
void far _0000H(void), far _0040H(void), far _A000H(void), far _B000H(void), far _B800H(void), far _C000H(void), far _D000H(void),
	far _E000H(void), far _F000H(void);

/* USER */
int far pascal MessageBox(HANDLE window, char far *text, char far *title, unsigned style);
#define MB_OK			0
#define MB_ICONEXCLAMATION	0x30
void far pascal GetCursorPos(POINT far *to);
void far pascal SetCursorPos(int x, int y);
int far pascal ShowCursor(int show);
int far pascal GetSystemMetrics(int what);
#define SM_CXSCREEN	0
#define SM_CYSCREEN	1
#define SM_MOUSEPRESENT	19
void far pascal SetEventHook(void (far *hook)(void));	/* USER.321, not in the manuals */
void far pascal GetKeyboardState(char far *to);		/* 256 bytes, one for each VK_ */
#define KEY_IS_DOWN	0x80		/* bits of such a byte; windows.h has no names for them */
#define KEY_IS_TOGGLED	1		/* Caps Lock and its like are on */
void far pascal SetKeyboardState(char far *from);
char far * far pascal AnsiUpper(char far *text);		/* by the rules of Windows' language, as the next two */
char far * far pascal AnsiLower(char far *text);
int far pascal lstrcmp(char far *a, char far *b);
int far pascal GlobalAddAtom(char far *name);
int far pascal GlobalDeleteAtom(int atom);
int far pascal IsWindow(HANDLE window);
long far pascal GetWindowLong(HANDLE window, int what);
#define GWL_WNDPROC	-4
long far pascal SendMessage(HANDLE window, unsigned what, unsigned wParam, long lParam);
#define HWND_BROADCAST	0xFFFF		/* as the window: all top-level windows */
int far pascal PostMessage(HANDLE window, unsigned what, unsigned wParam, long lParam);
#define WM_KEYDOWN		0x100
#define WM_KEYUP		0x101
#define WM_MOUSEMOVE		0x200
#define WM_LBUTTONDOWN		0x201
#define WM_LBUTTONUP		0x202
#define WM_LBUTTONDBLCLK	0x203
#define WM_RBUTTONDOWN		0x204
#define WM_RBUTTONUP		0x205
#define WM_DDE_INITIATE		0x3E0
#define WM_DDE_TERMINATE	0x3E1

/* KEYBOARD */
int far pascal ToAscii(unsigned key, unsigned scan, char far *state, void far *to, unsigned flags);
int far pascal AnsiToOem(char far *from, char far *to);
int far pascal OemToAnsi(char far *from, char far *to);
int far pascal lstrcmpi(char far *a, char far *b);	/* in the order and with the letters of Windows' language */
void far pascal AnsiToOemBuff(char far *from, char far *to, int n);

/* Windows's codes of keys */
#define VK_BACK		8
#define VK_TAB		9
#define VK_RETURN	0xD
#define VK_SHIFT	0x10
#define VK_CONTROL	0x11
#define VK_MENU		0x12
#define VK_CAPITAL	0x14
#define VK_SPACE	0x20
#define VK_PRIOR	0x21
#define VK_NEXT		0x22
#define VK_END		0x23
#define VK_HOME		0x24
#define VK_LEFT		0x25
#define VK_UP		0x26
#define VK_RIGHT	0x27
#define VK_DOWN		0x28
#define VK_INSERT	0x2D
#define VK_DELETE	0x2E
#define VK_F1		0x70
#define VK_F12		0x7B
#define VK_NUMLOCK	0x90
#define VK_SCROLL	0x91

#endif

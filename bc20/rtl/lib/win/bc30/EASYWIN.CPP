/* opts: -O1 -X */
/* library: CWIN */
/* dll30: -WDE -O1 */
/* comments30: easywin.cpp 1991-11-19 16:29:46 */
/* EASYWIN.CPP: EasyWin's window. It is the unit WinCrt of Turbo Pascal for Windows in C++: the text is in a buffer
   of 80 by 25 characters that is used as a ring of lines, and the window shows a part of it. */
#include <stdlib.h>
#include <string.h>
#include <_easywin.h>

#define CTRL_C  3
#define CTRL_Z  26

inline int Min(int a, int b) { return a < b ? a : b; }
inline int Max(int a, int b) { return a > b ? a : b; }

inline WORD LoWord(LONG v) { return ((WORD *) &v)[0]; }
inline WORD HiWord(LONG v) { return ((WORD *) &v)[1]; }

HANDLE __hInstance;
HANDLE __hPrev;
int __cmdShow;

POINT _WindowOrg = { CW_USEDEFAULT, CW_USEDEFAULT };
POINT _WindowSize = { CW_USEDEFAULT, CW_USEDEFAULT };
POINT _ScreenSize = { 80, 25 };
POINT _Cursor = { 0, 0 };
POINT _Origin = { 0, 0 };
char *_InactiveTitle = "(Inactive %s)";
BOOL _AutoTracking = TRUE;
BOOL _CheckEOF = FALSE;
BOOL _CheckBreak = TRUE;
char _WindowTitle[80];

static WNDCLASS crtClass = { CS_HREDRAW | CS_VREDRAW, _EasyWinProc, 0, 0, 0, 0, 0, 0, NULL, "BCEasyWin" };
static int firstLine = 0;               /* where the first line of the text is in the ring */
static int keyCount = 0;                /* the keys in keyBuffer */
static BOOL created = FALSE;
static BOOL focused = FALSE;            /* the window has the keyboard */
static BOOL reading = FALSE;            /* the program waits for a key: there is a cursor */
static BOOL painting = FALSE;           /* inside WM_PAINT */
static HWND hWindow;
static char *screenBuffer;
static POINT clientSize;                /* the window's columns and lines */
static POINT range;                     /* how far it can scroll */
static POINT charSize;                  /* in pixels */
static int charAscent;
static HDC dc;
static PAINTSTRUCT ps;
static HFONT saveFont;
static char keyBuffer[64];

/* the keys that scroll */
struct ScrollKey {
    BYTE key;
    BOOL ctrl;
    BYTE bar;
    BYTE action;
};
static ScrollKey scrollKeys[] = {
    { VK_LEFT,  FALSE, SB_HORZ, SB_LINEUP },
    { VK_RIGHT, FALSE, SB_HORZ, SB_LINEDOWN },
    { VK_LEFT,  TRUE,  SB_HORZ, SB_PAGEUP },
    { VK_RIGHT, TRUE,  SB_HORZ, SB_PAGEDOWN },
    { VK_HOME,  FALSE, SB_HORZ, SB_TOP },
    { VK_END,   FALSE, SB_HORZ, SB_BOTTOM },
    { VK_UP,    FALSE, SB_VERT, SB_LINEUP },
    { VK_DOWN,  FALSE, SB_VERT, SB_LINEDOWN },
    { VK_PRIOR, FALSE, SB_VERT, SB_PAGEUP },
    { VK_NEXT,  FALSE, SB_VERT, SB_PAGEDOWN },
    { VK_HOME,  TRUE,  SB_VERT, SB_TOP },
    { VK_END,   TRUE,  SB_VERT, SB_BOTTOM },
};
#define SCROLL_KEYS ((int) (sizeof(scrollKeys) / sizeof(scrollKeys[0])))

/* gets a device context with the fixed font */
static void InitDeviceContext(void)
{
    if (painting)
        dc = BeginPaint(hWindow, &ps);
    else
        dc = GetDC(hWindow);
    saveFont = SelectObject(dc, GetStockObject(SYSTEM_FIXED_FONT));
}

static void DoneDeviceContext(void)
{
    SelectObject(dc, saveFont);
    if (painting)
        EndPaint(hWindow, &ps);
    else
        ReleaseDC(hWindow, dc);
}

static void ShowCursor(void)
{
    CreateCaret(hWindow, 0, charSize.x, 2);
    SetCaretPos((_Cursor.x - _Origin.x) * charSize.x, (_Cursor.y - _Origin.y) * charSize.y + charAscent);
    ShowCaret(hWindow);
}

static void HideCursor(void)
{
    DestroyCaret();
}

static void SetScrollBars(void)
{
    SetScrollRange(hWindow, SB_HORZ, 0, Max(1, range.x), FALSE);
    SetScrollPos(hWindow, SB_HORZ, _Origin.x, TRUE);
    SetScrollRange(hWindow, SB_VERT, 0, Max(1, range.y), FALSE);
    SetScrollPos(hWindow, SB_VERT, _Origin.y, TRUE);
}

/* ends the program on Ctrl-C or when its window is closed */
static void Terminate(void)
{
    if (focused && reading)
        HideCursor();
    exit(255);
}

void _CursorTo(int x, int y)
{
    _Cursor.x = Max(0, Min(x, _ScreenSize.x - 1));
    _Cursor.y = Max(0, Min(y, _ScreenSize.y - 1));
}

void _ScrollTo(int x, int y)
{
    if (created) {
        x = Max(0, Min(x, range.x));
        y = Max(0, Min(y, range.y));
        if (x != _Origin.x || y != _Origin.y) {
            if (x != _Origin.x)
                SetScrollPos(hWindow, SB_HORZ, x, TRUE);
            if (y != _Origin.y)
                SetScrollPos(hWindow, SB_VERT, y, TRUE);
            ScrollWindow(hWindow, (_Origin.x - x) * charSize.x, (_Origin.y - y) * charSize.y, NULL, NULL);
            _Origin.x = x;
            _Origin.y = y;
            UpdateWindow(hWindow);
        }
    }
}

/* scrolls so that the cursor is in the window */
void _TrackCursor(void)
{
    _ScrollTo(Max(_Cursor.x - clientSize.x + 1, Min(_Origin.x, _Cursor.x)),
              Max(_Cursor.y - clientSize.y + 1, Min(_Origin.y, _Cursor.y)));
}

/* where the character at x, y is in the ring */
static char *ScreenPtr(int x, int y)
{
    y += firstLine;
    if (y >= _ScreenSize.y)
        y -= _ScreenSize.y;
    return screenBuffer + (y * _ScreenSize.x + x);
}

/* draws the cursor's line from column left up to right */
static void ShowText(int left, int right)
{
    if (left < right) {
        InitDeviceContext();
        TextOut(dc, (left - _Origin.x) * charSize.x, (_Cursor.y - _Origin.y) * charSize.y,
                ScreenPtr(left, _Cursor.y), right - left);
        DoneDeviceContext();
    }
}

/* draws what is new in the line and goes to the next one */
static void NewLine(int *left, int *right)
{
    ShowText(*left, *right);
    *left = 0;
    *right = 0;
    _Cursor.x = 0;
    if (++_Cursor.y == _ScreenSize.y) {
        --_Cursor.y;
        if (++firstLine == _ScreenSize.y)
            firstLine = 0;
        memset(ScreenPtr(0, _Cursor.y), ' ', _ScreenSize.x);
        ScrollWindow(hWindow, 0, -charSize.y, NULL, NULL);
        UpdateWindow(hWindow);
    }
}

void _WriteBuf(char *buffer, WORD count)
{
    int left, right;                    /* the columns that have changed */

    __InitEasyWin();
    right = left = _Cursor.x;
    while (count > 0) {
        switch (*buffer) {
        case '\r':
            NewLine(&left, &right);
            break;
        case '\n':                      /* write() puts '\r' before it */
            break;
        case '\t':
            do {
                *ScreenPtr(_Cursor.x, _Cursor.y) = ' ';
                _Cursor.x++;
                if (_Cursor.x > right)
                    right = _Cursor.x;
                if (_Cursor.x == _ScreenSize.x) {
                    NewLine(&left, &right);
                    break;
                }
            } while (_Cursor.x % 8 != 0);
            break;
        case '\b':
            if (_Cursor.x > 0) {
                _Cursor.x--;
                *ScreenPtr(_Cursor.x, _Cursor.y) = ' ';
                if (_Cursor.x < left)
                    left = _Cursor.x;
            }
            break;
        case '\a':
            MessageBeep(0);
            break;
        default:
            *ScreenPtr(_Cursor.x, _Cursor.y) = *buffer;
            _Cursor.x++;
            if (_Cursor.x > right)
                right = _Cursor.x;
            if (_Cursor.x == _ScreenSize.x)
                NewLine(&left, &right);
        }
        buffer++;
        count--;
    }
    ShowText(left, right);
    if (_AutoTracking)
        _TrackCursor();
}

void _WriteChar(char ch)
{
    _WriteBuf(&ch, 1);
}

/* handles the waiting messages; TRUE when there is a key */
BOOL _KeyPressed(void)
{
    MSG msg;

    __InitEasyWin();
    while (PeekMessage(&msg, 0, 0, 0, PM_REMOVE)) {
        if (msg.message == WM_QUIT)
            Terminate();
        TranslateMessage(&msg);
        DispatchMessage(&msg);
    }
    return keyCount > 0;
}

int _ReadKey(void)
{
    int key;

    _TrackCursor();
    if (!_KeyPressed()) {
        reading = TRUE;
        if (focused)
            ShowCursor();
        do ; while (!_KeyPressed());
        if (focused)
            HideCursor();
        reading = FALSE;
    }
    key = keyBuffer[0];
    keyCount--;
    memmove(keyBuffer, keyBuffer + 1, keyCount);
    return key;
}

/* reads a line of at most count characters, "\r\n" included */
int _ReadBuf(char *buffer, WORD count)
{
    WORD i;
    BYTE ch;

    i = 0;
    do {
        ch = _ReadKey();
        if (ch == '\b') {
            if (i > 0) {
                i--;
                _WriteChar('\b');
            }
        } else if (ch >= ' ' && i < count) {
            buffer[i] = ch;
            i++;
            _WriteChar(ch);
        }
    } while (ch != '\r' && !(_CheckEOF && ch == CTRL_Z));
    if (i < count - 2) {                /* bug: a longer line has no end, and a count below 2 no limit here */
        buffer[i] = ch;
        i++;
        if (ch == '\r') {
            buffer[i] = '\n';
            i++;
            _WriteChar('\r');
        }
    }
    _TrackCursor();
    return i;
}

void gotoxy(int x, int y)
{
    _CursorTo(x - 1, y - 1);
}

int wherex(void)
{
    return _Cursor.x + 1;
}

int wherey(void)
{
    return _Cursor.y + 1;
}

void clrscr(void)
{
    __InitEasyWin();
    memset(screenBuffer, ' ', _ScreenSize.x * _ScreenSize.y);
    _Cursor.x = 0;
    _Cursor.y = 0;
    _Origin.x = 0;
    _Origin.y = 0;
    SetScrollBars();
    InvalidateRect(hWindow, NULL, TRUE);
    UpdateWindow(hWindow);
}

void clreol(void)
{
    __InitEasyWin();
    memset(ScreenPtr(_Cursor.x, _Cursor.y), ' ', _ScreenSize.x - _Cursor.x);
    ShowText(_Cursor.x, _ScreenSize.x);
}

/* What the window does with its messages */

static void WindowCreate(void)
{
    created = TRUE;
    screenBuffer = (char *) malloc(_ScreenSize.x * _ScreenSize.y);      /* bug: NULL is not looked for */
    memset(screenBuffer, ' ', _ScreenSize.x * _ScreenSize.y);
    if (!_CheckBreak)
        EnableMenuItem(GetSystemMenu(hWindow, FALSE), SC_CLOSE, MF_DISABLED | MF_GRAYED);
}

static void WindowPaint(void)
{
    int left, right, line, end;

    painting = TRUE;
    InitDeviceContext();
    left = Max(0, ps.rcPaint.left / charSize.x + _Origin.x);
    right = Min(_ScreenSize.x, (ps.rcPaint.right + charSize.x - 1) / charSize.x + _Origin.x);
    line = Max(0, ps.rcPaint.top / charSize.y + _Origin.y);
    end = Min(_ScreenSize.y, (ps.rcPaint.bottom + charSize.y - 1) / charSize.y + _Origin.y);
    while (line < end) {
        TextOut(dc, (left - _Origin.x) * charSize.x, (line - _Origin.y) * charSize.y, ScreenPtr(left, line),
                right - left);
        line++;
    }
    DoneDeviceContext();
    painting = FALSE;
}

/* where a scroll bar's action leads */
static int GetNewPos(int pos, int page, int last, WORD action, int thumb)
{
    switch (action) {
    case SB_LINEUP:
        return pos - 1;
    case SB_LINEDOWN:
        return pos + 1;
    case SB_PAGEUP:
        return pos - page;
    case SB_PAGEDOWN:
        return pos + page;
    case SB_TOP:
        return 0;
    case SB_BOTTOM:
        return last;
    case SB_THUMBPOSITION:
        return thumb;
    default:
        return pos;
    }
}

static void WindowScroll(int bar, WORD action, int thumb)
{
    int x, y;

    x = _Origin.x;
    y = _Origin.y;
    switch (bar) {
    case SB_HORZ:
        x = GetNewPos(x, clientSize.x / 2, range.x, action, thumb);
        break;
    case SB_VERT:
        y = GetNewPos(y, clientSize.y, range.y, action, thumb);
        break;
    }
    _ScrollTo(x, y);
}

static void WindowResize(int width, int height)
{
    if (focused && reading)
        HideCursor();
    clientSize.x = width / charSize.x;
    clientSize.y = height / charSize.y;
    range.x = Max(0, _ScreenSize.x - clientSize.x);
    range.y = Max(0, _ScreenSize.y - clientSize.y);
    _Origin.x = Min(_Origin.x, range.x);
    _Origin.y = Min(_Origin.y, range.y);
    SetScrollBars();
    if (focused && reading)
        ShowCursor();
}

/* sets the window's largest and smallest size. It is the first message, so the font is measured here. */
static void WindowMinMaxInfo(LPPOINT info)
{
    int width, height;
    TEXTMETRIC metrics;

    InitDeviceContext();
    GetTextMetrics(dc, &metrics);
    charSize.x = metrics.tmMaxCharWidth;
    charSize.y = metrics.tmHeight + metrics.tmExternalLeading;
    charAscent = metrics.tmAscent;
    width = Min(_ScreenSize.x * charSize.x + GetSystemMetrics(SM_CXVSCROLL), GetSystemMetrics(SM_CXSCREEN)) +
        GetSystemMetrics(SM_CXFRAME) * 2;
    height = Min(_ScreenSize.y * charSize.y + GetSystemMetrics(SM_CYHSCROLL) + GetSystemMetrics(SM_CYCAPTION),
                 GetSystemMetrics(SM_CYSCREEN)) + GetSystemMetrics(SM_CYFRAME) * 2;
    info[1].x = width;                  /* maximized */
    info[1].y = height;
    info[3].x = charSize.x * 16 + GetSystemMetrics(SM_CXVSCROLL) + GetSystemMetrics(SM_CXFRAME) * 2;    /* the smallest */
    info[3].y = charSize.y * 4 + GetSystemMetrics(SM_CYHSCROLL) + GetSystemMetrics(SM_CYFRAME) * 2 +
        GetSystemMetrics(SM_CYCAPTION);
    info[4].x = width;                  /* the largest */
    info[4].y = height;
    DoneDeviceContext();
}

static void WindowChar(char ch)
{
    if (_CheckBreak && ch == CTRL_C)
        Terminate();
    if (keyCount < (int) sizeof(keyBuffer)) {
        keyBuffer[keyCount] = ch;
        keyCount++;
    }
}

static void WindowKeyDown(BYTE key)
{
    BOOL ctrl;
    int i;

    if (_CheckBreak && key == CTRL_C)
        Terminate();
    ctrl = GetKeyState(VK_CONTROL < 0); /* bug: must be GetKeyState(VK_CONTROL) < 0. The keys with Ctrl do not work. */
    for (i = 0; i < SCROLL_KEYS; i++)
        if (scrollKeys[i].key == key && scrollKeys[i].ctrl == ctrl) {
            WindowScroll(scrollKeys[i].bar, scrollKeys[i].action, 0);
            return;
        }
}

static void WindowSetFocus(void)
{
    focused = TRUE;
    if (reading)
        ShowCursor();
}

static void WindowKillFocus(void)
{
    if (reading)
        HideCursor();
    focused = FALSE;
}

static void WindowDestroy(void)
{
    free(screenBuffer);
    _Cursor.x = 0;
    _Cursor.y = 0;
    _Origin.x = 0;
    _Origin.y = 0;
    PostQuitMessage(0);
    created = FALSE;
}

long FAR PASCAL _export _EasyWinProc(HWND window, WORD message, WORD wParam, LONG lParam)
{
    hWindow = window;
    switch (message) {
    case WM_CREATE:
        WindowCreate();
        break;
    case WM_PAINT:
        WindowPaint();
        break;
    case WM_VSCROLL:
        WindowScroll(SB_VERT, wParam, LoWord(lParam));
        break;
    case WM_HSCROLL:
        WindowScroll(SB_HORZ, wParam, LoWord(lParam));
        break;
    case WM_SIZE:
        WindowResize(LoWord(lParam), HiWord(lParam));
        break;
    case WM_GETMINMAXINFO:
        WindowMinMaxInfo((LPPOINT) lParam);
        break;
    case WM_CHAR:
        WindowChar(wParam);
        break;
    case WM_KEYDOWN:
        WindowKeyDown(wParam);
        break;
    case WM_SETFOCUS:
        WindowSetFocus();
        break;
    case WM_KILLFOCUS:
        WindowKillFocus();
        break;
    case WM_DESTROY:
        WindowDestroy();
        break;
    default:
        return DefWindowProc(window, message, wParam, lParam);
    }
    return 0;
}

void __InitEasyWin(void)
{
    if (!created) {
        hWindow = CreateWindow(crtClass.lpszClassName, _WindowTitle, WS_OVERLAPPEDWINDOW | WS_HSCROLL | WS_VSCROLL,
                               _WindowOrg.x, _WindowOrg.y, _WindowSize.x, _WindowSize.y, 0, 0, __hInstance, NULL);
        ShowWindow(hWindow, __cmdShow);
        UpdateWindow(hWindow);
    }
}

/* ends the program and closes the window at once */
void _DoneEasyWin(void)
{
    if (created)
        DestroyWindow(hWindow);
    exit(0);
}

void far __ExitEasyWin(void)
{
    char *name;
    MSG msg;
    char title[128];

    if (created) {
        name = _WindowTitle;
        wsprintf(title, _InactiveTitle, (LPSTR) name);
        SetWindowText(hWindow, title);
        EnableMenuItem(GetSystemMenu(hWindow, TRUE), SC_CLOSE, MF_ENABLED);
        _CheckBreak = FALSE;
        while (GetMessage(&msg, 0, 0, 0)) {
            TranslateMessage(&msg);
            DispatchMessage(&msg);
        }
    }
}

void __CreateEasyWin(void)
{
    if (__hPrev == 0) {
        crtClass.hInstance = __hInstance;
        crtClass.hIcon = LoadIcon(NULL, IDI_APPLICATION);
        crtClass.hCursor = LoadCursor(NULL, IDC_ARROW);
        crtClass.hbrBackground = GetStockObject(WHITE_BRUSH);
        RegisterClass(&crtClass);
    }
    GetModuleFileName(__hInstance, _WindowTitle, sizeof(_WindowTitle));
#ifndef _RTLDLL
    OemToAnsi(_WindowTitle, _WindowTitle);
#endif
    __ReadBufFPtr = _ReadBuf;
    __WriteBufFPtr = _WriteBuf;
}

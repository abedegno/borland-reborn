/* WRSETUP.C: WRSETUP.EXE of Borland C++ 2.0, the settings of WREMOTE.EXE, Turbo Debugger's remote driver.
   With BC30 it is that of 3.0, which can also reach the debugger through a network.
   opts: -ms -2 -WS -O -d
   opts30: -ms -2 -WS -O -Z -d */
#include <windows.h>
#include <stdio.h>
#include "WRSETUP.H"

char baudWarning[] = "This baud rate may not work reliably on all systems.  "
    "Disabling clock interrupts may help.  Do you want to use this baud rate?";

/* 3.0's compiler gives them addresses in the reverse of this order; 2.0's sorts by the names */
#ifdef BC30
char linkType;                  /* LINK_SERIAL or LINK_NETWORK */
#endif
HANDLE thisInstance;
char quitWithTD;                /* WREMOTE ends when Turbo Debugger does */
unsigned baudRate;              /* the rate itself, or BAUD_38400 or BAUD_115000 */
int port;                       /* 1 or 2 */
int stopClock;                  /* no timer interrupts while the debugger works */
char startDir[80];              /* where WREMOTE starts */
#ifdef BC30
char remoteName[17];            /* this computer's name in the network */
#endif

BOOL registerClass(HANDLE);
BOOL createWindow(HANDLE, int);
long FAR PASCAL MainWndProc(HWND, unsigned, WORD, LONG);
BOOL FAR PASCAL About(HWND, unsigned, WORD, LONG);
BOOL FAR PASCAL SettingsDlgProc(HWND, unsigned, WORD, LONG);

#ifdef BC30
/* switches on what belongs to one kind of link, and off what belongs to the other */
void enableLink(HWND dialog, int type)
{
    char serial;
    int id;

    serial = type == LINK_SERIAL ? 1 : 0;
    for (id = ID_BAUD_GROUP; id <= ID_115000; id++)
        EnableWindow(GetDlgItem(dialog, id), serial);
    for (id = ID_PORT_GROUP; id <= ID_COM2; id++)
        EnableWindow(GetDlgItem(dialog, id), serial);
    for (id = ID_NAME_TEXT; id <= ID_NAME; id++)
        EnableWindow(GetDlgItem(dialog, id), !serial);
}
#endif

/* bug: only done when the program ends by itself. Nothing is saved when Windows ends before it */
void saveSettings(void)
{
    char number[10];

    sprintf(number, "%u", baudRate);
    WritePrivateProfileString("WRemote", "BaudRate", number, "wremote.ini");
    sprintf(number, "%u", port);
    WritePrivateProfileString("WRemote", "Port", number, "wremote.ini");
    sprintf(number, "%d", quitWithTD);
    WritePrivateProfileString("WRemote", "Quit", number, "wremote.ini");
    sprintf(number, "%d", stopClock);
    WritePrivateProfileString("WRemote", "Clock", number, "wremote.ini");
    WritePrivateProfileString("WRemote", "Directory", startDir, "wremote.ini");
#ifdef BC30
    sprintf(number, "%d", linkType);
    WritePrivateProfileString("WRemote", "Type", number, "wremote.ini");
    WritePrivateProfileString("WRemote", "RemoteName", remoteName, "wremote.ini");
#endif
}

/* reads the settings from WREMOTE.INI after the window is on the screen, and writes them when it is closed */
int PASCAL WinMain(HANDLE hInstance, HANDLE hPrevious, LPSTR commandLine, int show)
{
    MSG msg;

    if (!hPrevious)
        if (!registerClass(hInstance))
            return FALSE;
    if (!createWindow(hInstance, show))
        return FALSE;
    quitWithTD = GetPrivateProfileInt("WRemote", "Quit", 1, "wremote.ini");
    baudRate = GetPrivateProfileInt("WRemote", "BaudRate", 19200, "wremote.ini");
    port = GetPrivateProfileInt("WRemote", "Port", 1, "wremote.ini");
    stopClock = GetPrivateProfileInt("WRemote", "Clock", 0, "wremote.ini");
    GetPrivateProfileString("WRemote", "Directory", "", startDir, sizeof startDir, "wremote.ini");
#ifdef BC30
    linkType = GetPrivateProfileInt("WRemote", "Type", LINK_SERIAL, "wremote.ini");
    GetPrivateProfileString("WRemote", "RemoteName", "REMOTE", remoteName, sizeof remoteName, "wremote.ini");
#endif
    while (GetMessage(&msg, NULL, 0, 0)) {
        TranslateMessage(&msg);
        DispatchMessage(&msg);
    }
    saveSettings();
    return msg.wParam;
}

/* the class of the main window */
BOOL registerClass(HANDLE hInstance)
{
    WNDCLASS wc;

    wc.style = 0;
    wc.lpfnWndProc = MainWndProc;
    wc.cbClsExtra = 0;
    wc.cbWndExtra = 0;
    wc.hInstance = hInstance;
    wc.hIcon = LoadIcon(hInstance, MAKEINTRESOURCE(1));
    wc.hCursor = LoadCursor(NULL, IDC_ARROW);
    wc.hbrBackground = GetStockObject(WHITE_BRUSH);
    wc.lpszMenuName = "WRSetupMenu";
    wc.lpszClassName = "WRSetupWClass";
    return RegisterClass(&wc);
}

#ifdef BC30
#define TITLE "WRSetup Remote Driver Setup"
#else
#define TITLE "WRSetup Turbo Debugger Setup"
#endif

/* the main window, which has only a menu */
BOOL createWindow(HANDLE hInstance, int show)
{
    HWND window;

    thisInstance = hInstance;
#ifdef BC30
    window = CreateWindow("WRSetupWClass", TITLE, WS_OVERLAPPEDWINDOW, CW_USEDEFAULT,
                          CW_USEDEFAULT, 300, 150, NULL, NULL, hInstance, NULL);
    if (window == NULL)
        return FALSE;
#else
    if ((window = CreateWindow("WRSetupWClass", TITLE, WS_OVERLAPPEDWINDOW, CW_USEDEFAULT,
                          CW_USEDEFAULT, 300, 150, NULL, NULL, hInstance, NULL)) == NULL)
        return FALSE;
#endif
    ShowWindow(window, show);
    UpdateWindow(window);
    return TRUE;
}

/* the main window: the commands of the menu */
long FAR PASCAL MainWndProc(HWND window, unsigned message, WORD wParam, LONG lParam)
{
    char notHandled = FALSE;
    FARPROC proc;

    switch (message) {
    case WM_COMMAND:
        switch (wParam) {
        case CMD_EXIT:
            PostMessage(window, WM_CLOSE, 0, 0L);
            break;
        case CMD_SETTINGS:
            proc = MakeProcInstance(SettingsDlgProc, thisInstance);
            DialogBox(thisInstance, "DLGSETTINGS", window, proc);
            FreeProcInstance(proc);
            break;
        case CMD_ABOUT:
            proc = MakeProcInstance(About, thisInstance);
            DialogBox(thisInstance, "AboutBox", window, proc);
            FreeProcInstance(proc);
            break;
        default:
            notHandled++;
        }
        break;
    case WM_DESTROY:
        PostQuitMessage(0);
        break;
    default:
        notHandled++;
    }
    if (notHandled)
        return DefWindowProc(window, message, wParam, lParam);
    else
        return 0L;
}

/* the box with the version */
BOOL FAR PASCAL About(HWND dialog, unsigned message, WORD wParam, LONG lParam)
{
    switch (message) {
    case WM_INITDIALOG:
        return TRUE;
    case WM_COMMAND:
        if (wParam == IDOK || wParam == IDCANCEL) {
            EndDialog(dialog, TRUE);
            return TRUE;
        }
    }
    return FALSE;
}

/* the settings. The new ones are kept apart until OK */
BOOL FAR PASCAL SettingsDlgProc(HWND dialog, unsigned message, WORD wParam, LONG lParam)
{
#ifdef BC30
    static int newPort, newBaud, newQuit, newClock, newType;
#else
    static int newPort, newBaud, newQuit, newClock;
#endif
    int id;

    switch (message) {
    case WM_COMMAND:
        if (wParam == IDOK) {
            if ((newBaud != baudRate) && (newBaud == BAUD_38400 || newBaud == BAUD_115000))
                if (MessageBox(NULL, baudWarning, "", MB_YESNO | MB_ICONEXCLAMATION) == IDNO)
                    break;
            port = newPort;
            baudRate = newBaud;
            quitWithTD = newQuit;
            stopClock = newClock;
            GetDlgItemText(dialog, ID_DIRECTORY, startDir, sizeof startDir);
#ifdef BC30
            linkType = newType;
            GetDlgItemText(dialog, ID_NAME, remoteName, sizeof remoteName);
#endif
            EndDialog(dialog, TRUE);
        } else if (wParam == IDCANCEL) {
            EndDialog(dialog, FALSE);
#ifndef BC30
            (void)0;                    /* match: keeps this call apart from the one for OK */
#endif
        } else if (HIWORD(lParam) == 0) {
            HWND control;

            control = GetDlgItem(dialog, wParam);
            switch (wParam) {
            case ID_19200:
                newBaud = 19200;
                break;
            case ID_9600:
                newBaud = 9600;
                break;
            case ID_38400:
                newBaud = BAUD_38400;
                break;
            case ID_115000:
                newBaud = BAUD_115000;
                break;
            case ID_COM1:
                newPort = 1;
                break;
            case ID_COM2:
                newPort = 2;
                break;
            case ID_QUIT:
                newQuit = SendMessage(control, BM_GETCHECK, ID_QUIT, 0L);
                break;
            case ID_CLOCK:
                newClock = SendMessage(control, BM_GETCHECK, ID_CLOCK, 0L);
                break;
#ifdef BC30
            case ID_SERIAL:
                newType = LINK_SERIAL;
                SendDlgItemMessage(dialog, ID_SERIAL, BM_SETCHECK, TRUE, 0L);
                enableLink(dialog, LINK_SERIAL);
                break;
            case ID_NETWORK:
                newType = LINK_NETWORK;
                SendDlgItemMessage(dialog, ID_NETWORK, BM_SETCHECK, TRUE, 0L);
                enableLink(dialog, LINK_NETWORK);
                break;
#endif
            }
        } else
            return FALSE;
        break;
    case WM_INITDIALOG:
        newPort = port;
        newBaud = baudRate;
        newQuit = quitWithTD;
        newClock = stopClock;
#ifdef BC30
        newType = linkType;
#endif
        id = newPort == 2 ? ID_COM2 : ID_COM1;
        SendDlgItemMessage(dialog, id, BM_SETCHECK, TRUE, 0L);
        SendDlgItemMessage(dialog, ID_QUIT, BM_SETCHECK, newQuit, 0L);
        SendDlgItemMessage(dialog, ID_CLOCK, BM_SETCHECK, newClock, 0L);
#ifdef BC30
        id = newType == LINK_SERIAL ? ID_SERIAL : ID_NETWORK;
        SendDlgItemMessage(dialog, id, BM_SETCHECK, TRUE, 0L);
        SetDlgItemText(dialog, ID_NAME, remoteName);
#endif
        SetDlgItemText(dialog, ID_DIRECTORY, startDir);
        switch (newBaud) {
        case 19200:
            id = ID_19200;
            break;
        default:
            id = ID_9600;
            break;
        case BAUD_38400:
            id = ID_38400;
            break;
        case BAUD_115000:
            id = ID_115000;
            break;
        }
        SendDlgItemMessage(dialog, id, BM_SETCHECK, TRUE, 0L);
#ifdef BC30
        SetFocus(GetDlgItem(dialog, ID_CLOCK));
        enableLink(dialog, newType);
#else
        SetFocus(GetDlgItem(dialog, id));
#endif
        return FALSE;
    default:
        return FALSE;
    }
    return TRUE;
}

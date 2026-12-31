/* opts: -WE -O -Z */
/* library: CWIN */
/* ERREXIT.C: _errorBox() and _errorExitBox(), how the library reports errors under Windows */
#ifdef BC30      /* match: the order of the declarations */
#include <stdlib.h>
#endif
#include <windows.h>
#include <stdlib.h>
#include <string.h>
#include <_winrtl.h>

/* bug of 2.0: MessageBox gets the instance where it wants a window */
void _errorBox(char *message)
{
    char *title;

    title = strrchr(_argv0, '\\');
    if (title == NULL)
        title = _argv0;
    else
        title++;
#ifdef BC30
    MessageBox(GetDesktopWindow(), message, title, MB_SYSTEMMODAL | MB_ICONHAND);
#else
    MessageBox(_hInstance, message, title, MB_SYSTEMMODAL | MB_ICONHAND);
#endif
}

void _errorExitBox(char *message, int code)
{
    _errorBox(message);
    _exit(code);
}

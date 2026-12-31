/* opts: -W -O */
/* ERREXIT.C: _errorExitBox(), how the library reports errors under Windows, as it was before Borland C++ 2.0. The released one
   (../../../rtl/lib/win/ERREXIT.C) has _errorBox() apart */
#include <windows.h>
#include <stdlib.h>
#include <string.h>
#include <_winrtl.h>

/* bug: MessageBox gets the instance where it wants a window */
void _errorExitBox(char *message, int code)
{
    char *title;

    title = strrchr(_argv0, '\\');
    if (title == NULL)
        title = _argv0;
    else
        title++;
    MessageBox(_hInstance, message, title, MB_SYSTEMMODAL | MB_ICONHAND);
    _exit(code);
}

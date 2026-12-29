/* opts: -WE -O -Z */
/* library: CWIN */
/* SETARGV0.C: finds the program's path before it starts */
#include <windows.h>
#include <stdlib.h>
#include <_winrtl.h>

#define PATH_LEN 80

char *_argv0 = NULL;

static void _setargv0(void)
{
    _argv0 = malloc(PATH_LEN + 1);
    if (_argv0 == NULL)
        _errorExitBox("Out of memory in _setargv0", 3);
    GetModuleFileName(_hInstance, _argv0, PATH_LEN);
}
#pragma startup _setargv0 9

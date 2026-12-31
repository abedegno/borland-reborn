/* opts: -WE -O -Z */
/* library: CWIN */
/* SETENV.C: finds the environment before the program starts: where it is, its length, and the room that
   environ's pointers will take */
#include <windows.h>
#include <dos.h>
#ifdef BC30      /* match: the order of the public names */
extern unsigned _envseg;
#endif
#include <_winrtl.h>

char far *far pascal GetDOSEnvironment(void);

unsigned _envseg = 0;
unsigned _envLng = 0;
unsigned _envSize = 0;

static void _setenv(void)
{
    char far *env;
    int i;

    env = GetDOSEnvironment();
    i = 0;
    for (;;) {
        _envSize++;
        while (env[i++] != 0)
            ;
        if (!env[i])
            break;
    }
    _envSize *= sizeof(char *);
    _envLng = i + 1;
    _envseg = FP_SEG(env);
}
#pragma startup _setenv 8

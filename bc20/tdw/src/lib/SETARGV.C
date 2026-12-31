/* opts: -W -O -Z -B */
/* SETARGV.C: what happens before the program starts under Windows: finds the environment, makes _argc and _argv from the command line, and
   finds the program's path. It is the library's from before Borland C++ 2.0, which has it in three sources (../../../rtl/lib/win: SETENV.C,
   SETARGV.C, SETARGV0.C) and measures the command line itself. TPROFW.EXE of 3.0 still has this one */
#include <windows.h>
#include <dos.h>
#include <mem.h>
#include <stdlib.h>
#include <string.h>
#include <_winrtl.h>

#define PATH_LEN 80
#define PSP_LENGTH 0x80                 /* the length of the command line in the PSP */

char far *far pascal GetDOSEnvironment(void);

int _argc = 1;
char **_argv = NULL;
unsigned _envseg = 0;
unsigned _envLng = 0;
unsigned _envSize = 0;
char **_C0environ = NULL;
char *_argv0 = NULL;

/* finds the environment: where it is, its length, and the room that environ's pointers will take */
static void measureEnv(void)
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

/* First a copy of the command line is cut into arguments, each ended with a 0, and they are counted; then
   _argv and the strings go together into one block.
   bug: no malloc is checked, and a tab does not end an argument. */
static void _setargv(void)
{
    char far *cmdline;
    unsigned char far *length;  /* of the command line, in front of it in the PSP */
    char *cp;                   /* the character in the copy */
    char *copy;
    char *end;
    char *start;                /* of the argument; later where the next string goes */
    int quoted;
    int i;                      /* 1 at the end of the line; later the argument's number */
    int n;                      /* the argument's length */

    measureEnv();
    cmdline = MK_FP(_psp, _pszCmdline);
    length = MK_FP(_psp, PSP_LENGTH);
    copy = cp = malloc(*length + 1);
    movedata(FP_SEG(cmdline), FP_OFF(cmdline), FP_SEG((void far *) cp), (unsigned) cp, *length + 1);
    end = cp + *length;
    while (*cp == ' ')
        *cp++ = 0;
    quoted = i = 0;
    start = cp;
    while (!i) {
        n = 0;
        while (*cp) {
            switch (*cp) {
            case '"':
                if (!quoted) {
                    if (start == cp) {
                        quoted = 1;
                        *cp++ = 0;
                        start = cp;
                    } else {            /* it ends the argument before it */
                        *cp = 0;
                        quoted = 1;
                    }
                } else {
                    *cp = 0;
                    quoted = 0;
                }
                break;
            case ' ':
                if (!quoted)
                    *cp = 0;
                else {
                    n++;
                    cp++;
                }
                break;
            case '\r':
                *cp = 0;
                i = 1;
                break;
            default:
                cp++;
                n++;
            }
        }
        if (cp >= end)
            i = 1;
        if (!i) {
            cp++;
            if (!quoted)
                while (*cp == ' ')
                    *cp++ = 0;
            start = cp;
        }
        if (n)
            _argc++;
    }

    _argv = malloc((_argc + 1) * sizeof(char *) + *length + strlen(_argv0) + 2);
    start = (char *) (_argv + (_argc + 1));
    *_argv = start;
    strcpy(start, _argv0);
    start += strlen(start) + 1;
    cp = copy;
    for (i = 1; i < _argc; i++) {
        _argv[i] = start;
        while (*cp == 0)
            cp++;
        strcpy(start, cp);
        n = strlen(start) + 1;
        start += n;
        cp += n;
    }
    _argv[i] = NULL;
    free(_argv0);
    _argv0 = *_argv;
    free(copy);
}
#pragma startup _setargv 10

static void _setargv0(void)
{
    _argv0 = malloc(PATH_LEN + 1);
    if (_argv0 == NULL)
        _errorExitBox("Out of memory in _setargv0", 3);
    GetModuleFileName(_hInstance, _argv0, PATH_LEN);
}
#pragma startup _setargv0 9

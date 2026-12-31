/* opts: -WE -O -Z */
/* library: CWIN */
/* SETARGV.C: makes _argc and _argv from Windows' command line before the program starts */
#ifndef BC30
#include <dos.h>
#include <mem.h>
#include <stdlib.h>
#else
#include <stdlib.h>
#include <dos.h>
#endif
#include <string.h>
#include <_winrtl.h>

int _argc = 1;
char **_argv = NULL;

/* First a copy of the command line is cut into arguments, each ended with a 0, and they are counted; then
   _argv and the strings go together into one block.
   bug: no malloc is checked, and a tab does not end an argument. */
void _setargv(void)
{
    char far *cmdline;
    char *cp;                   /* the character in the copy */
    char *copy;
    char *end;
    char *start;                /* of the argument; later where the next string goes */
    int quoted;
    int i;                      /* 1 at the end of the line; later the argument's number */
    int n;                      /* the argument's length */
    int size;

    cmdline = MK_FP(_psp, _pszCmdline);
    size = _fstrlen(cmdline);
    copy = cp = malloc(size + 1);
    movedata(FP_SEG(cmdline), FP_OFF(cmdline), FP_SEG((void far *) cp), (unsigned) cp, size + 1);
    end = cp + size;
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

    _argv = malloc((_argc + 1) * sizeof(char *) + size + strlen(_argv0) + 2);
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

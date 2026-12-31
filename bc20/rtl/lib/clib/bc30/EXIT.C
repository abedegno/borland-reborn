/* opts: -O1 -k- */
/* EXIT.C: exit(), which leaves the program, and its hooks */
/* match: -k- leaves out the stack frame of functions that do not need one */
#include <stdlib.h>
#ifdef _Windows
static void dummy(void);                /* match: the order of the public names */
#endif
#include <stdio.h>
#include <_process.h>
#include <_io.h>

void _terminate(int status);		/* in the start-up code: leaves for DOS */
void _cleanup(void);			/* calls the functions of #pragma exit */
void _checknull(void);			/* the test for "Null pointer assignment" */
void _restorezero(void);		/* puts back the interrupt vectors the start-up code took */

/* stands in for the parts of the library a program does not use */
static void dummy(void)
{
}

/* buffers, streams and handles put their closing functions here when they are used */
void (*_exitbuf)(void) = dummy;
void (*_exitfopen)(void) = dummy;
void (*_exitopen)(void) = dummy;

/* the four ways to leave the program: with or without the functions of atexit and the closing of files (quick),
   ending the program or going back to the caller (stay) */
static void pascal near leave(int quick, int stay, int status)
{
    if (!quick) {
        while (_atexitcnt) (*_atexittbl[--_atexitcnt])();
        _cleanup();
        (*_exitbuf)();
    }
    _restorezero();
    _checknull();
    if (!stay) {
        if (!quick) {
            (*_exitfopen)();
            (*_exitopen)();
        }
        _terminate(status);
    }
}

void exit(int status)
{
    leave(0, 0, status);
}

void _exit(int status)
{
    leave(1, 0, status);
}

void _cexit(void)
{
    leave(0, 1, 0);
}

void _c_exit(void)
{
    leave(1, 1, 0);
}

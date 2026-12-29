/* opts: -mm */
/* EXIT.C: exit(), which leaves the program, and its hooks */
#include <stdlib.h>
#include <stdio.h>

typedef void (*exitfunc)(void);
extern int _atexitcnt;			/* ATEXIT.C */
extern exitfunc _atexittbl[];

/* stands in for the parts of the library a program does not use */
static void dummy(void)
{
}

/* buffers, streams and handles put their closing functions here when they are used */
void (*_exitbuf)(void) = dummy;
void (*_exitfopen)(void) = dummy;
void (*_exitopen)(void) = dummy;

/* calls the atexit functions, last one first, then the closing functions, and ends the program */
void exit(int status)
{
    while (_atexitcnt--) (*_atexittbl[_atexitcnt])();
    (*_exitbuf)();
    (*_exitfopen)();
    (*_exitopen)();
    _exit(status);
}

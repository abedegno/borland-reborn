/* opts: -O -Z -k- */
/* match: -k- leaves out the stack frame of functions that do not need one */
/* EXIT: leave the program */
#include <stdlib.h>
#include <stdio.h>
#include <_clib1.h>

extern int _atexitcnt;
extern atexit_t _atexittbl[];

/* stands in for the parts of the library a program does not use */
static void dummy(void)
{
}

/* buffers, streams and handles put their closing functions here when they are used */
void (*_exitbuf)(void) = dummy;
void (*_exitfopen)(void) = dummy;
void (*_exitopen)(void) = dummy;

/* calls the atexit functions, last one first, then cleans up and ends the program */
void exit(int status)
{
    while (_atexitcnt--) (*_atexittbl[_atexitcnt])();
    _exitclean(status);
}

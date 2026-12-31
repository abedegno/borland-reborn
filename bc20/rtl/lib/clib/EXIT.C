/* opts: -O -Z -k- */
/* windows: -WE -O -Z */
/* EXIT.C: exit(), which leaves the program, and its hooks */
/* match: -k- leaves out the stack frame of functions that do not need one */
#include <stdlib.h>
#include <stdio.h>
#include <_process.h>

void _restorezero(void);		/* puts back the interrupt vectors the start-up code took */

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

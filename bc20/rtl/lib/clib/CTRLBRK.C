/* opts: -O -Z -k- */
/* CTRLBRK.C: ctrlbrk(), a C function as the Ctrl-Break handler */
/* match: -k- leaves out the stack frame of functions that do not need one */
#include <dos.h>
#include <process.h>
#include <_intr.h>

static int (*handler)(void);

/* int 23h: calls the program's function and leaves the program if it gives 0 */
static void interrupt cbreak(void)
{
    if ((*handler)() == 0) _exit(0);
}

/* sets the function to call when Ctrl-Break is pressed */
void ctrlbrk(int (*func)(void))
{
    handler = func;
    setvect(0x23, VECTOR(cbreak));
}

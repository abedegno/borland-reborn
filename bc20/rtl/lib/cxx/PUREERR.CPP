/* opts: -O -Z -k- */
/* PUREERR: what the compiler puts in virtual tables for pure virtual functions. */
#include <stdio.h>
#include <stdlib.h>

/* for near member functions */
extern "C" void near _npure_error_(void)
{
    printf("Pure virtual function called\n");
    exit(1);
}

/* for far ones */
extern "C" void far _fpure_error_(void)
{
    printf("Pure virtual function called\n");
    exit(1);
}

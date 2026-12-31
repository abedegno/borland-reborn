/* opts: -O -Z -k- */
/* PUREERR: what the compiler puts in virtual tables for pure virtual functions. */
#include <stdio.h>
#include <stdlib.h>

#ifdef BC30
extern "C" void __ErrorMessage(const char *text);
#define MESSAGE	__ErrorMessage("Pure virtual function called")
#else
#define MESSAGE	printf("Pure virtual function called\n")
#endif

/* for near member functions */
extern "C" void near _npure_error_(void)
{
    MESSAGE;
    exit(1);
}

/* for far ones */
extern "C" void far _fpure_error_(void)
{
    MESSAGE;
    exit(1);
}

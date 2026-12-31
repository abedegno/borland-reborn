/* opts: -WE -O -Z */
/* library: CWIN */
/* versions: BC20 */
/* PUREERR: what the compiler puts in virtual tables for pure virtual functions. */
extern "C" {
#include <_winrtl.h>
}

/* for near member functions */
extern "C" void near _npure_error_(void)
{
    _errorExitBox("Pure virtual function called", 1);
}

/* for far ones */
extern "C" void far _fpure_error_(void)
{
    _errorExitBox("Pure virtual function called", 1);
}

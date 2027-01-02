/* opts: -O1 */
/* HARD.C: harderr(), hardresume() and hardretn(), the older names of _harderr() and so on */
#include <dos.h>

void __harderr(int (_cdecl *handler)());

void harderr(int (_cdecl *handler)())
{
    __harderr(handler);
}

void hardresume(int axret)
{
    _hardresume(axret);
}

void hardretn(int retn)
{
    _hardretn(retn);
}

/* opts: -O1 */
/* HARD.C: harderr(), hardresume() and hardretn(), the older names of _harderr() and so on */
#include <dos.h>

void near __harderr(int (*handler)());

void harderr(int (*handler)())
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

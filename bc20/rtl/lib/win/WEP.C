/* opts: -WE -O -Z */
/* library: CWIN */
/* WEP.C: __WEP(), which Windows calls when it unloads a DLL that has no WEP of its own */
#include <windows.h>

int far pascal __WEP(int nParameter)
{
    return 1;
}

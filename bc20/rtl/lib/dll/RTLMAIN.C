/* opts: -v -WDE -2 -O1 -U_BUILDRTLDLL -P */
/* library: BC30RTL */
/* RTLMAIN.C: LibMain(), which Windows calls when it loads the DLL. There is nothing to do. */
#include <windows.h>
extern "C" int FAR PASCAL LibMain(HANDLE hInst, WORD wData, WORD cbHeap, LPSTR cmd)
{
    return 1;
}

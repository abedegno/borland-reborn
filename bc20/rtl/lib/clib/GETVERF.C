/* opts: -B -Tm2 -O -Z -k- */
/* GETVERF.C: getverify() and setverify(), DOS's flag for checking what is written to disk */
#include <dos.h>
int getverify(void)
{
    asm mov ax, 5400h
    asm cwd
    asm int 21h
    asm cbw
    return _AX;
}
/* bug: DOS before 3.0 also wants DL = 0, which is not set. */
void setverify(int value)
{
    asm mov ah, 2Eh
    asm mov al, byte ptr value
    asm int 21h
}

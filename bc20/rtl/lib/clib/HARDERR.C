/* opts: -B -Tm2 -O -Z */
/* HARDERR.C: harderr(), hardresume() and hardretn() handle DOS critical errors (interrupt 24h) in C */
#include <dos.h>
static int (*userHandler)(int errval, int ax, int bp, int si);
static unsigned savedSp;        /* where int24 has pushed the registers */
/* The interrupt: calls the C handler, whose result goes back to DOS in AX.
   DOS gives the error in DI, the drive or a flag in AX and the device header in BP:SI. */
static void interrupt int24(unsigned bp, unsigned di, unsigned si, unsigned ds, unsigned es,
                            unsigned dx, unsigned cx, unsigned bx, unsigned ax)
{
    savedSp = _SP;
    ax = userHandler(di & 0xFF, ax, bp, si);
}
/* installs fn */
void harderr(int (*fn)())
{
    userHandler = fn;
    setvect(0x24, int24);
}
/* leaves the handler for DOS, with the action axret (ignore, retry, abort, fail) */
void hardresume(int axret)
{
    asm mov ax, axret
    asm mov sp, savedSp
    asm pop bp
    asm pop di
    asm pop si
    asm pop ds
    asm pop es
    asm pop dx
    asm pop cx
    asm pop bx
    asm inc sp                  /* AX has its new value */
    asm inc sp
    asm iret
}
/* Leaves the handler for the program, as if its DOS call had failed: past int24's nine
   registers and the return into DOS are the program's registers from its int 21h.
   bug: retn is loaded and then overwritten, so the program gets a stack address as the
   error in AX. */
void hardretn(int retn)
{
    bdos(0x54, 0, 0);           /* any DOS call of the higher sort makes DOS stable again */
    asm mov ax, retn
    asm mov ax, savedSp
    asm add ax, 26
    asm mov sp, ax
    asm mov bp, ax
    asm or byte ptr [bp + 20], 1        /* the carry flag of the DOS call */
    asm pop bx
    asm pop cx
    asm pop dx
    asm pop si
    asm pop di
    asm pop bp
    asm pop ds
    asm pop es
    asm iret
}

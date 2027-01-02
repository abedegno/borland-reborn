/* opts: -B -Tm2 -O1 */
/* HARDERR.C: _harderr(), _hardresume() and _hardretn() handle DOS critical errors (interrupt 24h) in C */
#include <dos.h>
#include <_intr.h>

void __harderr(int (_cdecl *handler)());

static unsigned savedSp;        /* where int24 has pushed the registers */
static int (_cdecl *nearHandler)(int errval, int ax, int bp, int si);  /* harderr()'s kind */
static void (far _cdecl *farHandler)(unsigned deverr, unsigned errval, unsigned far *devhdr);  /* _harderr()'s */
static int useFar;              /* which of the two is set */

/* The interrupt: calls the C handler. The result of harderr()'s kind goes back to DOS in AX.
   DOS gives the error in DI, the drive or a flag in AX and the device header in BP:SI. */
static void interrupt int24(unsigned bp, unsigned di, unsigned si, unsigned ds, unsigned es,
                            unsigned dx, unsigned cx, unsigned bx, volatile unsigned ax)
{
    savedSp = _SP;
    if (useFar) farHandler(ax, di, MK_FP(bp, si));
    else ax = nearHandler(di & 0xFF, ax, bp, si);
}

/* installs a handler for harderr() */
void __harderr(int (_cdecl *handler)())
{
    nearHandler = handler;
    useFar = 0;
    setvect(0x24, VECTOR(int24));
}

/* installs handler */
void _harderr(void (far _cdecl *handler)(unsigned deverr, unsigned errval, unsigned far *devhdr))
{
    farHandler = handler;
    useFar = 1;
    setvect(0x24, VECTOR(int24));
}

/* leaves the handler for DOS, with the action axret (ignore, retry, abort, fail) */
void _hardresume(int axret)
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
   registers and the return into DOS are the program's registers from its int 21h. The calls
   from 38h on show an error with the carry flag and retn in AX, the old calls for files with
   AL = 0FFh. */
void _hardretn(int retn)
{
    bdos(0x54, 0, 0);           /* any DOS call of the higher sort makes DOS stable again */
    asm mov si, retn
    asm mov ax, savedSp
    asm add ax, 24
    asm mov sp, ax
    asm mov bp, ax
    asm pop ax                  /* AH = the number of the call */
    if (_AH < 0x38) {
        if (_AH >= 0x0F && _AH <= 0x13 || _AH == 0x16 || _AH == 0x17 || _AH == 0x23 || _AH == 0x29) {
            asm mov al, 0FFh
            asm jmp short restore
        }
    }
    else {
        asm or byte ptr [bp + 22], 1    /* the carry flag of the DOS call */
        _AX = _SI;
    }
restore:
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

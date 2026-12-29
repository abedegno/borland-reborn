/* opts: -B -Tm2 -O -Z */
/* windows: -WE -B -Tm2 -O -Z */
/* INTDOS.C: intdos() and intdosx() make a DOS call with given registers */
#include <dos.h>
#include <_asm.h>
#include <_io.h>
#ifdef _Windows
void far pascal Dos3Call(void);
#define CALL_DOS asm call far ptr Dos3Call
#else
#define CALL_DOS asm int 21h
#endif
/* intdosx with the segment registers as they are */
int intdos(union REGS *inregs, union REGS *outregs)
{
    struct SREGS s;
    segread(&s);
    return intdosx(inregs, outregs, &s);
}
int intdosx(union REGS *inregs, union REGS *outregs, struct SREGS *segregs)
{
    asm push ds
    asm LDS_ si, segregs
    asm push word ptr [si + S_ES]
    asm push word ptr [si + S_DS]
    asm LDS_ si, inregs
    asm mov ax, [si + X_AX]
    asm mov bx, [si + X_BX]
    asm mov cx, [si + X_CX]
    asm mov dx, [si + X_DX]
    asm mov di, [si + X_DI]
    asm mov si, [si + X_SI]
    asm pop ds
    asm pop es
    asm push bp
    CALL_DOS;
    asm pop bp
    asm pushf
    asm pushf
    asm push si
    asm push ds
    asm push es
#if !LDATA
    asm mov ds, [bp - 6]        /* the DS pushed above, under SI and DI */
#endif
    asm LDS_ si, segregs
    asm pop word ptr [si + S_ES]
    asm pop word ptr [si + S_DS]
    asm LDS_ si, outregs
    asm pop word ptr [si + X_SI]
    asm pop word ptr [si + X_FLAGS]
    asm pop word ptr [si + X_CFLAG]
    asm and word ptr [si + X_CFLAG], 1
    asm mov [si + X_DI], di
    asm mov [si + X_DX], dx
    asm mov [si + X_CX], cx
    asm mov [si + X_BX], bx
    asm mov [si + X_AX], ax
    asm pop ds
    asm jz done
    asm push ax
    __IOerror(_AX);
    asm pop ax
done:
    return _AX;
}

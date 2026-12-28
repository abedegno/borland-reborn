/* opts: -B -Tm2 -O -Z */
/* INT86.C: int86() and int86x() make a software interrupt with given registers */
#include <dos.h>
#include <_asm.h>
#include <_io.h>
/* int86x with the segment registers as they are */
int int86(int intno, union REGS *inregs, union REGS *outregs)
{
    struct SREGS s;
    segread(&s);
    return int86x(intno, inregs, outregs, &s);
}
/* An int instruction has its number in it, so a small far routine is made on the stack:
       push bp / int intno / pop bp / retf
   and, as interrupts 25h and 26h leave the flags on the stack, for those
       push bp / int intno / pop word ptr ss:[code] / pop bp / retf   */
int int86x(int intno, union REGS *inregs, union REGS *outregs, struct SREGS *segregs)
{
    void far *routine;
    unsigned char code[10];
    asm push ds
    asm lea cx, code
    asm mov word ptr routine, cx
    asm mov word ptr routine + 2, ss
    asm mov byte ptr code, 55h          /* push bp */
    asm mov byte ptr code + 1, 0CDh     /* int */
    asm mov ax, intno
    asm mov byte ptr code + 2, al
    asm mov word ptr code + 3, 0CB5Dh   /* pop bp, retf */
    asm cmp al, 25h
    asm jb ready
    asm cmp al, 26h
    asm ja ready
    asm mov byte ptr code + 3, 36h      /* pop word ptr ss:[...] */
    asm mov word ptr code + 4, 068Fh
    asm mov word ptr code + 6, cx
    asm mov word ptr code + 8, 0CB5Dh
ready:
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
    asm call dword ptr routine
    asm pushf
    asm pushf
    asm push si
    asm push ds
    asm push es
#if !LDATA
    asm mov ds, word ptr code - 6       /* the DS pushed above, under DI and SI */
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
    __IOerror(_AX);             /* the carry flag means an error, as for DOS */
    asm pop ax
done:
    return _AX;
}

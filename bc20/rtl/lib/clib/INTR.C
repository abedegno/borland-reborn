/* opts: -B -Tm2 -O -Z */
/* windows: -WE -B -Tm2 -O -Z */
/* INTR.C: intr() makes a software interrupt with all registers, BP and the flags too, taken from
   and stored in *preg. */
#include <dos.h>
#include <_asm.h>
#ifdef _Windows
#ifdef BC30      /* match: declared before the functions of windows.h */
unsigned far pascal AllocDStoCSAlias(unsigned selector);
unsigned far pascal FreeSelector(unsigned selector);
#endif
#include <windows.h>
#ifndef BC30
WORD far pascal AllocDStoCSAlias(WORD selector);
WORD far pascal FreeSelector(WORD selector);
#endif
#endif
/* As in int86x, a far routine is made on the stack. It loads BP from the copy pushed for it:
       mov bp, [bp - 34] / int intno / retf 2
   and for interrupts 25h and 26h, which leave the flags on the stack,
       mov bp, [bp - 34] / int intno / pop word ptr ss:[code] / retf 2   */
void intr(int intno, struct REGPACK *preg)
{
    void far *routine;
    unsigned char code[14];
    asm push bp
    asm push ds
    asm pushf
#ifndef _Windows
    asm lea cx, code
    asm mov word ptr routine, cx
    asm mov word ptr routine + 2, ss
#endif
    asm mov word ptr code, 6E8Bh        /* mov bp, [bp - 34] */
    asm mov byte ptr code + 2, 0DEh
    asm mov byte ptr code + 3, 0CDh     /* int */
    asm mov ax, intno
    asm mov byte ptr code + 4, al
    asm cmp al, 25h
    asm jb other
    asm cmp al, 26h
    asm ja other
    asm mov byte ptr code + 5, 36h      /* pop word ptr ss:[...] */
    asm mov word ptr code + 6, 068Fh
    asm mov word ptr code + 8, cx       /* bug: under Windows CX is not set yet (only read) */
    asm mov byte ptr code + 10, 0CAh    /* retf 2 */
    asm mov word ptr code + 11, 2
    asm jmp short ready
    asm popFlags label near
    asm iret
other:
    asm mov byte ptr code + 5, 0CAh     /* retf 2 */
    asm mov word ptr code + 6, 2
ready:
#ifdef _Windows
    asm lea cx, code                    /* the stack is no code segment, so it needs an alias */
    asm mov word ptr routine, cx
    GlobalFix(_SS);
    *((unsigned *) &routine + 1) = AllocDStoCSAlias(_SS);
#endif
    asm LDS_ di, preg
    asm push ds
    asm push di
    asm mov ax, [di].r_ax
    asm mov bx, [di].r_bx
    asm mov cx, [di].r_cx
    asm mov dx, [di].r_dx
    asm push word ptr [di].r_bp
    asm mov si, [di].r_si
    asm mov es, [di].r_es
    asm lds di, dword ptr [di].r_di     /* r_ds follows it */
    asm call dword ptr routine
    asm push ds
    asm push di
    asm push bp
    asm pushf
    asm mov bp, sp
    asm lds di, [bp + 8]        /* preg, over the four words just pushed */
    asm mov [di].r_ax, ax
    asm mov [di].r_bx, bx
    asm mov [di].r_cx, cx
    asm mov [di].r_dx, dx
    asm mov [di].r_si, si
    asm mov [di].r_es, es
    asm pop word ptr [di].r_flags
    asm pop word ptr [di].r_bp
    asm pop word ptr [di].r_di
    asm pop word ptr [di].r_ds
    asm add sp, 4
    asm push cs                 /* the iret takes the flags pushed at the start */
    asm call popFlags
    asm pop ds
    asm pop bp
#ifdef _Windows
    FreeSelector(FP_SEG(routine));
    GlobalUnfix(_SS);
#endif
}

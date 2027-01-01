/* cc: TC201 */
/* opts: -mm -G -Z -p */
/* REXEC.C: _exec() of the library: loads and runs a program through function 4Bh of DOS. mode 0: runs it and returns its exit
   code. The name is copied into the program segment prefix, at 80h, and has to fit there. Returns -1 after an error */
#pragma inline
#include <dos.h>
extern int errno;
extern unsigned int LIBRARY_PSP;     /* C0.ASM: the program segment prefix */
static unsigned int SS_BEFORE, SP_BEFORE;      /* Turbo C puts them in an order that depends on the names */
extern char far * far pascal STRING_COPY(char far *,char far *);
/* Loads and runs path through DOS function 4Bh; returns the child's exit code (mode 0), 0, or -1 with errno set. */
int far pascal RTL_EXEC(char far *path,char mode,void far *parameters)
{
    /* Save SS:SP in DGROUP: DOS 2.x loses every register in function 4Bh. */
    asm mov ax,sp
    asm mov word ptr DGROUP:SP_BEFORE,ax
    asm mov ax,ss
    asm mov word ptr DGROUP:SS_BEFORE,ax
    STRING_COPY(MK_FP(LIBRARY_PSP,0x80),path);
    /* ES:BX = parameter block, DS:DX = PSP:80h (the path), AL = mode. */
    asm les bx,parameters
    asm mov ds,word ptr DGROUP:LIBRARY_PSP
    asm mov dx,80h
    asm mov ah,4Bh
    asm mov al,mode
    asm int 21h
    /* Back from the child: reload DS, then SS:SP with interrupts off, and
       rebuild BP.  The jae tests the carry flag from int 21h, which these
       moves leave alone. */
    asm mov dx,DGROUP
    asm mov ds,dx
    asm cli
    asm mov ss,word ptr DGROUP:SS_BEFORE
    asm mov sp,word ptr DGROUP:SP_BEFORE
    asm sti
    asm mov bp,sp
    asm jae loaded
    errno=_AX;      /* DOS error code */
    return -1;
loaded:
    /* After a load-and-run, DOS 4Dh returns the child's exit code in AL and
       how it ended in AH (1 = Ctrl-C, which RUN_PROGRAM checks). */
    if(mode==0) {
        asm mov ah,4Dh
        asm int 21h
        return _AX; /* the child's return code */
    }
    return 0;
}

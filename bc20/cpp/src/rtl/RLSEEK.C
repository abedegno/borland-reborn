/* target: RLSEEK */
/* compiler: TC201 */
/* opts: -mm -G -O -Z -p */
/* The same file as bcc's src/rtl/RLSEEK.C. */
/* Role: run-time library. Entry points: RTL_LSEEK. */
/* Overview: the C library's lseek: moves a file's read/write position
   with DOS function 42h.  whence is SEEK_SET (0), SEEK_CUR (1) or SEEK_END
   (2).  Used in CPP.EXE by the source input code (lexer/INPUT.C) and the
   driver (CONFIG, DRVLINK); BCC.EXE's precompiled-header code, another
   caller there, is not in CPP.EXE.  The ";" after the moved label is an
   empty statement that only carries the label. */
/* Borland run-time library lseek with pascal calling:
   DOS 42h; returns the new position, or -1L with errno set.  On success
   the function falls off its end with the position in DX:AX from DOS
   (documented fall-off-end).
   Written the way Borland wrote its DOS-call run-time functions (.CAS
   files): C with inline assembly for the DOS call, compiled by Turbo C 2.01. */
#pragma inline
extern int errno;

long far pascal RTL_LSEEK(int handle,long position,int whence)
{
    asm mov al,byte ptr whence
    asm mov cx,word ptr position+2
    asm mov dx,word ptr position
    asm mov bx,handle
    asm mov ah,42h
    asm int 21h
    asm jnc moved
    errno=_AX;      /* DOS error code */
    return -1L;
moved:
    ;
}

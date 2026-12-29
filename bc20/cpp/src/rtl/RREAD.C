/* target: RREAD */
/* compiler: TC201 */
/* opts: -mm -G -O -Z -p */
/* The same file as bcc's src/rtl/RREAD.C. */
/* Role: run-time library. Entry points: RTL_READ. */
/* Overview: the C library's _read: reads up to count bytes from a DOS
   handle with function 3Fh.  A return value of 0 means end of file.  Used
   in CPP.EXE by the source input code (lexer/INPUT.C), the configuration
   file reader (CONFIG) and the driver (DRVLINK). */
/* Borland run-time library _read with pascal calling:
   DOS 3Fh; returns the byte count, or -1 with errno set.
   Written the way Borland wrote its DOS-call run-time functions (.CAS
   files): C with inline assembly for the DOS call, compiled by Turbo C 2.01. */
#pragma inline
extern int errno;

int far pascal RTL_READ(int handle,void far *buffer,unsigned count)
{
    asm mov cx,count
    asm mov bx,handle
    asm mov ah,3Fh
    asm push ds
    asm lds dx,buffer
    asm int 21h
    asm pop ds
    asm jc failed
    return _AX;     /* the count DOS returned */
failed:
    errno=_AX;      /* DOS error code */
    return -1;
}

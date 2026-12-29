/* target: RWRITE */
/* compiler: TC201 */
/* opts: -mm -G -O -Z -p */
/* The same file as bcc's src/rtl/RWRITE.C. */
/* Role: run-time library. Entry points: RTL_WRITE. */
/* Overview: the C library's _write: writes count bytes to a DOS handle
   with function 40h.  A count smaller than asked for means the disk is
   full; the output file code (RFILEIO.C) treats that as an error.  Also
   used by WRITE_STDOUT_STRING, which CPP.EXE has in driver/CPPMAIN.C
   (BCC.EXE has it in RPUTS.C, and its precompiled-header writer also
   calls RTL_WRITE). */
/* Borland run-time library _write with pascal calling:
   DOS 40h; returns the byte count, or -1 with errno set.
   Written the way Borland wrote its DOS-call run-time functions (.CAS
   files): C with inline assembly for the DOS call, compiled by Turbo C 2.01. */
#pragma inline
extern int errno;

int far pascal RTL_WRITE(int handle,void far *buffer,unsigned count)
{
    asm mov cx,count
    asm mov bx,handle
    asm mov ah,40h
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

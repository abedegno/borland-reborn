/* opts: -B -Tm2 -O -Z */
/* FSTAT.C: fstat() fills a stat structure for an open file */
#include <sys\stat.h>
#include <io.h>
#ifdef BC30
int pascal near __IOerror(int dosErr);  /* match: declared before what _time.h has, and _openfd after it */
#endif
#include <_time.h>
#include <_io.h>
#include <fcntl.h>
#include <_asm.h>
#include <_rtldll.h>
int fstat(int handle, struct stat *statbuf)
{
    _QRTLDataAccess
    asm mov bx, handle
    asm mov ax, 4400h
    asm int 21h
#ifdef BC30
    asm jnc found
    goto failed;
found:
#else
    asm jc failed
#endif
    asm sub si, si              /* SI = st_mode */
    asm or dl, dl
    asm js device
    asm or si, S_IFREG or S_IREAD
    asm and dx, 3Fh
    asm mov di, dx              /* DI = drive number */
#ifdef BC30
    if (_QRTLInstanceData(_openfd)[handle] & _O_WRITABLE)
        asm or si, S_IWRITE
    _BX = handle;
#endif
    filelength(_BX);            /* leaves the handle in BX */
    asm or dx, dx
#ifdef BC30
    asm jl noLength
#else
    asm jl failed               /* bug: errno is set already, and is now set to 1 for AX = -1 */
#endif
    asm push dx
    asm push ax
    asm mov ax, 5700h
    asm int 21h
    asm jc noTime
    __DOStimeToU(_DX, _CX);     /* DX:CX = the time */
    asm xchg ax, cx
    asm jmp short store
device:
    asm or si, S_IFCHR or S_IREAD or S_IWRITE
    asm mov di, bx              /* DI = handle */
    asm sub ax, ax
    asm push ax                 /* no length */
    asm push ax
noTime:
    asm sub cx, cx
    asm mov dx, cx
store:
    asm xchg ax, di
#ifdef TC101
    asm les di, dword ptr statbuf       /* bug: a near pointer in the small models; ES is set below */
#else
    asm LES_ di, statbuf
#endif
#if !LDATA
    asm push ds
    asm pop es
#endif
    asm cld
    asm stosw                   /* st_dev */
    asm xchg ax, bx
    asm sub ax, ax
    asm stosw                   /* st_ino */
    asm xchg ax, si
    asm stosw                   /* st_mode */
    asm mov ax, 1
    asm stosw                   /* st_nlink */
    asm xchg ax, si
    asm stosw                   /* st_uid */
    asm stosw                   /* st_gid */
    asm xchg ax, bx
    asm stosw                   /* st_rdev */
    asm pop ax
    asm stosw                   /* st_size */
    asm pop ax
    asm stosw
    asm xchg ax, cx
    asm stosw                   /* st_atime */
    asm xchg ax, dx
    asm stosw
    asm xchg ax, dx
    asm stosw                   /* st_mtime */
    asm xchg ax, dx
    asm stosw
    asm xchg ax, dx
    asm stosw                   /* st_ctime */
    asm xchg ax, dx
    asm stosw
    return 0;
#ifdef BC30
noLength:
    return -1;                  /* errno is set already */
#endif
failed:
    return __IOerror(_AX);
}

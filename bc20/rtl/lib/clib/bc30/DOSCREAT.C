/* opts: -B -Tm2 -O1 */
/* DOSCREAT.C: _dos_creat() and _dos_creatnew() */
#include <dos.h>
#include <_asm.h>
#include <_io.h>

/* makes a file with DOS's function and stores its handle in *handle; 0, or DOS's error */
static unsigned pascal near Create(const char *path, unsigned attrib, int *handle, char function)
{
    PUSH_DS
    asm mov ah, function
    asm mov cx, attrib
    asm LDS_ dx, path
    asm int 21h
    POP_DS
    asm jc failed
    *handle = _AX;
    return 0;
failed:
    return __DOSerror(_AX);
}

unsigned _dos_creat(const char *path, unsigned attrib, int *handle)     /* empties a file that is there */
{
    return Create(path, attrib, handle, 0x3C);
}

unsigned _dos_creatnew(const char *path, unsigned attrib, int *handle)  /* fails when the file is there */
{
    return Create(path, attrib, handle, 0x5B);
}

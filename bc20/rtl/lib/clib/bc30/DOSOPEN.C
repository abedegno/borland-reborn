/* opts: -B -Tm2 -O1 */
/* DOSOPEN.C: _dos_open() */
#include <dos.h>
#include <fcntl.h>
#include <_asm.h>
#include <_io.h>

/* opens a file by DOS; oflag has O_RDONLY, O_WRONLY or O_RDWR and the bits for sharing. Stores the handle in
   *handle; 0, or DOS's error */
unsigned _dos_open(const char *path, unsigned oflag, int *handle)
{
    asm mov cl, byte ptr oflag
    asm mov al, 1
    asm test cl, O_WRONLY
    asm jnz mode
    asm mov al, 2
    asm test cl, O_RDWR
    asm jnz mode
    asm mov al, 0
mode:
    asm and cl, 0F0h
    asm or al, cl
    asm mov ah, 3Dh
    PUSH_DS
    asm LDS_ dx, path
    asm int 21h
    POP_DS
    asm jc failed
    asm LES_ bx, handle
    asm mov ES_ [bx], ax
    return 0;
failed:
    return __DOSerror(_AX);
}

/* opts: -B -Tm2 -O1 */
/* GETDCWD.C: _getdcwd() */
#include <direct.h>
#include <stdlib.h>
#include <errno.h>
#include <string.h>
#include <_asm.h>

/* the current directory of a drive (0 = the current one, 1 = A) with the drive in front, in buffer, or in a block from
   malloc() if that is NULL. NULL if it does not fit in length bytes, with errno set, or if there is no such drive. */
char *_getdcwd(int drive, char *buffer, int length)
{
    int number;
    char text[3 + 67];

    if ((number = drive) == 0) {
        _AH = 0x19;
        asm int 21h
        _AH = 0;
        number = _AX + 1;
    }
    text[0] = number + '@';
    text[1] = ':';
    text[2] = '\\';
    PUSH_DS
#if LDATA
    asm mov ax, ss
    asm mov ds, ax
#endif
    asm lea si, text + 3
    asm mov ah, 47h
    asm mov dl, byte ptr number
    asm int 21h
    POP_DS
    asm jnc found
    return NULL;
found:
    if (strlen(text) >= length) {
        errno = ERANGE;
        return NULL;
    }
    if (buffer == NULL && (buffer = malloc(length)) == NULL) {
        errno = ENOMEM;
        return NULL;
    }
    strcpy(buffer, text);
    return buffer;
}

/* opts: -O1 -X */
/* comments30: dosdfree.c 1991-11-07 10:46:10 */
/* DOSDFREE.C: _dos_getdiskfree() */
#include <dos.h>
#include <errno.h>

/* stores the free space of a drive (0 = the current one, 1 = A) in *table; 0, or EINVAL if there is no such drive */
unsigned _dos_getdiskfree(unsigned drive, struct diskfree_t *table)
{
    unsigned free;

    _DL = drive;
    _AH = 0x36;
    geninterrupt(0x21);
    if (_AX == 0xFFFF)
        return errno = EINVAL;
    free = _BX;
    table->total_clusters = _DX;
    table->sectors_per_cluster = _AX;
    table->bytes_per_sector = _CX;
    table->avail_clusters = free;
    return 0;
}

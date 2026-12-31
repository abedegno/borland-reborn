/* opts: -O1 */
/* GETDISK.C: getdisk() and setdisk(), the current drive */
#include <dir.h>
#include <dos.h>

int getdisk(void)		/* the current drive, 0 = A */
{
    unsigned drive;

    _dos_getdrive(&drive);
    return drive - 1;
}

int setdisk(int drive)		/* makes drive (0 = A) current; gives the number of drives */
{
    unsigned drives;

    _dos_setdrive(drive + 1, &drives);
    return drives;
}

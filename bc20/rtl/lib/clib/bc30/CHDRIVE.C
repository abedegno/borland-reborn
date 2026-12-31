/* opts: -O1 */
/* CHDRIVE.C: _chdrive() and _getdrive(), the current drive, 1 = A */
#include <dos.h>
#include <direct.h>

int _chdrive(int drive)		/* makes drive current: 0, or -1 */
{
    unsigned now;

    _dos_setdrive(drive, &now);
    _dos_getdrive(&now);
    return now == drive ? 0 : -1;
}

int _getdrive(void)
{
    unsigned drive;

    _dos_getdrive(&drive);
    return drive;
}

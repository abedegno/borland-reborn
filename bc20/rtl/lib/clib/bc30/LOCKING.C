/* opts: -O1 */
/* LOCKING.C: locking() */
unsigned _dos_lock(int handle, unsigned long offset, unsigned long length);
unsigned _dos_seek(int handle, unsigned long distance, int fromwhere, unsigned long *position);
unsigned _dos_unlock(int handle, unsigned long offset, unsigned long length);
#include <errno.h>
#include <dos.h>
#include <io.h>
#include <sys\locking.h>

#define TRIES	10

/* waits a second */
static void near Wait(void)
{
    struct dostime_t start, now;
    unsigned char next;

    _dos_gettime(&start);
    if (start.second == 59) next = 0;
    else next = start.second + 1;
    do
        _dos_gettime(&now);
    while (now.second == start.second);
    while (now.second == next && now.hsecond < start.hsecond)
        _dos_gettime(&now);
}

/* locks or unlocks length bytes of an open file from the position on; 0, or -1 with errno set. LK_LOCK and LK_RLCK try
   ten times, a second apart. */
int locking(int handle, int cmd, long length)
{
    unsigned long position;
    int tries;

    if (_dos_seek(handle, 0, SEEK_CUR, &position) == 0) {
        switch (cmd) {
        case LK_LOCK:
        case LK_RLCK:
            for (tries = 1; tries <= TRIES; tries++) {
                if (_dos_lock(handle, position, length) == 0) return 0;
                if (errno != EACCES) return -1;
                Wait();
            }
            errno = EDEADLOCK;
            break;
        case LK_NBLCK:
        case LK_NBRLCK:
            return _dos_lock(handle, position, length) == 0 ? 0 : -1;
        case LK_UNLCK:
            return _dos_unlock(handle, position, length) == 0 ? 0 : -1;
        default:
            errno = EINVAL;
        }
    }
    return -1;
}

/* opts: -mm */
/* FILES2.C: _openfd, the flags of each file handle */
#include <io.h>
#include <fcntl.h>
#include <stdio.h>

/* the five standard handles are open; -1 is a handle not in use */
unsigned _openfd[SYS_OPEN] = {
    O_DEVICE | O_RDONLY,                    /* stdin */
    O_DEVICE | O_WRONLY,                    /* stdout */
    O_DEVICE | O_WRONLY,                    /* stderr */
    O_DEVICE | O_BINARY | O_RDWR,           /* stdaux */
    O_DEVICE | O_BINARY | O_WRONLY,         /* stdprn */
    -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
};

/* opts: -O -Z */
/* FILES.C: _streams, the table of streams */
#ifndef _RTLDLL                         /* the DLL has it: this module is empty in its library */
#include <stdio.h>

#define STREAM(i, fd, flags) { 0, flags, fd, 0, 0, NULL, NULL, 0, (short)&_streams[i] }
#define FREE(i) STREAM(i, -1, 0)

/* the five standard streams are open; the token of each entry is its own address */
FILE _streams[FOPEN_MAX] = {
    STREAM(0, 0, _F_TERM | _F_LBUF | _F_READ),      /* stdin */
    STREAM(1, 1, _F_TERM | _F_LBUF | _F_WRIT),      /* stdout */
    STREAM(2, 2, _F_TERM | _F_WRIT),                /* stderr */
    STREAM(3, 3, _F_TERM | _F_BIN | _F_RDWR),       /* stdaux */
    STREAM(4, 4, _F_TERM | _F_BIN | _F_WRIT),       /* stdprn */
#ifndef BC30                                        /* 3.0's start-up code (SETUPIO) marks the others as free */
    FREE(5), FREE(6), FREE(7), FREE(8), FREE(9),
    FREE(10), FREE(11), FREE(12), FREE(13), FREE(14),
    FREE(15), FREE(16), FREE(17), FREE(18), FREE(19)
#endif
};
#endif

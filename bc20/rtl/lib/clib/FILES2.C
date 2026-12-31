/* opts: -O -Z */
/* FILES2.C: _openfd, the flags of each file handle */
#include <io.h>
#include <fcntl.h>

/* the five standard handles are open; -1 is a handle not in use (0 in 3.0) */
#ifdef BC30
#define STDTEXT O_TEXT                      /* 2.0 has no mark for text */
unsigned _nfile = HANDLE_MAX;               /* how many handles there are */
unsigned _openfd[HANDLE_MAX] = {
#else
#define STDTEXT 0
unsigned _openfd[HANDLE_MAX] = {
#endif
    O_DEVICE | STDTEXT | O_RDONLY,                  /* stdin */
    O_DEVICE | STDTEXT | O_WRONLY,                  /* stdout */
    O_DEVICE | STDTEXT | O_WRONLY,                  /* stderr */
    O_DEVICE | O_BINARY | O_RDWR,           /* stdaux */
    O_DEVICE | O_BINARY | O_WRONLY,         /* stdprn */
#ifndef BC30
    -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1, -1
#endif
};

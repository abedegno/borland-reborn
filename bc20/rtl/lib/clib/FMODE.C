/* opts: -O -Z */
/* FMODE.C: _fmode and _notUmask, how files are opened unless the program says otherwise */
#include <fcntl.h>
#include <_io.h>

int _fmode = O_TEXT;
unsigned _notUmask = 0xFFFF;        /* the permissions umask leaves on, all at first */

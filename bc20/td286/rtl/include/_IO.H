/* _IO.H: what the library's modules share. In TD286.EXE's library each module has a code segment of its own, so all these
   functions are far; in the later libraries they are near */
#ifndef ___IO_H
#define ___IO_H

#include <stdio.h>
#include <stdarg.h>

/* sets errno from a DOS error, or from an errno value with its sign changed, and gives -1 */
int pascal __IOerror(int dosErr);
#define DOS_EINVFNC 0x01	/* DOS's errors: invalid function */
#define DOS_EBADF   0x06	/* invalid handle */
#define DOS_EEXIST  0x50	/* the file exists */
#define DOS_EINVAL  0x57	/* invalid parameter */

#define CTRL_Z 0x1A		/* ends a text file */
extern unsigned _notUmask;	/* the permissions umask leaves on: the complement of its mask */
void _xclose(void);		/* closes the handles from 2 up; _exitopen is set to it */
void _xfclose(void);		/* closes every stream; _exitfopen is set to it */
void _xfflush(void);		/* flushes the first four streams; _exitbuf is set to it */

/* printf: the core, and the functions it writes with. A putnfunc writes n characters of s to dest. What it gives is not looked at:
   __fputn() gives how many characters it did not write, sprintf()'s always 0 */
typedef unsigned pascal (*putnfunc)(const void *s, unsigned n, void *dest);
int pascal __vprinter(putnfunc putn, void *dest, const char *format, void *args);
unsigned pascal __fputn(const void *s, unsigned n, FILE *fp);
/* number to text: digits after 9 start with the letter hexStart */
char *pascal __longtoa(long value, char *str, int radix, char isSigned, char hexStart);

#endif

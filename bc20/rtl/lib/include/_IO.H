/* _IO.H: errors, files, streams, and the cores of the printf and scanf families
   match: Borland C++ 3.0 lists a module's external names backwards, the one declared last first. So the
   order of the declarations in these headers, and of the #include lines in the sources, is Borland's
   wherever a module of 3.0's library shows it. The older compilers sort the names. */
#ifndef ___IO_H
#define ___IO_H

#include <stdio.h>
#include <stdarg.h>

#ifdef __cplusplus
extern "C" {
#endif

/* Errors. __IOerror sets errno from a DOS error, or from an errno value with its sign changed,
   and gives -1. */
int pascal near __IOerror(int dosErr);
int pascal near __DOSerror(int dosErr);          /* the same, but gives dosErr back, for _dos_open() and so on */

#define DOS_EINVFNC 0x01        /* DOS's errors: invalid function */
#define DOS_EBADF   0x06        /* invalid handle */
#define DOS_EEXIST  0x50        /* the file exists */
#define DOS_EINVAL  0x57        /* invalid parameter */

/* Files */
#define CTRL_Z 0x1A                     /* ends a text file */

#ifdef BC30
int __write(int fd, const void *buf, unsigned len);     /* write() for the library itself: write is not a name of ANSI C */
extern unsigned _cdecl _openfd[];       /* the O_ flags of each handle. 2.0 has it in io.h, and no _nfile */
#endif
void pascal near __trimCtlZ(int handle);        /* cuts a Ctrl-Z off the end of a file */
void pascal near __appendCtlZ(int handle);      /* adds one when there is none */

/* Streams */
int near _Nfgetc(FILE *fp);             /* fgetc and ungetc, called near in every model */
int near _Nungetc(int c, FILE *fp);

#ifdef BC30
/* sets up the table entry fp: opens path, with the O_ bits of sharing, unless the entry has a handle. NULL on an error */
FILE *pascal near __openfp(FILE *fp, const char *path, const char *type, int sharing);
FILE *pascal near __getfp(void);               /* a free entry of _streams, or NULL */
#endif

#ifdef BC30
char *pascal near __mkname(char *name, char *prefix, unsigned number);  /* makes the temporary file name with that number */
char *pascal near __tmpnam(char *name, int *number);    /* a name that no file has; number is the last one's and changes */
#else
char *pascal near __mkname(char *name, unsigned number);        /* makes the temporary file name with that number */
#endif

#if !defined(BC30) || !defined(TMPFILE)
extern int _tmpnum;                     /* the number in tmpnam's last name */
#endif

/* printf: the core, and the functions it writes with. A putnfunc writes n characters of s to
   dest and gives 0 on an error. */
typedef unsigned pascal (near *putnfunc)(const void *s, unsigned n, void *dest);
int pascal near __vprinter(putnfunc putn, void *dest, const char *format, void _ss *args);
unsigned pascal near __fputn(const void *s, unsigned n, FILE *fp);      /* writes n bytes: n, or 0 on an error */

/* number to text, for __vprinter: digits after 9 start with the letter hexStart */
char *pascal near __longtoa(long value, char *str, int radix, char isSigned, char hexStart);
/* the same for a double (type 6) or a long double (type 8) in the format e, f or g */
void pascal near __realcvt(void *value, int digits, char *str, char format, char keep_zeros, int type);

/* scanf: the core, and the functions it reads with. A getfunc gives the next character of src,
   or EOF; an ungetfunc puts one back. */
typedef int (near *getfunc)(void *src);
typedef void (near *ungetfunc)(int c, void *src);
int near _scanner(getfunc get, ungetfunc unget, void *src, const char *format, va_list args);

/* Text to number, for _scanner: at most width characters. They add the number of characters used
   to *count; *status: 1, 0 no number, -1 the end of the input, 2 too large. _scantod's number
   stays in the coprocessor or emulator, until _scanrslt stores it, as a float (type 0), a double
   (4) or a long double (8), or _scanpop throws it away.
   match: _scantod comes first, for SCANNER's list of externals follows this order. */
void near _scantod(getfunc get, ungetfunc unget, void *src, int width, int *count, int *status);
long near _scantol(getfunc get, ungetfunc unget, void *src, int radix, int width, int *count, int *status);
#ifdef BC30
void near _scanpop(void);
void near _scanrslt(void *result, int type);
#else
void near _scanrslt(void *result, int type);
void near _scanpop(void);
#endif

#ifdef __cplusplus
}
#endif

#endif

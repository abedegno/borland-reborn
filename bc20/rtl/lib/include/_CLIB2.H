/* _CLIB2.H: the library's internal functions and variables that Borland's headers
 * leave out, for the second half of the plain C library (KEEP to XFFLUSH). */
#ifndef __CLIB2_H
#define __CLIB2_H

#include <stdio.h>
#include <stdarg.h>

#define NFILES	20		/* entries in _streams[] and in _openfd[] */

/* Errors, start and end of the program */
int	pascal near __IOerror(int doserr);	/* sets errno from a DOS error (or, negative, an errno): -1 */
void	cdecl _restorezero(void);		/* puts back the interrupt vectors the startup code took */
extern	void (*cdecl _exitbuf)(void);		/* flushes the streams at exit, once one has a buffer */
void	cdecl _xfflush(void);			/* what _exitbuf is then set to */

/* Starting programs */
typedef int cdecl (near *loader)(char *path, char *cmd, char *env);
int	near cdecl _spawn(char *path, char *cmd, char *env);	/* runs a program as a child */
int	near cdecl _exec(char *path, char *cmd, char *env);	/* runs a program in place of this one */
int	near cdecl _LoadProg(loader load, char *path, char **argv, char **envp, int search);
char	*pascal near __searchpath(char *path, int flags);	/* the full path of a program, or NULL */
char	*pascal near __DOScmd(char **argv);	/* makes a DOS command tail, malloc'ed */
char	*pascal near __DOSenv(char **envp, char *path, void **block);	/* makes a DOS environment; *block gets what to free */

/* Formatted input and output */
typedef unsigned pascal (near *putnfunc)(const void *s, unsigned n, void *dest);
unsigned pascal near __fputn(const void *s, unsigned n, FILE *fp);	/* writes n bytes to a stream: n, or 0 on an error */
int	pascal near __vprinter(putnfunc putn, void *dest, const char *fmt, void _ss *args);
typedef int cdecl (near *getfunc)(void *src);
typedef void cdecl (near *ungetfunc)(int c, void *src);
int	near cdecl _Nfgetc(FILE *fp);		/* fgetc(), called near */
void	near cdecl _Nungetc(int c, FILE *fp);	/* ungetc(), called near */
int	near cdecl _scanner(getfunc get, ungetfunc unget, void *src, const char *fmt, va_list args);
long	near cdecl _scantol(getfunc get, ungetfunc unget, void *src, int radix, int width, int *count, int *status);

/* Files */
extern	unsigned cdecl _notUmask;		/* the complement of umask()'s mask */
extern	int cdecl _tmpnum;			/* the number in the last tmpnam() name */
char	*pascal near __mkname(char *s, unsigned num);	/* makes the temporary file name number num */

/* Time */
int	pascal near __isDST(unsigned hour, unsigned yday, unsigned month, unsigned year);	/* is daylight saving time in force? */

/* The text screen */
typedef struct {
	unsigned char windowx1, windowy1;	/* the window's corners, from 0 */
	unsigned char windowx2, windowy2;
	unsigned char attribute;		/* the current text attribute */
	unsigned char normattr;			/* the attribute at the start */
	unsigned char currmode;			/* the BIOS video mode */
	unsigned char screenheight, screenwidth;
	unsigned char graphicsmode;		/* set in a graphics mode */
	unsigned char snow;			/* set for a CGA, whose memory shows snow */
	void far *displayptr;			/* the screen's memory */
} VIDEOREC;
extern	VIDEOREC cdecl _video;

void	near cdecl _VideoInt(void);		/* int 10h, its registers in ours */
unsigned near cdecl _wherexy(void);		/* the cursor's row (high byte) and column, from 0 */
void	near cdecl _crtinit(char mode);		/* sets the video mode and fills in _video */
int	pascal near __cputn(const void *s, unsigned n, void *unused);	/* writes n characters to the window */
int	pascal near __validatexy(int left, int top, int right, int bottom);	/* is the box on the screen? */
void far *pascal near __vptr(int x, int y);	/* the address of a cell of the screen, from 1 */
void	pascal near __screenio(void far *dst, void far *src, int n);	/* copies n cells to, from or on the screen */
void	pascal near __vram(void far *dst, void far *src, int n);	/* the same for text memory, without snow */
void	pascal near __scroll(unsigned char func, unsigned char left, unsigned char top, unsigned char right, unsigned char bottom, unsigned char lines);

#endif

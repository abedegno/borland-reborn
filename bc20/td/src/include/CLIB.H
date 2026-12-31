/* CLIB.H: the functions of the run-time library, as the debugger declares them. What IO.H, DOS.H, DIR.H, ALLOC.H and PROCESS.H
   have is not here: a file that needs it reads those */
#ifndef CLIB_H
#define CLIB_H

void *memcpy(void *to, void *from, unsigned n);
void *memset(void *to, int c, unsigned n);
void movmem(void *from, void *to, unsigned n);
unsigned strlen(char *s);
char *strcpy(char *to, char *from);
void setmem(void *to, unsigned n, char c);
long atol(char *s);
char *strcat(char *to, char *from);
int strcmp(char *a, char *b);
int sprintf(char *to, char *format, ...);
char *strchr(char *s, int c);
char *strrchr(char *s, int c);
int stricmp(char *a, char *b);
char *strncat(char *to, char *from, unsigned n);
char *strncpy(char *to, char *from, unsigned n);
#if defined(BC30) && !defined(TD286)		/* SERIAL.C of TD286.EXE does without it: see there */
void far *_fmemcpy(void far *to, void far *from, unsigned n);
#endif
int memcmp(void *a, void *b, unsigned n);
int vsprintf(char *to, char *format, void *arguments);
char *strtok(char *s, char *between);
int strncmp(char *a, char *b, unsigned n);
int printf(char *format, ...);
int puts(char *s);
char *getenv(char *name);
void *memmove(void *to, void *from, unsigned n);
void _exit(int code);
int abs(int n);
int cdecl __abs__(int x);		/* the same, as code in its place: LISTPANE.C and VIEWFILE.C make abs a macro for it */
void far *farmalloc(unsigned long n);
void farfree(void far *block);
long lseek(int file, long position, int from);
#define SEEK_SET	0
#define SEEK_CUR	1
#define SEEK_END	2

#endif

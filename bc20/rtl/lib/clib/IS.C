/* opts: -B -Tm2 -O -Z -k- */
/* IS.C: the functions behind the macros of ctype.h and stdio.h, for programs that take their
   address or undefine the macros. A name in brackets is not taken for the macro. */
#include <ctype.h>
#include <stdio.h>
int (isalnum)(int c)  { return isalnum(c); }
int (isascii)(int c)  { return isascii(c); }
int (isalpha)(int c)  { return isalpha(c); }
int (iscntrl)(int c)  { return iscntrl(c); }
int (isdigit)(int c)  { return isdigit(c); }
int (isgraph)(int c)  { return isgraph(c); }
int (islower)(int c)  { return islower(c); }
int (isprint)(int c)  { return isprint(c); }
int (ispunct)(int c)  { return ispunct(c); }
int (isspace)(int c)  { return isspace(c); }
int (isupper)(int c)  { return isupper(c); }
int (isxdigit)(int c) { return isxdigit(c); }
#ifdef TC101
int (remove)(const char *path) { return remove(path); }     /* a macro for unlink here */
#endif
int (getc)(FILE *fp)  { return getc(fp); }
#if !defined(BC30) || !defined(_Windows)
int (getchar)(void)   { return getchar(); }
#endif
int (putc)(const int c, FILE *fp) { return putc(c, fp); }
int (putchar)(const int c) { return putchar(c); }
int (feof)(FILE *fp)  { return feof(fp); }
int (ferror)(FILE *fp) { return ferror(fp); }

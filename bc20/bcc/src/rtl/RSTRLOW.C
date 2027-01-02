/* target: CODE_1_RSTRLOW */
/* in 3.0: 74 at 1BC1 */
/* cc in 3.0: BC20 */
/* opts in 3.0: -mm -p -K -O -Z */
/* opts: -mm -G -O -Z -p */
/* Role: run-time library. Entry points: RTL_STRUPR. Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: RTL_STRUPR is the C library's strupr: changes a far string to
   upper case in place, one character at a time through RTL_TOUPPER.  A
   NULL pointer is ignored.  Unlike the library version it returns
   nothing.  The module name RSTRLOW suggests strlwr but the code is
   strupr.  Callers: ADD_TRAILING_BACKSLASH (RADDSL.C), SEGNAMES and the
   preprocessor. */
extern unsigned int far pascal RTL_TOUPPER(int);
void far pascal RTL_STRUPR(char far *text)   /* strupr: changes a far string to upper case in place. */
{
#ifdef BC30
    if (text)
#elif !defined(IDE)
    if (!text) return;
#endif
    while (*text) {
        *text=RTL_TOUPPER(*text);
        ++text;
    }
}
#ifdef IDE
extern unsigned int far pascal TOLOWER(int);
void far pascal RTL_STRLWR(char far *text)   /* strlwr: only in the IDE. */
{
#ifdef BC30
    if (text)
#endif
    while (*text) {
        *text=TOLOWER(*text);
        ++text;
    }
}
#endif

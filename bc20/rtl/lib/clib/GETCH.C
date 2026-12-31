/* opts: -B -Tm2 -O -Z -k- */
/* GETCH.C: getch(), getche() and ungetch() read the keyboard through DOS */
#include <conio.h>
#include <_asm.h>
#ifdef BC30
extern unsigned char _cFlag, _cChar;    /* KBHIT has them: */
#define waiting _cFlag
#define ungotten _cChar
#else
static unsigned char waiting = 0;       /* ungetch has put a character back */
static unsigned char ungotten = 0;      /* this one */
#endif
/* reads a key without showing it */
int getch(void)
{
    if (waiting) {
        waiting = 0;
        return ungotten;
    }
    asm mov ax, 700h
    asm int 21h
    return _AL;
}
NEAR_ENTRY(__Ngetche)
/* reads a key and shows it, unless it comes from ungetch */
int getche(void)
{
    register int c;
    if (waiting)
        c = getch();
    else
        putch(c = getch());
    return c;
}
NEAR_ENTRY(__Nungetch)
/* puts one character back for the next getch; EOF (-1) if there is one already */
int ungetch(int c)
{
    if (waiting)
        return -1;
    waiting = 1;
    _AX = c;
    ungotten = _AL;
    return _AX;
}

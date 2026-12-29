/* target: STUBS */
/* opts: -mc -O -Z */
/* STUBS.C: three empty functions, linked straight after the startup code.
 *
 * TLIB.EXE has three bytes, three RETs, between C0's code and the first of TLIB's own.
 * Such stubs keep the library's argv and environment set-up out of a program that reads
 * its command line itself, as TLIB does. In the TLIB.EXE of Turbo C++ 1.01, the startup
 * code calls the second and the third: they are _setargv and _setenvp, in this order.
 * Nothing calls the first in any version, and its name is a guess. In Borland C++ 2.0
 * nothing calls any of them. */
int matherr(void)
{
}

void _setargv(void)
{
}

void _setenvp(void)
{
}

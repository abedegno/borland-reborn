/* target: seg054 */
/* opts: -mm -p -Y -O -Z -d -y */
/* in 3.0: 53 at 0000 */
/* SWITCHAR.C: the character that DOS takes for switches. When it is not '/', DOS users expect '/' between directories */
#include <dos.h>
#include "FILENAME.H"

char slash = '\\';
char switchLetter;

void askSwitchLetter(void)
{
    _AX = 0x3700;			/* get the switch character */
    geninterrupt(0x21);
    if ((switchLetter = _AL = _DL) != '/') slash = '/';
}

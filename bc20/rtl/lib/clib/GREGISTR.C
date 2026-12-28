/* opts: -O -Z */
/* GREGISTR.C: registerbgidriver() and registerbgifont(), graphics drivers and fonts linked into the
   program */
#include <graphics.h>

/* registers a driver; gives its number, or an error below 0 */
int registerbgidriver(void (*driver)(void))
{
    return registerfarbgidriver((void far *)driver);
}

/* registers a font; gives its number, or an error below 0 */
int registerbgifont(void (*font)(void))
{
    return registerfarbgifont((void far *)font);
}

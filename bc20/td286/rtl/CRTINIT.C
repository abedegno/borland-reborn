/* opts: -mm -O -k */
/* CRTINIT.C: _crtinit() and _VideoInt(), the video hardware for the text window functions */
#include <conio.h>
#include <dos.h>
#define __IN_CRTINIT
#include <_video.h>

VIDEOREC _video = {0};
int directvideo = 1;            /* write to video memory, not through the BIOS */
static unsigned savedBP;        /* some BIOSes change BP */

/* Selectors of the video memory: TD286.EXE runs in protected mode (inferred from the values, which in real mode would be
   segments, 0xB000 and 0xB800) */
#define MONO_MEMORY  0xB0
#define COLOR_MEMORY 0xB8

/* whether the bytes in the ROM begin with str; nothing calls it here */
static int pascal near startsWith(char far *rom, char *str)
{
    while (*str)
        if (*rom++ != *str++)
            return 0;
    return 1;
}
/* nonzero if there is an EGA or VGA: only those tell the number of rows; nothing calls it here */
static int near hasEga(void)
{
    _AX = 0x1130;
    _BH = 0;
    _DL = 0xFF;
    _VideoInt();
    return (unsigned char)(_DL + 1);
}
/* interrupt 10h, with the registers as they are */
void _VideoInt(void)
{
    _SI; _DI;                   /* match: see BDOS.C */
    savedBP = _BP;
    geninterrupt(0x10);
    _BP = savedBP;
}
/* before main: keeps the mode the program finds, and the colour under the cursor */
void _c0crtinit(void)
{
    _AH = 0x0F;
    _VideoInt();
    _crtinit(_AX);              /* not _AL: with asm text in the module the compiler would write `push al' */
    _AH = 8;
    _BH = 0;
    _VideoInt();
    _AH &= 0x7F;
    _video.normattr = _AH;
    _video.attribute = _AH;
}
/* sets the video mode, if it is not on already, and fills _video in; a mode without text becomes C80 */
void _crtinit(unsigned char newmode)
{
    _AL = newmode;
    if (_AL > C80 && _AL != MONO)
        _AL = C80;
    _video.currmode = _AL;
    _AH = 0x0F;
    _VideoInt();
    if (_AL != _video.currmode) {
        _AL = _video.currmode;
        _AH = 0;
        _VideoInt();
        _AH = 0x0F;
        _VideoInt();
        _video.currmode = _AL;
    }
    _video.screenwidth = _AH;
    _video.graphicsmode = _video.currmode > C80 && _video.currmode != MONO;
    _video.screenheight = 25;
    _video.snow = 0;
    _video.displayseg = _video.currmode == MONO ? MONO_MEMORY : COLOR_MEMORY;
    _video.displayofs = 0;
    _video.windowx1 = _video.windowy1 = 0;
    _video.windowx2 = _video.screenwidth - 1;
    _video.windowy2 = 24;
}
/* a program refers to this to have the module linked in. It puts _c0crtinit() into the word through which the start-up module calls the
   console's routine, in place of the dummy that is there */
void _turboCrt(void)
{
    asm _CRTSEG SEGMENT WORD COMMON 'DATA'
    asm DW  OFFSET __c0crtinit
    asm _CRTSEG ENDS
}

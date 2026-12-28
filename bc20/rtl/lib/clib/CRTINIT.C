/* opts: -B -Tm2 -O -Z -k- */
/* CRTINIT.C: _crtinit() and _VideoInt(), the video hardware for the text window functions */
#include <dos.h>
#include <conio.h>
#define __IN_CRTINIT            /* _video.h: leave _video out, which is defined here */
#include <_video.h>

/* a program refers to this to have the module linked in */
asm public __turboCrt;
asm __turboCrt equ 0;

VIDEOREC _video = {0};
int directvideo = 1;            /* write to video memory, not through the BIOS */

#define BIOS_ROWS (*(char far *)MK_FP(0x40, 0x84))      /* rows on the screen, less 1 */

/* whether the bytes in the ROM begin with str */
static int pascal near startsWith(char far *rom, char *str)
{
    while (*str)
        if (*str++ != *rom++)
            return 0;
    return 1;
}
/* nonzero if there is an EGA or VGA: function 12h changes BL only on those */
static int near hasEga(void)
{
    _AH = 0x12;
    _BL = 0x10;
    _VideoInt();
    return (unsigned char)(_BL - 0x10);
}
/* Interrupt 10h with a mode of its own, C4350 (64): 80 by 25 colour text with the 8 by 8
   font, which gives 43 lines on an EGA and 50 on a VGA. Setting mode 3 puts the normal
   cursor back; asking for the mode in that state gives 64. */
#pragma saveregs                /* keeps AX when the huge model loads DS */
void near _VideoInt(void)
{
    asm push bp
    asm push ds
    asm push cx
    asm mov cx, 40h             /* the BIOS's data */
    asm mov ds, cx
    asm pop cx
    asm cmp ah, 0
    asm je setMode
    asm cmp ah, 0Fh
    asm je getMode
plain:
    asm int 10h
    asm jmp short done
setMode:
    asm cmp al, C80
    asm jne notC80
    asm mov ax, 1A00h           /* a VGA answers this with AL = 1Ah */
    asm int 10h
    asm cmp al, 1Ah
    asm je cursor
    asm and byte ptr ds:[87h], 0FEh     /* an EGA: let the BIOS adapt the cursor again */
cursor:
    asm mov ah, 1
    asm mov cx, 607h
    asm int 10h
    asm mov ax, C80
    asm jmp short plain
notC80:
    asm cmp al, C4350
    asm jne plain
    asm mov bl, 10h
    asm mov ah, 12h
    asm int 10h
    asm cmp bl, 10h
    asm je done                 /* no EGA */
    asm mov ax, 1112h           /* load the 8 by 8 font */
    asm xor bl, bl
    asm int 10h
    asm mov ax, 1200h           /* print screen for this many lines */
    asm mov bl, 20h
    asm int 10h
    asm mov ax, 1A00h
    asm int 10h
    asm cmp al, 1Ah
    asm je done
    asm or byte ptr ds:[87h], 1 /* an EGA: take the cursor lines as they are */
    asm mov ah, 1
    asm mov cx, 600h
    asm int 10h
    asm jmp short done
getMode:
    asm int 10h
    asm cmp al, C80
    asm jne done
    asm push ax
    hasEga();
    asm or al, al
    asm pop ax
    asm je done
    asm cmp byte ptr ds:[84h], 24
    asm je done
    asm mov al, C4350
done:
    asm pop ds
    asm pop bp
}
/* before main: keeps the mode the program finds, and the colour under the cursor */
void near _c0crtinit(void)
{
    _AH = 0x0F;
    _VideoInt();
    _crtinit(_AL);
    _AH = 8;
    _BH = 0;
    _VideoInt();
    _AH &= 0x7F;
    _video.normattr = _AH;
    _video.attribute = _AH;
}
/* sets the video mode, if it is not on already, and fills _video in */
void near _crtinit(unsigned char newmode)
{
    _video.currmode = newmode;
    _AH = 0x0F;
    _VideoInt();
    _video.screenwidth = _AH;
    if (_AL != _video.currmode) {
        _AL = _video.currmode;
        _AH = 0;
        _VideoInt();
        _AH = 0x0F;
        _VideoInt();
        _video.currmode = _AL;
        _video.screenwidth = _AH;
        if (_video.currmode == C80 && BIOS_ROWS > 24)
            _video.currmode = C4350;
    }
    _video.graphicsmode = _video.currmode > C80 && _video.currmode < C4350
                          && _video.currmode != MONO;
    _video.screenheight = _video.currmode != C4350 ? 25 : BIOS_ROWS + 1;
    /* a CGA shows snow, but not Compaq's */
    _video.snow = _video.currmode != MONO && !startsWith(MK_FP(0xF000, 0xFFEA), "COMPAQ")
                  && !hasEga();
    _video.displayseg = _video.currmode == MONO ? 0xB000 : 0xB800;
    _video.displayofs = 0;
    _video.windowx1 = _video.windowy1 = 0;
    _video.windowx2 = _video.screenwidth - 1;
    _video.windowy2 = _video.screenheight - 1;
}

/* Has the startup code call _c0crtinit. match: #pragma startup would do, but it writes the
   address as a far one. */
asm _INIT_ segment word public 'INITDATA';
asm db 0;                       /* a near call */
asm db 16;                      /* priority */
asm dw __c0crtinit;
asm dw ?;
asm _INIT_ ends;

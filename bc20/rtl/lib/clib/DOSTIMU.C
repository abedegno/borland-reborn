/* opts: -B -Tm2 -O -Z */
/* DOSTIMU.C: __DOStimeToU() turns the date and time words of a DOS directory entry into seconds
   since 1 January 1970, UTC. */
#ifdef BC30
int pascal near __isDST(unsigned hour, unsigned day, unsigned month, unsigned year);   /* match: declared before time.h's */
#endif
#include <time.h>
#include <_time.h>
long pascal near __DOStimeToU(unsigned date, unsigned time)
{
    unsigned hour, yday, year;
#ifdef BC30
    long zone = timezone;
    int summer = daylight;
#else
#define zone timezone
#define summer daylight
#endif
    asm mov cx, time
    asm mov dx, date
    asm mov si, cx
    asm mov di, dx
    asm mov bx, 1E0h            /* BX = month, 1 to 12 */
    asm and bx, dx
    asm mov cl, 5
    asm shr bx, cl
    asm and dx, 1Fh             /* DX = day of the month */
    asm mov cx, 0FE00h          /* CX = years since 1980 */
    asm and cx, di
    asm shr cx, 1
    asm xchg cl, ch
    asm test cl, 3
    asm jnz noLeapDay
    asm cmp bl, 2
    asm jbe noLeapDay
    asm inc dx
noLeapDay:
    asm shl bx, 1
    asm mov bx, _monthDay[bx - 2]
    asm add bx, dx
    asm dec bx
    asm mov yday, bx            /* counted from 0 */
    asm add cl, 10
    asm mov year, cx            /* since 1970 */
    asm mov ax, cx              /* BX = days since 1 January 1970 */
    asm inc ax
    asm shr ax, 1
    asm shr ax, 1
    asm add bx, ax
    asm mov ax, 365
    asm mul cx
    asm add bx, ax
    asm mov ax, 0A8C0h          /* 43200, half the seconds in a day */
    asm mul bx
    asm shl ax, 1
    asm rcl dx, 1
    asm xchg ax, si             /* BX:SI = seconds up to midnight, AX = the time */
    asm mov bx, dx
    asm push ax
    asm mov cl, 3
    asm shr ax, cl
    asm mov byte ptr hour, ah
    asm mov byte ptr hour + 1, 0
    asm dec cx
    asm shr al, cl
    asm mov cx, 60
    asm xchg al, cl
    asm mul ah                  /* minutes */
    asm add ax, cx
    asm mov cl, 60
    asm mul cx
    asm pop cx
    asm and cx, 1Fh             /* DOS stores the seconds halved */
    asm shl cx, 1
    asm add ax, cx
    asm adc dl, dh
    asm add ax, si
    asm adc dx, bx
    asm add ax, word ptr zone
    asm adc dx, word ptr zone + 2
    asm cmp summer, 0
    asm jz done
    asm push ax
    asm push dx
    _SI = __isDST(hour, yday, 0, year) ? 3600 : 0;
    asm pop dx
    asm pop ax
    asm sub ax, si
    asm sbb dx, 0
done:
    return;                     /* the result is in DX:AX */
}

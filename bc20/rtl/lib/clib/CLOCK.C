/* opts: -B -Tm2 -O -Z */
/* CLOCK.C: clock(), timer ticks since the program started */
#include <time.h>
#include <_time.h>
#ifdef _RTLDLL
#include <_rtldll.h>
#define _StartTime (__GetRTLInstanceData()->startTime)
#endif
/* bug: the count of midnights only says whether there was one, so a program that runs
   past a second midnight gets a time that is a day short. */
clock_t clock(void)
{
    static char midnights;      /* added up from the BIOS's "midnight has passed" flag */
    long now;
    asm xor ah, ah
    asm int 1Ah
    asm add midnights, al
    asm mov word ptr now, dx
    asm mov word ptr now + 2, cx
#ifdef BC30
    asm or al, al
    asm jz sameday
    asm mov ax, 40h             /* put the BIOS's flag back, and let DOS see it: it changes the date then */
    asm mov es, ax
    asm mov byte ptr es:[70h], 1
    asm mov ah, 2Ah
    asm int 21h
sameday:
#endif
    if (midnights)
        now += 0x1800B0L;       /* ticks in a day */
    return now - _StartTime;
}

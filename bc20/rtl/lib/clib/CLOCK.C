/* opts: -B -Tm2 -O -Z */
/* CLOCK.C: clock(), timer ticks since the program started */
#include <time.h>
#include <_time.h>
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
    if (midnights)
        now += 0x1800B0L;       /* ticks in a day */
    return now - _StartTime;
}

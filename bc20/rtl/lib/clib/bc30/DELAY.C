/* opts: -B -Tm2 -O1 -k- */
/* DELAY.C: delay() waits some milliseconds by watching the timer chip */
#include <dos.h>

/* Timer 0's steps in a millisecond. In its mode 3, which the BIOS sets, it counts down by 2. */
static unsigned long stepsPerMs = 2386;

/* match: only a call and a return, to give the chip time */
static void near pause(void)
{
}

/* how far timer 0 has counted since it last began again */
static unsigned near readTimer(void)
{
    asm pushf
    asm cli
    asm mov al, 0               /* hold the count */
    asm out 43h, al
    pause();
    asm in al, 40h
    asm mov bl, al
    pause();
    asm in al, 40h
    asm mov bh, al
    asm not bx                  /* it counts down */
    asm popf
    return _BX;
}

/* finds out how the timer counts, before main: by 2 the lowest bit is always the same; if it
   changes, someone has set mode 2, where the count goes down by 1 */
static void findMode(void)
{
    int i;

    for (i = 0; i < 100; i++)
        if (!(readTimer() & 1)) {
            stepsPerMs = 1193;
            break;
        }
}
#pragma startup findMode 16

void delay(unsigned milliseconds)
{
    unsigned long end;
    unsigned last, now;

    end = (last = readTimer()) + stepsPerMs * milliseconds;
    while ((now = readTimer()) < end) {
        if (now < last) {               /* the count has begun again */
            if (end < 0x10000L) break;
            end -= 0x10000L;
        }
        last = now;
    }
}

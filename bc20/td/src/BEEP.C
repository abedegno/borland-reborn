/* target: seg032 */
/* tprof: seg017 */
/* td286: seg055 */
/* opts: -mm -O -d -Y -Z */
/* BEEP.C: the loudspeaker */
#include <dos.h>
#include "TD.H"

extern char soundOn;

#define TIMER		0x42
#define TIMERCONTROL	0x43
#define SPEAKER		0x61

/* DIVISOR of the timer's 1.19 MHz, for DURATION ticks */
static void near pascal tone(int divisor, register int duration)
{
	char old;

	if (soundOn) {
		outportb(TIMERCONTROL, 0xB6);
		outportb(TIMER, divisor);
		outportb(TIMER, divisor >> 8);
		outportb(SPEAKER, (old = inportb(SPEAKER)) | 3);
		waitTicks(duration);
		outportb(SPEAKER, old);
	}
}

void far errorBeep(void)
{
	tone(2662, 2);
	tone(5324, 2);
}

void far shortBeep(void)
{
	tone(1331, 4);
}

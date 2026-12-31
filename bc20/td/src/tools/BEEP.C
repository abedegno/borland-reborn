/* target: seg032 */
/* tprof: seg017 */
/* td286: seg055 */
/* td286 bc30: seg058 */
/* tdw: seg016_194E */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: seg021 */
/* tdw bc30: seg018_06B6 */
/* tprofw bc30: seg002_0000 */
/* td bc30: seg032 */
/* BEEP.C: the loudspeaker. It is silent unless the option "Beep on error" is on */
#include <dos.h>
#include "TD.H"

#ifdef TDW				/* there they are calls, and not instructions */
#undef inportb
#undef outportb
#endif
#if defined(BC30) && defined(INSTALLER)
#undef inportb
#undef outportb
#endif

extern char soundOn;

/* ports, and what is written to them */
#define TIMER		0x42
#define TIMERCONTROL	0x43
#define SQUARE_WAVE	0xB6			/* of channel 2, whose divisor follows in two bytes */
#define SPEAKER		0x61
#define SPEAKER_ON	3			/* the loudspeaker is driven by the timer */

/* the timer's divisors for three octaves of a note: it counts 1193182 times in a second */
#define TONE_LOW	5324			/* 224 Hz */
#define TONE_MIDDLE	2662			/* 448 Hz */
#define TONE_HIGH	1331			/* 896 Hz */

/* sounds for DURATION ticks of the clock */
static void near pascal tone(int divisor, int duration)
{
	char wasOn;

	if (soundOn) {
		outportb(TIMERCONTROL, SQUARE_WAVE);
		outportb(TIMER, divisor);
		outportb(TIMER, divisor >> 8);
		outportb(SPEAKER, (wasOn = inportb(SPEAKER)) | SPEAKER_ON);
		waitTicks(duration);
		outportb(SPEAKER, wasOn);
	}
}

void far errorBeep(void)
{
	tone(TONE_MIDDLE, 2);
	tone(TONE_LOW, 2);
}

void far shortBeep(void)
{
	tone(TONE_HIGH, 4);
}

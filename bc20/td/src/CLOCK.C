/* target: seg011 */
/* tprof: seg039 */
/* tdw: seg002_0000 */
/* td286: seg008 */
/* opts: -mm -O -d -Y -Z */
/* CLOCK.C: the timer, and the time of day as text */
#include <dos.h>
#include <bios.h>
#include "TD.H"

/* the BIOS's count since midnight, 18.2 a second */
long far ticks(void)
{
	return biostime(0, 0L);
}

/* bug (read, not run): at midnight the BIOS's count goes back from 1800AFh to 0. A wait over midnight never ends, because the count never
   reaches END (read) */
void far pascal waitTicks(register int n)
{
	long end = ticks() + n;

	while (ticks() < end)
		;
}

#ifdef TD286
#undef register		/* match: here Turbo C 2.01 needs the keyword (README.md, `register') */
#endif

/* puts date and time in TO, as "12-29-1990  3:05pm". In even seconds a blank stands for the colon, so that it blinks. Gives 1 in
   odd seconds */
int far pascal formatTime(register char *to)
{
	int odd;
	char half = 'a';			/* of the day */
	char separator = ' ';
#ifndef TD286
	char unused[2];
#endif
	struct date date;
	struct time now;
	register int hour;

#ifndef TD286
	(void)unused;			/* match: the frame has two bytes that no code uses */
#endif
	getdate(&date);
	gettime(&now);
	hour = now.ti_hour;
	sprintf(to, "%d-%d-%d  ", date.da_mon, date.da_day, date.da_year);
	if (hour > 11)
		half = 'p';
	if (hour > 12)
		hour -= 12;
	if (hour == 0)
		hour = 12;
	odd = now.ti_sec & 1;
	if (odd)
		separator = ':';
	sprintf(to + strlen(to), "%d%c%2.2d%cm", hour, separator, now.ti_min, half);
	return odd;
}

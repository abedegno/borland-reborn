/* target: seg011 */
/* tprof: seg039 */
/* td286: seg008 */
/* opts: -mm -O -d -Y -Z */
/* CLOCK.C: the timer, and the time of day as text */
#include <dos.h>
#include <bios.h>
#include "TD.H"

/* the BIOS's count, 18.2 a second */
long far ticks(void)
{
	return biostime(0, 0L);
}

/* bug: at midnight the count begins again at 0, and the wait takes a day */
void far pascal waitTicks(register int n)
{
	long end = ticks() + n;

	while (ticks() < end)
		;
}

#ifdef TD286
#undef register		/* match: here Turbo C 2.01 needs the keyword (README.md, `register') */
#endif

/* put date and time in TO. In odd minutes the hour is followed by ':', in even ones by a blank; 1 for an odd one */
int far pascal formatTime(register char *to)
{
	int odd;
	char half = 'a', separator = ' ';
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

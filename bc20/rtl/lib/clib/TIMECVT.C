/* opts: -O -Z */
/* TIMECVT.C: dostounix() and unixtodos(), DOS's date and time to and from seconds */
#include <_time.h>
#include <time.h>
#include <dos.h>

#define MINUTE		60L
#define HOUR		(60 * MINUTE)
#define DAY		(24 * HOUR)
#define YEARS1970	(3652 * DAY)		/* 1970 to 1980 */
#define YEAR_HOURS	(365 * 24L)
#define LEAP_HOURS	(366 * 24L)
#define CYCLE_HOURS	(1461 * 24L)		/* four years, the first a leap year */

static char days[12] = { 31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31 };

long dostounix(struct date *d, struct time *t)	/* local time to seconds from 1970, UTC */
{
	long secs;
	register int i, yday;
	int hours;

	tzset();
	secs = timezone + YEARS1970;
	i = d->da_year - 1980;
	secs += (i >> 2) * (1461 * DAY);
	secs += (i & 3) * (365 * DAY);
	if (i & 3)
		secs += DAY;		/* the cycle's first year is the leap year */
	yday = 0;
	i = d->da_mon - 1;
	while (i > 0) {
		i--;
		yday += days[i];
	}
	yday += d->da_day - 1;
	if (d->da_mon > 2 && (d->da_year & 3) == 0)
		yday++;
	hours = yday * 24 + t->ti_hour;
	if (daylight && __isDST(t->ti_hour, yday, 0, d->da_year - 1970))
		hours--;
	secs += hours * HOUR;
	secs += t->ti_min * MINUTE + t->ti_sec;
	return secs;
}

void unixtodos(long time, struct date *d, struct time *t)	/* seconds from 1970, UTC, to local time */
{
	tzset();
	time -= timezone + YEARS1970;
	t->ti_hund = 0;
	t->ti_sec = time % 60;
	time /= 60;
	t->ti_min = time % 60;
	time /= 60;			/* now in hours */
	d->da_year = 1980 + (int)(time / CYCLE_HOURS << 2);
	time %= CYCLE_HOURS;
#ifdef BC30
	if (time >= LEAP_HOURS) {
#else
	if (time > LEAP_HOURS) {	/* bug: should be >=. In the first hour after a leap year the day is 366 (from 0), and the loop below runs off the end of days[]: the year stays the old one, the month is 13 or more */
#endif
		time -= LEAP_HOURS;
		d->da_year++;
		d->da_year += (int)(time / YEAR_HOURS);
		time %= YEAR_HOURS;
	}
	if (daylight && __isDST(time % 24, time / 24, 0, d->da_year - 1970))
		time++;
	t->ti_hour = time % 24;
	time /= 24;			/* now in days */
	time++;
	if ((d->da_year & 3) == 0) {
		if (time > 60)
			time--;
		else if (time == 60) {
			d->da_mon = 2;
			d->da_day = 29;
			return;
		}
	}
	for (d->da_mon = 0; days[d->da_mon] < time; d->da_mon++)
		time -= days[d->da_mon];
	d->da_mon++;
	d->da_day = time;
}

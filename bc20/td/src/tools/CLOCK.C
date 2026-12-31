/* target: seg011 */
/* tprof: seg039 */
/* tdw: seg002_0000 */
/* td286: seg008 */
/* td286 bc30: seg008 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: seg046 */
/* tdw bc30: seg002_0000 */
/* tprofw bc30: seg036_0000 */
/* td bc30: seg011 */
/* CLOCK.C: the timer, and the time of day as text */
#include <dos.h>
#include <bios.h>
#include "TD.H"
#ifdef BC30
#include "CONFIG.H"
#ifdef TDW
#include "WINAPI.H"
#endif
#endif

/* the BIOS's count since midnight, 18.2 a second */
long far ticks(void)
{
	return biostime(0, 0L);
}

/* bug (read, not run): at midnight the BIOS's count goes back from 1800AFh to 0. A wait over midnight never ends, because the
   count never reaches END */
void far pascal waitTicks(int n)
{
	long end = ticks() + n;

	while (ticks() < end)
		;
}

#ifdef BC30
#ifdef TDW
#define SEPARATOR	3		/* bytes: a character or two, and a 0 */

/* the order of day, month and year in the country that Windows is set up for: 0 month first, 1 day first, 2 year first */
int far dateOrder(void)
{
	return internationalSupport ? GetProfileInt("intl", "iDate", 0) : 0;
}

/* TO becomes what stands between day, month and year there */
static void far pascal dateSeparator(char *to)
{
	if (internationalSupport)
		GetProfileString("intl", "sDate", "-", to, SEPARATOR);
	else
		strcpy(to, "-");
}

/* TO becomes what stands between hours and minutes there */
static void far pascal timeSeparator(char *to)
{
	if (internationalSupport)
		GetProfileString("intl", "sTime", ":", to, SEPARATOR);
	else
		strcpy(to, ":");
}
#else
#ifdef TD286
#define COUNTRY		country		/* Turbo C 2.01's name for it */
#endif
#define HAS_COUNTRY	(internationalSupport && _osmajor >= 3)		/* DOS 2 tells less about the country */

/* the order of day, month and year in the country that DOS is set up for: 0 month first, 1 day first, 2 year first */
int far dateOrder(void)
{
	struct COUNTRY c;

	if (HAS_COUNTRY) {
		country(0, &c);
		return c.co_date;
	}
	return 0;
}

/* TO becomes what stands between day, month and year there */
static void far pascal dateSeparator(char *to)
{
	struct COUNTRY c;

	if (HAS_COUNTRY) {
		country(0, &c);
		strcpy(to, c.co_dtsep);
	} else
		strcpy(to, "-");
}

/* TO becomes what stands between hours and minutes there */
static void far pascal timeSeparator(char *to)
{
	struct COUNTRY c;

	if (HAS_COUNTRY) {
		country(0, &c);
		strcpy(to, c.co_tmsep);
	} else
		strcpy(to, ":");
}
#endif
#endif

#ifdef TD286
#undef register		/* match: here Turbo C 2.01 needs the keyword (README.md, `register') */
#endif

/* puts date and time in TO, as "12-29-1990  3:05pm". In even seconds a blank stands for the colon, so that it blinks. Gives 1 in
   odd seconds */
int far pascal formatTime(register char *to)
{
	int odd;
	char half = 'a';			/* of the day */
#ifdef BC30
	char separator[3];
	char between[4];			/* the parts of the date */
#else
	char separator = ' ';
#endif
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
#ifdef BC30
	dateSeparator(between);
	switch (dateOrder()) {
	case 0:
		sprintf(to, "%d%s%d%s%d  ", date.da_mon, between, date.da_day, between, date.da_year);
		break;
	case 1:
		sprintf(to, "%d%s%d%s%d  ", date.da_day, between, date.da_mon, between, date.da_year);
		break;
	case 2:
		sprintf(to, "%d%s%d%s%d  ", date.da_year, between, date.da_mon, between, date.da_day);
		break;
	}
#else
	sprintf(to, "%d-%d-%d  ", date.da_mon, date.da_day, date.da_year);
#endif
	if (hour > 11)
		half = 'p';
	if (hour > 12)
		hour -= 12;
	if (hour == 0)
		hour = 12;
#ifdef BC30
	if ((odd = now.ti_sec & 1) != 0)
		timeSeparator(separator);
	else
		strcpy(separator, " ");
	sprintf(to + strlen(to), "%d%s%2.2d%cm", hour, separator, now.ti_min, half);
#else
	odd = now.ti_sec & 1;
	if (odd)
		separator = ':';
	sprintf(to + strlen(to), "%d%c%2.2d%cm", hour, separator, now.ti_min, half);
#endif
	return odd;
}

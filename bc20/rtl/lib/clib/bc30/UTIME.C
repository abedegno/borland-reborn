/* opts: -O1 -X */
/* comments30: utime.c 1991-11-06 17:49:34 */
/* UTIME.C: utime() */
#include <_time.h>
#include <dos.h>
#include <time.h>
#include <utime.h>

#define YEARS_1970_1980		315532800L	/* seconds from the start of 1970 to that of 1980 */
#define HOURS_YEAR		(365 * 24)
#define HOURS_LEAP_YEAR		(366 * 24)
#define HOURS_4_YEARS		(HOURS_LEAP_YEAR + 3L * HOURS_YEAR)

#define READ_WRITE		2		/* DOS's code */

static char monthDays[] = { 31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31 };

/* sets the time of a file's last change, to now if times is 0 */
int utime(char *path, struct utimbuf *times)
{
	long time;			/* what is left of the time, in smaller and smaller units */
	struct dosdate_t date;
	struct dostime_t clock;
	unsigned fileDate;
	unsigned fileTime;
	int error;
	int handle;

	if (_dos_open(path, READ_WRITE, &handle) != 0)
		return -1;
	if (times == 0) {
		_dos_getdate(&date);
		_dos_gettime(&clock);
	}
	else {
		time = times->modtime;
		tzset();
		time -= timezone + YEARS_1970_1980;
		clock.second = time % 60;
		time /= 60;
		clock.minute = time % 60;
		time /= 60;
		date.year = 1980 + (int)(time / HOURS_4_YEARS) * 4;
		time %= HOURS_4_YEARS;
		if (time >= HOURS_LEAP_YEAR) {
			time -= HOURS_LEAP_YEAR;
			date.year++;
			date.year += (int)(time / HOURS_YEAR);
			time %= HOURS_YEAR;
		}
		if (daylight && __isDST((int)(time % 24), (int)(time / 24), 0, date.year - 1970))
			time++;
		clock.hour = time % 24;
		time /= 24;
		time++;
		if ((date.year & 3) == 0) {
			if (time > 31 + 29)
				time--;
			else if (time == 31 + 29) {
				date.month = 2;
				date.day = 29;
				goto set;
			}
		}
		for (date.month = 0; monthDays[date.month] < time; date.month++)
			time -= monthDays[date.month];
		date.month++;
		date.day = time;
	}
set:
#ifdef _RTLDLL			/* bug: the DLL has an older version, where the seconds come out as half of what they are */
#define HALF(seconds)	((unsigned)(seconds) >> 2)
#else
#define HALF(seconds)	((unsigned)(seconds) >> 1)
#endif
	fileTime = HALF(clock.second) | clock.minute << 5 | clock.hour << 11;
	fileDate = date.day | date.month << 5 | (date.year - 1980) << 9;
	error = _dos_setftime(handle, fileDate, fileTime);
	_dos_close(handle);
	return error == 0 ? 0 : -1;
}

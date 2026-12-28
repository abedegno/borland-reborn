/* opts: -O -Z */
/* STIME.C: stime() and time(). */
#include <time.h>
#include <dos.h>

int stime(time_t *tp)	/* sets the clock to *tp, seconds from 1970: 0 */
{
	struct date d;
	struct time t;

	unixtodos(*tp, &d, &t);
	setdate(&d);
	settime(&t);
	return 0;
}

time_t time(time_t *timer)	/* the time in seconds from 1970, also stored in *timer unless it is NULL */
{
	struct date d;
	struct time t;
	time_t now;

	getdate(&d);	/* bug: at midnight the date can be a day behind the time read after it */
	gettime(&t);
	now = dostounix(&d, &t);
	if (timer)
		*timer = now;
	return now;
}

/* tprof: seg001_21C0 */
/* tprof part: 21C0-2245 */
/* compiler: TC100 */
/* opts: -mm -O -Z -zC_TEXT */
/* STIME.C: stime() and time(), a module of the run-time library in an older version than any released one: a date takes 6 bytes
   on the stack, where the DOS.H of all releases has a struct date of 4 */
#include <time.h>

struct oldDate {
	int year;
	char day;
	char month;
	int unknown;			/* nothing here uses it; that it is a field is a guess */
};
struct time {
	unsigned char minute, hour, hundredth, second;
};
void getdate(struct oldDate *d);
void gettime(struct time *t);
void setdate(struct oldDate *d);
void settime(struct time *t);
long dostounix(struct oldDate *d, struct time *t);
void unixtodos(long time, struct oldDate *d, struct time *t);

/* sets the clock to *TP, seconds from 1970: 0 */
int stime(time_t *tp)
{
	struct oldDate d;
	struct time t;

	unixtodos(*tp, &d, &t);
	setdate(&d);
	settime(&t);
	return 0;
}

/* the time in seconds from 1970, also stored in *TIMER unless it is 0 */
time_t time(time_t *timer)
{
	struct oldDate d;
	struct time t;
	time_t now;

	getdate(&d);			/* bug: (read) at midnight the date can be a day behind the time read after it */
	gettime(&t);
	now = dostounix(&d, &t);
	if (timer)
		*timer = now;
	return now;
}

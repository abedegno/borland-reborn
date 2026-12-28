/* opts: -O -Z */
/* SLEEP.C: sleep(). */
#include <dos.h>

void sleep(unsigned seconds)	/* waits, by DOS's clock */
{
	struct time t;
	register int sec, hund;

	gettime(&t);
	hund = t.ti_hund > 90 ? 90 : t.ti_hund;	/* the clock steps 5 or 6 hundredths at a time, and could pass over the last ones */
	while (seconds--) {
		sec = t.ti_sec;
		do
			gettime(&t);
		while (t.ti_sec == sec);
	}
	do
		gettime(&t);
	while (t.ti_hund < hund);
}

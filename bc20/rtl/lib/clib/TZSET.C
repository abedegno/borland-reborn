/* opts: -B -Tm2 -O -Z -k- */
/* TZSET.C: tzset(), __isDST() and the time zone */
#include <ctype.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <_time.h>
#include <_asm.h>

/* the days of the year before each month */
unsigned _monthDay[] = { 0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334, 365 };

#ifndef _RTLDLL			/* each program has its own of these in the DLL */
static char standard[4];
static char summer[4];

char *tzname[2] = { standard, summer };
long timezone = 5 * 3600L;	/* seconds west of Greenwich */
int daylight = 1;		/* 1: there is a summer time */
#endif

/* sets the time zone from the environment's TZ, such as EST5EDT, which is also what it is without one */
void tzset(void)
{
	char *tz;
	register int i;

	if ((tz = getenv("TZ")) == NULL || strlen(tz) < 4 || !isalpha(tz[0]) || !isalpha(tz[1]) || !isalpha(tz[2]) ||
	    !(tz[3] == '-' || tz[3] == '+' || isdigit(tz[3])) ||
	    (!isdigit(tz[3]) && !isdigit(tz[4]))) {
		daylight = 1;
		timezone = 5 * 3600L;
		strcpy(tzname[0], "EST");
		strcpy(tzname[1], "EDT");
	} else {
		memset(tzname[1], 0, 4);
		strncpy(tzname[0], tz, 3);
		tzname[0][3] = 0;
		timezone = atol(tz + 3) * 3600L;
		daylight = 0;
		for (i = 3; tz[i]; i++)
			if (isalpha(tz[i])) {
				if (strlen(tz + i) < 3 || !isalpha(tz[i + 1]) || !isalpha(tz[i + 2]))
					break;
				strncpy(tzname[1], tz + i, 3);
				tzname[1][3] = 0;
				daylight = 1;
				break;
			}
	}
}

#if defined(BC30) && !defined(EARLY30)
/* match: #pragma startup makes a far address in every model */
asm _INIT_	segment word public 'INITDATA'
#if LCODE
asm	db	1, 30				/* call tzset() before main(), with priority 30; 1: a far call */
asm	dd	_tzset
#else
asm	db	0, 30
#if defined(__COMPACT__) || defined(_Windows)
asm	dd	_tzset
#else
asm	dw	offset _tzset
asm	dw	0
#endif
#endif
asm _INIT_	ends
#endif

/* 1 when a time is in the summer time of the United States; year counts from 1970, month from 1 with
 * day in the month from 1, or is 0 with day in the year, from 0 */
int pascal near __isDST(unsigned hour, unsigned day, unsigned month, unsigned year)
{
	if (month == 0) {
		_SI = day;
		if (day >= 31 + 28 && ((year + 70) & 3) == 0)
			_SI--;
		for (month = 0; _monthDay[month] <= _SI; month++)
			;
	} else {
		if (month < 3 || ((year + 70) & 3))
			day--;
		day += _monthDay[month - 1];
	}
	/* day: in the year, from 0, with no February 29 */
	asm	cmp	word ptr month, 4
	asm	jb	no
	asm	je	change
	asm	cmp	word ptr month, 10
	asm	ja	no
	asm	jne	yes
change:						/* cx: the Sunday it begins or ends */
	asm	mov	bx, month
	asm	shl	bx, 1
	asm	cmp	word ptr year, 16
	asm	jle	last
	asm	cmp	word ptr month, 4
	asm	jne	last
	asm	mov	cx, _monthDay[bx - 2]	/* from 1987 the first Sunday of April, not the last */
	asm	add	cx, 7
	asm	jmp	short found
last:
	asm	mov	cx, _monthDay[bx]
found:
	asm	mov	bx, year
	asm	add	bx, 1970
	asm	test	bl, 3
	asm	jz	leap
	asm	dec	cx
leap:
	asm	mov	bx, year
	asm	inc	bx
	asm	sar	bx, 1
	asm	sar	bx, 1
	asm	add	bx, cx
	asm	mov	ax, 365
	asm	mul	word ptr year
	asm	add	ax, bx
	asm	add	ax, 4
	asm	xor	dx, dx
	asm	mov	bx, 7
	asm	div	bx
	asm	sub	cx, dx
	asm	mov	ax, day
	asm	cmp	word ptr month, 4
	asm	jne	october
	asm	cmp	ax, cx
	asm	ja	yes
	asm	jne	no
	asm	cmp	byte ptr hour, 2
	asm	jb	no
	asm	jmp	short yes
october:
	asm	cmp	ax, cx
	asm	jb	yes
	asm	jne	no
	asm	cmp	byte ptr hour, 1
	asm	ja	no
yes:
	return 1;
no:
	return 0;
}

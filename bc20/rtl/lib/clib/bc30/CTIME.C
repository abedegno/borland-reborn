/* opts: -O1 */
/* rtldll30: -P -WDE -O1 */
/* CTIME.C: ctime() and its relations, which turn times into dates and text, and back.
   TC101 gives the module of Turbo C++ 1.01; INTERIM the one between the two that MAKER.EXE of
   Borland C++ 3.0 was linked with, which has only totext() of Borland C++ 2.0's changes. */
#include <_time.h>
#ifdef __cplusplus
extern "C"
#endif
char *pascal near __utoa(unsigned value, char *text);
#include <time.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <_rtldll.h>
#define HOURS4YEARS (1461L * 24)            /* hours in four years, one a leap year */

static char monthdays[12] = { 31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31 };
static int daysbefore[12] = { 0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334 };

static char *weekday[7] = { "Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat" };
static char *longweekday[7] = {
    "Sunday", "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday"
};
static char *month[12] = {
    "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"
};
static char *longmonth[12] = {
    "January", "February", "March", "April", "May", "June",
    "July", "August", "September", "October", "November", "December"
};
static char *half[2] = { "AM", "PM" };

#ifdef _RTLDLL
#define result  _QRTLInstanceData(tmX)
#define text    _QRTLInstanceData(a)
#else
static struct tm result;        /* gmtime's and localtime's result */
static char text[26];           /* asctime's result */
#endif

/* splits a time into result; with local set, adds the hour of daylight saving time */
static struct tm *split(long time, int local)
{
    register int yearhours;
    register unsigned days;     /* since 1 January 1970 */
    unsigned cycles;
    _QRTLDataAccess

    result.tm_sec = (int)(time % 60);
    time /= 60;
    result.tm_min = (int)(time % 60);
    time /= 60;                             /* now hours */
    cycles = (unsigned)(time / HOURS4YEARS);
    result.tm_year = cycles << 2;
    result.tm_year += 70;
    days = cycles * 1461;
    time %= HOURS4YEARS;
    for (;;) {
        yearhours = 365 * 24;
        if ((result.tm_year & 3) == 0) yearhours += 24;
        if (time < yearhours) break;
        days += yearhours / 24;
        result.tm_year++;
        time -= yearhours;
    }
    if (local && daylight &&
#if defined(TC101) || defined(INTERIM)
        __isDST((int)(time % 24), (int)(time / 24), 0, result.tm_year)) {      /* bug: it wants the year from 1970 */
#else
        __isDST((int)(time % 24), (int)(time / 24), 0, result.tm_year - 70)) {
#endif
        time++;
        result.tm_isdst = 1;
    }
    else result.tm_isdst = 0;
    result.tm_hour = (int)(time % 24);
    time /= 24;                             /* now days */
    result.tm_yday = (int)time;
    days += (int)time + 4;                  /* 1 January 1970 was a Thursday */
    result.tm_wday = days % 7;
    time++;
    if ((result.tm_year & 3) == 0) {
        if (time > 60) time--;
        else if (time == 60) {
            result.tm_mon = 1;
            result.tm_mday = 29;
            return &result;
        }
    }
    for (result.tm_mon = 0; monthdays[result.tm_mon] < time; result.tm_mon++)
        time -= monthdays[result.tm_mon];
    result.tm_mday = (int)time;
    return &result;
}

#ifndef TC101
/* writes the date and time as text; gives the length */
static int _FARFUNC totext(char *s, const struct tm *t)
{
    return sprintf(s, "%s %s %02d %02d:%02d:%02d %4d", weekday[t->tm_wday], month[t->tm_mon],
                   t->tm_mday, t->tm_hour, t->tm_min, t->tm_sec, t->tm_year + 1900);
}

#endif

/* splits a time, universal time */
struct tm *_FARFUNC gmtime(const time_t *time)
{
    return split(*time, 0);
}

/* splits a time, local time */
struct tm *_FARFUNC localtime(const time_t *time)
{
    long local;

    tzset();
    local = *time - timezone;
    return split(local, 1);
}

/* gives a date as text with a line feed */
char *_FARFUNC asctime(const struct tm *t)
{
#ifdef TC101
    sprintf(text, "%s %s %02d %02d:%02d:%02d %4d\n", weekday[t->tm_wday], month[t->tm_mon],
            t->tm_mday, t->tm_hour, t->tm_min, t->tm_sec, t->tm_year + 1900);
#else
    int n;
    _QRTLDataAccess

    n = totext(text, t);
    text[n++] = '\n';
    text[n] = '\0';
#endif
    return text;
}

/* gives a time as text, local time */
char *_FARFUNC ctime(const time_t *time)
{
    return asctime(localtime(time));
}

/* makes a time from its parts, day counted from 0, and carries what is too large into the
   next part. Gives -1 for a year outside 1970 to 2038. */
static long near join(int year, int mon, int day, int hour, int min, int sec)
{
    int leaps;
    long days;
    long time;

    if (year < 70 || year > 138) return -1L;
    min += sec / 60;
    sec %= 60;
    hour += min / 60;
    min %= 60;
    day += hour / 24;
    hour %= 24;
#if defined(TC101) || defined(INTERIM)      /* bug: a month past December is carried too late */
    if ((year & 3) == 0 && mon == 1) {
        if (day > 28) {
            mon++;
            day -= 29;
        }
    }
    else                            /* bug: a February that is reached here never has 29 days */
        while (monthdays[mon] <= day) {
            day -= monthdays[mon];
            mon++;                  /* bug: goes on past December */
        }
    year += mon / 12;
    mon %= 12;
#else
    year += mon / 12;
    mon %= 12;
    while (monthdays[mon] <= day) {
        if ((year & 3) == 0 && mon == 1) {
            if (day <= 28) break;           /* 2.0 went round for ever here on 29 February */
            day -= 29;
            mon++;
        }
        else {
            day -= monthdays[mon];
            mon++;
        }
        year += mon / 12;
        mon %= 12;
    }
#endif
    year -= 70;
    leaps = (year + 2) / 4;
    if (((year + 70) & 3) == 0 && mon < 2) leaps--;
    days = year * 365L + leaps + daysbefore[mon] + day;
    time = days * 86400L + hour * 3600L + min * 60L + sec + timezone;
    if (daylight && __isDST(hour, day, mon + 1, year)) time -= 3600L;
    return time > 0 ? time : -1L;
}

/* makes a time from a local date, and corrects the result.
   bug: it uses the time zone before tzset has read TZ, unless the program called tzset
   or localtime earlier. */
time_t _FARFUNC mktime(struct tm *t)
{
    long time;

    time = join(t->tm_year, t->tm_mon, t->tm_mday - 1, t->tm_hour, t->tm_min, t->tm_sec);
    if (time != -1L) {
        localtime(&time);
#ifdef _RTLDLL
        *t = _RTLInstanceData(tmX);
#else
        *t = result;
#endif
    }
    return time;
}

/* writes a date as the format says; gives the length, or 0 if it does not fit in max.
   bugs: %U is one too low when the year starts on a Sunday, and %W when it starts on a
   Sunday or a Monday; a format that ends in a single % reads on past its end. */
size_t _FARFUNC strftime(char *s, size_t max, const char *format, const struct tm *t)
{
    char *part;                 /* what the % code stands for */
    unsigned used;              /* with the final zero */
    char work[26];
    int n;

    for (part = work, used = 1; used < max && *format; format++, part = work) {
        if (*format != '%') {
            used++;
            *s++ = *format;
        }
        else {
            strcpy(work, "00");         /* so a one-digit number gets a zero in front */
            switch (*++format) {
            case 'a':
                part = weekday[t->tm_wday];
                break;
            case 'A':
                part = longweekday[t->tm_wday];
                break;
            case 'b':
                part = month[t->tm_mon];
                break;
            case 'B':
                part = longmonth[t->tm_mon];
                break;
            case 'c':
#ifdef TC101
                part = asctime(t);      /* bug: with asctime's line feed */
#else
                totext(part, t);
#endif
                break;
            case 'd':
                __utoa(t->tm_mday, &work[t->tm_mday < 10]);
                break;
            case 'H':
                __utoa(t->tm_hour, &work[t->tm_hour < 10]);
                break;
            case 'I':
                if (t->tm_hour == 12) n = 12;
                else n = t->tm_hour % 12;
                __utoa(n, &work[n < 10]);
                break;
            case 'j':
                n = t->tm_yday + 1;
                __utoa(n, &work[(n < 10) + (n < 100)]);
                break;
            case 'm':
                n = t->tm_mon + 1;
                __utoa(n, &work[n < 10]);
                break;
            case 'M':
                __utoa(t->tm_min, &work[t->tm_min < 10]);
                break;
            case 'p':
                part = half[t->tm_hour / 12];
                break;
            case 'S':
                __utoa(t->tm_sec, &work[t->tm_sec < 10]);
                break;
            case 'U':
                n = t->tm_wday - t->tm_yday % 7;        /* the first weekday of the year */
                if (n < 0) n += 7;
                n = (t->tm_yday + n) / 7;
                __utoa(n, &work[n < 10]);
                break;
            case 'w':
                __utoa(t->tm_wday, work);
                break;
            case 'W':
                n = t->tm_wday - t->tm_yday % 7;
                if (n < 0) n += 7;
                n = (t->tm_yday + n - 1) / 7;
                __utoa(n, &work[n < 10]);
                break;
            case 'x':
                strcpy(work, weekday[t->tm_wday]);
                strcat(work, " ");
                strcat(work, month[t->tm_mon]);
                strcat(work, " ");
                __utoa(t->tm_mday, &work[strlen(work)]);
                strcat(work, ", ");
                __utoa(t->tm_year + 1900, &work[strlen(work)]);
                break;
            case 'X':
                __utoa(t->tm_hour, &work[t->tm_hour < 10]);
                strcat(work, ":0");
                __utoa(t->tm_min, &work[strlen(work)] - (t->tm_min > 9));
                strcat(work, ":0");
                __utoa(t->tm_sec, &work[strlen(work)] - (t->tm_sec > 9));
                break;
            case 'y':
                n = t->tm_year % 100;
                __utoa(n, &work[n < 10]);
                break;
            case 'Y':
                __utoa(t->tm_year + 1900, work);
                break;
            case 'Z':
                part = tzname[t->tm_isdst];
                break;
            case '%':
                part = "%";
                break;
            }
            n = strlen(part) < max - used ? strlen(part) : max - used;
            strncpy(s, part, n);
            used += n;
            s += n;
        }
    }
    *s = '\0';
    return *format ? 0 : used - 1;
}

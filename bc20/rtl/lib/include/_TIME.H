/* _TIME.H: dates and times */
#ifndef ___TIME_H
#define ___TIME_H

#ifdef __cplusplus
extern "C" {
#endif

extern long _StartTime;                 /* the BIOS's tick count when the program started */
extern unsigned _monthDay[];            /* the days of the year before each month, February with 28 */

/* 1 when daylight saving time is in force. year counts from 1970; month from 1, with day in the
   month from 1, or month is 0 and day is in the year, from 0. */
int pascal near __isDST(unsigned hour, unsigned day, unsigned month, unsigned year);

/* seconds since 1970, UTC, of a DOS directory entry's date and time */
long pascal near __DOStimeToU(unsigned date, unsigned time);

#ifdef __cplusplus
}
#endif

#endif

/* STOPWTCH.H: the timer as a stopwatch. STOPWTCH.C, 02E4 */
#ifndef STOPWTCH_H
#define STOPWTCH_H

extern void setTimerMode(int mode);		/* 000C: 2 counts by one, 3 is what the BIOS sets */
extern void startStopwatch(void);		/* 0022 */
extern unsigned long readStopwatch(void);	/* 0053 */

#endif

/* STOPWTCH.H: the timer as a stopwatch (STOPWTCH.C) */
#ifndef STOPWTCH_H
#define STOPWTCH_H

extern void setTimerMode(int mode);		/* 2 counts by one, 3 is what the BIOS sets */
extern void startStopwatch(void);
extern unsigned long readStopwatch(void);

#endif

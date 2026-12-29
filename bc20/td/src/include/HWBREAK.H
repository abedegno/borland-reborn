/* HWBREAK.H: breakpoints in hardware, which a driver looks after (HWBREAK.C). ../tdh386 has the other side for the 80386 */
#ifndef HWBREAK_H
#define HWBREAK_H

#include "BREAKS.H"

/* ---- what is written to the driver */
typedef struct {
	char command;			/* HC_ */
	union {
		void far *whenItStops;	/* HC_INSTALL */
		char number;		/* HC_CLEAR */
		struct {			/* HC_SET */
			char access;		/* HA_ */
			hardwareMatch address;
			int passCount;
			char size;		/* always 1. TDH386 does not look at it, nor at the next one; it may be the
						   size of the data */
			char unknown;		/* always 3; not known */
			hardwareMatch data;
			long mask;		/* the bits of the data that count */
		} breaks;
	} u;
} hardwareRequest;
#define HC_INSTALL	0
#define HC_STATUS	1
#define HC_ENABLE	2
#define HC_DISABLE	3
#define HC_SET		4
#define HC_CLEAR	5
#define HC_RESTORE	7		/* the driver is not needed any more */

/* ---- and read from it. The driver leaves the rest as it was when a command has no more to say */
typedef struct {
	char status;			/* HS_ */
	union {
		char number;		/* HC_SET: the breakpoint's */
		struct {			/* HC_STATUS */
			int version;		/* of the interface */
			int driverVersion;
			char breakpoints;	/* how many it has */
			unsigned : 3;
			unsigned canCount : 1;
			unsigned : 4;
			char accesses;		/* a bit for each HA_ */
			int addressMatches;	/* a bit for each HM_ */
			int dataMatches;
			char unknown[5];
			unsigned flagSegment;	/* its first byte is not 0 while the program runs */
		} about;
	} u;
} hardwareReply;
#define HS_OK		0
#define HS_BAD_NUMBER	1
#define HS_NOT_POSSIBLE	3
#define HS_NO_MORE	4
#define HS_NO_HARDWARE	5
#define HS_BAD_REQUEST	7
#define HS_NOT_INSTALLED 8

extern char hasHardware;		/* the driver is there, and has been installed */
extern unsigned debugDriver;		/* its flagSegment */

void far pascal openHardwareDebugger(void far *whenItStops);
int far pascal setInHardware(breakpoint *b);	/* a BC_HARDWARE: the driver's number for it, or an error below 0 */
int far pascal watchMemoryBreak(breakpoint *b);	/* the same for a BC_CHANGED; -1 for any error */
int far pascal dropHardwareBreak(int number);	/* HS_, as from the next two */
int far activateHardwareBreaks(void);		/* the breakpoints begin to work */
int far stopHardwareBreaks(void);
void far closeDriver(void);
int far hardwareCounts(void);			/* the driver looks at passCount */
extern unsigned char hardwareIndex;	/* which hardware breakpoint, HARDWARE_ */
#define HARDWARE_KEY	0xFF		/* none: the button of the hardware debugger */
#define HARDWARE_STUCK	0xFE

#endif

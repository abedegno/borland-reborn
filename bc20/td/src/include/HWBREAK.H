/* HWBREAK.H: breakpoints in hardware, which a driver looks after (HWBREAK.C). ../tdh386 has the other side for the 80386 */
#ifndef HWBREAK_H
#define HWBREAK_H

#include "BREAKS.H"

/* ---- what is written to the driver */
typedef struct {
	char command;			/* HC_ */
	union {
		unsigned long whenItStops;	/* HC_INSTALL: a far address */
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
typedef enum {
	HS_OK = 0,
	HS_BAD_NUMBER = 1,
	HS_NOT_POSSIBLE = 3,
	HS_NO_MORE = 4,
	HS_NO_HARDWARE = 5,
	HS_BAD_REQUEST = 7,
	HS_NOT_INSTALLED = 8
} hardwareStatus;

extern char hasHardware;		/* the driver is there, and has been installed */
extern unsigned debugDriver;		/* its flagSegment */

#ifdef TD286
void far setRealDriverFlag(unsigned segment);	/* REALPART.C: gives flagSegment to the part in real mode */
#endif
#ifdef BC30
int far pascal watchMemoryBreak(breakCondition *c, int passCount);
int far pascal setInHardware(breakCondition *c);
#else
int far pascal watchMemoryBreak(breakpoint *b);	/* the same for a BC_CHANGED; -1 for any error */
int far pascal setInHardware(breakpoint *b);	/* a BC_HARDWARE: the driver's number for it, or an error below 0 */
#endif
void far pascal openHardwareDebugger(unsigned long whenItStops);
#if defined(BC30) && defined(TDW)			/* DRBREAK.C of ../../../bc30/tdw has these there: they give nothing back */
void far pascal dropHardwareBreak(int number);
void far activateHardwareBreaks(void);
void far stopHardwareBreaks(void);
#else
int far pascal dropHardwareBreak(int number);	/* HS_, as from the next two */
int far activateHardwareBreaks(void);		/* the breakpoints begin to work */
int far stopHardwareBreaks(void);
#endif
#if defined(TDW) && defined(BC30)
int far hardwareBreakReached(void);		/* the number of the one that has stopped the program, or 0 */
#endif
int far hardwareCounts(void);			/* the driver looks at passCount */
void far closeDriver(void);
#define hardwareIndex	lastHitNumber	/* match: the name on the right is the one that the linker sees */
extern unsigned char hardwareIndex;	/* which hardware breakpoint, HARDWARE_ */
#define HARDWARE_KEY	0xFF		/* none: the button of the hardware debugger */
#define HARDWARE_STUCK	0xFE

#endif

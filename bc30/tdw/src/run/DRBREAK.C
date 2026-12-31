/* tdw bc30: seg053_0C98 */
/* DRBREAK.C: breakpoints in hardware for Turbo Debugger for Windows, in place of HWBREAK.C. Windows' virtual device TDDEBUG.386
   sets the debug registers of the 80386. HWBREAK.H has the prototypes, and the names of the functions are HWBREAK.C's.
   One register watches 1, 2 or 4 bytes at an address that is a multiple of that, so a larger or a crooked place takes several
   of them.
   What the device does with a request is read from these calls and from what the registers mean, not in TDDEBUG.386 */
#include <dos.h>
#include "HWBREAK.H"
#include "WINSELF.H"

#define MULTIPLEX	0x2F
#define GET_DEVICE_ENTRY 0x1684		/* AX for Windows: the entry of the virtual device whose number is in BX, to ES:DI */
#define DEVICE_NUMBER	0x1D
#define DPMI		0x31
#define DPMI_BASE	6		/* AX: the linear address of the selector BX, to CX:DX */

/* requests to the device, in AX. A value of 32 bits is in DX:CX */
#define DR_WHO		0		/* CX: the device's mark */
#define DEVICE_MARK	0x7324
#define DR_GET_STATUS	3		/* debug register 6, to CX: a bit for each register that was hit */
#define STATUS_STEP	0x4000		/* there: it was a single step */
#define DR_GET_CONTROL	4		/* debug register 7 */
#define DR_SET_STATUS	5		/* 6 */
#define DR_SET_CONTROL	6		/* 7 */
#define DR_SET_ADDRESS	7		/* the one whose number is in BX, 0 to 3 */

/* debug register 7: two bits for each register, which turn it on; two that make them exact; and from bit 16 on four bits for each,
   the kind of the access and above it the size */
#define DR_ON		3
#define DR_EXACT	0x300
#define DR_ACCESSES	16
#define ON_EXECUTION	0
#define ON_WRITE	1
#define ON_ACCESS	2		/* bug (read, not run), unless the device changes it: for reading and writing the 80386 wants 3, and 2 is
						   undefined */

#define DEBUG_REGISTERS	4
#define LONGEST		16		/* bytes: all four registers */
#define NOT_ENOUGH	-2		/* there is no free register for the rest */

char hasHardware;

static int breakOfRegister[DEBUG_REGISTERS] = { 0, 0, 0, 0 };	/* the number of the breakpoint: that of its first register, from 1 on. 0: free */
static void (far *device)(void) = 0;
static char largestAt[4] = { 4, 1, 2, 1 };		/* bytes that one register can watch, by the last two bits of the address */
static char sizeBits[5] = { 0, 0, 4, 0, 0xC };		/* how that is written in register 7 */

/* the registers have the request already */
static void near callDevice(void)
{
	if (hasHardware)
		(*device)();
}

/* looks for the device, and clears its registers. The address in WHENITSTOPS is not used here */
void far pascal openHardwareDebugger(unsigned long whenItStops)
{
	if (isEnhancedMode()) {
		_AX = GET_DEVICE_ENTRY;
		_BX = DEVICE_NUMBER;
		geninterrupt(MULTIPLEX);
		device = MK_FP(_ES, _DI);
		if (device) {
			_AX = DR_WHO;
			(*device)();
			if (_CX == DEVICE_MARK)
				hasHardware++;
		}
		_CX = 0;
		_DX = 0;
		_AX = DR_SET_CONTROL;
		callDevice();
		_CX = 0;
		_DX = 0;
		_AX = DR_SET_STATUS;
		callDevice();
	}
}

/* watches SIZE bytes at AT. The number of the breakpoint, or an error below 0.
   bug (read, not run): when the registers do not suffice, those that were taken already are not given back, for the caller gets
   no number to drop */
int far pascal watchPlace(address *at, char access, unsigned size)
{
	int number = 0;
	unsigned long linear;
	int failed = 0;
	long bits;
	int n;
	int part;

	if (size > LONGEST)
		return -HS_NOT_POSSIBLE;
	_BX = at->segment;
	_AX = DPMI_BASE;
	geninterrupt(DPMI);
	((unsigned *)&linear)[0] = _DX;
	((unsigned *)&linear)[1] = _CX;
	linear += at->offset;
	while (size > 0) {
		part = largestAt[(unsigned)linear & 3];
		for (n = 0; breakOfRegister[n] && n < DEBUG_REGISTERS; n++)
			;
		if (n >= DEBUG_REGISTERS) {
			failed = NOT_ENOUGH;
			break;
		}
		while (part > size)
			part >>= 1;
		bits = (long)(sizeBits[part] | access) << (n * 4 + DR_ACCESSES);
		_AX = DR_SET_ADDRESS;
		_BX = n;
		_DX = ((unsigned *)&linear)[1];
		_CX = ((unsigned *)&linear)[0];
		callDevice();
		_AX = DR_GET_CONTROL;
		callDevice();
		_CX |= ((unsigned *)&bits)[0];
		_DX |= ((unsigned *)&bits)[1];
		_AX = DR_SET_CONTROL;
		callDevice();
		linear += part;
		if (number == 0)
			number = n + 1;
		breakOfRegister[n] = number;
		size -= part;
	}
	if (failed == 0)
		return number;
	return failed;
}

/* the debug registers cannot look at the data, and only at one address or at a block of them */
int far pascal setInHardware(breakCondition *c)
{
	char access;
	int size;

	switch (c->when.hardware.access) {
	case HA_READ:
	case HA_INPUT:
	case HA_OUTPUT:
	case HA_PORT:
		return -HS_NOT_POSSIBLE;
	case HA_EXECUTE:
		access = ON_EXECUTION;
		break;
	case HA_WRITE:
		access = ON_WRITE;
		break;
	case HA_ACCESS:
		access = ON_ACCESS;
		break;
	}
	if (c->when.hardware.data.match != HM_ANY)
		return -HS_NOT_POSSIBLE;
	switch (c->when.hardware.address.match) {
	case HM_EQUAL:
		size = 1;
		break;
	case HM_INSIDE:
		size = (int)c->when.hardware.address.high;
		break;
	default:
		return -HS_NOT_POSSIBLE;
	}
	return watchPlace((address *)&c->when.hardware.address.low, access, size);
}

/* no register counts, so that BREAKS.C looks after PASSCOUNT */
int far pascal watchMemoryBreak(breakCondition *c, int passCount)
{
	return watchPlace(&c->when.memory.at, ON_WRITE, c->when.memory.size);
}

/* its registers are free then. They are off since stopHardwareBreaks(), and activateHardwareBreaks() leaves them so.
   bug (read, not run): their kind of access and size stay in register 7, whose upper half stopHardwareBreaks() keeps, and
   watchPlace() adds those of the next breakpoint to them */
void far pascal dropHardwareBreak(int number)
{
	int n;

	for (n = 0; n < DEBUG_REGISTERS; n++)
		if (breakOfRegister[n] == number)
			breakOfRegister[n] = 0;
}

void far activateHardwareBreaks(void)
{
	int on;
	int n;

	if (hasHardware) {
		on = 0;
		_CX = 0;
		_DX = 0;
		_AX = DR_SET_STATUS;
		callDevice();
		for (n = 0; n < DEBUG_REGISTERS; n++)
			if (breakOfRegister[n])
				on |= DR_ON << n * 2;
		_AX = DR_GET_CONTROL;
		callDevice();
		_CX |= DR_EXACT;
		_CX |= on;
		_AX = DR_SET_CONTROL;
		callDevice();
	}
}

void far stopHardwareBreaks(void)
{
	if (hasHardware) {
		_AX = DR_GET_CONTROL;
		callDevice();
		_CX = 0;
		_AX = DR_SET_CONTROL;
		callDevice();
	}
}

void far closeDriver(void)
{
	stopHardwareBreaks();
}

/* no: a register stops the program at once */
int far hardwareCounts(void)
{
	return 0;
}

/* the number of the breakpoint whose register has stopped the program; 0 when none has, and after a single step */
int far hardwareBreakReached(void)
{
	unsigned status;

	_AX = DR_GET_STATUS;
	callDevice();
	status = _CX;
	if (!(status & STATUS_STEP)) {
		int n;

		for (n = 0; n < DEBUG_REGISTERS; n++)
			if (status & 1 << n)
				return breakOfRegister[n];
	}
	return 0;
}

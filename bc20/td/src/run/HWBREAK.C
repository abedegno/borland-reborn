/* target: ovr085 */
/* tdw: seg041_0A92 */
/* td286: seg080 */
/* td286 bc30: seg084 */
/* opts: -mm -O -d -Y -Z */
/* td bc30: ovr087 */
/* HWBREAK.C: breakpoints in hardware. The driver for it is the device TDHDEBUG: a request is written to it, and the
   answer is read */
#include <io.h>
#include <fcntl.h>
#include "HWBREAK.H"

/* variables that the headers declare */
char hasHardware;
unsigned char hardwareIndex;

static char driverName[] = "TDHDEBUG";
static int driver = -1;			/* the open file */
static hardwareReply replyOfDriver;	/* the answer to HC_STATUS */

static hardwareStatus near pascal ask(hardwareRequest *request, hardwareReply *reply)
{
	if (_write(driver, request, sizeof(hardwareRequest)) != -1 && _read(driver, reply, sizeof(hardwareReply)) != -1)
		return reply->status;
	return HS_NO_HARDWARE;
}

void far pascal openHardwareDebugger(unsigned long whenItStops)
{
	hardwareRequest request;
	hardwareReply reply;

	if ((driver = open(driverName, O_RDWR | O_BINARY)) != -1) {
		request.command = HC_INSTALL;
		request.u.whenItStops = whenItStops;
		if (ask(&request, &reply) == HS_OK) {
			hasHardware = 1;
			request.command = HC_STATUS;
			ask(&request, &replyOfDriver);
#ifdef TD286				/* the program runs in the part in real mode, so that is where it is needed */
			setRealDriverFlag(replyOfDriver.u.about.flagSegment);
#else
			debugDriver = replyOfDriver.u.about.flagSegment;
#endif
		}
	}
}

/* the parts of a request that its command does not use are 0 in version 3.0 */
#ifdef BC30
#define START_REQUEST(r)	memset(&(r), 0, sizeof(hardwareRequest))
#else
#define START_REQUEST(r)
#endif

#ifdef BC30
int far pascal setInHardware(breakCondition *b)
#else
int far pascal setInHardware(breakpoint *b)
#endif
{
	hardwareStatus status;
	hardwareRequest request;
	hardwareReply reply;

	START_REQUEST(request);
	request.command = HC_SET;
	request.u.breaks.access = b->when.hardware.access;
	request.u.breaks.data = b->when.hardware.data;
	request.u.breaks.address = b->when.hardware.address;
	request.u.breaks.passCount = 1;
	request.u.breaks.unknown = 3;
	request.u.breaks.size = 1;
	request.u.breaks.mask = -1;
	if ((request.u.breaks.access == HA_INPUT || request.u.breaks.access == HA_OUTPUT || request.u.breaks.access == HA_PORT)
		&& request.u.breaks.address.match == HM_ANY)
		return -HS_NOT_POSSIBLE;
	if ((status = ask(&request, &reply)) == HS_OK)
		return reply.u.number;
	return -status;
}

#ifdef BC30
int far pascal watchMemoryBreak(breakCondition *b, int passCount)
#else
int far pascal watchMemoryBreak(breakpoint *b)
#endif
{
	hardwareRequest request;
	hardwareReply reply;

	START_REQUEST(request);
	request.command = HC_SET;
	request.u.breaks.access = HA_WRITE;
	request.u.breaks.address.match = HM_INSIDE;
	request.u.breaks.address.low = ((unsigned long)b->when.memory.at.segment << 4) + b->when.memory.at.offset;
	request.u.breaks.address.high = (unsigned long)request.u.breaks.address.low + b->when.memory.size - 1;
#ifdef BC30
	request.u.breaks.passCount = hardwareCounts() ? passCount : 1;
#else
	request.u.breaks.passCount = hardwareCounts() ? b->passCount : 1;
#endif
	request.u.breaks.size = 1;
	request.u.breaks.unknown = 3;
	request.u.breaks.mask = -1;
	request.u.breaks.data.match = HM_ANY;
	if (ask(&request, &reply) == HS_OK)
		return reply.u.number;
	return -1;
}

int far pascal dropHardwareBreak(int number)
{
	hardwareRequest request;
	hardwareReply reply;

	if (hasHardware) {
		START_REQUEST(request);
		request.command = HC_CLEAR;
		request.u.number = number;
		return ask(&request, &reply);
	}
	return HS_NO_HARDWARE;
}

static int near pascal giveCommand(int command)
{
	hardwareRequest request;
	hardwareReply reply;

	if (hasHardware) {
		request.command = command;
		return ask(&request, &reply);
	}
	return HS_NO_HARDWARE;
}

int far activateHardwareBreaks(void)
{
	return giveCommand(HC_ENABLE);
}

int far stopHardwareBreaks(void)
{
	return giveCommand(HC_DISABLE);
}

void far closeDriver(void)
{
	if (hasHardware) {
		giveCommand(HC_RESTORE);
		_close(driver);
	}
}

int far hardwareCounts(void)
{
	return replyOfDriver.u.about.canCount;
}

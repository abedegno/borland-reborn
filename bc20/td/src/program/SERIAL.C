/* target: seg003 */
/* tprof: ovr104 */
/* td286: seg069 */
/* td286 bc30: seg073 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: ovr112 */
/* tdw bc30: seg028_01A7 */
/* td bc30: seg003 */
/* SERIAL.C: the link to TDREMOTE over a serial port: packets come in by interrupt and go out by waiting. TDREMOTE and
   TDRF have the same file */
#include <dos.h>
#include "REMOTE.H"
#include "TOOLS.H"
#ifdef BC30
#include "CONFIG.H"
#include "NETBIOS.H"
#endif

/* the 8250's registers, from the port's address */
#define DATA		0	/* with DIVISOR on: the speed, low and high byte */
#define INTERRUPTS	1
#define LINE		3
#define DIVISOR		0x80
#define BITS8		3	/* 8 bits, 1 stop bit, no parity */
#define MODEM		4
#define DTR_RTS		3
#define OUT2		8	/* lets the interrupt through to the machine */
#define STATUS		5
#define RECEIVED	1
#define SENT		0x20

#define PIC		0x20	/* the interrupt controller: commands, and the mask after it */
#define END_INTERRUPT	0x20

#define SECOND		18	/* ticks */
#define TWO_MINUTES	2160

void far emptyHandler(void);

#ifdef BC30
char netOpen = 0;			/* there is a session of NETBIOS.C */
static char netFailed = 0;
#endif
static char noWait = 0;		/* the other side does not answer a packet's length */
static char irq = 4;
static int port = 0x3F8;
static void (far *whenReceived)(void) = emptyHandler;	/* called when a packet has come in */
static char timedOut = 0;
char linkOpen = 0;
#ifndef TD286
static char divisors[4] = { 12, 6, 3, 1 };
#endif

#if defined(BC30) && !defined(TD286)
static int nobodyUsesThisVariable;	/* TDRF's SERIAL.C has it, too */
static void interrupt (far *previousIrqHandler)();
static char gotOne;		/* a packet has come in */
static unsigned char previousControllerMask;	/* of the interrupt controller */
struct packet send, reply;
#else
static char gotOne;		/* a packet has come in */
struct packet send, reply;
static void interrupt (far *previousIrqHandler)();
static unsigned char previousControllerMask;	/* of the interrupt controller */
#ifdef BC30
static int nobodyUsesThisVariable;	/* TDRF's SERIAL.C has it, too */
#endif
#endif

void far emptyHandler(void)
{
}

static int near readPort(void)
{
	while (!(inportb(port + STATUS) & RECEIVED))
		;
	return inportb(port);
}

static void near pascal writePort(char c)
{
	while (!(inportb(port + STATUS) & SENT))
		;
	outportb(port, c);
}

/* the port's interrupt: the first byte of a packet has come. Takes the rest here and now */
void interrupt receive(void)
{
	unsigned char *p;
	unsigned n;

	p = (unsigned char *)&reply;
	if (!linkOpen)
		outportb(PIC, END_INTERRUPT);
	else {
		inportb(port + STATUS);
		*p++ = n = inportb(port);
		if (n > 0)
			writePort(0);
		if (n <= sizeof reply.data) {
			while (n--)
				*p++ = readPort();
			gotOne = 1;
		}
		outportb(PIC, END_INTERRUPT);
		(*whenReceived)();
	}
}

/* call F, in the interrupt, for every packet that comes in */
void far pascal setHandler(void (far *f)(void))
{
	whenReceived = f;
}

static void near startReceiving(void)
{
	outportb(port + MODEM, OUT2 | DTR_RTS);
	outportb(port + INTERRUPTS, RECEIVED);
	outportb(PIC + 1, inportb(PIC + 1) & ~(1 << irq));
}

#ifdef TD286
/* no link: TD286.EXE cannot work with another machine */
int far pascal openLink(int comPort, int speed)
{
	return 1;
}
#else
/* COMPORT is 0 or 1 for COM1 or COM2, SPEED 0 to 3 for 9600 to 115200 bits a second */
int far pascal openLink(int comPort, int speed)
{
	if (comPort == 1) {
		irq = 3;
		port = 0x2F8;
	}
	outportb(port + LINE, DIVISOR);
	outportb(port + DATA, divisors[speed]);
	outportb(port + DATA + 1, 0);
	outportb(port + LINE, BITS8);
	previousIrqHandler = getvect(irq + 8);
	*(void interrupt (far * far *)())(long)((irq + 8) * 4) = receive;
	debuggerVectors[OWN][(unsigned)(irq + 8)] = receive;
	previousControllerMask = inportb(PIC + 1);
	outportb(PIC + 1, inportb(PIC + 1) | 1 << irq);
	outportb(port + INTERRUPTS, 0);
	outportb(port + MODEM, DTR_RTS);
	inportb(port + DATA);			/* drop what is still in it */
	inportb(port + STATUS);
	inportb(port + DATA);
	inportb(port + DATA);
	inportb(port + DATA);
	startReceiving();
	linkOpen++;
	return 1;
}
#endif

void far closeLink(void)
{
	if (linkOpen) {
		linkOpen = 0;
#ifdef BC30
		if (linkKind == REMOTE_NETWORK)
			return;
#endif
		outportb(PIC + 1, previousControllerMask);
		outportb(port + INTERRUPTS, 0);
		outportb(port + MODEM, DTR_RTS);
		*(void interrupt (far * far *)())(long)((irq + 8) * 4) = previousIrqHandler;
	}
}

#ifdef BC30
#include "NETERROR.H"
#endif

/* has a packet come in since the last call? Over the network it waits for one */
int far havePacket(void)
{
	char got;

#ifdef BC30
	if (linkKind == REMOTE_NETWORK) {
		if (!receivePacket()) {
			netError(arrivedPacket.result);
			if (arrivedPacket.result == 0 && arrivedPacket.command == N_RECEIVE) {
				reply.length = arrivedPacket.length;
				/* bug (read, not run), only in TD286.EXE, as <mem.h> declares it for the others: _fmemcpy() is not declared here, so it gets near pointers and takes
				   the two offsets for one far pointer. The packet does not come into reply */
				_fmemcpy(reply.data, arrivedPacket.data, arrivedPacket.length);
				got = 1;
			} else
				got = 0;
		} else
			got = 0;
	} else
#endif
	{
		disable();
		got = gotOne;
		gotOne = 0;
		enable();
	}
	return got;
}

/* sends the packet in send */
void far transmitWholePacket(void)
{
	unsigned n;
	char *p;

	p = send.data;
	n = send.length;
#ifdef BC30
	if (linkKind == REMOTE_NETWORK) {
		netError(sendNet(p, n));
		return;
	}
#endif
	startReceiving();
	if (!timedOut) {
		writePort(n);
		if (n > 0 && !noWait) {		/* wait for the answer, but no longer than a second */
			long start;

			start = ticks();
			do
				if (havePacket())
					break;
			while (ticks() <= start + SECOND);
		}
		while (n--)
			writePort(*p++);
	}
}

/* waits for a packet, which is in reply then */
void far waitForReply(void)
{
	while (!timedOut && !havePacket())
		;
}

/* the same, but gives up after a second, or two minutes over a network */
void far waitReplyInOneSecond(void)
{
	long start;
#ifdef BC30
	int limit;
#else
#define limit	SECOND
#endif

	start = ticks();
#ifdef BC30
	if (linkKind == REMOTE_NETWORK)
		limit = TWO_MINUTES;
	else
		limit = SECOND;
#endif
	while (!timedOut && !havePacket())
		if (ticks() > start + limit) {
			timedOut++;
			fatal("Remote link timeout");
		}
}

/* from now on do not wait for the answer to a packet's length */
void far doWithoutWaiting(void)
{
	noWait++;
}

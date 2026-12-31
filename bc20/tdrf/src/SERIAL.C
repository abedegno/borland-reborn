/* opts: -mm -O -d */
/* opts30: -mm -O -Z -d */
/* SERIAL.C: the link over a serial port: packets come in by interrupt and go out by waiting */
#include <dos.h>
#include "REMOTE.H"
#ifdef BC30
#include <mem.h>
#include "NETBIOS.H"
#ifndef TFREMOTE
/* match: ports are read and written with the library's functions */
#undef inportb
#undef outportb
#endif
#endif

/* the serial ports' addresses */
#define COM1		0x3F8	/* interrupt request 4 */
#define COM2		0x2F8	/* 3 */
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
#define TWOMINUTES	2160

static void far noHandler(void);

#ifdef BC30
char netOpen = 0;
char netFailed = 0;
#endif
static char noWait = 0;		/* the other side does not answer a packet's length */
static char irq = 4;
static int port = COM1;
static void (far *handler)(void) = noHandler;	/* called when a packet has come in */
static char timedOut = 0;
static char linkOpen = 0;
static char divisors[4] = { 12, 6, 3, 1 };	/* of the clock, for 9600 to 115200 bits a second */

#ifdef BC30
/* match: the compiler puts these after send and reply, which REMOTE.H declares, and in the opposite order */
static int notUsed;
static void interrupt (far *oldVector)();
static char gotOne;		/* a packet has come in */
struct packet send, reply;
static unsigned char savedMask;	/* of the interrupt controller */
#else
/* match: the compiler puts these in the order of a sum over their names */
static char gotOne;		/* a packet has come in */
struct packet send, reply;
static void interrupt (far *oldVector)();
static unsigned char savedMask;	/* of the interrupt controller */
#endif

/* the handler when there is none */
static void far noHandler(void)
{
}

/* waits for a byte */
static int near readByte(void)
{
	while (!(inportb(port + STATUS) & RECEIVED))
		;
	return inportb(port);
}

/* waits until there is room, and sends a byte */
static void near pascal writeByte(char c)
{
	while (!(inportb(port + STATUS) & SENT))
		;
	outportb(port, c);
}

/* the port's interrupt: the first byte of a packet has come. Takes the rest here and now. */
static void interrupt receive(void)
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
			writeByte(0);
		if (n <= sizeof reply.data) {
			while (n--)
				*p++ = readByte();
			gotOne = 1;
		}
		outportb(PIC, END_INTERRUPT);
		(*handler)();
	}
}

/* not used by TDRF */
void far pascal setHandler(void (far *f)(void))
{
	handler = f;
}

/* lets the interrupts of the port through */
static void near startReceiving(void)
{
	outportb(port + MODEM, OUT2 | DTR_RTS);
	outportb(port + INTERRUPTS, RECEIVED);
	outportb(PIC + 1, inportb(PIC + 1) & ~(1 << irq));
}

/* opens the serial port: comPort is 0 for COM1, 1 for COM2, speed 0 to 3. Always returns 1 */
int far pascal openLink(int comPort, int speed)
{
	if (comPort == 1) {
		irq = 3;
		port = COM2;
	}
	outportb(port + LINE, DIVISOR);
	outportb(port + DATA, divisors[speed]);
	outportb(port + DATA + 1, 0);
	outportb(port + LINE, BITS8);
	oldVector = getvect(irq + 8);
	*(void interrupt (far * far *)())(long)((irq + 8) * 4) = receive;
	savedMask = inportb(PIC + 1);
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

/* the port and its interrupt as they were before */
void far closeLink(void)
{
	if (linkOpen) {
		linkOpen = 0;
#ifdef BC30
		if (options.link == NETWORK)
			return;
#endif
		outportb(PIC + 1, savedMask);
		outportb(port + INTERRUPTS, 0);
		outportb(port + MODEM, DTR_RTS);
		*(void interrupt (far * far *)())(long)((irq + 8) * 4) = oldVector;
	}
}

#ifdef BC30
#include "NETERROR.H"

/* has a packet come in since the last call? Over the network it waits for one */
int far received(void)
{
	char got;

	if (options.link == NETWORK) {
		if (!receivePacket()) {
			netError(arrivedPacket.result);
			if (arrivedPacket.result == 0 && arrivedPacket.command == N_RECEIVE) {
				reply.length = arrivedPacket.length;
				_fmemcpy(reply.data, arrivedPacket.data, arrivedPacket.length);
				got = 1;
			} else
				got = 0;
		} else
			got = 0;
	} else {
		disable();
		got = gotOne;
		gotOne = 0;
		enable();
	}
	return got;
}
#else
/* has a packet come in since the last call? */
int far received(void)
{
	char got;

	disable();
	got = gotOne;
	gotOne = 0;
	enable();
	return got;
}
#endif

/* sends the packet in send */
void far sendPacket(void)
{
	unsigned n;
	long start;
	char *p;

	p = send.data;
	n = send.length;
#ifdef BC30
	if (options.link == NETWORK) {
		netError(sendNet(p, n));
		return;
	}
#endif
	startReceiving();
	if (!timedOut) {
		writeByte(n);
		if (n > 0 && !noWait) {		/* wait for the answer, but no longer than a second */
			start = ticks();
			do
				if (received())
					break;
			while (ticks() <= start + SECOND);
		}
		while (n--)
			writeByte(*p++);
	}
}

/* waits for a packet, which is in reply then */
void far waitReply(void)
{
	while (!timedOut && !received())
		;
}

/* the same, but gives up after a second, or two minutes over a network; not used by TDRF */
void far waitSecond(void)
{
	long start;
#ifdef BC30
	int limit;
#else
#define limit	SECOND
#endif

	start = ticks();
#ifdef BC30
	if (options.link == NETWORK)
		limit = TWOMINUTES;
	else
		limit = SECOND;
#endif
	while (!timedOut && !received())
		if (ticks() > start + limit) {
			timedOut++;
			fatal("Remote link timeout");
		}
}

/* from now on sendPacket() does not wait for the answer to a packet's length. TDRF does not use it */
void far setNoWait(void)
{
	noWait++;
}

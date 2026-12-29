/* opts: -ms -2 -WS -O -d -Fc */
/* SERIAL.C: the link over a serial port, through Windows's driver. A packet is its length and then the data.
   The one who gets a length normally answers it with a byte before the data are sent. WREMOTE waits for
   that byte but does not give one */
#include <windows.h>
#include "WREMOTE.H"

/* the serial ports' addresses */
#define COM1		0x3F8
#define COM2		0x2F8
/* the 8250's registers, from the port's address */
#define DATA		0	/* with DIVISOR on: the speed, low and high byte */
#define INTERRUPTS	1
#define LINE		3
#define DIVISOR		0x80
#define BITS8		3	/* 8 bits, 1 stop bit, no parity */

#define QUEUE		256	/* the driver's queues */
#define NO_BYTE		(-1)

#define READ_QUEUE	1	/* for FlushComm() */

static DCB settings = { 0 };
static int missing = 0;		/* bytes of the packet that are still to come */
static char gotOne = 0;		/* a packet has come in */
static void (*packetHandler)(void) = NULL;
static char portName[] = "COM1";

static char *next;		/* where the packet's data go */
unsigned comPort;
struct packet request, reply;

void outportb(int port, unsigned char value);

/* speed: baud, or what WRSETUP stores for its buttons. The two highest, which Windows's driver
   does not know, are set in the port itself. bug: OpenComm()'s errors are negative
   numbers, but Id is an unsigned byte. It does no harm, as SetCommState() fails then. */
int openLink(unsigned speed, int port)
{
	int base;

	comPort = port;
	portName[3] = port + '0';
	settings.Id = OpenComm(portName, QUEUE, QUEUE);
	if (settings.Id >= 0) {
		if (speed == 1)
			speed = 9600;
		else if (speed == 2)
			speed = 19200;
		settings.BaudRate = speed < 9600 ? 9600 : speed;
		settings.ByteSize = 8;
		settings.fBinary = 1;
		if (SetCommState(&settings) == 0) {
			flushLink();
			if (speed == 3 || speed == 4) {
				base = port == 1 ? COM1 : COM2;
				outportb(base + LINE, DIVISOR);
				outportb(base + DATA, speed == 4 ? 1 : 3);
				outportb(base + INTERRUPTS, 0);
				outportb(base + LINE, BITS8);
			}
			return 1;
		}
	}
	return 0;
}

/* the end of the link */
void closeLink(void)
{
	CloseComm(settings.Id);
}

/* one byte */
void sendByte(char c)
{
	WriteComm(settings.Id, &c, 1);
}

/* a byte that has come in, or NO_BYTE */
int receiveByte(void)
{
	unsigned char c[1];

	if (ReadComm(settings.Id, c, 1) == 0)
		return NO_BYTE;
	return c[0];
}

/* drops what has come in */
void flushLink(void)
{
	FlushComm(settings.Id, READ_QUEUE);
}

/* sends reply */
void sendPacket(void)
{
	unsigned length;

	length = reply.length;
	sendByte(length);
	if (length > 0)
		while (receiveByte() == NO_BYTE)
			;
	WriteComm(settings.Id, reply.data, length);
}

/* the function to call when a packet has come in */
void setHandler(void (*handler)(void))
{
	packetHandler = handler;
}

/* Takes what has come in; the data of a packet only when all are there. bug: when more bytes wait than the
   packet still needs, it is never taken; and a length above 129 writes past request */
void poll(void)
{
	COMSTAT state;

	GetCommError(settings.Id, &state);
	if (state.cbInQue < 0) {	/* bug: never true, it is unsigned */
		GetCommEventMask(settings.Id, -1);
		state.cbInQue = -state.cbInQue;
	}
	if (state.cbInQue > 0) {
		if (missing == 0) {
			next = (char *)&request;
			*next++ = missing = receiveByte();
			state.cbInQue--;
		}
		if (missing > 0 && state.cbInQue == missing) {
			ReadComm(settings.Id, next, missing);
			missing = 0;
		}
		if (missing == 0) {
			if (packetHandler)
				(*packetHandler)();
			else
				gotOne++;
		}
	}
}

/* has a packet come in? It is in request */
int received(void)
{
	if (gotOne) {
		gotOne = 0;
		return 1;
	}
	poll();
	return 0;
}

/* waits for a packet */
void waitPacket(void)
{
	while (!received())
		;
}

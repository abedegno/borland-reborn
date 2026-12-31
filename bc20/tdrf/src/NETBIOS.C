/* opts30: -mm -O -Z -d */
/* td286 bc30: seg111 */
/* td286 opts: -TjNOSMART */
/* td bc30: seg046 */
/* NETBIOS.C: the link over a network, new in Borland C++ 3.0: a session between two names, made with NetBIOS.
   Most functions give NetBIOS's return code; SERIAL.C's netError() has their texts. TDREMOTE has this module, too, and the debuggers */
#include <mem.h>
#include <string.h>
#include <dos.h>
#ifndef TD286
#include "REMOTE.H"
#endif
#include "NETBIOS.H"

/* commands, with N_RECEIVE in NETBIOS.H. Each comes back when it is done, but with NOWAIT at once */
#define N_CALL		0x10	/* begin a session with a name that listens */
#define N_LISTEN	0x11
#define N_HANGUP	0x12
#define N_SEND		0x14
#define N_ADDNAME	0x30
#define N_DELETENAME	0x31
#define N_RESET		0x32
#define N_NONE		0x7F	/* no command: a NetBIOS that is there says so */
#define NOWAIT		0x80

#define NETBIOS		0x5C	/* the interrupt */
#define GETVECT		0x35	/* DOS: the address of an interrupt's handler, in es:bx */
#define ROMSEG		0xF000

#define SESSIONS	2	/* as many as N_RESET asks for */
#define COMMANDS	32	/* at the same time */
#define SESSION_CLOSED	0x0A	/* return codes */
#define SESSION_BAD	8
#define SESSION_BROKEN	0x18
#define TIMED_OUT	5
#define INCOMPLETE	6
#define FAILED		0xFF	/* not one of NetBIOS's */

/* a NetBIOS control block */
struct ncb {
	unsigned char command;
	unsigned char result;
	unsigned char session;
	unsigned char name;		/* its number */
	char far *buffer;
	unsigned length;
	char remote[NAMELEN];
	char local[NAMELEN];
	unsigned char receiveTimeout;	/* in half seconds; 0 is for ever */
	unsigned char sendTimeout;
	void interrupt (far *done)();	/* called at the end of a command with NOWAIT */
	unsigned char adapter;
	unsigned char finished;
	char reserved[14];
};

static char inSession = 0;
static char listening = 0;	/* listenFor() has not been answered */

/* match: Borland C++ puts these in the opposite order, and Turbo C, for TD286.EXE, in the order of a sum over their names */
struct netPacket arrivedPacket;
static char packetBuffer[NETDATA];
static struct {
	char local[NAMELEN + 1];
	char remote[NAMELEN + 1];
	unsigned char number;
} ourSession;
static struct ncb listenBlock;
static struct ncb answeredBlock;
static struct ncb callBlock;

#ifdef TD286				/* Turbo C 2.01's library has none */
void far * far _fmemcpy(void far *to, void far *from, unsigned n)
{
	asm	push	ds
	asm	push	es
	asm	mov	cx, n
	asm	jcxz	done
	asm	cld
	asm	les	di, to
	asm	lds	si, from
	asm	rep	movsb
done:
	asm	pop	es
	asm	pop	ds
	return to;
}
#endif

unsigned char far hangUp(void);
unsigned char far receiveBlock(void);

static void far clearBlock(struct ncb *block)
{
	memset(block, 0, sizeof *block);
}

/* bug: the 0 after a name of 16 characters goes into what comes after it, in a control block the first byte of the
   other name or a timeout */
static void far setName(char *to, char *name)
{
	memset(to, 0, NAMELEN);
	strcpy(to, name);
}

/* ends the session */
int far endSession(void)
{
	int result;

	result = hangUp();
	if (result == 0 || result == SESSION_CLOSED || result == SESSION_BAD || result == SESSION_BROKEN)
		inSession = 0;
	return result;
}

/* waits for a packet, which is in arrivedPacket then. FAILED when it is not a good one */
unsigned char far receivePacket(void)
{
	unsigned char result;

	result = receiveBlock();
	if (!result)
		switch (arrivedPacket.result) {
		case TIMED_OUT:
			if (arrivedPacket.command != N_SEND)
				break;
		case SESSION_CLOSED:
		case SESSION_BROKEN:
			inSession = 0;
			return FAILED;
		case INCOMPLETE:
			if (arrivedPacket.command == N_RECEIVE)
				return FAILED;
			break;
		default:
			break;
		}
	return result;
}

/* a session has begun: keeps its names and number */
static void far begin(struct ncb *block)
{
	memset(&ourSession, 0, sizeof ourSession);
	setName(ourSession.local, block->local);
	setName(ourSession.remote, block->remote);
	ourSession.number = block->session;
	inSession = 1;
}

/* gives NetBIOS a command */
static unsigned char far netbios(struct ncb *block)
{
	union REGS in, out;
	struct SREGS segs;

	block->adapter = 0;
	segread(&segs);
	segs.es = FP_SEG((struct ncb far *)block);
	in.x.bx = FP_OFF((struct ncb far *)block);
	int86x(NETBIOS, &in, &out, &segs);
	return block->result;
}

/* NO_COMMAND when there is a NetBIOS, FAILED when nothing but the BIOS has the interrupt */
unsigned char far findNetbios(void)
{
	union REGS in, out;
	struct SREGS segs;
	struct ncb block;

	clearBlock(&block);
	segread(&segs);
	in.h.ah = GETVECT;
	in.h.al = NETBIOS;
	intdosx(&in, &out, &segs);
	switch (segs.es) {
	case 0:
		return FAILED;
	case ROMSEG:
		return FAILED;
	}
	block.command = N_NONE;
	return netbios(&block);
}

/* ends all sessions of this machine and makes it forget its names */
unsigned char far resetAdapter(void)
{
	struct ncb block;

	clearBlock(&block);
	block.command = N_RESET;
	block.session = SESSIONS;
	block.name = COMMANDS;
	return netbios(&block);
}

/* gives this machine a name on the network */
unsigned char far addName(char *name)
{
	struct ncb block;

	clearBlock(&block);
	block.command = N_ADDNAME;
	setName(block.local, name);
	return netbios(&block);
}

/* NetBIOS calls this with the block in es:bx when somebody has answered listenFor() */
static void interrupt onAnswer(unsigned bp, unsigned di, unsigned si, unsigned ds, unsigned es, unsigned dx,
	unsigned cx, unsigned bx)
{
	struct ncb far *block;

	block = MK_FP(es, bx);
	_fmemcpy(&answeredBlock, block, sizeof answeredBlock);
	if (!answeredBlock.result)
		begin(&answeredBlock);
	listening = 0;
}

/* waits in the background for anybody who calls name. 0 when there is a session, FAILED when it waits already */
unsigned char far listenFor(char *name, char receiveTimeout, char sendTimeout)
{
	if (listening)
		return FAILED;
	if (inSession)
		return 0;
	listening = 1;
	clearBlock(&listenBlock);
	listenBlock.command = N_LISTEN | NOWAIT;
	setName(listenBlock.local, name);
	setName(listenBlock.remote, "*");
	listenBlock.receiveTimeout = receiveTimeout;
	listenBlock.sendTimeout = sendTimeout;
	listenBlock.done = MK_FP(FP_SEG(onAnswer), FP_OFF(onAnswer));
	return netbios(&listenBlock);
}

/* begins a session with the machine that has the name remote */
unsigned char far callName(char *local, char *remote, char receiveTimeout, char sendTimeout)
{
	unsigned char result;

	clearBlock(&callBlock);
	callBlock.command = N_CALL;
	setName(callBlock.local, local);
	setName(callBlock.remote, remote);
	callBlock.receiveTimeout = receiveTimeout;
	callBlock.sendTimeout = sendTimeout;
	result = netbios(&callBlock);
	if (!result)
		begin(&callBlock);
	return result;
}

unsigned char far hangUp(void)
{
	struct ncb block;

	clearBlock(&block);
	block.command = N_HANGUP;
	block.session = ourSession.number;
	netbios(&block);
	return block.result;
}

/* sends length bytes, at most NETDATA */
unsigned char far sendNet(char far *data, int length)
{
	struct ncb block;

	clearBlock(&block);
	block.command = N_SEND;
	block.session = ourSession.number;
	block.buffer = packetBuffer;
	_fmemcpy(block.buffer, data, length);
	block.length = length;
	netbios(&block);
	return block.result;
}

/* waits for a packet, whatever is in it */
unsigned char far receiveBlock(void)
{
	struct ncb block;
	int result;

	clearBlock(&block);
	block.command = N_RECEIVE;
	block.session = ourSession.number;
	block.buffer = packetBuffer;
	block.length = NETDATA;
	result = netbios(&block);
	if (result == 0) {
		_fmemcpy(arrivedPacket.data, block.buffer, block.length);
		arrivedPacket.length = block.length;
		arrivedPacket.result = block.result;
		arrivedPacket.command = block.command;
	}
	return result;
}

/* gives up a name that addName() has made */
unsigned char far deleteName(char *name)
{
	struct ncb block;

	clearBlock(&block);
	block.command = N_DELETENAME;
	setName(block.local, name);
	return netbios(&block);
}

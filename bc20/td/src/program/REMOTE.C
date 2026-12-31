/* target: ovr162 */
/* tprof: ovr127 */
/* tprof bc30: ovr136 */
/* td286: seg048 */
/* td286 bc30: seg050 */
/* opts: -mm -O -d -Y -Z */
/* td bc30: ovr169 */
/* tdw bc30 behind: SWITCH */
/* REMOTE.C: the requests to TDREMOTE, or to WREMOTE for a Windows program, on the other machine; Turbo Profiler has TFREMOTE
   there. SERIAL.C has the link itself. A request goes out in send, and the answer comes in reply. ../tdremote and ../wremote
   have the other end.
   Turbo Debugger for Windows has no other machine, but 7 bytes of uninitialised data in 3.0 stand where the variables of this
   source would be, so it was part of the link without its functions (inferred) */
#if defined(TDW) && defined(BC30)
#include "REMOTE.H"

address programStart;
unsigned char remoteCpu;
char unusedInRemote;			/* stoppedBySysreq in the other programs; here DEBUG.C has that */
char remoteHasFpu;
#else
#include <io.h>
#include <fcntl.h>
#include "FILES.H"
#include "RUN.H"
#include "SYMBOLS.H"
#include "SYMLOAD.H"
#include "WINPROG.H"
#include "REMOTE.H"
#include "TOOLS.H"
#if defined(PROFILER) || defined(BC30)
#include "CONFIG.H"
#endif
#ifdef BC30
#include "NETBIOS.H"
#endif
#ifdef TD286
#include "PROTECT.H"
#endif

#define COMMAND		send.data[0]
#define ARGUMENTS(type)	((type *)(send.data + 1))	/* what follows the command */
#define ANSWER(type)	(*(type *)reply.data)

#define HELLO_TICKS	10		/* between the empty packets that ask whether somebody is there */
#define FILE_PART	128		/* bytes of a file in a packet */
#define MEMORY_PART	122		/* bytes of memory in a packet */

/* the arguments of requests */
struct memoryArguments {
	unsigned char length;
	address at;
	char data[1];			/* R_WRITEMEMORY */
};
struct portArguments {
	int port;
	char isWord;
	int value;			/* R_WRITEPORT */
};
struct fillArguments {
	address at;
	unsigned length;
	char value;
};
struct moveArguments {
	address from, to;
	unsigned length;
};
struct fileArguments {
	long time;
	char name[1];
};
struct handleArguments {
	int handle;
	char isLocal;
};
struct moduleArguments {		/* R_PROCADDRESS */
	int module, number;
};
struct segmentArguments {		/* R_SELECTOR */
	int number, module;
};
#ifdef BC30
struct descriptor {			/* the answer to R_DESCRIPTOR */
	unsigned rights, limit;
};
#endif
struct listArguments {
	char what;			/* LIST_ */
	int handle;
};

#ifdef PROFILER
struct timerArguments {
	int rate;
	char mode;			/* MODE_. TFREMOTE only looks whether it is 0 */
};
#endif

/* answers */
struct hello {
	char mark;			/* R_HELLO */
	unsigned char cpu;
	char fpu;
	char version;
};
#define VERSION_DOS	2		/* TDREMOTE */
#define VERSION_WINDOWS	3		/* WREMOTE. It does not answer the length of a packet */
struct loaded {
	int result;			/* LOAD_, a number of DOS, or TELL_ */
	unsigned psp;
	char fpu;
};
struct stopped {			/* why the program has stopped, and what WREMOTE tells without a request */
	int reason;			/* PS_ or TELL_ */
	int unused;
	char fpu;
	int codes[2];			/* of PS_EXCEPTION */
	char sysreq;
	int module;			/* TELL_LOADED, TELL_UNLOADED: its handle; TELL_START: its number */
	char isLibrary;			/* TELL_LOADED: the program itself is loaded already */
	char unused2;
	char text[1];
};
struct line {
	char isLast;			/* and then there is no text */
	char text[1];
};

#if (!defined(PROFILER) || defined(BC30)) && !defined(TD286)
static char endInstructions[4] = { 0xB4, 0x4C, 0xCD, 0x21 };	/* mov ah, 4Ch; int 21h */
#endif

#if (!defined(PROFILER) || defined(BC30)) && !defined(TD286)
address programStart;
#endif
unsigned char remoteCpu;
#if (!defined(PROFILER) || defined(BC30)) && !defined(TD286)
char stoppedBySysreq;
#endif
char remoteHasFpu;

static void near acknowledge(void)
{
	send.length = 0;
	transmitWholePacket();
}

void far pascal commandRemote(char command)
{
	send.length = 1;
	COMMAND = command;
	transmitWholePacket();
}

void far awaitHello(void)
{
#ifdef BC30
	char asked = 0;

#endif
#if defined(BC30) && !defined(TD286)
	for (;;) {
		if (ctrlBreakHit)
			fatal("\nInterrupted");
		if (useRemote != REMOTE_NETWORK || !asked++)
			acknowledge();
		waitTicks(HELLO_TICKS);
		if (havePacket() && ANSWER(struct hello).mark == R_HELLO) {
			remoteCpu = ANSWER(struct hello).cpu;
			remoteHasFpu = ANSWER(struct hello).fpu;
			if (ANSWER(struct hello).version != VERSION_DOS)
				if (ANSWER(struct hello).version == VERSION_WINDOWS)
					doWithoutWaiting();
				else
					fatal("Wrong version of remote driver");
			break;
		}
	}
#else
	do {
		if (ctrlBreakHit)
			fatal("\nInterrupted");
#ifdef BC30
		if (useRemote != REMOTE_NETWORK || !asked++)
#endif
			acknowledge();
		waitTicks(HELLO_TICKS);
	} while (!havePacket() || ANSWER(struct hello).mark != R_HELLO);
	remoteCpu = ANSWER(struct hello).cpu;
	remoteHasFpu = ANSWER(struct hello).fpu;
	if (ANSWER(struct hello).version != VERSION_DOS)
		if (ANSWER(struct hello).version == VERSION_WINDOWS)
			doWithoutWaiting();
		else
			fatal(BY_VERSION("Wrong version of TDREMOTE", "Wrong version of remote driver"));
#endif
}

char far pascal getByteFromRemote(address *from)
{
	send.length = 6;
	COMMAND = R_READMEMORY;
	ARGUMENTS(struct memoryArguments)->length = 1;
	ARGUMENTS(struct memoryArguments)->at = *from;
	transmitWholePacket();
	waitReplyInOneSecond();
	return ANSWER(char);
}

void far pascal writeRemoteByteTo(address *to, char c)
{
	send.length = 7;
	COMMAND = R_WRITEMEMORY;
	ARGUMENTS(struct memoryArguments)->length = 1;
	ARGUMENTS(struct memoryArguments)->at = *to;
	ARGUMENTS(struct memoryArguments)->data[0] = c;
	transmitWholePacket();
	waitReplyInOneSecond();
}

void far readRemoteState(void)
{
	send.length = 1;
	COMMAND = R_READREGS;
	transmitWholePacket();
	waitReplyInOneSecond();
	regsOfDebuggee = ANSWER(struct regs);
#ifndef PROFILER
	if (remoteHasFpu) {
		send.length = 1;
		COMMAND = R_READFPU;
		transmitWholePacket();
		waitReplyInOneSecond();
		savedFpu = ANSWER(fpuState);
	}
#endif
}

void far sendProgramState(void)
{
	send.length = sizeof(struct regs) + 2;		/* one byte more than is needed */
	COMMAND = R_WRITEREGS;
	*ARGUMENTS(struct regs) = regsOfDebuggee;
	transmitWholePacket();
	waitReplyInOneSecond();
#ifndef PROFILER
	if (remoteHasFpu) {
		send.length = sizeof(fpuState) + 2;
		COMMAND = R_WRITEFPU;
		*ARGUMENTS(fpuState) = savedFpu;
		transmitWholePacket();
		waitReplyInOneSecond();
	}
#endif
}

long far pascal remoteStampOfFile(char *path)
{
	send.length = strlen(path) + 3;
	COMMAND = R_FILETIME;
	strcpy(ARGUMENTS(char), nameIn(path));
	transmitWholePacket();
	waitForReply();
	return ANSWER(long);
}

#if defined(PROFILER) && !defined(BC30) || defined(TD286)
void far killRemoteProgram(void)
{
	commandRemote(R_ENDPROGRAM);
	waitReplyInOneSecond();
}
#else
/* A Windows program is not simply ended: it runs once more, to a call of DOS's function 4Ch that is written over the place
   where it was loaded, so that Windows cleans up behind it */
void far killRemoteProgram(void)
{
	char answer;
	char goOn;
	int state;

	if (windowsProgram && linkOpen && programState != PS_ENDED && programState != PS_NONE) {
		goOn = 1;
		programCounter = programStart;
		regsOfDebuggee.flags.trap = 0;
		sendProgramState();
		writeBlock(endInstructions, &programCounter, sizeof endInstructions);
		do {
			if (goOn)
				runRemote();
			waitReplyInOneSecond();
			programState = ANSWER(char);
			answer = whatArrived();
			goOn = answer == AR_GO_ON;
		} while (answer != AR_STOPPED);
	}
	commandRemote(R_ENDPROGRAM);
	if (isWindows()) {
		state = programState;
		do {
			waitReplyInOneSecond();
			programState = ANSWER(char);
			answer = whatArrived();
		} while (answer != AR_STOPPED);
		programState = state;
	} else
		waitReplyInOneSecond();
}
#endif

void far emptyRemoteProgram(void)
{
	commandRemote(R_NEWPROGRAM);
	waitReplyInOneSecond();
}

int far pascal upload(char *path)
{
	long left;
	int n;
	int file;

	file = open(path, O_RDONLY | O_BINARY);
	if (file < 0)
		return 0;
	send.length = strlen(path) + 6;
	COMMAND = R_RECEIVEFILE;
	ARGUMENTS(struct fileArguments)->time = fileTime(path);
	strcpy(ARGUMENTS(struct fileArguments)->name, nameIn(path));
	transmitWholePacket();
	waitForReply();
	left = findSymbolsPosition(file);
	lseek(file, 0L, SEEK_SET);
	while (left > 0) {
		n = FILE_PART;
		if (n > left)
			n = left;
		send.length = n + 1;
		read(file, ARGUMENTS(char), n);
		transmitWholePacket();
		waitForReply();
		left -= n;
	}
	close(file);
	acknowledge();
	waitForReply();
	return ANSWER(char);
}

#if defined(PROFILER) && !defined(BC30) || defined(TD286)
int far pascal loadProgramRemote(char *path, char *arguments, unsigned *psp)
{
	int result;
	char *name;

	name = nameIn(path);
	COMMAND = R_LOAD;
	send.length = strlen(name) + strlen(arguments) + 7;
	strcpy(ARGUMENTS(char), name);
	strcpy(ARGUMENTS(char) + strlen(name) + 1, arguments);
	transmitWholePacket();
	waitForReply();
	result = ANSWER(struct loaded).result;
	remoteHasFpu = ANSWER(struct loaded).fpu;
	*psp = ANSWER(struct loaded).psp;
	return result;
}
#else
int far pascal loadProgramRemote(char *path, char *arguments, unsigned *psp)
{
	int users;
	int result;
	char *name;

	name = nameIn(path);
	if (isWindows())
		users = emulatorUses();
	COMMAND = R_LOAD;
	send.length = strlen(name) + strlen(arguments) + 7;
	strcpy(ARGUMENTS(char), name);
	strcpy(ARGUMENTS(char) + strlen(name) + 1, arguments);
	transmitWholePacket();
	do {
		waitForReply();
		result = ANSWER(struct loaded).result;
		switch (result) {
		case TELL_MESSAGE:
			remoteConsole(0);
			break;
		case TELL_QUESTION:
			answerChoice(remoteConsole(1));
			break;
		case TELL_START:
			tellStop();
			break;
		case TELL_LOADED:
			moduleArrived();
			break;
		case TELL_UNLOADED:
			forgetLibrary();
			break;
		case TELL_END:
			toldThatEnd();
			break;
		}
	} while (result >= TELL_MESSAGE);
	remoteHasFpu = ANSWER(struct loaded).fpu;
	*psp = ANSWER(struct loaded).psp;
	if (result == 0) {
		readRemoteState();
		programStart = programCounter;
	}
	if (isWindows())
		emulatorInUse = emulatorUses() > users;
	return result;
}
#endif

void far pascal reportOverlays(void far *hook)
{
	COMMAND = R_OVERLAYHOOK;
	send.length = 5;
	*ARGUMENTS(void far *) = hook;
	transmitWholePacket();
	waitReplyInOneSecond();
}

void far runRemote(void)
{
	commandRemote(R_RUN);
}

void far remoteStop(void)
{
	commandRemote(R_STOP);
}

static void far pascal writePort(int port, int value, char isWord)
{
	COMMAND = R_WRITEPORT;
	ARGUMENTS(struct portArguments)->isWord = isWord;
	ARGUMENTS(struct portArguments)->port = port;
	ARGUMENTS(struct portArguments)->value = value;
	send.length = 6;
	transmitWholePacket();
	waitReplyInOneSecond();
}

void far outputRemoteByte(int port, unsigned char value)
{
	writePort(port, value, 0);
}

void far outRemotePortInt(int port, int value)
{
	writePort(port, value, 1);
}

static int far pascal readPort(int port, char isWord)
{
	COMMAND = R_READPORT;
	ARGUMENTS(struct portArguments)->isWord = isWord;
	ARGUMENTS(struct portArguments)->port = port;
	send.length = 4;
	transmitWholePacket();
	waitReplyInOneSecond();
	if (!isWord)
		ANSWER(int) &= 0xFF;
	return ANSWER(int);
}

int far inPortByte(int port)
{
	return readPort(port, 0);
}

int far readRemotePort(int port)
{
	return readPort(port, 1);
}

void far pascal fillRemote(address to, char c, int n)
{
	ARGUMENTS(struct fillArguments)->at = to;
	ARGUMENTS(struct fillArguments)->length = n;
	ARGUMENTS(struct fillArguments)->value = c;
	COMMAND = R_FILLMEMORY;
	send.length = 8;
	transmitWholePacket();
	waitForReply();
}

void far pascal remoteMoveBytes(address to, address from, int n)
{
	ARGUMENTS(struct moveArguments)->from = from;
	ARGUMENTS(struct moveArguments)->to = to;
	ARGUMENTS(struct moveArguments)->length = n;
	COMMAND = R_MOVEMEMORY;
	send.length = 11;
	transmitWholePacket();
	waitForReply();
}

/* TDREMOTE's answer is a memoryInfo. WREMOTE's has only 18 bytes with another meaning */
void far pascal readMemoryInfo(memoryInfo *to)
{
	commandRemote(R_MEMORYINFO);
	waitReplyInOneSecond();
	*to = ANSWER(memoryInfo);
}

/* bug (read, not run): a packet has 122 bytes, but the address goes on by 7 paragraphs, which are 112. So each part is
   written over the last 10 bytes of the one before, and everything behind it lies too low */
int far pascal sendRemoteBytes(int file, address to, long n)
{
	int part;

	while (n > 0) {
		part = n < MEMORY_PART ? n : MEMORY_PART;
		if (read(file, ARGUMENTS(struct memoryArguments)->data, part) != part)
			return -1;
		send.length = part + 6;
		COMMAND = R_WRITEMEMORY;
		ARGUMENTS(struct memoryArguments)->length = part;
		ARGUMENTS(struct memoryArguments)->at = to;
		transmitWholePacket();
		waitReplyInOneSecond();
		n -= MEMORY_PART;
		to.segment += MEMORY_PART >> 4;
	}
	return 1;
}

/* bug (read, not run): as in sendRemoteBytes(): the file gets 10 bytes twice after each 122 */
int far pascal copyToDisk(int file, address from, long n)
{
	int part;

	while (n > 0) {
		part = n < MEMORY_PART ? n : MEMORY_PART;
		send.length = 6;
		COMMAND = R_READMEMORY;
		ARGUMENTS(struct memoryArguments)->length = part;
		ARGUMENTS(struct memoryArguments)->at = from;
		transmitWholePacket();
		waitReplyInOneSecond();
		if (write(file, reply.data, part) != part)
			return -1;
		n -= MEMORY_PART;
		from.segment += MEMORY_PART >> 4;
	}
	return 1;
}

void far breakSession(void)
{
	commandRemote(R_QUIT);
}

void far makeResidentRemote(void)
{
	commandRemote(R_RESIDENT);
}

#ifdef PROFILER
/* the requests that only TFREMOTE knows. It sets its timer to so many ticks a second */
void far askTicks(int rate)
{
	send.length = 4;
	COMMAND = R_TIMER;
	ARGUMENTS(struct timerArguments)->rate = rate;
	ARGUMENTS(struct timerArguments)->mode = profileMode;
	transmitWholePacket();
	waitReplyInOneSecond();
}

/* TFREMOTE times the calls of an interrupt from now on */
void far countInterruptCalls(int number)
{
	COMMAND = R_HOOK;
	*ARGUMENTS(char) = number;
	send.length = 2;
	transmitWholePacket();
	waitReplyInOneSecond();
}

void far finishCounting(int number)
{
	COMMAND = R_UNHOOK;
	*ARGUMENTS(char) = number;
	send.length = 2;
	transmitWholePacket();
	waitReplyInOneSecond();
}
#endif

#if (!defined(PROFILER) || defined(BC30)) && !defined(TD286)
int far whatArrived(void)
{
	char result;

	result = AR_STOPPED;
	switch (programState) {
	case PS_EXCEPTION:
		exceptionNumber = ANSWER(struct stopped).codes[0];
		errorCode = ANSWER(struct stopped).codes[1];
		break;
	case TELL_MESSAGE:
		remoteConsole(0);
		result = AR_GO_ON;
		break;
	case TELL_QUESTION:
		answerChoice(remoteConsole(1));
		result = AR_GO_ON;
		break;
	case PS_MODULE:
		if (stopsAtStart(1)) {
			readRemoteState();
			loadSymbolsFor(programCs);
			programState = PS_MODULE;
		} else
			result = AR_GO_ON;
		break;
	case TELL_START:
		tellStop();
		result = AR_ANSWERED;
		break;
	case TELL_LOADED:
		moduleArrived();
		result = AR_ANSWERED;
		break;
	case TELL_UNLOADED:
		forgetLibrary();
		result = AR_ANSWERED;
		break;
	case TELL_END:
		toldThatEnd();
		result = AR_ANSWERED;
		break;
	}
	return result;
}

void far * far blockOfHandle(int handle, int isLocal)
{
	COMMAND = R_TRANSLATE;
	ARGUMENTS(struct handleArguments)->handle = handle;
	ARGUMENTS(struct handleArguments)->isLocal = isLocal;
	send.length = 4;
	transmitWholePacket();
	waitReplyInOneSecond();
	return ANSWER(void far *);
}

void far procedureOfWindow(int window, address *to)
{
	COMMAND = R_WINDOWPROC;
	*ARGUMENTS(int) = window;
	send.length = 3;
	transmitWholePacket();
	waitReplyInOneSecond();
	*to = ANSWER(address);
}

#ifdef BC30
void far describeSelector(unsigned selector, unsigned *rights, unsigned *limit)
{
	COMMAND = R_DESCRIPTOR;
	*ARGUMENTS(unsigned) = selector;
	send.length = 3;
	transmitWholePacket();
	waitReplyInOneSecond();
	*rights = ANSWER(struct descriptor).rights;
	*limit = ANSWER(struct descriptor).limit;
}
#endif

void far procedureThere(int module, int number, address *to)
{
	COMMAND = R_PROCADDRESS;
	ARGUMENTS(struct moduleArguments)->module = module;
	ARGUMENTS(struct moduleArguments)->number = number;
	send.length = 5;
	transmitWholePacket();
	waitReplyInOneSecond();
	*to = ANSWER(address);
}

/* calls VISIT for each line of a list. HANDLE is only used with LIST_GLOBAL */
void far getLines(int what, int handle, void (far *visit)(char *line))
{
	COMMAND = R_LIST;
	ARGUMENTS(struct listArguments)->what = what;
	ARGUMENTS(struct listArguments)->handle = handle;
	send.length = 4;
	transmitWholePacket();
	for (;;) {
		waitReplyInOneSecond();
		if (ANSWER(struct line).isLast)
			break;
		visit(ANSWER(struct line).text);
		acknowledge();
	}
}

void far answerChoice(char key)
{
	COMMAND = R_SELECT;
	send.length = 2;
	*ARGUMENTS(char) = key;
	transmitWholePacket();
	waitReplyInOneSecond();
	readRemoteState();
}

int far moduleSegment(int number, int module)
{
	COMMAND = R_SELECTOR;
	ARGUMENTS(struct segmentArguments)->number = number;
	ARGUMENTS(struct segmentArguments)->module = module;
	send.length = 5;
	transmitWholePacket();
	waitReplyInOneSecond();
	return ANSWER(int);
}

/* emulatorUses() compares the answers before and after a program is loaded, as if they said how many use the module. But
   WREMOTE sends what GetModuleHandle() gives for it (its function for the count is not called) */
int far usersOfModule(int module)
{
	COMMAND = R_MODULE;
	*ARGUMENTS(int) = module;
	send.length = 3;
	transmitWholePacket();
	waitReplyInOneSecond();
	return ANSWER(int);
}

int far dllFromPath(char *path)
{
	send.length = strlen(path) + 3;
	COMMAND = R_MODULENAME;
	strcpy(ARGUMENTS(char), path);
	transmitWholePacket();
	waitForReply();
	return ANSWER(int);
}

#ifdef BC30
int far enhancedMode(void)
{
	COMMAND = R_ENHANCED;
	send.length = 1;
	transmitWholePacket();
	waitReplyInOneSecond();
	return ANSWER(int);
}
#endif

/* The answers of the next two have the first byte of the last request in front, which the other side does not look at */
void far tellStop(void)
{
	*ARGUMENTS(char) = stopsAtStart(ANSWER(struct stopped).module);
	send.length = 2;
	transmitWholePacket();
}

void far moduleArrived(void)
{
	*ARGUMENTS(char) = moduleAdded(ANSWER(struct stopped).text, ANSWER(struct stopped).module, ANSWER(struct stopped).isLibrary);
	send.length = 2;
	transmitWholePacket();
}

void far forgetLibrary(void)
{
	moduleDropped(ANSWER(struct stopped).module);
	acknowledge();
}

void far toldThatEnd(void)
{
	programEnded();
	acknowledge();
}
#endif

#ifdef BC30
/* begins the session with the other machine. It must call itself remoteName */
void far openNetwork(void)
{
	char text[80];

	if (useRemote == REMOTE_NETWORK) {
		if (findNetbios() != NO_COMMAND || resetAdapter())
			fatal("\nNo network present");
		sprintf(text, "Adding local name \"%s\"", localName);
		puts(text);
		netError(addName(localName));
		puts("Waiting for handshake from remote driver (Ctrl-Break to quit)");
		while (!ctrlBreakHit && callName(localName, remoteName, 0, 0))
			;
		if (ctrlBreakHit)
			fatal("\n\nInterrupted");
		netOpen = 1;
	}
}
#endif
#endif

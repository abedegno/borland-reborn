/* opts: -mm -O -d */
/* opts30: -mm -O -Z -d */
/* TDREMOTE.C: carries out what Turbo Debugger asks for from the other end of a serial line. With TFREMOTE
   defined it is the Turbo Profiler's TFREMOTE */
#include <stdio.h>
#include <stdlib.h>
#include <stdarg.h>
#include <string.h>
#include <bios.h>
#include <dir.h>
#include <dos.h>
#include <fcntl.h>
#include <io.h>
#include <sys\stat.h>
#include "REMOTE.H"
#include "TDREMOTE.H"
#ifdef BC30
#include "NETBIOS.H"
#endif

#ifndef TFREMOTE
#define PROGRAM		"TDREMOTE"
#define CALLER		"Debugger"
#define TITLE		"TD Remote Program Loader Version "
#ifdef BC30
#define VERSION		"3.00"
#else
#define VERSION		"2.51"
#endif
#define COPYRIGHT	"  Copyright (c) 1988, 1991 Borland Intl\n\n"
#else
#define PROGRAM		"TFREMOTE"
#define CALLER		"Profiler"
#define TITLE		"TF Remote Program Loader Version "
#ifdef BC30
#define VERSION		"2.0"
#else
#define VERSION		"1.11"
#endif
#define COPYRIGHT	" Copyright (c) 1990,91 Borland International\n\n"
#endif
#define BUFFERSIZE	2048
#define FILEBLOCK	128	/* the most bytes of a file in one packet */
#define PATHSIZE	82

/* the usage message; afterwards the buffer of a file being received */
char buffer[BUFFERSIZE] =
	"Syntax: " PROGRAM " [options]\n"
	"\n"
#ifdef BC30
	"  -rn<Name>   Run on a network with remote machine named <Name>\n"
#endif
	"  -rp<#>      Set COM # port for remote link: 1=COM1, 2=COM2\n"
	"  -rs<#>      Set link speed: 1=9600 bps, 2=19Kbps, 3=38Kbps, 4=115Kbps\n"
	"  -w          Write options to exe file\n"
	"\n"
	"The default is -rp%d and -rs%d (use COM%d at %sbps).\n"
	"\n"
	PROGRAM " needs a \"null modem\" or \"printer\" cable connecting the\n"
	"serial ports of the two systems.  A \"straight through\" cable will not\n"
	"work.  The cable must swap the transmit data (pin 2) and receive data\n"
	"(pin 3) signals.\n"
	"\n"
	"You must also make sure that the speed (set by the -rs switch) is the same\n"
	"on both ends.  First, try running the link at the highest speed (-rs4).\n"
	"If this doesn't work, switch to a lower speed (-rs3, -rs2 or -rs1) and try\n"
	"again.  The faster you run the link, the quicker the response of Turbo\n"
	CALLER ".\n"
	"\n";
char writeFlag = 0;			/* -w */
unsigned _stklen = 256;
unsigned _heaplen = 512;
char connected = 0;			/* the handlers are installed, and the link is open */

void interrupt breakHandler(void);
/* an interrupt that is taken over while TDREMOTE runs */
struct handler {
	unsigned char number;
	routine new;
	vector old;
};
struct handler breakKey = { 0x1B, (routine)breakHandler, 0 };
#ifdef TFREMOTE
struct handler divide = { 0, divideHandler, 0 };
#endif
struct handler step = { 1, stepHandler, 0 };
struct handler breakpoint = { 3, breakpointHandler, 0 };
#ifdef BC30
struct options options = { "$(*!@#$", 0, 3, SERIAL, "REMOTE" };
#else
struct options options = { "$(*!@#$", 0, 3 };
#endif
char breakHit = 0;			/* Ctrl-Break was pressed */

/* match: as in CPU.C */
#ifdef BC30
unsigned savedSP;
char savedMode;				/* of the screen */
struct ffblk fileFound;
char oldName[PATHSIZE - 1];		/* R_RENAME */
#else
char oldName[PATHSIZE];		/* R_RENAME */
unsigned savedSP;
char savedMode;				/* of the screen */
struct ffblk fileFound;
#endif

/* the screen's mode */
int far getMode(void)
{
	_AH = 0xF;			/* the BIOS: the mode of the screen */
	geninterrupt(0x10);
	return _AL;
}

/* the mode the screen shall have */
void far setMode(int mode)
{
	_AH = 0;
	_AL = mode;
	geninterrupt(0x10);
}

/* the mode that the screen had at the start */
void far restoreMode(void)
{
	if (getMode() != savedMode)
		setMode(savedMode);
}

/* Ctrl-Break: serve() looks at breakHit */
void interrupt breakHandler(void)
{
	breakHit = 1;
}

/* sends a packet of length 0 */
static void near acknowledge(void)
{
	answer.length = 0;
	sendPacket();
}

/* puts a handler in the place of the one that is there */
static void near pascal install(struct handler *h)
{
	h->old = getvect(h->number);
	setvect(h->number, (vector)h->new);
}

static void near pascal uninstall(struct handler *h)
{
	setvect(h->number, h->old);
}

/* ends the program under test and TDREMOTE, with everything as it was before */
void far quit(int code)
{
	endProgram();
	restoreMode();
	if (connected) {
		restoreVectors();
		uninstall(&breakKey);
#ifdef TFREMOTE
		uninstall(&divide);
#endif
		uninstall(&step);
		uninstall(&breakpoint);
	}
#ifdef TFREMOTE
	unhookAll();
#endif
	closeLink();
#ifdef TFREMOTE
	normalTimer();
#endif
	exit(code);
}

#ifdef TFREMOTE
/* prints straight to the screen. Not used */
void far screenPrintf(char *format, ...)
{
	char line[80];
	char *p;
	va_list args;

	p = line;
	args = _va_ptr;
	vsprintf(line, format, args);
	while (*p) {
		_AL = *p++;
		_AH = 0xE;
		geninterrupt(0x10);
	}
}
#endif

/* prints a message and ends the program */
void far fatal(char *format, ...)
{
	va_list args;

	args = _va_ptr;
	vprintf(format, args);
	quit(1);
}

/* an option that is wrong ends the program */
static void near pascal badOption(char *arg)
{
	fatal("Invalid command line option: %s (" PROGRAM " -? for help)\n", arg);
}

char *speeds[] = { "9600 ", "19 K", "38 K", "115 K" };

/* does what one option says */
static void near pascal option(char *arg)
{
	char *p;
#ifdef BC30
	char *c;
#endif

	p = arg + 2;
#ifdef BC30
	strlwr(arg);
#endif
	switch (arg[1]) {
	case '?':
	case 'h':
		fatal(buffer, options.port + 1, options.speed + 1, options.port + 1, speeds[options.speed]);
	case 'w':		/* fatal() does not return */
		writeFlag++;
		break;
	case 'r':
		switch (*p++) {
		case 'p':
			options.port = atoi(p) - 1;
			if (options.port < 0 || options.port > 1) {
				badOption(arg);
#ifndef BC30
				(void)0;	/* match: keeps this call apart from the next ones */
#endif
			}
			break;
		case 's':
			options.speed = atoi(p) - 1;
			if (options.speed < 0 || options.speed > 3) {
				badOption(arg);
#ifndef BC30
				(void)arg;	/* match: as above */
#endif
			}
			break;
#ifdef BC30
		case 'n':	/* -rn- for no network, or this machine's name */
			if (*p == '-')
				options.link = SERIAL;
			else {
				c = p;
				options.link = NETWORK;
				if (*c == 0 || *c == ' ')
					break;
				strncpy(options.remoteName, c, NAMELEN);
				options.remoteName[NAMELEN] = 0;
				for (c = options.remoteName; *c; c++)	/* strlwr() has done this */
					if (*c >= 'A' && *c <= 'Z')
						*c = *c + 'a' - 'A';
				p = strchr(p, ' ');
				break;
			}
			break;
#endif
		default:
			badOption(arg);
		}
		break;
	default:
		badOption(arg);
	}
}

#ifndef TFREMOTE
struct portArguments {
	int port;
	char isWord;
	int value;
};

/* R_READPORT: a byte or a word from a port */
static void near readPort(void)
{
	*(int *)answer.data = ARGUMENTS(struct portArguments)->isWord ? inport(ARGUMENTS(struct portArguments)->port)
		: inportb(ARGUMENTS(struct portArguments)->port);
	answer.length = 2;
	sendPacket();
}

/* R_WRITEPORT */
static void near writePort(void)
{
	if (ARGUMENTS(struct portArguments)->isWord)
		outport(ARGUMENTS(struct portArguments)->port, ARGUMENTS(struct portArguments)->value);
	else
		outportb(ARGUMENTS(struct portArguments)->port, ARGUMENTS(struct portArguments)->value);
	acknowledge();
}

#endif

struct memoryArguments {
	unsigned char length;
	unsigned offset, segment;
	char data[1];			/* R_WRITEMEMORY */
};

/* R_READMEMORY */
static void near readMemory(void)
{
	movedata(ARGUMENTS(struct memoryArguments)->segment, ARGUMENTS(struct memoryArguments)->offset,
		_DS, (unsigned)answer.data, ARGUMENTS(struct memoryArguments)->length);
	answer.length = ARGUMENTS(struct memoryArguments)->length;
	sendPacket();
}

/* R_READREGS: the program's registers */
static void near readRegs(void)
{
	answer.length = sizeof programRegs;
	ANSWER_AS(struct regs) = programRegs;
	sendPacket();
}

/* R_WRITEREGS: the registers for when the program goes on */
static void near writeRegs(void)
{
	programRegs = *ARGUMENTS(struct regs);
	acknowledge();
}

/* R_WRITEMEMORY */
static void near writeMemory(void)
{
	movedata(_DS, (unsigned)ARGUMENTS(struct memoryArguments)->data, ARGUMENTS(struct memoryArguments)->segment,
		ARGUMENTS(struct memoryArguments)->offset, ARGUMENTS(struct memoryArguments)->length);
	acknowledge();
}

#ifndef TFREMOTE
/* R_READFPU: the program's 8087, in FSAVE's form */
static void near readFpu(void)
{
	ANSWER_AS(struct fpu) = savedFpu;
	answer.length = sizeof savedFpu + 1;
	sendPacket();
}

/* R_WRITEFPU */
static void near writeFpu(void)
{
	savedFpu = *ARGUMENTS(struct fpu);
	acknowledge();
}

#else

/* R_TIMER: how to measure time */
static void near setTimer(void)
{
	timerRate = ARGUMENTS(struct timerArguments)->rate;
	useTicksOnly = ARGUMENTS(struct timerArguments)->countTicks;
	startTimer();
	acknowledge();
}

/* R_HOOK: calls of an interrupt are to be timed */
static void near doHook(void)
{
	hookInterrupt(request.data[1]);
	acknowledge();
}

/* R_UNHOOK */
static void near doUnhook(void)
{
	unhookInterrupt(request.data[1]);
	acknowledge();
}

#endif

/* R_RECEIVEFILE: writes a file that the debugger sends */
static void near receiveFile(void)
{
	long count;
	char failed;
	long time;
	char name[PATHSIZE];
	int file;
	char *p;

	count = 0;
	failed = 0;
	file = open(ARGUMENTS(struct fileArguments)->name, O_RDWR | O_CREAT | O_TRUNC | O_BINARY, S_IWRITE);
	strcpy(name, ARGUMENTS(struct fileArguments)->name);
	printf("Reading file \"%s\" from Turbo " CALLER "\n", ARGUMENTS(struct fileArguments)->name);
	time = ARGUMENTS(struct fileArguments)->time;
	acknowledge();
	p = buffer;
	for (;;) {
		waitReply();
		if (request.length > 0)
			request.length--;
		memcpy(p, request.data + 1, request.length);
		p += request.length;
		if (p >= buffer + sizeof buffer || request.length == 0) {
			if (file >= 0 && write(file, buffer, p - buffer) != p - buffer)
				failed = 1;
			count += p - buffer;
			printf("\r%ld bytes downloaded", count);
			p = buffer;
			if (request.length == 0)
				break;
		}
		acknowledge();
	}
	if (file >= 0) {
		setftime(file, (struct ftime *)&time);
		close(file);
	}
	answer.length = 1;
	answer.data[0] = file >= 0 && !failed ? 1 : 0;
	sendPacket();
	if (file >= 0) {
		printf("\nDownload %s\n", failed ? "failed, write error on disk (disk may be full)" : "complete");
		if (failed) {
			unlink(name);
#ifndef BC30
			(void)0;	/* match: keeps this call's end apart from the next one's */
#endif
		}
	} else
		printf("\nCan't create file\n");
}

/* R_FILETIME: the time of a file; 0 if there is none, or if it is empty */
static void near fileTime(void)
{
	int file;

	file = open(request.data + 1, O_RDONLY | O_BINARY);
	*(long *)answer.data = 0;
	if (file >= 0) {
		if (lseek(file, 0L, SEEK_END))
			getftime(file, (struct ftime *)answer.data);
		close(file);
	}
	answer.length = 5;
	sendPacket();
}

char *loadErrors[] = {		/* from -1; DOS's error codes */
	"EXEC failure", NULL, NULL, "Not enough memory", "Program not found", NULL, NULL, "Not enough memory"
};

/* R_LOAD: loads the program with the name in the request; its arguments follow the name */
static void near load(void)
{
	printf("Loading program \"%s\" from disk\n", request.data + 1);
	((struct loaded *)answer.data)->result = loadProgram(request.data + 1,
		request.data + 2 + strlen(request.data + 1), &((struct loaded *)answer.data)->segment);
#ifndef TFREMOTE
	((struct loaded *)answer.data)->fpu = fpuType();
#endif
	answer.length = sizeof(struct loaded);
	sendPacket();
	printf("Program load ");
	if (((struct loaded *)answer.data)->result == 0)
		printf("successful\n");
	else
		printf("failed, %s\n", loadErrors[((struct loaded *)answer.data)->result + 1]);
}

/* R_OVERLAYHOOK: has the program's overlay manager call overlayHook */
void far setOverlayHook(void)
{
	routine far *hook;

	hook = *ARGUMENTS(routine far *);
	if (FP_SEG(hook) || FP_OFF(hook))
		*hook = overlayHook;
#ifdef TFREMOTE
	hasStubs = 1;
#endif
	acknowledge();
}

/* R_MOVEMEMORY */
static void near moveMemory(void)
{
	movedata(ARGUMENTS(struct moveArguments)->fromSegment, ARGUMENTS(struct moveArguments)->fromOffset,
		ARGUMENTS(struct moveArguments)->toSegment, ARGUMENTS(struct moveArguments)->toOffset,
		ARGUMENTS(struct moveArguments)->length);
	acknowledge();
}

/* R_FILLMEMORY */
static void near doFill(void)
{
	fillMemory(ARGUMENTS(struct fillArguments)->segment, ARGUMENTS(struct fillArguments)->offset,
		ARGUMENTS(struct fillArguments)->value, ARGUMENTS(struct fillArguments)->length);
	acknowledge();
}

/* answers with one byte */
void far sendResult(char result)
{
	answer.data[0] = result;
	answer.length = 1;
	sendPacket();
}

/* is path a directory or only a drive? 1 yes, 0 no, -1 there is no such drive.
   bug: a directory on another drive becomes the current one there, for only the current drive's
   directory is put back. */
int far localDir(char *path)
{
	int result;
	char oldDrive;
	char drive;
	char cwd[PATHSIZE];

	result = 0;
	oldDrive = drive = getdisk();
	if (strlen(path) > 1 && path[1] == ':') {
		drive = path[0];
		drive -= drive >= 'a' && drive <= 'z' ? 'a' : 'A';
		setdisk(drive);
		if (drive < 0 || drive > 25 || getdisk() != drive)
			result = -1;
		else if (path[2] == 0)
			result = 1;
	}
	if (!result) {
		getcurdir(oldDrive + 1, cwd + 3);
		if (chdir(path) == 0)
			result = 1;
		cwd[0] = oldDrive + 'A';
		cwd[1] = ':';
		cwd[2] = '\\';
		chdir(cwd);
	}
	setdisk(oldDrive);
	return result;
}

/* R_ISDIR: localDir()'s answer */
void far isDirectory(void)
{
	sendResult(localDir(request.data + 1));
}

/* R_RECEIVE: sends a file */
void far sendFile(void)
{
	int n;
	int file;

	file = open(request.data + 1, O_RDONLY | O_BINARY);
	if (file >= 0) {
		sendResult(1);
		waitSecond();
		while ((n = read(file, answer.data + 1, FILEBLOCK)) > 0) {
			answer.length = n + 1;
			sendPacket();
			waitReply();
		}
		close(file);
		acknowledge();
	} else
		sendResult(0);
}

/* R_MKDIR: 1 when it is done, as for the next two */
void far makeDirectory(void)
{
	sendResult(mkdir(request.data + 1) == 0 ? 1 : 0);
}

/* R_RMDIR */
void far removeDirectory(void)
{
	sendResult(rmdir(request.data + 1) == 0 ? 1 : 0);
}

/* R_DELETE */
void far deleteFile(void)
{
	sendResult(unlink(request.data + 1) == 0 ? 1 : 0);
}

/* R_GETCWD: the current directory, with its drive */
static void near currentDirectory(void)
{
	char *path;

	path = answer.data;
	path[0] = getdisk() + 'A';
	path[1] = ':';
	path[2] = '\\';
	getcurdir(0, path + 3);
	answer.length = strlen(path) + 2;
	sendPacket();
}

/* R_CHDIR: changes to a drive, a directory or both. 1: done; else everything is as before */
static void near changeDirectory(void)
{
	char failed;
	char oldDrive;
	char onlyDrive;
	char drive;
	char *path;

	path = request.data + 1;
	failed = 0;
	oldDrive = getdisk();
	onlyDrive = 0;
	if (strlen(path) > 1 && path[1] == ':') {
		drive = path[0];
		onlyDrive = path[2] == 0;
		drive -= drive >= 'a' && drive <= 'z' ? 'a' : 'A';
		setdisk(drive);
		if (getdisk() != drive)
			failed = 1;
	}
	if (!failed && !onlyDrive)
		failed = chdir(path);
	if (failed)
		setdisk(oldDrive);
	sendResult(failed ? 0 : 1);
}

/* R_RENAME: the old name has come; the new one follows in a second packet */
static void near renameFile(void)
{
	strcpy(oldName, request.data + 1);
	acknowledge();
	waitSecond();
	sendResult(rename(oldName, request.data + 1) == 0 ? 1 : 0);
}

/* R_DIR: an answer for each file, and one with the free space at the end */
void far directory(void)
{
	char drive;
	struct ffblk ff;
	struct dfree space;
	int count;

	count = 0;
	drive = 0;
	if (findfirst(request.data + 1, &ff, FA_DIREC | FA_ARCH | FA_RDONLY) == 0) {
		if (request.data[2] == ':') {
			drive = request.data[1];
			drive -= drive >= 'a' && drive <= 'z' ? 'a' - 1 : 'A' - 1;
		}
		do {
			memcpy(answer.data, &ff.ff_attrib, sizeof(struct entry));
			answer.length = sizeof(struct entry);
			sendPacket();
			waitReply();
			count++;
			if (request.length)
				break;
		} while (findnext(&ff) == 0);
	}
	acknowledge();
	if (count > 0) {
		getdfree(drive, &space);
		*(long *)answer.data = (unsigned long)space.df_avail * space.df_bsec * space.df_sclus;
		answer.length = sizeof(struct entry);
		sendPacket();
	}
}

/* R_FINDFIRST */
void far findFirst(void)
{
	((struct found *)answer.data)->result = findfirst(request.data + 1, &fileFound, FA_DIREC | FA_ARCH | FA_RDONLY);
	((struct found *)answer.data)->file = *(struct entry *)&fileFound.ff_attrib;
	answer.length = sizeof(struct found);
	sendPacket();
}

/* R_FINDNEXT: the next file of the last R_FINDFIRST */
void far findNext(void)
{
	((struct found *)answer.data)->result = findnext(&fileFound);
	((struct found *)answer.data)->file = *(struct entry *)&fileFound.ff_attrib;
	answer.length = sizeof(struct found);
	sendPacket();
}

/* carries out requests for ever */
void far serve(void)
{
	for (;;) {
		while (!received())
			if (breakHit) {
#ifdef BC30
				if (options.link == NETWORK && netOpen) {
					endSession();
					deleteName(options.remoteName);
				}
#endif
#ifndef TFREMOTE
				restorePsp();
#endif
				fatal("Interrupted");
			}
		dispatch();
	}
}

#ifdef BC30
/* lets the debugger's machine call this one, now or later */
void far waitCaller(void)
{
	if (options.link != NETWORK)
		return;
	while (listenFor(options.remoteName, 0, 0) != 0 && !breakHit)
		;
}

/* makes this machine known on the network */
void far startNetwork(void)
{
	char text[80];

	if (options.link == NETWORK) {
		if (findNetbios() != NO_COMMAND || resetAdapter() != 0)
			fatal("No network present");
		sprintf(text, "Adding remote name \"%s\"", options.remoteName);
		puts(text);
		netError(addName(options.remoteName));
		netOpen = 1;
		waitCaller();
	}
}
#endif

/* carries out the request that has come in */
void far dispatch(void)
{
	static char unknown[] = "Unknown request: x";

	if (request.length == 0)
		request.data[0] = R_HELLO;
	switch ((unsigned char)request.data[0]) {
	case R_QUIT:
#ifndef TFREMOTE
		puts("Link broken");
#ifdef BC30
		endSession();
#endif
		if (resident)
			freeResident();
		usePsp();
#ifdef BC30
		waitCaller();
#endif
#else
		usePsp();
		puts("Link broken");
#ifdef BC30
		endSession();
		waitCaller();
#endif
#endif
		break;
	case R_HELLO:
		answer.data[0] = 'A';
		answer.length = 4;
		answer.data[1] = detectCpu();
#ifndef TFREMOTE
		answer.data[2] = fpuType();
#endif
		answer.data[3] = 2;			/* TDRF's REMOTE.H: version */
		sendPacket();
		puts("Link established");
		break;
	case R_READMEMORY:
		readMemory();
		break;
	case R_WRITEMEMORY:
		writeMemory();
		break;
	case R_READREGS:
		readRegs();
		break;
	case R_WRITEREGS:
		writeRegs();
		break;
	case R_RECEIVEFILE:
		usePsp();
		receiveFile();
		break;
	case R_FILETIME:
		usePsp();
		fileTime();
		break;
	case R_NEWPROGRAM:
		usePsp();
		newProgram();
		acknowledge();
		break;
	case R_ENDPROGRAM:
		usePsp();
		endProgram();
		restoreMode();
		acknowledge();
		break;
	case R_FILLMEMORY:
		doFill();
		break;
	case R_MOVEMEMORY:
		moveMemory();
		break;
	case R_MEMORYINFO:
		memoryInfo();
		break;
	case R_LOAD:
		usePsp();
		load();
		break;
	case R_OVERLAYHOOK:
		setOverlayHook();
		break;
	case R_RUN:
		runProgram();
#ifdef TFREMOTE
	case R_STOP:			/* runProgram() does not return */
		stopTimer();
		break;
#else
	case R_READPORT:		/* runProgram() does not return */
		readPort();
		break;
	case R_WRITEPORT:
		writePort();
		break;
	case R_READFPU:
		readFpu();
		break;
	case R_WRITEFPU:
		writeFpu();
		break;
#ifdef BC30
	case R_STOP:
		break;
#endif
#endif
	case R_ISDIR:
		usePsp();
		isDirectory();
		break;
	case R_RECEIVE:
		usePsp();
		sendFile();
		break;
	case R_MKDIR:
		usePsp();
		makeDirectory();
		break;
	case R_RMDIR:
		usePsp();
		removeDirectory();
		break;
	case R_DELETE:
		usePsp();
		deleteFile();
		break;
	case R_RENAME:
		usePsp();
		renameFile();
		break;
	case R_DIR:
		usePsp();
		directory();
		break;
	case R_CHDIR:
		usePsp();
		changeDirectory();
		break;
	case R_GETCWD:
		usePsp();
		currentDirectory();
		break;
	case R_FINDFIRST:
		usePsp();
		findFirst();
		break;
	case R_FINDNEXT:
		usePsp();
		findNext();
		break;
#ifndef TFREMOTE
	case R_RESIDENT:
		stayResident();
		break;
#ifndef BC30
	case R_STOP:
		break;
#endif
#else
	case R_TIMER:
		setTimer();
		break;
	case R_HOOK:
		doHook();
		break;
	case R_UNHOOK:
		doUnhook();
		break;
#endif
	default:
		unknown[strlen(unknown) - 1] = request.data[0];
		fatal(unknown);
	}
}

/* the options are first, then it waits for the debugger. serve() does not return */
void far main(int argc, char **argv)
{
	char *program;

	program = argv[0];
	savedMode = getMode();
	savedSP = _SP;
	printf("%s%s%s", TITLE, VERSION, COPYRIGHT);
	while (--argc && (**++argv == '-' || **argv == '/'))
		option(*argv);
	if (writeFlag)
		writeOptions(program);
	install(&breakKey);
#ifdef TFREMOTE
	install(&divide);
#endif
	install(&step);
	install(&breakpoint);
	detectCpu();
#ifndef TFREMOTE
	detectFpu();
#endif
	openLink(options.port, options.speed);
	setHandler(packetHandler);
#ifdef TFREMOTE
	timeTimer();
	timeHooks();
#endif
	emsInit();
	saveVectors();
	findPsp();
#ifdef TFREMOTE
	initHooks();
#endif
	connected++;
#if defined(BC30) && !defined(TFREMOTE)
	startNetwork();
#endif
	puts("Waiting for handshake (press Ctrl-Break to quit)");
#ifndef TFREMOTE
	saveFpu();
#elif defined(BC30)
	startNetwork();
#endif
	serve();
}

/* the BIOS's clock; SERIAL.C uses it */
long far ticks(void)
{
	return biostime(0, 0L);
}

/* the same as the library's, which is linked too, for setvect(); but SERIAL.C calls this one */
void interrupt (far *getvect(int number))()
{
	return *(vector far *)MK_FP(0, number * 4);
}

#ifdef TFREMOTE
void setvect(int number, vector handler)
{
	*(vector far *)MK_FP(0, number * 4) = handler;
}
#endif

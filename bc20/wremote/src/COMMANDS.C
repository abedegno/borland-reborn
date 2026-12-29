/* opts: -ms -2 -WS -O -d -Fc */
/* COMMANDS.C: carries out the requests of Turbo Debugger. The ones with files are nearly TDREMOTE's */
#include <windows.h>
#include <alloc.h>
#include <dir.h>
#include <dos.h>
#include <fcntl.h>
#include <io.h>
#include <sys\stat.h>
#include "WREMOTE.H"

/* match: the library's functions, not the instructions that DOS.H makes the compiler use. There is no
   STRING.H, so strlen() counts as an int */
#undef inportb
#undef outportb

#define ARGUMENTS(type)	((type *)(request.data + 1))	/* what follows the command */
#define ANSWER_AS(type)	(*(type *)reply.data)

#define BUFFERSIZE	1024
#define FILEBLOCK	128	/* the most bytes of a file in one packet */
#define PATHSIZE	82
#define DOS_VERSION	0x30	/* the DOS function */
#define FILES		(FA_DIREC | FA_ARCH | FA_RDONLY)

/* the arguments of requests */
struct fileArguments {
	long time;
	char name[1];
};
struct portArguments {
	int port;
	char isWord;
	int value;
};
struct memoryArguments {
	unsigned char length;
	unsigned offset, segment;
	char data[1];		/* R_WRITEMEMORY */
};
struct fillArguments {
	unsigned offset, segment, length;
	char value;
};
struct moveArguments {
	unsigned fromOffset, fromSegment, toOffset, toSegment, length;
};
struct handleArguments {
	int handle;
	char local;
};
struct procArguments {
	int module, number;
};

/* answers */
struct entry {			/* the parts of a DOS directory entry, as DOS's search gives them */
	char attrib;
	struct ftime time;
	long size;
	char name[13];
};
struct found {
	char result;		/* 0: found */
	struct entry file;
};
struct loaded {
	int result;		/* loadProgram()'s */
	int segment;		/* not set here */
	int fpu;		/* 0 */
};
struct stopped {		/* the answer to R_RUN, and what is told without a request */
	int reason;		/* STOP_... or TELL_... */
	int zero;
	unsigned char fpu;
	int code, offset;
	char stopRequested;
	unsigned module;
	int flag;
	char text[1];
};
struct memoryAnswer {
	int dosVersion;
	long free;		/* of EMS, when Windows uses it */
	long freeBelow;		/* not of EMS */
	long largest;
	unsigned char largeFrame, smallFrame;	/* how Windows uses EMS */
};

extern int _8087;

int sessions = 0;
struct fpu fpuRegs;

/* match: the compiler puts these in the order of a sum over their names */
static char fromName[PATHSIZE];
static int receivedFile;	/* being received */
static char writeFailed;
static long bytes;
static char *put;		/* in fileBuffer */
static char newName[PATHSIZE];
static long fileTime;
static char fileBuffer[BUFFERSIZE];
static struct ffblk fileFound;

/* a copy of s in new memory; NULL when there is none */
char *duplicate(char *s)
{
	char *p;

	p = malloc(strlen(s) + 1);
	if (p)
		strcpy(p, s);
	return p;
}

/* sends a packet of length 0 */
void acknowledge(void)
{
	reply.length = 0;
	sendPacket();
}

/* strcpy() with far pointers */
void copyString(char far *to, char far *from)
{
	while ((*to++ = *from++) != 0)
		;
}

/* answers with one byte */
void sendResult(char result)
{
	reply.data[0] = result;
	reply.length = 1;
	sendPacket();
}

/* is path a directory or only a drive? 1 yes, 0 no, -1 there is no such drive. bug: as in TDREMOTE, a
   directory on another drive becomes the current one there */
int localDir(char *path)
{
	int result;
	char oldDrive;
	char drive;
	char cwd[82];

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

/* R_FILETIME: the time of a file; 0 if there is none, or if it is empty */
void sendFileTime(void)
{
	int file;

	file = open(request.data + 1, O_RDONLY | O_BINARY);
	ANSWER_AS(long) = 0;
	if (file >= 0) {
		if (lseek(file, 0L, SEEK_END))
			getftime(file, (struct ftime *)reply.data);
		close(file);
	}
	reply.length = 5;
	sendPacket();
}

/* R_ISDIR: localDir()'s answer */
void isDirectory(void)
{
	sendResult(localDir(request.data + 1));
}

/* handles each packet of a file; an empty one is the end */
void receiveData(void)
{
	if (request.length > 0)
		request.length--;
	memcpy(put, request.data + 1, request.length);
	put += request.length;
	if (put >= fileBuffer + sizeof fileBuffer || request.length == 0) {
		if (receivedFile >= 0 && write(receivedFile, fileBuffer, put - fileBuffer) != put - fileBuffer)
			writeFailed = 1;
		bytes += put - fileBuffer;
		put = fileBuffer;
		if (request.length == 0) {
			setHandler(NULL);
			if (receivedFile >= 0) {
				setftime(receivedFile, (struct ftime *)&fileTime);
				close(receivedFile);
			}
			reply.length = 1;
			reply.data[0] = receivedFile >= 0 && !writeFailed ? 1 : 0;
			sendPacket();
			if (receivedFile >= 0 && writeFailed)
				unlink(newName);
			return;
		}
	}
	acknowledge();
}

/* R_RECEIVEFILE */
void receiveFile(void)
{
	receivedFile = open(ARGUMENTS(struct fileArguments)->name, O_RDWR | O_CREAT | O_TRUNC | O_BINARY, S_IWRITE);
	strcpy(newName, ARGUMENTS(struct fileArguments)->name);
	fileTime = ARGUMENTS(struct fileArguments)->time;
	acknowledge();
	put = fileBuffer;
	writeFailed = 0;
	bytes = 0;
	setHandler(receiveData);
}

/* R_SENDFILE: 1 and then the file, or 0 */
void sendFile(void)
{
	int n;
	int file;

	if ((file = open(request.data + 1, O_RDONLY | O_BINARY)) >= 0) {
		sendResult(1);
		waitPacket();
		while ((n = read(file, reply.data + 1, FILEBLOCK)) > 0) {
			reply.length = n + 1;
			sendPacket();
			waitPacket();
		}
		close(file);
		acknowledge();
	} else
		sendResult(0);
}

/* R_MKDIR: 1 when it is done, as for the next two */
void makeDirectory(void)
{
	sendResult(mkdir(request.data + 1) == 0 ? 1 : 0);
}

/* R_RMDIR */
void removeDirectory(void)
{
	sendResult(rmdir(request.data + 1) == 0 ? 1 : 0);
}

/* R_DELETE */
void deleteFile(void)
{
	sendResult(unlink(request.data + 1) == 0 ? 1 : 0);
}

/* R_GETCWD: the current directory, with its drive */
void currentDirectory(void)
{
	getcwd(reply.data, MAXDATA - 1);
	reply.length = strlen(reply.data) + 2;
	sendPacket();
}

/* R_CHDIR: changes to a drive, a directory or both. 1: done; else everything is as before */
void changeDirectory(void)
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
void renameFile(void)
{
	strcpy(fromName, request.data + 1);
	acknowledge();
	waitPacket();
	sendResult(rename(fromName, request.data + 1) == 0 ? 1 : 0);
}

/* R_DIR: an answer for each file, and one with the free space at the end */
void directory(void)
{
	char drive;
	struct dfree space;
	struct ffblk ff;
	int count;

	count = 0;
	drive = 0;
	if (findfirst(request.data + 1, &ff, FILES) == 0) {
		if (request.data[2] == ':') {
			drive = request.data[1];
			drive -= drive >= 'a' && drive <= 'z' ? 'a' - 1 : 'A' - 1;
		}
		do {
			memcpy(reply.data, &ff.ff_attrib, sizeof(struct entry));
			reply.length = sizeof(struct entry);
			sendPacket();
			waitPacket();
			count++;
			if (request.length)
				break;
		} while (findnext(&ff) == 0);
	}
	acknowledge();
	if (count > 0) {
		getdfree(drive, &space);
		ANSWER_AS(long) = (unsigned long)space.df_avail * space.df_bsec * space.df_sclus;
		reply.length = sizeof(struct entry);
		sendPacket();
	}
}

/* R_FINDFIRST */
void findFirst(void)
{
	ANSWER_AS(struct found).result = findfirst(request.data + 1, &fileFound, FILES);
	ANSWER_AS(struct found).file = *(struct entry *)&fileFound.ff_attrib;
	reply.length = sizeof(struct found);
	sendPacket();
}

/* R_FINDNEXT: the next file of the last R_FINDFIRST */
void findNext(void)
{
	ANSWER_AS(struct found).result = findnext(&fileFound);
	ANSWER_AS(struct found).file = *(struct entry *)&fileFound.ff_attrib;
	reply.length = sizeof(struct found);
	sendPacket();
}

/* R_READREGS: the program's registers */
void readRegs(void)
{
	reply.length = sizeof(struct regs);
	getRegs((struct regs *)reply.data);
	sendPacket();
}

/* R_WRITEREGS: the registers for when the program goes on */
void writeRegs(void)
{
	setRegs(ARGUMENTS(struct regs));
	acknowledge();
}

/* R_READPORT: a byte or a word from a port */
void readPort(void)
{
	ANSWER_AS(int) = ARGUMENTS(struct portArguments)->isWord ? inport(ARGUMENTS(struct portArguments)->port)
		: inportb(ARGUMENTS(struct portArguments)->port);
	reply.length = 2;
	sendPacket();
}

/* R_WRITEPORT */
void writePort(void)
{
	if (ARGUMENTS(struct portArguments)->isWord)
		outport(ARGUMENTS(struct portArguments)->port, ARGUMENTS(struct portArguments)->value);
	else
		outportb(ARGUMENTS(struct portArguments)->port, ARGUMENTS(struct portArguments)->value);
	acknowledge();
}

/* R_READMEMORY */
void doReadMemory(void)
{
	readMemory(ARGUMENTS(struct memoryArguments)->segment, ARGUMENTS(struct memoryArguments)->offset,
		reply.data, ARGUMENTS(struct memoryArguments)->length);
	reply.length = ARGUMENTS(struct memoryArguments)->length;
	sendPacket();
}

/* R_WRITEMEMORY */
void doWriteMemory(void)
{
	writeMemory(ARGUMENTS(struct memoryArguments)->segment, ARGUMENTS(struct memoryArguments)->offset,
		ARGUMENTS(struct memoryArguments)->data, ARGUMENTS(struct memoryArguments)->length);
	acknowledge();
}

/* R_MOVEMEMORY. bug: the length is taken from the place where R_FILLMEMORY has it, which here is the
   offset to move to */
void moveMemory(void)
{
	char c;
	int length;

	length = ARGUMENTS(struct fillArguments)->length;
	while (length--) {
		readMemory(ARGUMENTS(struct moveArguments)->fromSegment, ARGUMENTS(struct moveArguments)->fromOffset++, &c, 1);
		writeMemory(ARGUMENTS(struct moveArguments)->toSegment, ARGUMENTS(struct moveArguments)->toOffset++, &c, 1);
	}
	acknowledge();
}

/* R_FILLMEMORY */
void fillMemory(void)
{
	int length;

	length = ARGUMENTS(struct fillArguments)->length;
	while (length--)
		writeMemory(ARGUMENTS(struct fillArguments)->segment, ARGUMENTS(struct fillArguments)->offset++,
			&ARGUMENTS(struct fillArguments)->value, 1);
	acknowledge();
}

/* loadProgram() calls this at a message or question of WINDEBUG.DLL. bug: it returns nothing, so the
   answer to a question is whatever is in ax */
int noAnswer(int what)
{
}

/* R_LOAD: name and arguments are two texts, one behind the other */
void load(void)
{
	char *name;
	char *arguments;

	keyboardOff();
	name = duplicate(request.data + 1);
	arguments = duplicate(request.data + 2 + strlen(request.data + 1));
	ANSWER_AS(struct loaded).result = loadProgram(name, arguments, noAnswer);
	free(name);
	free(arguments);
	keyboardOn();
	ANSWER_AS(struct loaded).fpu = 0;
	reply.length = sizeof(struct loaded);
	sendPacket();
}

struct selectorArguments {
	int number;
	unsigned module;
};

/* R_SELECTOR */
void sendSelector(void)
{
	ANSWER_AS(int) = selectorOf(ARGUMENTS(struct selectorArguments)->number, ARGUMENTS(struct selectorArguments)->module);
	reply.length = 2;
	sendPacket();
}

/* R_MODULENAME */
void sendModuleNamed(void)
{
	ANSWER_AS(int) = GetModuleHandle(request.data + 1);
	reply.length = 2;
	sendPacket();
}

/* R_MODULE */
void sendModule(void)
{
	ANSWER_AS(int) = GetModuleHandle((LPSTR)(long)*ARGUMENTS(int));
	reply.length = 2;
	sendPacket();
}

/* the address of a window's procedure; its segment is 0 when there is no such window */
void windowProc(HWND window, long *proc)
{
	((int *)proc)[1] = 0;
	if (IsWindow(window))
		*proc = GetWindowLong(window, GWL_WNDPROC);
}

/* R_WINDOWPROC */
void sendWindowProc(void)
{
	windowProc(*ARGUMENTS(HWND), (long *)reply.data);
	reply.length = 4;
	sendPacket();
}

/* R_PROCADDRESS */
void sendProcAddress(void)
{
	ANSWER_AS(FARPROC) = GetProcAddress(ARGUMENTS(struct procArguments)->module,
		(LPSTR)(long)ARGUMENTS(struct procArguments)->number);
	reply.length = 4;
	sendPacket();
}

/* R_TRANSLATE */
void sendTranslation(void)
{
	ANSWER_AS(long) = translate(ARGUMENTS(struct handleArguments)->handle, ARGUMENTS(struct handleArguments)->local);
	reply.length = 4;
	sendPacket();
}

/* R_LIST: one line of the list; the other side answers each */
void sendLine(char *line)
{
	strcpy(reply.data + 1, line);
	reply.data[0] = 0;
	reply.length = strlen(line) + 2;
	sendPacket();
	waitPacket();
}

/* R_LIST: a packet for each line, and one with a 1 at the end */
void sendList(void)
{
	switch (request.data[1]) {
	case LIST_GLOBAL:
		listGlobal(*(int *)(request.data + 2), sendLine);
		break;
	case LIST_LOCAL:
		listLocal(sendLine);
		break;
	case LIST_MODULES:
		listModules(sendLine);
		break;
	}
	reply.data[0] = 1;
	reply.length = 1;
	sendPacket();
}

/* R_MEMORYINFO: free is 0 when Windows does not use expanded memory */
void memoryInfo(void)
{
	struct memoryAnswer *info;
	int flags;

	info = (struct memoryAnswer *)reply.data;
	flags = GetWinFlags();
	info->dosVersion = bdos(DOS_VERSION, 0, 0);
	info->free = GetFreeSpace(0);
	info->freeBelow = GetFreeSpace(GMEM_NOT_BANKED);
	info->largest = GlobalCompact(0L);
	info->largeFrame = (flags & WF_LARGEFRAME) != 0;
	info->smallFrame = (flags & WF_SMALLFRAME) != 0;
	if (!info->largeFrame && !info->smallFrame)
		info->free = 0;
	reply.length = sizeof *info;
	sendPacket();
}

/* R_RUN: goes on with the program and, when it stops, tells why */
void run(void)
{
	keyboardOff();
	clockOn();
	ANSWER_AS(struct stopped).reason = runProgram();
	clockOff();
	reply.length = 10;
	keyboardOn();
	ANSWER_AS(struct stopped).stopRequested = stopRequested;
	switch (ANSWER_AS(struct stopped).reason) {
	case STOP_FAULT:
		ANSWER_AS(struct stopped).code = stopSegment;
		ANSWER_AS(struct stopped).offset = offsetOfStop;
		break;
	case STOP_MESSAGE:
		copyString(ANSWER_AS(struct stopped).text, MK_FP(stopSegment, offsetOfStop));
		reply.length = strlen(ANSWER_AS(struct stopped).text) + sizeof(struct stopped);
		break;
	default:
		ANSWER_AS(struct stopped).fpu = _8087;
		ANSWER_AS(struct stopped).zero = 0;
	}
	sendPacket();
}

/* bug: nothing ever fills in fpuRegs from the program; KEYBOARD.C has the functions, but they are not called */
void readFpu(void)
{
	ANSWER_AS(struct fpu) = fpuRegs;
	reply.length = sizeof fpuRegs + 1;
	sendPacket();
}

/* R_WRITEFPU */
void writeFpu(void)
{
	fpuRegs = *ARGUMENTS(struct fpu);
	acknowledge();
}

/* carries out the request that has come in. 0: that was the end of a session */
int dispatch(void)
{
	if (request.length == 0)
		request.data[0] = R_HELLO;
	switch ((unsigned char)request.data[0]) {
	case R_QUIT:
		return --sessions;
	case R_HELLO:
		flushLink();
		reply.data[0] = 'A';
		reply.length = 4;
		reply.data[1] = detectCpu();
		reply.data[2] = 0;
		reply.data[3] = 3;	/* TDREMOTE has a 2 here */
		sendPacket();
		sessions++;
		break;
	case R_RECEIVEFILE:
		receiveFile();
		break;
	case R_FILETIME:
		sendFileTime();
		break;
	case R_READREGS:
		readRegs();
		break;
	case R_WRITEREGS:
		writeRegs();
		break;
	case R_READPORT:
		readPort();
		break;
	case R_WRITEPORT:
		writePort();
		break;
	case R_READMEMORY:
		doReadMemory();
		break;
	case R_WRITEMEMORY:
		doWriteMemory();
		break;
	case R_FILLMEMORY:
		fillMemory();
		break;
	case R_MOVEMEMORY:
		moveMemory();
		break;
	case R_ENDPROGRAM:
		endProgram();
		ANSWER_AS(int) = STOP_END;
		reply.length = 2;
		sendPacket();
		break;
	case R_LOAD:
		load();
		break;
	case R_MEMORYINFO:
		memoryInfo();
		break;
	case R_RUN:
		run();
		break;
	case R_ISDIR:
		isDirectory();
		break;
	case R_SENDFILE:
		sendFile();
		break;
	case R_MKDIR:
		makeDirectory();
		break;
	case R_RMDIR:
		removeDirectory();
		break;
	case R_DELETE:
		deleteFile();
		break;
	case R_RENAME:
		renameFile();
		break;
	case R_DIR:
		directory();
		break;
	case R_CHDIR:
		changeDirectory();
		break;
	case R_GETCWD:
		currentDirectory();
		break;
	case R_FINDFIRST:
		findFirst();
		break;
	case R_FINDNEXT:
		findNext();
		break;
	case R_LIST:
		sendList();
		break;
	case R_TRANSLATE:
		sendTranslation();
		break;
	case R_WINDOWPROC:
		sendWindowProc();
		break;
	case R_PROCADDRESS:
		sendProcAddress();
		break;
	case R_SELECT:
		select(request.data[1]);
		acknowledge();
		break;
	case R_SELECTOR:
		sendSelector();
		break;
	case R_MODULENAME:
		sendModuleNamed();
		break;
	case R_MODULE:
		sendModule();
		break;
	case R_READFPU:
		readFpu();
		break;
	case R_WRITEFPU:
		writeFpu();
		break;
	case R_NEWPROGRAM:
		acknowledge();
		break;
	default:
		return 0;
	}
	return 1;
}

/* asks the debugger whether to stop now that the program is loaded */
int tellStart(unsigned module)
{
	ANSWER_AS(struct stopped).reason = TELL_START;
	ANSWER_AS(struct stopped).module = module;
	reply.length = 12;
	sendPacket();
	waitPacket();
	return request.data[1];
}

/* a module is loaded; ours: it is the program that is debugged. Returns the other side's answer */
int tellLoaded(char *name, unsigned module, char ours)
{
	ANSWER_AS(struct stopped).reason = TELL_LOADED;
	ANSWER_AS(struct stopped).module = module;
	ANSWER_AS(struct stopped).flag = ours;
	strcpy(ANSWER_AS(struct stopped).text, name);
	reply.length = strlen(name) + sizeof(struct stopped);
	sendPacket();
	waitPacket();
	return request.data[1];
}

/* a module is gone */
void tellUnloaded(unsigned module)
{
	ANSWER_AS(struct stopped).reason = TELL_UNLOADED;
	ANSWER_AS(struct stopped).module = module;
	reply.length = 12;
	sendPacket();
	waitPacket();
}

/* WINDEBUG.DLL is let go of */
void tellEnd(void)
{
	if (sessions > 0) {
		ANSWER_AS(struct stopped).reason = TELL_END;
		reply.length = 2;
		sendPacket();
		waitPacket();
	}
}

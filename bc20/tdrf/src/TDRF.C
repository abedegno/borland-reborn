/* opts: -mm -O -d */
/* opts30: -mm -O -Z -d */
/* TDRF.C: works with files on another machine, on which TDREMOTE runs, over a serial line */
#include <stdio.h>
#include <stdlib.h>
#include <stdarg.h>
#include <string.h>
#include <ctype.h>
#include <bios.h>
#include <conio.h>
#include <dir.h>
#include <dos.h>
#include <fcntl.h>
#include <io.h>
#include <sys\stat.h>
#include "REMOTE.H"
#ifdef BC30
#include <mem.h>
#include "NETBIOS.H"
#endif

#ifdef BC30
#define VERSION		"3.00"
#define WAITING		"Waiting for handshake from remote driver (press Ctrl-Break to quit)\n"
#else
#define VERSION		"2.51"
#define WAITING		"Waiting for handshake from TDREMOTE (press Ctrl-Break to quit)\n"
#endif
#define ALLFILES	"????????.???"
#define FILEBLOCK	128	/* the most bytes of a file in one packet */
#define CTRL_C		3	/* the character */

unsigned _heaplen = 512;

void far copyTo(int argc, char **argv);
void far copyFrom(int argc, char **argv);
void far delete(int argc, char **argv);
void far renameFile(int argc, char **argv);
void far makeDir(int argc, char **argv);
void far removeDir(int argc, char **argv);
void far directory(int argc, char **argv);
void far changeDir(int argc, char **argv);

char badDrive[] = "Invalid destination disk drive";
char noRemoteFiles[] = "No matching files on remote";
char noFiles[] = "No matching files";
char writeFlag = 0;			/* -w */
char connected = 0;			/* TDREMOTE has answered */
#ifdef BC30
struct options options = { "$(*!@#$", 0, 3, SERIAL, "LOCAL", "REMOTE" };
#else
struct options options = { "$(*!@#$", 0, 3 };
#endif
char breakHit = 0;			/* how often Ctrl-Break was pressed */
char usageText[] =
	"Syntax:  TDRF [options] command [arguments]\n"
	"\n"
#ifdef BC30
	"  -rn<L;R>    Debug on a network with local machine L and remote machine R\n"
#endif
	"  -rp<#>      Set COM # port for remote link: 1=COM1, 2=COM2\n"
	"  -rs<#>      Set link speed: 1=9600 bps, 2=19Kbps, 3=38Kbps, 4=115Kbps\n"
	"  -w          Write options to exe file\n"
	"\n"
	"The default is -rp%d and -rs%d (use COM%d at %sbps).\n"
	"\n"
	"\"command\" can be either a word similar to the equivalent DOS command\n"
	"or a single letter abbreviation.  You can use wildcards with the\n"
	"dir, copy, del and copyfrom commands.  The commands are:\n"
	"\n"
	"Command       Letter    Arguments    Description\n"
	"------------------------------------------------\n"
	"copy, copyto  t         1 or 2       Copy file to remote system\n"
	"copyfrom      f         1 or 2       Copy file from remote system\n"
	"del, erase    e         1            Delete file\n"
	"dir           d         0 or 1       Directory\n"
	"ren           r         2            Rename file\n"
	"md            m         1            Make directory\n"
	"rd            k         1            Remove directory\n"
	"cd            c         0 or 1       Change drive/directory";

/* The commands. Each function gets the arguments after the command, and ends the program when it fails */
struct command {
	char *name;
	char letter;
	void (far *run)(int argc, char **argv);
	char minArgs;
	char maxArgs;
} commands[] = {
	{ "copyto", 't', copyTo, 1, 2 },
	{ "copy", 't', copyTo, 1, 2 },
	{ "copyfrom", 'f', copyFrom, 1, 2 },
	{ "del", 'e', delete, 1, 1 },
	{ "erase", 'e', delete, 1, 1 },
	{ "ren", 'r', renameFile, 2, 2 },
	{ "md", 'm', makeDir, 1, 1 },
	{ "rd", 'k', removeDir, 1, 1 },
	{ "dir", 'd', directory, 0, 1 },
	{ "cd", 'c', changeDir, 0, 1 }
};
#define NCOMMANDS	(sizeof commands / sizeof commands[0])

char *speeds[] = { "9600 ", "19 K", "38 K", "115 K" };

char buffer[2048];			/* of a file being received */

/* the help text, for -? and without arguments */
void far usage(void)
{
	printf("%s%s%s", "TD Remote File Utility  Version ", VERSION, "  Copyright (c) 1988, 1991 Borland Intl\n");
	printf(usageText, options.port + 1, options.speed + 1, options.port + 1, speeds[options.speed]);
	exit(0);
}

/* the part of a path after its drive and directory */
char *far baseName(char *path)
{
	char *name;
	char *slash;

	name = (name = strchr(path, ':')) == NULL ? path : name + 1;
	return name = (slash = strrchr(name, '\\')) == NULL ? name : slash + 1;
}

/* leaves only the drive or directory of a path */
static void near pascal stripName(char *path)
{
	char *p;

	if ((p = strrchr(path, '\\')) != NULL)
		*p = 0;
	else if ((p = strrchr(path, ':')) != NULL)
		p[1] = 0;
	else
		*path = 0;
}

/* has Ctrl-Break been pressed? */
int far breakPressed(void)
{
	kbhit();			/* lets DOS look for it */
	return breakHit;
}

/* Ctrl-Break: the program goes on, and breakPressed() tells */
int far breakHandler(void)
{
	breakHit++;
	return 1;
}

/* sends a packet of one byte */
static void near pascal sendByte(char c)
{
	send.length = 1;
	send.data[0] = c;
	sendPacket();
}

/* breaks the link, which TDREMOTE is told of, and ends the program */
void far quit(int code)
{
#ifdef BC30
	if (connected && !netFailed)
#else
	if (connected)
#endif
		sendByte(R_QUIT);
	closeLink();
#ifdef BC30
	if (options.link == NETWORK && netOpen && !netFailed) {
		endSession();
		deleteName(options.localName);
	}
#endif
	exit(code);
}

/* prints a message and ends the program */
void far fatal(char *format, ...)
{
	va_list args;

	args = _va_ptr;
	vprintf(format, args);
	printf("\n");
	quit(1);
}

/* an option that is wrong ends the program */
static void near pascal badOption(char *arg)
{
	fatal("Invalid command line option: %s", arg);
}

/* does what one option says */
static void near pascal option(char *arg)
{
	char *p;
#ifdef BC30
	char *names;
	char *end;
	int length;
#endif

	p = arg + 2;
	switch (arg[1]) {
	case '?':
	case 'h':
		usage();
		break;
	case 'w':
		writeFlag++;
		break;
	case 'r':
		switch (*p++) {
#ifdef BC30
		case 'n':	/* -rn- for no network, or the machines' names */
			if (*p == '-')
				options.link = SERIAL;
			else {
				options.link = NETWORK;
				if (*p == 0 || *p == ' ')
					break;
				names = strchr(p, ';');
				if ((end = strchr(p, ' ')) == NULL)
					end = strchr(p, 0);
				if (names == NULL || end < names) {
					if (end != p) {
						setmem(options.localName, sizeof options.localName, 0);
						length = end - p > NAMELEN ? NAMELEN : end - p;
						strncpy(options.localName, p, length);
					}
				} else {
					if (names - p != 0) {
						setmem(options.localName, sizeof options.localName, 0);
						length = names - p > NAMELEN ? NAMELEN : names - p;
						strncpy(options.localName, p, length);
					}
					setmem(options.remoteName, sizeof options.remoteName, 0);
					length = end - names - 1 > NAMELEN ? NAMELEN : end - names - 1;
					strncpy(options.remoteName, names + 1, length);
				}
				p = strchr(p, ' ');
				break;
			}
			break;
#endif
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
		default:
			badOption(arg);
		}
		break;
	default:
		badOption(arg);
	}
}

/* the time of day in ticks. bug: starts again at midnight, which the waiting loops do not expect */
long far ticks(void)
{
	return biostime(0, 0L);
}

/* waits for n ticks of the BIOS's clock */
void far waitTicks(int n)
{
	long end;

	end = ticks() + n;
	while (ticks() < end)
		;
}

/* sends a packet of length 0 */
static void near acknowledge(void)
{
	send.length = 0;
	sendPacket();
}

/* waits until TDREMOTE answers, and looks at its version */
void far handshake(void)
{
#ifdef BC30
	char called;
	char tries;
#endif
	char waiting;
#ifdef BC30
	char text[80];
#endif

#ifdef BC30
	called = 0;
	tries = 0;
#endif
	waiting = 0;
	for (;;) {
		if (breakPressed())
			fatal("Interrupted");
#ifdef BC30
		if (options.link == NETWORK && !called) {
			waiting = 1;
			if (findNetbios() != NO_COMMAND || resetAdapter() != 0)
				fatal("\nNo network present");
			sprintf(text, "Adding local name \"%s\"", options.localName);
			puts(text);
			netError(addName(options.localName));
			while (!breakPressed() && callName(options.localName, options.remoteName, 0, 0) != 0)
				;
			if (breakHit) {
				deleteName(options.localName);
				fatal("Interrupted");
			}
			netOpen = 1;
			called = 1;
			printf(WAITING);
		}
		if (options.link != NETWORK || !tries++)
#endif
		acknowledge();
		waitTicks(10);
		if (received() && reply.data[0] == 'A') {
			if (reply.data[3] == 2)
				break;
			if (reply.data[3] == 3) {
				setNoWait();
			} else {
				fatal("Wrong version of TDREMOTE");
				break;
			}
			break;
		} else if (!waiting) {
			waiting = 1;
			printf(WAITING);
		}
	}
}

/* TDRF [options] command [arguments]: all in small letters from here on */
void far main(int argc, register char **argv)
{
	char *program;
	char **arg;
	int n;
	char *p;
	struct command *command;

	program = argv[0];
	if (argc == 1)
		usage();
	for (n = argc, arg = argv + 1; --n; arg++)
		for (p = *arg; *p; p++)
			*p = tolower(*p);
	while (--argc && (**++argv == '-' || **argv == '/'))
		option(*argv);
	if (writeFlag)
		writeOptions(program);
	if (!argc)
		fatal("No remote command specified");
	ctrlbrk(breakHandler);
	for (command = commands; command < commands + NCOMMANDS; command++)
		if (strlen(*argv) == 1) {
			if (**argv == command->letter)
				break;
		} else if (strcmp(*argv, command->name) == 0)
			break;
	if (command == commands + NCOMMANDS)
		fatal("Invalid command: %s", *argv);
	argc--;
	if (command->minArgs > argc)
		fatal("Too few arguments");
	if (command->maxArgs < argc)
		fatal("Too many arguments");
	openLink(options.port, options.speed);
	handshake();
	connected++;
	(*command->run)(argc, argv + 1);
	quit(0);
}

/* path = the directory or drive dir, and name in it */
void far makePath(char *path, char *dir, char *name)
{
	char *end;

	strcpy(path, dir);
	end = path + strlen(path);
	if (end > path && end[-1] != ':' && end[-1] != '\\')
		*end++ = '\\';
	strcpy(end, name);
}

/* the time of a file on this machine */
long far fileTime(char *name)
{
	long time;
	int file;

	file = open(name, O_RDONLY);
	getftime(file, (struct ftime *)&time);
	close(file);
	return time;
}

/* sends a command with a name, and gives the result TDREMOTE answers */
int far command(int code, char *name)
{
	send.length = strlen(name) + 2;
	send.data[0] = code;
	strcpy(send.data + 1, name);
	sendPacket();
	waitReply();
	return reply.data[0];
}

/* is path a directory or only a drive? 1 yes, 0 no, -1 there is no such drive.
   bug: a directory on another drive becomes the current one there, for only the current drive's
   directory is put back. */
int far localDir(register char *path)
{
	int result;
	char oldDrive;
	char drive;
	char cwd[80];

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

/* the same on the other machine */
int far remoteDir(char *path)
{
	return command(R_ISDIR, path);
}

/* copies one file to the other machine */
static void near pascal sendFile(char *from, char *to)
{
	int file;
	int n;

	if ((file = open(from, O_RDONLY | O_BINARY)) < 0)
		fatal("Error opening file: %s", from);
	printf("Copying \"%s\" to \"%s\" on remote\n", from, to);
	send.length = strlen(to) + 6;
	send.data[0] = R_SEND;
	*(long *)(send.data + 1) = fileTime(from);
	strcpy(send.data + 5, to);
	while ((sendPacket(), waitReply(), n = read(file, send.data + 1, FILEBLOCK)) > 0)
		send.length = n + 1;
	close(file);
	acknowledge();
	waitReply();
	if (reply.data[0] == 0)
		fatal("Error writing file %s on remote system\n(Disk may be full)", to);
}

/* Is name more than one file? Then dir becomes its directory, and pattern the name to look for. */
static int near pascal localFiles(register char *name, char *dir, char *pattern)
{
	strcpy(dir, name);
	strcpy(pattern, name);
	if (strpbrk(name, "?*")) {
		stripName(dir);
		return 1;
	}
	if (localDir(name)) {
		makePath(pattern, name, ALLFILES);
		return 1;
	}
	return 0;
}

/* copyto from [to]: files of this machine to the other one. to can be a directory there, or for one file a
   name */
void far copyTo(int argc, register char **argv)
{
	char dir[82];
	char pattern[82];
	char to[82];

	if (localFiles(argv[0], dir, pattern)) {
		char *toDir;
		char isDir;
		struct ffblk ff;
		char from[82];
		int count;

		count = 0;
		toDir = "";
		if (argc == 2) {
			if ((isDir = remoteDir(argv[1])) > 0)
				toDir = argv[1];
			else
				fatal(isDir == 0 ? "Destination must be drive or directory" : badDrive);
		}
		if (findfirst(pattern, &ff, FA_RDONLY | FA_ARCH) == 0)
			do {
				if (strcmp(ff.ff_name, ".") && strcmp(ff.ff_name, "..")) {
					makePath(from, dir, ff.ff_name);
					makePath(to, toDir, ff.ff_name);
					sendFile(from, to);
					count++;
				}
			} while (!breakPressed() && findnext(&ff) == 0);
		if (!count)
			fatal(noFiles);
	} else {
		char isDir;

		if (argc == 2) {
			if ((isDir = remoteDir(argv[1])) > 0)
				makePath(to, argv[1], baseName(argv[0]));
			else if (isDir == 0)
				strcpy(to, argv[1]);
			else
				fatal(badDrive);
		} else {
			if (remoteDir(baseName(argv[0])) > 0)
				fatal("File name is a directory on remote");
			strcpy(to, baseName(argv[0]));
		}
		sendFile(argv[0], to);
	}
}

/* ends the program with the message if a command has given 0 */
void far check(int result, char *message)
{
	if (!result)
		fatal(message);
}

/* the time of a file on the other machine; 0 when there is none */
long far remoteTime(char *name)
{
	send.length = strlen(name) + 3;
	send.data[0] = R_GETTIME;
	strcpy(send.data + 1, name);
	sendPacket();
	waitReply();
	return ANSWER(long);
}

/* copies one file from the other machine */
static void near pascal receiveFile(char *from, char *to)
{
	char failed;
	long time;
#ifdef BC30
	int file;
#else
	register int file;
#endif
	register char *p;

	failed = 0;
	time = remoteTime(from);
	check(command(R_RECEIVE, from), "Can't find file on remote");
	file = open(to, O_RDWR | O_CREAT | O_TRUNC | O_BINARY, S_IWRITE);
	if (file < 0)
		fatal("Can't create file on local system: %s", to);
	acknowledge();
	printf("Copying \"%s\" on remote to \"%s\"\n", from, to);
	p = buffer;
	for (;;) {
		waitReply();
		if (reply.length > 0)
			reply.length--;
		memcpy(p, reply.data + 1, reply.length);
		p += reply.length;
		if (p >= buffer + sizeof buffer || reply.length == 0) {
			if (file >= 0 && write(file, buffer, p - buffer) != p - buffer)
				failed = 1;
			p = buffer;
			if (reply.length == 0)
				break;
		}
		acknowledge();
	}
	setftime(file, (struct ftime *)&time);
	close(file);
	if (failed) {
		unlink(to);
		fatal("Error writing file %s, disk may be full", to);
	}
}

/* 0 when there is a file; it is in reply then */
static int near pascal remoteFirst(char *pattern)
{
	command(R_FINDFIRST, pattern);
	return reply.data[0];
}

/* the next file after remoteFirst(): 0 when there is one, and it is in reply */
static int near remoteNext(void)
{
	sendByte(R_FINDNEXT);
	waitReply();
	return reply.data[0];
}

/* localFiles for a name on the other machine */
static int near pascal remoteFiles(register char *name, char *dir, char *pattern)
{
	strcpy(dir, name);
	strcpy(pattern, name);
	if (strpbrk(name, "?*")) {
		stripName(dir);
		return 1;
	}
	if (remoteDir(name)) {
		makePath(pattern, name, ALLFILES);
		return 1;
	}
	return 0;
}

/* copyfrom from [to]: the same in the other direction */
void far copyFrom(int argc, register char **argv)
{
	char dir[82];
	char pattern[82];
	char to[82];

	if (remoteFiles(argv[0], dir, pattern)) {
		char *toDir;
		char isDir;
		char from[82];
		int count;

		count = 0;
		toDir = "";
		if (argc == 2) {
			if ((isDir = localDir(argv[1])) > 0)
				toDir = argv[1];
			else
				fatal(isDir == 0 ? "Destination must be drive or directory" : badDrive);
		}
		if (remoteFirst(pattern) == 0)
			do {
				if (!(ANSWER(struct found).file.attrib & FA_DIREC)
				 && strcmp(ANSWER(struct found).file.name, ".") && strcmp(ANSWER(struct found).file.name, "..")) {
					makePath(from, dir, ANSWER(struct found).file.name);
					makePath(to, toDir, ANSWER(struct found).file.name);
					receiveFile(from, to);
					count++;
				}
			} while (!breakPressed() && remoteNext() == 0);
		if (!count)
			fatal(noRemoteFiles);
	} else {
		char isDir;

		if (argc == 2) {
			if ((isDir = localDir(argv[1])) > 0)
				makePath(to, argv[1], baseName(argv[0]));
			else if (isDir < 0)
				fatal(badDrive);
			else {
				strcpy(to, argv[1]);
#ifndef BC30
				(void)0;	/* match: keeps this end apart from the other branch's */
#endif
			}
		} else
			strcpy(to, baseName(argv[0]));
		receiveFile(argv[0], to);
	}
}

/* del files */
void far delete(int argc, char **argv)
{
	char dir[82];
	char pattern[82];
	char name[82];

	if (remoteFiles(argv[0], dir, pattern)) {
		int count;

		count = 0;
		if (remoteFirst(pattern) == 0)
			do {
				if (strcmp(ANSWER(struct found).file.name, ".") && strcmp(ANSWER(struct found).file.name, "..")) {
					makePath(name, dir, ANSWER(struct found).file.name);
					command(R_DELETE, name);
					count++;
				}
			} while (!breakPressed() && remoteNext() == 0);
		if (!count)
			fatal(noRemoteFiles);
	} else
		check(command(R_DELETE, argv[0]), "Can't find file to delete on remote");
}

/* ren old new */
void far renameFile(int argc, char **argv)
{
	send.length = strlen(argv[0]) + 2;
	send.data[0] = R_RENAME;
	strcpy(send.data + 1, argv[0]);
	sendPacket();
	waitReply();
	check(command(R_RENAME, argv[1]), "Can't rename file on remote");
}

/* md directory */
void far makeDir(int argc, char **argv)
{
	check(command(R_MKDIR, argv[0]), "Can't make directory on remote");
}

/* the other machine's current directory, in reply */
static char *near remoteCwd(void)
{
	sendByte(R_GETCWD);
	waitReply();
	return reply.data;
}

/* cd [directory]: without an argument shows where it is */
void far changeDir(int argc, char **argv)
{
	if (argc == 1)
		check(command(R_CHDIR, argv[0]), "Can't change to drive or directory on remote");
	else
		printf("%s\n", remoteCwd());
}

/* rd directory */
void far removeDir(int argc, char **argv)
{
	check(command(R_RMDIR, argv[0]), "Can't remove directory on remote");
}

/* dir [files]: name, size, date and time of each file, as DOS shows them, and the free space */
void far directory(int argc, char **argv)
{
	register char *name;
	int count;
	char amPm;
	char path[82];
	char title[80];

	name = argv[0];
	count = 0;
	strcpy(title, remoteCwd());
	if (argc == 0 || remoteDir(name)) {
		makePath(path, name, "*.*");
		name = path;
		if (argc)
			strcpy(title, name);
	}
	if (strcmp(baseName(name), "*") == 0) {
		stripName(name);
		makePath(name, name, "*.*");
	}
	printf(" Directory of  %s\n\n", title);
	send.length = strlen(name) + 2;
	send.data[0] = R_DIR;
	strcpy(send.data + 1, name);
	sendPacket();
	for (;;) {
		amPm = 'a';
		waitReply();
		if (reply.length == 0)
			break;
		count++;
		if ((bioskey(1) & 0xFF) == CTRL_C) {
			bioskey(0);
			breakHit++;
		}
		if (!breakPressed()) {
			if (strcmp(ANSWER(struct entry).name, ".") == 0 || strcmp(ANSWER(struct entry).name, "..") == 0)
				name = NULL;
			else if ((name = strchr(ANSWER(struct entry).name, '.')) != NULL)
				*name++ = 0;
			printf("%-8s %-3s ", ANSWER(struct entry).name, name != NULL ? name : "");
			if (ANSWER(struct entry).attrib & FA_DIREC)
				printf("<DIR>   ");
			else
				printf("%8ld", ANSWER(struct entry).size);
			if (ANSWER(struct entry).time.ft_hour == 0)
				ANSWER(struct entry).time.ft_hour = 12;
			else if (ANSWER(struct entry).time.ft_hour >= 12) {
				amPm = 'p';
				if (ANSWER(struct entry).time.ft_hour > 12)
					ANSWER(struct entry).time.ft_hour -= 12;
			}
			/* bug: 2000 is 100 */
			printf("  %2d-%2.2d-%2d  %2d:%2.2d%c\n", ANSWER(struct entry).time.ft_month,
				ANSWER(struct entry).time.ft_day, ANSWER(struct entry).time.ft_year + 80,
				ANSWER(struct entry).time.ft_hour, ANSWER(struct entry).time.ft_min, amPm);
			acknowledge();
		} else
			sendByte(0);
	}
	if (!count)
		fatal(noRemoteFiles);
	else {
		waitReply();
		printf("%6d File(s)  %8ld bytes free\n", count, ANSWER(long));
	}
}

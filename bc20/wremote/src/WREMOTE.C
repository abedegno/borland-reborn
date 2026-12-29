/* opts: -ms -2 -WS -O -d -Fc */
/* WREMOTE.C: WREMOTE.EXE of Borland C++ 2.0, which debugs a Windows program for Turbo Debugger at the
   other end of a serial line */
#include <windows.h>
#include <stdio.h>
#include <stdlib.h>
#undef atoi			/* the function, not the macro for atol() */
#include <stdarg.h>
#include <string.h>
#include <alloc.h>
#include <dir.h>
#include <dos.h>
#include <fcntl.h>
#include <io.h>
#include "WREMOTE.H"

/* match: the library's functions, not the instructions that DOS.H makes the compiler use */
#undef inportb
#undef outportb

#define PIC_MASK	0x21	/* the interrupt controller's mask */
#define TIMER		1

char breakCount;		/* how often Ctrl-Break was pressed */

char *iniFile = "wremote.ini";

static int port;
static int speed;
static char startDir[80];
static int stopClock;			/* no timer interrupts while the debugger works */
static char quitWithTD;

/* shows a message like printf() in a box, which waits */
void message(char *format, ...)
{
	char text[128];
	va_list args;

	args = _va_ptr;
	vsprintf(text, format, args);
	MessageBox(NULL, text, "WRemote", MB_ICONEXCLAMATION);
}

/* can the file be opened? */
int fileExists(char *name)
{
	int file;

	if ((file = open(name, O_RDONLY)) > 0) {
		close(file);
		return 1;
	}
	return 0;
}

/* an option that is wrong */
void badSwitch(char *arg)
{
	message("Invalid switch: %s", arg);
}

/* looks for -c, which names another file with settings */
int findConfig(int argc, char **argv)
{
	char *p;

	while (--argc && (**++argv == '-' || **argv == '/')) {
		p = *argv + 1;
		switch (*p++) {
		case 'c':
			if (!fileExists(p)) {
				message("Can't find configuration file: %s", p);
				return 0;
			}
			iniFile = p;
			break;
		}
	}
	return 1;
}

/* the other switches: -dDIRECTORY, -rcN, -rpN, -rqN, -rsN */
int options(int argc, char **argv)
{
	while (--argc && (**++argv == '-' || **argv == '/')) {
		char *arg = *argv;
		char *p = arg + 2;
		int value;

		switch (arg[1]) {
		case 'c':
			break;
		case 'd':
			strcpy(startDir, p);
			break;
		case 'r':
			value = atoi(p + 1);
			switch (*p) {
			case 'c':
				stopClock = value;
				break;
			case 'p':
				port = value;
				break;
			case 'q':
				quitWithTD = value;
				break;
			case 's':
				speed = value;
				break;
			default:
				badSwitch(arg);
				return 0;
			}
			break;
		default:
			badSwitch(arg);
			return 0;
		}
	}
	return 1;
}

/* how often Ctrl-Break was pressed since the last call. The key that keyboard() holds is dropped */
int breakPressed(void)
{
	int count;

	if (keyboard(1))
		keyboard(0);
	count = breakCount;
	breakCount = 0;
	return count;
}

/* the settings come from WREMOTE.INI and the command line; then it does what Turbo Debugger asks for until
   that ends */
int PASCAL WinMain(HANDLE instance, HANDLE previous, LPSTR commandLine, int show)
{
	int mask;
	int argc;
	int drive;
	char line[128];
	char *argv[32];
	char **arg;
	char *p;

	arg = argv;
	argc = 1;
	*arg++ = "";
	p = line;
	while ((*p++ = *commandLine++) != 0)
		;
	for (p = strtok(line, " "); p; p = strtok(NULL, " ")) {
		*arg++ = p;
		argc++;
	}
	if (!findConfig(argc, argv))
		return 0;
	GetPrivateProfileString("WRemote", "Directory", "", startDir, sizeof startDir, iniFile);
	quitWithTD = GetPrivateProfileInt("WRemote", "Quit", 1, iniFile);
	stopClock = GetPrivateProfileInt("WRemote", "Clock", 0, iniFile);
	port = GetPrivateProfileInt("WRemote", "Port", 1, iniFile);
	speed = GetPrivateProfileInt("WRemote", "BaudRate", 19200, iniFile);
	if (!options(argc, argv))
		return 0;
	if (!openLink(speed, port)) {
		message("Can't open COM%d serial port", port);
		return 0;
	}
	if (stopClock) {
		outportb(PIC_MASK, (mask = inportb(PIC_MASK)) | TIMER);
	}
	if (startDir[0]) {
		if (startDir[1] == ':') {
			/* bug: the letter should be in the sum: this gives 60h, a drive that there is not */
			drive = startDir[0] - 'a' <= startDir[0] && startDir[0] <= 'z' ? 'a' - 1 : 'A' - 1;
			setdisk(drive);
		}
		chdir(startDir);
	}
	hookKeyboard();
	while (!breakPressed()) {
		poll();
		if (received())
			if (!dispatch())
				if (quitWithTD)
					break;
	}
	if (stopClock)
		outportb(PIC_MASK, mask);
	endProgram();
	closeLink();
	unhookKeyboard();
	return 0;
}

/* From here to nothing(): not used */
static void *near pascal allocate(unsigned size)
{
	void *p;

	if ((p = malloc(size)) != NULL)
		memset(p, 0, size);
	return p;
}

static void near pascal release(void *p)
{
	free(p);
}

/* a copy of s in new memory */
static char *near pascal duplicate(char *s)
{
	char *p;

	if (s) {
		p = allocate(strlen(s) + 1);
		if (p)
			strcpy(p, s);
		return p;
	}
	return NULL;
}

static int near pascal larger(int a, int b)
{
	return a > b ? a : b;
}

void nothing(void)
{
}

/* timer interrupts again, while the program runs */
void clockOn(void)
{
	if (stopClock)
		outportb(PIC_MASK, inportb(PIC_MASK) & ~TIMER);
}

/* none while the debugger works; only when WREMOTE.INI says so */
void clockOff(void)
{
	if (stopClock)
		outportb(PIC_MASK, inportb(PIC_MASK) | TIMER);
}

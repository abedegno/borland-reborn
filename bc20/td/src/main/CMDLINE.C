/* target: ovr126 */
/* tprof: ovr065 */
/* opts: -mm -O -d -Y -Z */
/* CMDLINE.C: starts all parts of the debugger, in the order that they need, and reads the options of the command line

   What each option sets. A sign behind the option turns it off: -r- clears useRemote. Capital letters are the same.
   The options that have names here are the variables of switchOptions in CONFIG.H, so the configuration file sets them too,
   and the command line comes after it. Turbo Profiler has no -k, -l, -sm and -w.

	-c<file>	configurationFile: read this file and not TDCONFIG.TD		before the configuration is read
	-do -dp -ds	displayMode = DISPLAY_TWO, DISPLAY_FLIP, DISPLAY_SWAP
	-h -?		shows the options and ends
	-i		allowPspSwitch
	-k		allowKeyLog
	-l		startAtEntry
	-m<n>		the size of the near heap in KB: the start-up module reads it, and nothing here does.
			0 is all there is, other numbers up to 6 are 7, and those above 18 are 0
	-p		useMouse
	-r		useRemote
	-rp<n>		useRemote, and remotePort = n - 1
	-rs<n>		useRemote, and remoteSpeed = n - 1
			bug (seen by running, for -rs1), in Turbo Profiler only: these three do nothing. Its help text offers them,
			and SERIAL.C is in the program, but nothing there reads the variables or calls openLink()
	-sc		ignoreCase
	-sd<dirs>	adds source directories; there may be several, with ; between them
	-sm<n>		symbolMemory = n, in KB
	-vg		saveGraphics
	-vn		fewLines
	-vp		mustSavePalette							before the screen is looked at
	-w		windowsProgram
	-y<n>		the size of the buffer for overlays in KB, 20 to 256: MAIN.C
	-ye<n>		overlayPages = n, 16 KB each: MAIN.C */
#include <dos.h>
#include <io.h>
#include "SYMBOLS.H"
#include "COMMANDS.H"
#include "TASKS.H"
#include "KEYLOG.H"
#include "TARGET.H"
#include "RUN.H"
#include "SYMLOAD.H"
#include "HISTORY.H"
#include "LOADPROG.H"
#include "REMOTE.H"
#include "BREAKS.H"
#include "WATCHES.H"
#include "STACKWIN.H"
#include "CONFIG.H"
#include "STARTUP.H"
#include "TOOLS.H"
#include "TEXTS.H"
#ifdef PROFILER
#include "MENUS.H"
void far startChanges(void);
void far findReadingCost(void);
void far measureHooks(void);
void far startInterruptLists(void);
void far startFileLists(void);
#endif

#ifdef PROFILER
unsigned _stklen = 0x1800;
unsigned _heaplen = 0x4000;
#else
unsigned _stklen = 0x800;
unsigned _heaplen = 0x5000;
#endif
char mustSavePalette = 0;			/* SCRNINIT.C reads it */
char configurationRead;			/* 0: the main loop has to say that the file was not found */
static int usageLength = 1;
static char usage[] =
	"\n"
#ifdef PROFILER
	"Syntax: TPROF [options] [program [arguments]]   -x-  = turn option x off\n"
#else
	"Syntax: TD [options] [program [arguments]]   -x-  = turn option x off\n"
#endif
	"\n"
	"  -c<file>     Use configuration file <file>\n"
	"  -do,-dp,-ds  Screen updating: do=Other display, dp=Page flip, ds=Screen swap\n"
	"  -h,-?        Display this help screen\n"
	"  -i           Allow process id switching\n"
#ifndef PROFILER
	"  -k           Allow keystroke recording\n"
	"  -l           Assembler startup\n"
#endif
	"  -m<#>        Set heap size to # kbytes\n"
	"  -p           Use mouse\n"
#ifdef PROFILER
	"  -r           Use remote analysis\n"
#else
	"  -r           Use remote debugging\n"
#endif
	"  -rp<#>       Set COM # port for remote link\n"
	"  -rs<#>       Remote link speed: 1=slowest, 2=slow, 3=medium, 4=fast\n"
	"  -sc          No case checking on symbols\n"
	"  -sd<dir>     Source file directory <dir>\n"
#ifndef PROFILER
	"  -sm<#>       Set spare symbol memory to # Kbytes (max 256Kb)\n"
#endif
	"  -vg          Complete graphics screen save\n"
	"  -vn          43/50 line display not allowed\n"
	"  -vp          Enable EGA/VGA palette save\n"
#ifndef PROFILER
	"  -w           Debug remote Windows program (must use -r as well)\n"
#endif
	"  -y<#>        Set overlay area size in Kb\n"
	"  -ye<#>       Set EMS overlay area size to # 16Kb pages\n"
;

#define PORT_IRQ_MASK	0x21
#define IRQ_KEYBOARD	2
#define MONITOR_SPLIT_MEMORY	0x18	/* AX: the debugger's PSP. From here on the program has memory of its own */
#define MONITOR_SET_BREAK_KEY	0x30	/* DX:AX: what is called; CL: scan code; CH: shift keys */
#define MOST_SYMBOL_MEMORY	256
#define DOS_LINE	128		/* of DOS's command line */

/* shared texts, which the window "About" shows, too */
extern char copyrightText[];		/* " Copyright (c) 1988,91" */

/* the options that have to be known before the configuration is read and the screen is looked at */
static void near pascal readEarlyOptions(register int argc, register char **argv)
{
	while (--argc && (**++argv == '-' || **argv == '/')) {
		lowerCase(*argv);
		earlySwitch(*argv);
	}
}

void far runDebugger(int argc, char **argv)
{
	int failed = LOADED;

	startTasks();
#ifndef PROFILER
	savedStackPointer = _SP;
#endif
	checkNumberedCalls();
	useNumberedCalls();
	usageLength = sizeof(usage);
	printf("%s %s %s %s\n", productText, versionText, copyrightText, companyText);
	nameConfigurationFile(0);
	readEarlyOptions(argc, argv);
	detectCpu();
	if (monitorRuns) {
		unsigned psp = getPsp();

		closeOverlays();
		_BX = MONITOR_SPLIT_MEMORY;
		_AX = psp;
		geninterrupt(MONITOR);
		setErrorHandler();
#ifdef PROFILER
		openOverlays();
#endif
	}
#ifdef PROFILER
	startChanges();
#else
	detectFpu();
#endif
	initScreen();
	configurationRead = loadInitialSetup(ownColours());
	dropNumberedCalls();
	outportb(PORT_IRQ_MASK, inportb(PORT_IRQ_MASK) | IRQ_KEYBOARD);
	installVectors();
	outportb(PORT_IRQ_MASK, inportb(PORT_IRQ_MASK) & ~IRQ_KEYBOARD);
	if (monitorRuns) {
		target = &monitorTarget;
		_DX = FP_SEG(stop);
		_AX = FP_OFF(stop);
		_CL = interruptKey;
		_CH = interruptShifts;
		_BX = MONITOR_SET_BREAK_KEY;
		geninterrupt(MONITOR);
	}
	while (--argc && (**++argv == '-' || **argv == '/'))
		setOption(*argv);
#ifndef PROFILER
	followLanguage();
	if (useRemote && !monitorRuns) {
		target = &remoteTarget;
		puts("Waiting for handshake from remote debugger (ctrl-break to quit)");
		openLink(remotePort, remoteSpeed);
		awaitHello();
		cpuType = remoteCpu;
	}
#endif
	beginOwnScreen();
	clearDesktop();
#ifndef PROFILER
	startBreakpoints();
#endif
	startEms();
	startSavedAreas();
#ifndef PROFILER
	startHistory();
	startKeyLog();
#endif
	startFarBlocks();
	startWindows();
	openHelpFile();
#ifdef PROFILER
	findReadingCost();
	measureHooks();
	startInterruptLists();
	startFileLists();
#else
	createWatches();
	createCallList();
	reserveSymbolMemory();
	noProgram();
	keepEmulatorVectors();
	saveFpu();
#endif
	if (argc > 0) {
		char line[DOS_LINE];

		line[0] = 0;
		while (argc > 0) {
			strcat(line, *argv++);
			if (--argc)
				strcat(line, blankText);
		}
		failed = loadCommandLine(line);
	}
#ifndef PROFILER
	startRecording();
#endif
	redraw = 1;
	showNewProgram(1);
	if (failed != LOADED) {
		int shown;

		if (!programShown)
			redrawOrShow();
		else
			takeScreenBack();
		shown = hideCursor();
		sayWhatFailed(failed);
		setCursorShown(shown);
#ifdef PROFILER
		if (!hasProgramName())
			openMenuBar();
#endif
	}
#ifndef PROFILER
	disableMenuCommands();
#endif
	mainLoop();
}

static void near pascal setSwitch(register char *to, register char sign)
{
	if (sign == '-')
		*to = 0;
	else
		*to = 1;
}

static void near pascal invalidSwitch(register char *option)
{
	fatal("Invalid switch: %s", option);
}

void far setOption(char *option)
{
	register char *p = option + 2;
#ifndef PROFILER
	int n;
#endif

	switch (option[1]) {
	case 'd':
		switch (*p++) {
		case 'o':
			displayMode = DISPLAY_TWO;
			break;
		case 'p':
			displayMode = DISPLAY_FLIP;
			break;
		case 's':
			displayMode = DISPLAY_SWAP;
			break;
		default:
			invalidSwitch(option);
		}
		break;
	case 'i':
		setSwitch(&allowPspSwitch, *p);
		break;
#ifndef PROFILER
	case 'k':
		setSwitch(&allowKeyLog, *p);
		break;
	case 'l':
		setSwitch(&startAtEntry, *p);
		break;
#endif
	case 'p':
		setSwitch(&useMouse, *p);
		break;
	case 'r':
		switch (*p++) {
		case 0:
		case '-':
			setSwitch(&useRemote, p[-1]);
			break;
		case 'p':
			useRemote = 1;
			remotePort = atol(p) - 1;
			break;
		case 's':
			useRemote = 1;
			remoteSpeed = atol(p) - 1;
			break;
		default:
			invalidSwitch(option);
		}
		break;
	case 's':
		switch (*p++) {
		case 'c':
			setSwitch(&ignoreCase, *p);
			break;
		case 'd':
			useSourceDirectories(p);
			break;
#ifndef PROFILER
		case 'm':
			/* bug (seen by running): symbolMemory is a byte, so 256 becomes 0, the most that the
			   help text allows, and what is made 256 here, too */
			if ((n = atol(p)) > MOST_SYMBOL_MEMORY)
				n = MOST_SYMBOL_MEMORY;
			symbolMemory = n;
			break;
#endif
		default:
			invalidSwitch(option);
		}
		break;
	case 'v':
		switch (*p++) {
		case 'g':
			setSwitch(&saveGraphics, *p);
			break;
		case 'n':
			setSwitch(&fewLines, *p);
			break;
#ifndef PROFILER
		case 'p':
			break;
		default:
			invalidSwitch(option);
#endif
		}
		break;
#ifndef PROFILER
	case 'w':
		setSwitch(&windowsProgram, *p);
		break;
#endif
	case 'c':			/* done already: earlySwitch(), the start-up module, MAIN.C */
	case 'm':
	case 'y':
		break;
	case 'h':
	case '?': {
		place cursor;

		write(1, usage, usageLength);
		readCursor(&cursor);
		placeCursor(&cursor);
		leave();
	}
	default:
		invalidSwitch(option);
	}
}

void far earlySwitch(char *option)
{
	register char *p = option + 2;

	switch (option[1]) {
	case 'c':
		nameConfigurationFile(p);
		break;
	case 'v':
		if (*p == 'p')
			mustSavePalette++;
	}
}

/* target: ovr126 */
/* tprof: ovr065 */
/* tdw: seg005_0000 */
/* td286: seg024 */
/* td286 bc30: seg025 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: ovr073 */
/* tdw bc30: seg006_04EE */
/* tprofw bc30: seg006_0FF6 */
/* td bc30: ovr132 */
/* CMDLINE.C: starts all parts of the debugger, in the order that they need, and reads the options of the command line

   What each option sets. A sign behind the option turns it off: -r- clears useRemote. Capital letters are the same.
   The options that have names here are the variables of switchOptions in CONFIG.H, so the configuration file sets them too,
   and the command line comes after it. Turbo Profiler has no -k, -l, -sm and -w.
   Turbo Debugger 286 has no -r, -sm, -w and -y, and its -vp does nothing on an EGA (SCRNINIT.C).
   Turbo Debugger for Windows has only -c, -do, -ds, -h, -l, -p, -sc, -sd and -t; it takes -w, too, and does not tell.
   Turbo Profiler for Windows has the same with -b and without -l, and takes -dp, -vg, -vn, -vp and -w, too.

	-b		inBatch: Turbo Profiler from 3.0 on, which has no -i any more but has -w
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
	-rn<l;r>	useRemote = REMOTE_NETWORK, localName and remoteName, up to 16 characters each: since 3.0
	-rp<n>		useRemote, and remotePort = n - 1
	-rs<n>		useRemote, and remoteSpeed = n - 1
			bug (seen by running, for -rs1), in Turbo Profiler of 2.0 only: these three do nothing. Its help text offers them,
			and SERIAL.C is in the program, but nothing there reads the variables or calls openLink()
	-sc		ignoreCase
	-sd<dirs>	adds source directories; there may be several, with ; between them
	-sm<n>		symbolMemory = n, in KB
	-t<dir>		startDirectory: the current one at the start, for Windows only	before the configuration is read
	-vg		saveGraphics
	-vn		fewLines
	-vp		mustSavePalette							before the screen is looked at
	-w		windowsProgram
	-y<n>		the size of the buffer for overlays in KB, 20 to 256: MAIN.C
	-ye<n>		overlayPages = n, 16 KB each: MAIN.C */
#include <dos.h>
#include <io.h>
#if defined(BC30) && defined(TDW) && !defined(PROFILER)
extern char linkKind;			/* CONFIG.H. match: before the other headers, for the order of the variables */
#endif
#if defined(TDW) && defined(PROFILER)
extern char inBatch;			/* the same */
#endif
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
#ifdef BC30
#include "MAINCMDS.H"
#include "OVERWIN.H"
#endif
#endif
/* the program can be on another machine; Turbo Profiler can do that from 3.0 on */
#if !defined(TDW) && !defined(TD286)
#if !defined(PROFILER) || defined(BC30)
#define HAS_LINK
#endif
#endif

#ifdef TD286
#include "CLIB.H"
#include "HWBREAK.H"
#include "PROTECT.H"
static void far setOption(char *option);	/* match: static here, for the calls from this file are near */
static void far earlySwitch(char *option);
#endif
#ifdef TDW
#include "GETINFO.H"
#include "WINSELF.H"
#ifdef BC30
#include "HWBREAK.H"
#endif
#ifdef PROFILER
unsigned _stklen = 0x1000;		/* both as in TPROF.EXE; here nothing uses them */
unsigned _heaplen = 0x4800;
#else
int stackTop = -2;			/* TD286.EXE's NOPROG.C uses it; here nothing does */
#endif
char forWindows = 0;			/* SCRNINIT.C reads it as mustSavePalette */
#else
#ifdef PROFILER
unsigned _stklen = BY_VERSION(0x1800, 0x1000);
unsigned _heaplen = BY_VERSION(0x4000, 0x4800);
#else
#ifdef TD286
int stackTop = -2;			/* NOPROG.C: the first value of savedStackPointer */
#else
unsigned _stklen = 0x800;
unsigned _heaplen = BY_VERSION(0x5000, 0x4E00);
#endif
#endif
char mustSavePalette = 0;			/* SCRNINIT.C reads it */
#endif
char configurationRead;			/* 0: the main loop has to say that the file was not found */
#ifdef BC30
#ifdef PROFILER
char inBatch;
#endif
char linkKind;
#endif
static int usageLength = 1;
#ifdef TDW
static char *startDirectory = 0;
#endif
static char usage[] =
#ifdef TDW
#ifdef PROFILER
	"Syntax: TPROFW [options] [program [arguments]]\n"
#else
	"Syntax: TDW [options] [program [arguments]]\n"
#endif
	"\n"
	"  -x-  = turn option x off\n"
	"\n"
#ifdef PROFILER
	"  -b\tRun in batch mode\n"
#endif
	"  -c<file>\tUse configuration file <file>\n"
	"  -do,-ds\tScreen updating: do=Other display,\n"
	"\tds=Screen swap\n"
	"  -h,-?\tDisplay this help screen\n"
#ifndef PROFILER
	"  -l\tAssembler startup\n"
#endif
	"  -p\tUse mouse\n"
	"  -sc\tNo case checking on symbols\n"
	"  -sd<dir> Source file directory <dir>\n"
	"  -t<dir>\tStart with current directory <dir>\n"
#else
	"\n"
#ifdef PROFILER
	"Syntax: TPROF [options] [program [arguments]]   -x-  = turn option x off\n"
#else
#ifdef TD286
	"Syntax: TD286 [options] [program [arguments]]   -x-  = turn option x off\n"
#else
	"Syntax: TD [options] [program [arguments]]   -x-  = turn option x off\n"
#endif
#endif
	"\n"
#if defined(PROFILER) && defined(BC30)
	"  -b           Run in batch mode\n"
#endif
	"  -c<file>     Use configuration file <file>\n"
	"  -do,-dp,-ds  Screen updating: do=Other display, dp=Page flip, ds=Screen swap\n"
	"  -h,-?        Display this help screen\n"
#if !defined(PROFILER) || !defined(BC30)
	"  -i           Allow process id switching\n"
#endif
#ifndef PROFILER
	"  -k           Allow keystroke recording\n"
	"  -l           Assembler startup\n"
#endif
	"  -m<#>        Set heap size to # kbytes\n"
	"  -p           Use mouse\n"
#ifndef TD286
#ifdef PROFILER
	"  -r           Use remote analysis\n"
#else
	"  -r           Use remote debugging\n"
#endif
#ifdef BC30
#ifdef PROFILER
	"  -rn<L;R>     Profile on a network with local machine L and remote machine R\n"
#else
	"  -rn<L;R>     Debug on a network with local machine L and remote machine R\n"
#endif
#endif
	"  -rp<#>       Set COM # port for remote link\n"
	"  -rs<#>       Remote link speed: 1=slowest, 2=slow, 3=medium, 4=fast\n"
#endif
	"  -sc          No case checking on symbols\n"
	"  -sd<dir>     Source file directory <dir>\n"
#if !defined(PROFILER) && !defined(TD286)
	"  -sm<#>       Set spare symbol memory to # Kbytes (max 256Kb)\n"
#endif
	"  -vg          Complete graphics screen save\n"
	"  -vn          43/50 line display not allowed\n"
	"  -vp          Enable EGA/VGA palette save\n"
#if !defined(PROFILER) && !defined(TD286)
	"  -w           Debug remote Windows program (must use -r as well)\n"
#endif
#if defined(PROFILER) && defined(BC30)
	"  -w           Profile remote Windows program (must use -r as well)\n"
#endif
#ifndef TD286
	"  -y<#>        Set overlay area size in Kb\n"
	"  -ye<#>       Set EMS overlay area size to # 16Kb pages\n"
#endif
#endif
;

#define PORT_IRQ_MASK	0x21
#define IRQ_KEYBOARD	2
#define MONITOR_SPLIT_MEMORY	0x18	/* AX: the debugger's PSP. From here on the program has memory of its own */
#define MONITOR_SET_BREAK_KEY	0x30	/* DX:AX: what is called; CL: scan code; CH: shift keys */
#define MOST_SYMBOL_MEMORY	256
#define HELD_FAR_MEMORY	0x9000		/* TD286: asked for first, and never given back */
#define DOS_LINE	128		/* of DOS's command line */

/* shared texts, which the window "About" shows, too */
extern char copyrightText[];		/* " Copyright (c) 1988,91" */

/* the options that have to be known before the configuration is read and the screen is looked at */
static void near pascal readEarlyOptions(int argc, char **argv)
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
#if !defined(PROFILER) && !defined(TD286)
	savedStackPointer = _SP;
#endif
#ifdef TDW
	forWindows++;
	windowsProgram++;
	target = &localTarget;
#else
#ifdef TD286
	farmalloc(HELD_FAR_MEMORY);
	target = &localTarget;
	startRealPart();
#else
	checkNumberedCalls();
#endif
	useNumberedCalls();
#endif
	usageLength = sizeof(usage);
#ifndef TDW
	printf("%s %s %s %s\n", productText, versionText, copyrightText, companyText);
#endif
	nameConfigurationFile(0);
	readEarlyOptions(argc, argv);
#if defined(TDW) && defined(BC30)
	loadVideoDll();
#endif
#ifdef TDW
	if (startDirectory)
		changeToDirectory(startDirectory);
#endif
	detectCpu();
#if !defined(TDW) && !defined(TD286)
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
#endif
#ifdef PROFILER
	startChanges();
#endif
#if !defined(PROFILER) && !defined(TD286)
	detectFpu();
#endif
	initScreen();
	configurationRead = loadInitialSetup(ownColours());
#ifdef TD286
	openHardwareDebugger((unsigned long)realHardwareHandler());
#endif
#if defined(TDW) && defined(BC30) && !defined(PROFILER)
	openHardwareDebugger(0L);
#endif
#if !defined(TDW) && !defined(TD286)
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
#endif
	while (--argc && (**++argv == '-' || **argv == '/'))
		setOption(*argv);
#ifdef BC30
	linkKind = useRemote;
#endif
#ifndef PROFILER
	followLanguage();
#endif
#ifdef HAS_LINK
	if (useRemote && !monitorRuns) {
		target = &remoteTarget;
#ifdef BC30
		if (useRemote == REMOTE_NETWORK) {
			openNetwork();
			linkOpen++;
		} else {
			puts("Waiting for handshake from remote driver (Ctrl-Break to quit)");
			openLink(remotePort, remoteSpeed);
		}
#else
		puts("Waiting for handshake from remote debugger (ctrl-break to quit)");
		openLink(remotePort, remoteSpeed);
#endif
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
#ifndef TDW
	findReadingCost();
	measureHooks();
	startInterruptLists();
	startFileLists();
#endif
#else
	createWatches();
	createCallList();
#if !defined(BC30) || !defined(TD286) && !defined(TDW)
	reserveSymbolMemory();
#endif
	noProgram();
#if !defined(TDW) && !defined(TD286)
	keepEmulatorVectors();
#endif
#ifndef TD286
	saveFpu();
#endif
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
#ifdef TDW
	startConversation();
#endif
	startRecording();
#endif
#if defined(PROFILER) && defined(BC30)
	if (inBatch) {
		if (failed != LOADED)
			fatal("%Fs", messages[failed].text);
		runBatch();
	}
#ifndef TDW
	zeroTheOverlayCounts();
#endif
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
#if !defined(PROFILER) && !defined(TDW)
	disableMenuCommands();
#endif
#if defined(PROFILER) && defined(BC30)
#ifndef TDW
	disableMenuCommands();			/* those that do not go with a program of Windows */
#endif
	offerForMode();
#endif
	mainLoop();
}

static void near pascal setSwitch(char *to, char sign)
{
	if (sign == '-')
		*to = 0;
	else
		*to = 1;
}

static void near pascal invalidSwitch(char *option)
{
	fatal("Invalid switch: %s", option);
}

void far setOption(char *option)
{
	char *p = option + 2;
#if defined(BC30) && !defined(TD286)
	char *end, *semicolon;
	int length;
#endif
#if !defined(PROFILER) && !defined(TDW) && !defined(TD286)
	int n;
#endif

	switch (option[1]) {
#if defined(PROFILER) && defined(BC30)
	case 'b':
		inBatch = 1;
		break;
#endif
#if !defined(TDW) || defined(BC30)
	case 'c':			/* done already: earlySwitch() */
		break;
#endif
	case 'd':
		switch (*p++) {
		case 'o':
			displayMode = DISPLAY_TWO;
			break;
#if !defined(TDW) || defined(PROFILER)
		case 'p':
			displayMode = DISPLAY_FLIP;
			break;
#endif
		case 's':
			displayMode = DISPLAY_SWAP;
			break;
		default:
			invalidSwitch(option);
		}
		break;
#if !defined(TDW) || defined(PROFILER)
	case 'm':			/* the start-up module */
		break;
#if !defined(PROFILER) || !defined(BC30)
	case 'i':
		setSwitch(&allowPspSwitch, *p);
		break;
#endif
#endif
#ifndef PROFILER
#ifndef TDW
	case 'k':
		setSwitch(&allowKeyLog, *p);
		break;
#endif
	case 'l':
		setSwitch(&startAtEntry, *p);
		break;
#endif
	case 'p':
		setSwitch(&useMouse, *p);
		break;
#if !defined(TDW) && !defined(TD286)
	case 'r':
		switch (*p++) {
		case 0:
		case '-':
			setSwitch(&useRemote, p[-1]);
			break;
#ifdef BC30
		case 'n':
			if (*p == '-')
				useRemote = REMOTE_NONE;
			else {
				useRemote = REMOTE_NETWORK;
				if (*p && *p != ' ') {
					semicolon = strchr(p, ';');
					if ((end = strchr(p, ' ')) == 0)
						end = strchr(p, 0);
					if (!semicolon || end < semicolon) {
						if (end != p) {
							setmem(localName, NETWORK_NAME + 1, 0);
							length = end - p > NETWORK_NAME ? NETWORK_NAME : end - p;
							strncpy(localName, p, length);
						}
					} else {
						if (semicolon - p) {
							setmem(localName, NETWORK_NAME + 1, 0);
							length = semicolon - p > NETWORK_NAME ? NETWORK_NAME : semicolon - p;
							strncpy(localName, p, length);
						}
						setmem(remoteName, NETWORK_NAME + 1, 0);
						length = end - semicolon - 1 > NETWORK_NAME ? NETWORK_NAME : end - semicolon - 1;
						strncpy(remoteName, semicolon + 1, length);
					}
					p = strchr(p, ' ');
				}
			}
			break;
#endif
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
#endif
	case 's':
		switch (*p++) {
		case 'c':
			setSwitch(&ignoreCase, *p);
			break;
		case 'd':
			useSourceDirectories(p);
			break;
#if !defined(PROFILER) && !defined(TDW) && !defined(TD286)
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
#if defined(TDW) && defined(PROFILER)
	case 't':			/* done already, too */
		break;
#endif
#if !defined(TDW) || defined(PROFILER)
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
#else
#ifdef BC30
		default:			/* bug (read, not run): a wrong letter behind -v is not reported */
			break;
#endif
#endif
		}
		break;
#endif
#if defined(TDW) || defined(HAS_LINK) && defined(BC30)
#define HAS_WINDOWS_OPTION
#endif
#if !defined(PROFILER) && !defined(TD286)
#define HAS_WINDOWS_OPTION
#endif
#if defined(TDW) && defined(BC30) && !defined(PROFILER)
	case 't':			/* done already, too */
		break;
#endif
#ifdef HAS_WINDOWS_OPTION
	case 'w':
		setSwitch(&windowsProgram, *p);
		break;
#endif
#ifdef TDW
#ifndef BC30
	case 'c':			/* done already: earlySwitch() */
	case 't':
		break;
#endif
#else
#ifndef TD286
	case 'y':			/* MAIN.C */
		break;
#endif
#endif
	case 'h':
	case '?': {
#ifdef TDW
		leaveWindows();
		sayInWindow(usage);
		quit(0);
#else
		place cursor;

		write(1, usage, usageLength);
		readCursor(&cursor);
		placeCursor(&cursor);
		leave();
#endif
	}
	default:
		invalidSwitch(option);
	}
}

void far earlySwitch(char *option)
{
	char *p = option + 2;

	switch (option[1]) {
	case 'c':
		nameConfigurationFile(p);
		break;
#ifdef TDW
	case 't':
		startDirectory = p;
#ifdef PROFILER
		break;
	case 'v':
		if (*p == 'p')
			forWindows++;
#endif
#else
	case 'v':
		if (*p == 'p')
			mustSavePalette++;
#endif
		break;
	default:
		break;
	}
}

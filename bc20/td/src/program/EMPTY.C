/* target: ovr071 */
/* tprof: ovr137 */
/* tdw: seg031_12D2 */
/* td286: seg106 */
/* td286 bc30: seg113 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: ovr144 */
/* td bc30: ovr072 */
/* tdw bc30: seg040_104E */
/* tprofw bc30: seg037_013A */
/* EMPTY.C: how the debugger gets at the program, by where that runs: on this machine, on the one that TDREMOTE serves, or under
   TD386. Everything goes through `target'; CMDLINE.C sets it by the options.

   The only function here does nothing. In the profiler it stands in the tables for what that program does not need. Nothing in the
   debugger uses it, and TD.EXE's stub has no entry for it, although uncalled public functions do get one: so there it is static.
   TD286.EXE knows only programs on this machine, too.
   TDW knows only programs on this machine, and the function stands for what Windows does itself */
#include "TARGET.H"
#include "RUN.H"
#include "VALUETXT.H"
#include "LOADPROG.H"
#include "OVERLAYS.H"
#include "REMOTE.H"
#ifdef TD286
#include "PROTECT.H"
#endif
#include "SYMLOAD.H"

/* the library's. DOS.H cannot be read here: with it the compiler makes code of its own for these, which has no address */
unsigned char inportb(int port);
void outportb(int port, unsigned char value);
int inport(int port);
void outport(int port, int value);

/* filling and moving take far pointers, as the functions of FARMEM.C do, which serve this machine. The others take an address,
   which is the same on the stack. Reading and writing blocks take an address, and there FARMEM.C's functions are the odd ones */
typedef void (far pascal *filler)(void far *to, char c, int n);
typedef void (far pascal *mover)(void far *to, void far *from, int n);
#ifndef TDW
typedef int (far pascal *blockMover)(int file, address at, long n);
#endif

#if defined TDW
void far emptyFunction(void);
#define makeProgramPsp	emptyFunction		/* LoadModule() does it */
#define plantHookHere	(void (far pascal *)(void far *))emptyFunction	/* Windows' programs have no overlays of this kind */
#ifdef PROFILER
#define UNUSED		, { emptyFunction, emptyFunction, emptyFunction }
#else
#define UNUSED
#endif
#elif defined PROFILER
void far emptyFunction(void);
#define makeProgramPsp	emptyFunction
#define makeRemotePsp	emptyFunction
#define UNUSED		, { emptyFunction, emptyFunction, emptyFunction }
#else
#define UNUSED
#endif

targetRoutines *target = &localTarget;

targetRoutines localTarget = {
	inportb,
	outportb,
	inport,
	outport,
	freeProgram,
	makeProgramPsp,
	execProgram,
	plantHookHere,
#if defined TDW
	resumeWindows,
#elif defined TD286
	resumeInRealMode,
#else
	resume,
#endif
	readHere,
	writeHere,
#if defined TDW || defined TD286
	(filler)fillHere,
	(mover)moveHere,
	loadHere,
	storeHere
#else
	(filler)farMemset,
	(mover)farMemmove,
	(blockMover)farRead,
	(blockMover)farWrite
#endif
	UNUSED
};

#if !defined(TDW) && !defined(TD286)
targetRoutines remoteTarget = {
	inPortByte,
	outputRemoteByte,
	readRemotePort,
	outRemotePortInt,
	killRemoteProgram,
	makeRemotePsp,
	loadRemote,
	reportOverlays,
	resumeRemote,
	getByteFromRemote,
	writeRemoteByteTo,
	(filler)fillRemote,
	(mover)remoteMoveBytes,
	sendRemoteBytes,
	copyToDisk
	UNUSED
};

targetRoutines monitorTarget = {
	inportb,
	outportb,
	inport,
	outport,
	freeMonitorProgram,
	makeProgramPsp,
	execProgram,
	setMonitorOverlayHook,
	resume,
	readHere,
	writeHere,
#ifdef PROFILER			/* TF386 has no such services: here these do nothing */
	(filler)emptyFunction,
	(mover)emptyFunction,
	(blockMover)emptyFunction,
	(blockMover)emptyFunction
#else
	(filler)fillProgramMemory,
	(mover)copyMemory,
	loadMemory,
	storeMemory
#endif
	UNUSED
};
#endif

#if defined PROFILER || defined TDW
void far emptyFunction(void)
{
}
#else
static void far nothing(void)
{
}
#endif

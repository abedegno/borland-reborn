/* target: ovr071 */
/* tprof: ovr137 */
/* opts: -mm -O -d -Y -Z */
/* EMPTY.C: how the debugger gets at the program, by where that runs: on this machine, on the one that TDREMOTE serves, or under
   TD386. Everything goes through `target'; CMDLINE.C sets it by the options.

   The only function here does nothing. Nothing calls it, and TPROF.EXE has it too. There the overlay's stub has an
   entry for it, so there it is public; TD.EXE's stub has none, although uncalled public functions do get one */
#include "TARGET.H"
#include "RUN.H"
#include "VALUETXT.H"
#include "LOADPROG.H"
#include "OVERLAYS.H"
#include "REMOTE.H"
#include "SYMLOAD.H"

#ifndef PROFILER
/* the library's. DOS.H cannot be read here: with it the compiler makes code of its own for these, which has no address */
unsigned char inportb(int port);
void outportb(int port, unsigned char value);
int inport(int port);
void outport(int port, int value);

/* on this machine the blocks go to the functions of FARMEM.C. They take a far pointer, which is an address, too */
typedef void (far pascal *filler)(address to, char c, int n);
typedef void (far pascal *mover)(address to, address from, int n);
typedef int (far pascal *blockMover)(int file, address at, long n);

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
	resume,
	readHere,
	writeHere,
	(filler)farMemset,
	(mover)farMemmove,
	(blockMover)farRead,
	(blockMover)farWrite
};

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
	fillRemote,
	remoteMoveBytes,
	sendRemoteBytes,
	copyToDisk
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
	fillProgramMemory,
	copyMemory,
	loadMemory,
	storeMemory
};
#endif

#ifdef PROFILER
void far emptyFunction(void)
{
}
#else
static void far nothing(void)
{
}
#endif

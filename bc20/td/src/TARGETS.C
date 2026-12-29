/* data: DS:041C */
/* opts: -mm -O -d -Y -Z */
/* TARGETS.C: how the debugger gets at the program, by where that runs: on this machine, on the one that TDREMOTE serves, or under
   TD386. Everything goes through `target'; CMDLINE.C sets it by the options */

typedef int (far *routine)();

typedef struct {
	routine inByte;			/* read a port: a byte */
	routine outByte;		/* write a port: a byte */
	routine inWord;			/* read a port: a word */
	routine outWord;		/* write a port: a word */
	routine endProgram;		/* end the program and give its memory back */
	routine makePsp;		/* make its PSP */
	routine load;			/* load it */
	routine watchOverlays;		/* watch what its overlays do */
	routine run;			/* let it run */
	routine readByte;		/* read a byte of its memory */
	routine writeByte;		/* write a byte */
	routine fill;			/* fill */
	routine move;			/* copy within its memory */
	routine readBlock;		/* read a block */
	routine writeBlock;		/* write a block */
} targetTable;

int far inportb(), outportb(), inport(), outport(), freeProgram(), makeProgramPsp(), execProgram(), resume(),
	inPortByte(), outputRemoteByte(), readRemotePort(), outRemotePortInt(), killRemoteProgram(), makeRemotePsp(),
	loadRemote(), resumeRemote(), freeMonitorProgram();
int far pascal plantHookHere(), pascal readHere(), pascal writeHere(), pascal farMemset(), pascal farMemmove(),
	pascal farRead(), pascal farWrite(), pascal reportOverlays(), pascal getByteFromRemote(),
	pascal writeRemoteByteTo(), pascal fillRemote(), pascal remoteMoveBytes(), pascal sendRemoteBytes(),
	pascal copyToDisk(), pascal setMonitorOverlayHook(), pascal fillProgramMemory(), pascal copyMemory(),
	pascal loadMemory(), pascal storeMemory();

extern targetTable localTarget;
targetTable *target = &localTarget;

targetTable localTarget = {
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
	farMemset,
	farMemmove,
	farRead,
	farWrite
};

targetTable remoteTarget = {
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

targetTable monitorTarget = {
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

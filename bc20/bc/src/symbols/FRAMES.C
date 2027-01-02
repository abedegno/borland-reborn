/* target: ovr193 */
/* opts: -mm -p -Y -Z -d -y */
/* in 3.0: 178 at 0000 */
/* cc in 3.0: BC30 */
/* FRAMES.C: the debugger: which function an address is in, and the frames of the functions on the stack */
#include "DEBUGTAB.H"

/* the segment record for an address in the program, or 0 */
segmentRecord far * findSegment(unsigned segment, unsigned offset)
{
	segmentRecord near *p;
	unsigned i;

	if (overlaid)
		segment = mapOverlay(segment);
	for (p = 0, i = 0; i < tableHeader.segments; i++, p++)
		if (FIELD(segmentsTable, p, segment) == segment) {
			if (FIELD(segmentsTable, p, offset) > offset)
				return 0;
			if (FIELD(segmentsTable, p, offset) <= offset && FIELD(segmentsTable, p, offset) + FIELD(segmentsTable, p, length) > offset)
				return segmentsTable + p;
		}
	return 0;
}

/* The last symbol at or before an address: first among those of its module, then among the global ones. With ISFUNCTION
   only a function counts. Its number, or 0 */
unsigned whichFunction(unsigned segment, unsigned offset, int isFunction, symbol far *to)
{
	segmentRecord far *p;
	symbol s;
	moduleRecord near *m;
	unsigned number;

	p = findSegment(segment, offset);
	if (!p)
		return 0;
	m = NEAR_RECORD(moduleRecord, p->module);
	s.offset = 0;
	number = nearestAt(FIELD(allModules, m, symbols), FIELD(allModules, m, symbolCount), segment, offset, s.offset, &s);
	if (!number || s.offset != offset) {
		unsigned global;

		global = nearestAt(1, tableHeader.globals, segment, offset, s.offset, &s);
		if (global)
			number = global;
		if (!number)
			return 0;
	}
	if (isFunction) {
		typeRecord far *t;

		if (!s.type)
			return 0;
		t = readEntry(T_TYPES, s.type, 0);
		if (t->id != TID_FUNCTION && t->id != TID_SPECIAL)
			return 0;
	}
	if (to)
		*to = s;
	return number;
}

/* before the first nextFrame(): starts at the place where the program stopped */
void firstFrame(void)
{
	callerCs = savedRegisters.cs;
	callerIp = savedRegisters.ip;
	callerBp = programRegisters->bp;
	callerSp = savedRegisters.sp;
#ifdef REAL_MODE_PROGRAM					/* addresses of the program: the values are read with loadWord() */
	if (haveExtended) {
		callerSi = &serverCopy->si;
		callerDi = &serverCopy->di;
	} else {				/* bug (read, not run): the same again; without the loader it should be savedRegisters */
		callerSi = &serverCopy->si;
		callerDi = &serverCopy->di;
	}
#else
	callerSi = &savedRegisters.si;
	callerDi = &savedRegisters.di;
#endif
}

/* Reads the instructions at the beginning of a function to see where it has saved SI and DI. STACK is the place of its BP */
static void near findSavedRegisters(char far *stack, unsigned char far *code)
{
	if (PROGRAM_BYTE(code) == 0xC8) {				/* enter */
		stack -= 2;
		code++;
		stack -= PROGRAM_WORD(code);
		code += 3;
	}
	if (PROGRAM_BYTE(code) == 0x55) {				/* push bp */
		stack -= 2;
		code++;
	}
	if (PROGRAM_BYTE(code) == 0x8B && PROGRAM_BYTE(code + 1) == 0xEC)		/* mov bp,sp */
		code += 2;
	if (PROGRAM_BYTE(code) == 0x83 && PROGRAM_BYTE(code + 1) == 0xEC) {		/* sub sp,byte */
		stack -= PROGRAM_BYTE(code + 2);
		code += 3;
	} else if (PROGRAM_BYTE(code) == 0x81 && PROGRAM_BYTE(code + 1) == 0xEC) {	/* sub sp,word */
		stack -= PROGRAM_WORD(code + 2);
		code += 4;
	} else if (PROGRAM_BYTE(code) == 0x4C) {			/* dec sp */
		stack--;
		code++;
		if (PROGRAM_BYTE(code) == 0x4C) {
			stack--;
			code++;
		}
	}
	if (PROGRAM_BYTE(code) == 0x56) {				/* push si */
		stack -= 2;
		callerSi = (unsigned far *)stack;
		code++;
	}
	if (PROGRAM_BYTE(code) == 0x57) {				/* push di */
		stack -= 2;
		callerDi = (unsigned far *)stack;
	}
}

/* Goes on to the function that called the one of the last call, and finds its caller. 0: there is none that has symbols */
int nextFrame(void)
{
	unsigned returnSize;
	int far *stack;
	typeRecord far *t;
	int info;

	/* the stub of an overlay that is not in memory */
	if (PROGRAM_WORD(FAR_POINTER(callerCs, 0)) == 0x3FCD && PROGRAM_WORD(FAR_POINTER(callerCs, 0x10)) == 0) {
		functionNumber = 0;
		return 0;
	}
	functionNumber = whichFunction(callerCs, callerIp, 1, &currentFunction);
	if (!functionNumber)
		return 0;
	t = readEntry(T_TYPES, currentFunction.type, 0);
	info = t->info;
	returnSize = ((info & FAR_CALL) >> 1) + 2;
	frameBp = callerBp;
	frameSp = callerSp;
	frameCs = callerCs;
	frameIp = callerIp;
	frameSi = callerSi;
	frameDi = callerDi;
	if (!currentFunction.flags.hasReturn) {
		frameBp = frameSp;
		callerCs = 0;
		callerIp = 0;
		return 1;
	}
	if (currentFunction.offset == callerIp && currentFunction.segment == callerCs) {
		frameBp = frameSp - (currentFunction.flags.returnWords << 1);
		stack = FAR_POINTER(savedRegisters.ss, frameSp);
	} else {
		callerBp = PROGRAM_WORD(FAR_POINTER(savedRegisters.ss, frameBp));
		stack = FAR_POINTER(savedRegisters.ss, frameBp + (currentFunction.flags.returnWords << 1));
		findSavedRegisters((char far *)stack, FAR_POINTER(currentFunction.segment, currentFunction.offset));
	}
	callerIp = PROGRAM_WORD(stack) - 1;
	callerSp = FP_OFF(stack) + 2;
	if (returnSize > 2) {
		callerCs = PROGRAM_WORD(stack + 1);
		callerSp += 2;
	}
	return 1;
}

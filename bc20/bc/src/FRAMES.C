/* target: ovr193 */
/* opts: -mm -p -Y -Z -d -y */
/* FRAMES.C: the debugger: which function an address is in, and the frames of the functions on the stack */
#include "DEBUGTAB.H"

/* the segment record for an address in the program, or 0 */
segmentRecord far * findSegment(unsigned segment, unsigned offset)
{
	segmentRecord *p;
	unsigned i;

	if (overlaid)
		segment = mapOverlay(segment);
	for (p = 0, i = 0; i < headerOfSymbols.segments; i++, p++)
		if (FIELD(segments, p, segment) == segment) {
			if (FIELD(segments, p, offset) > offset)
				return 0;
			if (FIELD(segments, p, offset) <= offset && FIELD(segments, p, offset) + FIELD(segments, p, length) > offset)
				return segments + p;
		}
	return 0;
}

/* The last symbol at or before an address: first among those of its module, then among the global ones. With ISFUNCTION
   only a function counts. Its number, or 0 */
unsigned whichFunction(unsigned segment, unsigned offset, int isFunction, symbol far *to)
{
	segmentRecord far *p;
	symbol s;
	moduleRecord *m;
	unsigned number;

	p = findSegment(segment, offset);
	if (!p)
		return 0;
	m = RECORD(moduleRecord, p->module);
	s.offset = 0;
	number = nearestAt(FIELD(modules, m, symbols), FIELD(modules, m, symbolCount), segment, offset, s.offset, &s);
	if (!number || s.offset != offset) {
		unsigned global;

		global = nearestAt(1, headerOfSymbols.globals, segment, offset, s.offset, &s);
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
	callerSi = &savedRegisters.si;
	callerDi = &savedRegisters.di;
}

/* Reads the instructions at the begin of a function to see where it has saved SI and DI. STACK is the place of its BP */
static void near findSavedRegisters(char far *stack, unsigned char far *code)
{
	if (*code == 0xC8) {				/* enter */
		stack -= 2;
		code++;
		stack -= *(int far *)code;
		code += 3;
	}
	if (*code == 0x55) {				/* push bp */
		stack -= 2;
		code++;
	}
	if (*code == 0x8B && code[1] == 0xEC)		/* mov bp,sp */
		code += 2;
	if (*code == 0x83 && code[1] == 0xEC) {		/* sub sp,byte */
		stack -= code[2];
		code += 3;
	} else if (*code == 0x81 && code[1] == 0xEC) {	/* sub sp,word */
		stack -= *(int far *)(code + 2);
		code += 4;
	} else if (*code == 0x4C) {			/* dec sp */
		stack--;
		code++;
		if (*code == 0x4C) {
			stack--;
			code++;
		}
	}
	if (*code == 0x56) {				/* push si */
		stack -= 2;
		callerSi = (unsigned far *)stack;
		code++;
	}
	if (*code == 0x57) {				/* push di */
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
	if (*(unsigned _seg *)callerCs == 0x3FCD && *(unsigned far *)FAR_POINTER(callerCs, 0x10) == 0) {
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
		callerBp = *(int far *)FAR_POINTER(savedRegisters.ss, frameBp);
		stack = FAR_POINTER(savedRegisters.ss, frameBp + (currentFunction.flags.returnWords << 1));
		findSavedRegisters((char far *)stack, FAR_POINTER(currentFunction.segment, currentFunction.offset));
	}
	callerIp = *stack - 1;
	callerSp = FP_OFF(stack) + 2;
	if (returnSize > 2) {
		callerCs = stack[1];
		callerSp += 2;
	}
	return 1;
}

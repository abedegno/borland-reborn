/* target: ovr194 */
/* opts: -mm -p -Y -Z -d -y */
/* in 3.0: 178 at 04B8 */
/* cc in 3.0: BC30 */
/* CALLS.C: the debugger: the functions on the stack of the stopped program, for the window Call Stack: how many, the call with its
   arguments as text, and the line */
#include "NAMES30.H"
#include "DEBUGTAB.H"
#include "EVALUATE.H"
#include "SHOWVAL.H"

#define REGISTER_SI	6		/* offset of a symbol in a register */

/* how many functions are on the stack; 1 when it shows none */
int numberOfCalls(void)
{
	int count;

	savedRegisters = *programRegisters;
#ifdef REAL_MODE_PROGRAM
	if (haveExtended)		/* frameSi and frameDi are to be addresses of the program */
		storeInProgram(serverCopy, &savedRegisters, sizeof(registers));
#endif
	firstFrame();
	for (count = 0; nextFrame(); count++)
		;
	if (count == 0)
		return 1;
	return count;
}

#ifdef TC101
char thisText[] = "this";		/* also for getInstance() of SYMBOLS.C */

/* 0: the symbol is this. Nothing calls it */
static int near isThis(symbol far *s)
{
	char far *name;

	name = loadName(s->name);
	return STRING_COMPARE(name, (char far *)(tableHeader.flags & DF_CASE ? thisText : "THIS"));
}
#endif

/* The function NUMBER, which counts from 1 for the innermost one: "name(argument, argument)" in valueText */
char far *describeCall(unsigned number)
{
	segmentRecord far *where;
	unsigned count;
	int shown;
	TYPE type;
	int frames;
	unsigned blockNumber;
	symbol argument;
	scope block;
	int arguments;
	unsigned symbolNumber;

	firstFrame();
	frames = 0;
	dsOfIde = _DS;
	outputSegment = &dsOfIde;
	outputAt = valueText;
	endOfOutput = valueText + sizeof(valueText) - 1;
	growOutput = 0;
	if (SET_JUMP(ERROR_JUMP_BUFFER))
		return valueText;
	for (; number > 0; number--, frames++)
		if (!nextFrame()) {
			if (!frames) {
				functionNumber = whichFunction(savedRegisters.cs, savedRegisters.ip, 0, &currentFunction);
				if (functionNumber) {
					showSymbol(&currentFunction, functionNumber, currentFunction.offset);
					return valueText;
				}
			}
			return "none";
		}
	arguments = showSymbol(&currentFunction, functionNumber, currentFunction.offset);
	if (arguments > 1)		/* the name has the types of the parameters with it: takes them off */
		while (*((char _seg *)*outputSegment + --outputAt) != '(')
			;
	putChar('(');
	where = findSegment(frameCs, frameIp);
	if (!where) {
		putChar(')');
		return valueText;
	}
	blockNumber = blockWithOffset(where, currentFunction.offset, &block);
	arguments = block.symbolCount;
	if (!arguments) {
		putChar(')');
		return valueText;
	}
	if (currentFunction.offset != frameIp)
		readEntry(T_SCOPES, ++blockNumber, &block);
	symbolNumber = block.symbolCount + block.symbols - 1;
	count = block.symbolCount - arguments;
	/* back to the last one that is on the stack or in a register */
	for (readEntry(T_SYMBOLS, symbolNumber, &argument); count && argument.flags.class != SC_AUTO && argument.flags.class != SC_REGISTER;
	     readEntry(T_SYMBOLS, symbolNumber, &argument)) {
		count--;
		symbolNumber--;
	}
	count = arguments;
	shown = 0;
	do {
		if (argument.flags.hasReturn) {
			if (shown++)
				putText(", ");
			type = compilerType(argument.type);
			showFlags = 0;
			if (argument.flags.class == SC_AUTO)
				showValueAt(type, FAR_POINTER(savedRegisters.ss, frameBp + argument.offset), 0, 1);
			else if ((char)argument.offset == REGISTER_SI)
				showValueAt(type, frameSi, 0, 2);
			else
				showValueAt(type, frameDi, 0, 2);
		}
		symbolNumber--;
		readEntry(T_SYMBOLS, symbolNumber, &argument);
	} while (--arguments);
	putChar(')');
	return valueText;
}

/* the line where the function NUMBER is, or 0 in both fields */
sourceLine callLine(unsigned number)
{
	void far *address;
	void far *start;
	unsigned length;
	sourceLine none;

	if (number == 1)
		return lookUpLine(FAR_POINTER(savedRegisters.cs, savedRegisters.ip), &start, &length);
	else
		number--;
	firstFrame();
	while (number > 0) {
		if (!nextFrame()) {
			none.file = 0;
			none.line = 0;
			return none;
		}
		number--;
	}
	address = FAR_POINTER(callerCs, callerIp);
	return lookUpLine(address, &start, &length);
}

/* target: seg022 */
/* tprof: seg044 */
/* tdw: seg004_086E */
/* td286: seg018 */
/* td286 bc30: seg019 */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: seg051 */
/* tdw bc30: seg005_09E8 */
/* tprofw bc30: seg006_0984 */
/* td bc30: seg022 */
/* HEXTOOLS.C: small tools: bytes and words of the program's memory, hexadecimal numbers, tables of bytes */
#include "EXPR.H"
#include "TOOLS.H"
#ifdef TD286
#undef register		/* match: here Turbo C 2.01 needs the keyword (README.md, `register') */
#endif

/* 8086 instructions */
#define I_CALL_NEAR	0xE8		/* a word follows: the distance from the next instruction */
#define I_CALL_FAR	0x9A		/* the address follows */
#define I_INT		0xCD		/* the number follows */
#define I_GROUP5	0xFF		/* bits 3 to 5 of the next byte say what it does */
#define GROUP5_OP	0x38
#define GROUP5_CALL_NEAR (2 << 3)
#define GROUP5_CALL_FAR	(3 << 3)
#define LONGEST_GROUP5	4


char far pascal byteAt(unsigned segment, unsigned offset)
{
	address at;

	at.segment = segment;
	at.offset = offset;
	return readByte(&at);
}

#if defined(TDW) || defined(TD286)
/* nothing calls it */
void far setByteAt(unsigned segment, unsigned offset, char value)
{
	address at;

	at.segment = segment;
	at.offset = offset;
	writeByte(&at, value);
}
#endif

int far pascal wordAt(unsigned segment, unsigned offset)
{
	address at;

	at.segment = segment;
	at.offset = offset;
	return readWord(&at);
}

/* the offset of an indirect call that ends at OFFSET, or 0 */
static int near pascal indirectCallBefore(unsigned segment, unsigned offset, char isFar)
{
	int length;

	for (length = 2; length <= LONGEST_GROUP5; length++)
		if (byteAt(segment, offset - length) == (char)I_GROUP5
		&& ((unsigned char)byteAt(segment, offset - length + 1) & GROUP5_OP) == (isFar ? GROUP5_CALL_FAR : GROUP5_CALL_NEAR))
			return offset - length;
	return 0;
}

/* what called CALLEE, when the word at STACK is where it returns to. The target is compared for direct calls only; any indirect
   call or INT in the right place is taken for the one */
int far pascal findCaller(address *from, unsigned stack, address *callee)
{
	unsigned offset;
	unsigned segment;
	int found = 1;

	restoreEmsMap();
	from->segment = callee->segment;
	if (byteAt(callee->segment, (offset = wordAt(programStack, stack)) - 3) == (char)I_CALL_NEAR
	&& wordAt(callee->segment, offset - 2) + offset == callee->offset)
		from->offset = offset - 3;
	else if ((offset = indirectCallBefore(callee->segment, offset, 0)) != 0)
		from->offset = offset;
	else if (byteAt(segment = wordAt(programStack, stack + 2), (offset = wordAt(programStack, stack)) - 5) == (char)I_CALL_FAR
	&& wordAt(segment, offset - 4) == callee->offset && wordAt(segment, offset - 2) == callee->segment) {
		from->segment = segment;
		from->offset = offset - 5;
	} else if ((offset = indirectCallBefore(segment, offset, 1)) != 0) {
		from->offset = offset;
		from->segment = segment;
	} else if (byteAt(segment = wordAt(programStack, stack + 2), offset = wordAt(programStack, stack) - 2) == (char)I_INT) {
		from->segment = segment;
		from->offset = offset;
	} else
		found = 0;
	saveEmsMap();
	return found;
}

void far pascal hexByte(char *to, char c)
{
	to[0] = hexDigit((unsigned char)c >> 4);
	to[1] = hexDigit((unsigned char)c & 0xF);
	to[2] = 0;
}

void far pascal hexWord(char *to, unsigned n)
{
	hexByte(to, n >> 8);
	hexByte(to + 2, n);
}

char far pascal hexDigit(int n)
{
	if (n > 9)
		return n + 'A' - 10;
	return n + '0';
}

/* the first byte of PAIRS is their number */
int far pascal lookUp(unsigned char *pairs, unsigned char key)
{
	register int n;

	for (n = *pairs++; n--; pairs++)
		if (*pairs++ == key)
			return *pairs;
	return -1;
}

#ifndef PROFILER
int far pascal twoNumbers(char *text, int *first, int *second)
{
	address number;
	int found = 0;

	number.segment = 0;
	if (parseTypedAddressOrValue(&text, &number, A_NUMBER, 0)) {
		found = 1;
		*first = number.offset;
		*second = 0;
		if (*text) {
			if (parseTypedAddressOrValue(&text, &number, A_NUMBER, 0)) {
				found = 2;
				*second = number.offset;
			} else
				found = 0;
		}
	}
	return found;
}
#endif

/* a comparison for sorting: 1, 0 or -1 */
int far pascal compareNumbers(unsigned a, unsigned b)
{
	if (a > b)
		return 1;
	if (a == b)
		return 0;
	return -1;
}

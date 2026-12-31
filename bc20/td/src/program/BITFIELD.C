/* target: ovr157 */
/* tdw: seg015_0D5E */
/* td286: seg044 */
/* td286 bc30: seg046 */
/* opts: -mm -O -d -Y -Z */
/* tdw bc30: seg016_0D62 */
/* td bc30: ovr165 */
/* BITFIELD.C: bit fields in the memory of the debugged program */
#include "PROGRAM.H"
#include "TYPES.H"

/* put VALUE into the bits of MASK of the word at WHERE */
void far pascal writeBitField(unsigned mask, unsigned value, address *where)
{
	unsigned word, allBits;
	char shift;

	word = readWord(where);
	allBits = mask;
	shift = 0;
	while (!(mask & 1)) {
		mask >>= 1;
		shift++;
	}
	value = (value & mask) << shift;
	word = word & ~allBits | value;
	writeBlock(&word, where, 2);
}

/* the bits of MASK in WORD, as a number of the type TYPE */
int far pascal extractBitFieldValue(unsigned mask, unsigned word, int type)
{
	char width = 0;

	word &= mask;
	while (!(mask & 1)) {
		mask >>= 1;
		word >>= 1;
	}
	while (mask) {
		mask >>= 1;
		width++;
	}
	if (type == TID_SCHAR && word >> width - 1)
		word |= -1 << width;
	return word;
}

int far pascal readBitField(int width, int shift, address *where, int type)
{
	unsigned mask;

	bitFieldMask(width, shift, &mask);
	return extractBitFieldValue(mask, readWord(where), type);
}

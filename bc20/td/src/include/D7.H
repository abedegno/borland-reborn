/* D7.H: package D7: small tools for hexadecimal numbers and the program's memory (HEXTOOLS.C, seg022), and the Numeric
   Processor window (FPUWIN.C, ovr178 and ovr179). Include it after TD.H */
#ifndef D7_H
#define D7_H

/* ---- HEXTOOLS.C (seg022) */
char far pascal byteAt(unsigned segment, unsigned offset);	/* 0007: of the program's memory */
int far pascal wordAt(unsigned segment, unsigned offset);	/* 002C */
int far pascal findCaller(address *from, unsigned stack, address *callee);	/* 00AA: is the word at STACK of the program's stack
							   where a call or an interrupt has to return that led to CALLEE?
							   FROM becomes the address of that instruction */
void far pascal hexByte(char *to, char c);			/* 01E2: two digits and a 0 */
void far pascal hexWord(char *to, unsigned n);			/* 0214: four digits and a 0 */
char far pascal hexDigit(int n);				/* 023A: also letters beyond F */
int far pascal lookUp(unsigned char *pairs, unsigned char key);	/* 0253: PAIRS: how many, and then a key and a value each time.
							   Gives the value, or -1 */
int far pascal twoNumbers(char *text, int *first, int *second);	/* 0286: "1,2": how many there are, or 0 when one is wrong.
							   Without a second one it is 0 */
int far pascal compareNumbers(unsigned a, unsigned b);		/* 02EF: -1, 0 or 1 */

/* ---- FPUWIN.C (ovr178 and ovr179) */
int far pascal openCoprocessorWindow(place *size);		/* ovr178_0084: SIZE 0: the usual one. 0 when there is no
							   coprocessor or no memory */
int far pascal setTag(int n, int what);				/* ovr178_033E: of ST(N). TS_READ: gives its tag, TAG_;
							   the others change it, and give 0 */
#define TAG_VALID	0		/* as the 8087 has them */
#define TAG_ZERO	1
#define TAG_SPECIAL	2
#define TAG_EMPTY	3
#define TS_READ		0
#define TS_VALID	(TAG_VALID + 1)	/* valid or zero: that depends on the number that is there */
#define TS_ZERO		(TAG_ZERO + 1)
#define TS_EMPTY	(TAG_EMPTY + 1)
#endif

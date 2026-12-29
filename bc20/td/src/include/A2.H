/* A2.H: long doubles without a coprocessor, and the Real of Turbo Pascal (seg048 to seg056).
   These files are a library of their own: C with inline assembler, compiled by Turbo C 2.01 with -mm and without -O, -Y and
   -B, through TASM in its smart mode. Turbo C 2.01 needs CR LF at the ends of lines */

/* an 80-bit number as it lies in memory */
typedef struct {
	unsigned m0, m1, m2, m3;	/* the mantissa, from the low word up; the 1 before the point is in it */
	unsigned signAndExponent;	/* the sign is the top bit; the exponent has EXPONENT_BIAS added */
} extended;
#define EXPONENT_BIAS	0x3FFF
#define EXPONENT_MASK	0x7FFF
#define FLOAT_BIAS	0x7F
#define DOUBLE_BIAS	0x3FF
#define SPECIAL		0x7FFF		/* the exponent of an infinity (mantissa 8000...) and of what is no number */

/* ---- LDARITH.C: *to = *to op *from */
void far pascal addExtended(extended far *to, extended far *from);
void far pascal subtractExtended(extended far *to, extended far *from);
void far pascal multiplyExtended(extended far *to, extended far *from);
void far pascal divideExtended(extended far *to, extended far *from);

/* ---- LDCMP.C */
int far pascal compareExtended(extended far *a, extended far *b);

/* ---- LDROUND.C */
void far pascal roundToFloat(extended far *x);
void far pascal extendedToFloat(extended far *from, float far *to);
void far pascal roundToDouble(extended far *x);
void far pascal extendedToDouble(extended far *from, double far *to);

/* ---- FLTTOLD.C */
void far pascal floatToExtended(float far *from, extended far *to);
void far pascal doubleToExtended(double far *from, extended far *to);

/* ---- LDINT.C */
typedef struct {
	unsigned i0, i1, i2, i3;	/* from the low word up, in two's complement */
} int64;
void far pascal int64ToExtended(int64 far *from, extended far *to);
void far pascal extendedToInt64(extended far *from, int64 far *to);
long far pascal extendedToLong(extended far *from);
unsigned long far pascal extendedToUnsigned(extended far *from);
void far pascal longToExtended(long from, extended far *to);
void far pascal unsignedToExtended(unsigned long from, extended far *to);

/* ---- PASREAL.C */
typedef struct {
	unsigned char exponentByte;	/* with REAL_BIAS added; 0 when the number is 0 */
	unsigned char low;
	unsigned middle;
	unsigned high;			/* its top bit is the sign */
} pascalReal;
#define REAL_BIAS	0x81
void far pascal realToExtended(pascalReal far *from, extended far *to);
void far pascal extendedToReal(extended far *from, pascalReal far *to);

/* ---- LDPOW10.C */
void far pascal scaleByPowerOf10(int power, extended far *x);

/* ---- TEXTTOLD.C */
int far pascal textToExtended(char far *text, extended far *to);

/* ---- LDTOTEXT.C */
int far pascal extendedToDigits(extended far *from, int digits, int far *sign, char far *to);

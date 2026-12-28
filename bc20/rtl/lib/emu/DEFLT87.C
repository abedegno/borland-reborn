/* opts: -O -Z */
/* library: EMU */
/* models: s */
/* DEFLT87.C: the 80x87 control word a program starts with. FP87.LIB has the same module. */

/* 64 bits of precision, rounded to nearest; the exceptions for precision loss and underflow are
   masked. Bit 12 makes the 8087 and 80287 treat infinity as signed. */
unsigned _default87 = 0x1330;

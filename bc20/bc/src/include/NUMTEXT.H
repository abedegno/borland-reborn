/* NUMTEXT.H: numbers as text (NUMTEXT.ASM, 0C06) */
#ifndef NUMTEXT_H
#define NUMTEXT_H

extern void unsignedLongText(unsigned long number, char far *to);	/* 0080 */
extern void longText(long number, char far *to);
extern void unsignedText(unsigned number, char far *to);	/* 00B6 */
extern void numberText(int number, char far *to);		/* 00D0 */
extern void hexText(unsigned number, char far *to);		/* 00E9: always four digits */

#endif

/* NUMTEXT.H: numbers as text (NUMTEXT.ASM) */
#ifndef NUMTEXT_H
#define NUMTEXT_H

extern void unsignedLongText(unsigned long number, char far *to);
extern void longText(long number, char far *to);
extern void unsignedText(unsigned number, char far *to);
extern void numberText(int number, char far *to);
extern void hexText(unsigned number, char far *to);		/* always four digits */

#endif

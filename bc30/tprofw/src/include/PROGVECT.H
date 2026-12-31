/* PROGVECT.H: the interrupt vectors of a program for Windows. Each task has its own, so INT 21h has to run in the program that is
   profiled, with its registers: PROGVECT.C */
#ifndef PROGVECT_H
#define PROGVECT_H

typedef void interrupt (far *interruptHandler)();

interruptHandler far setProgramVector(int number, interruptHandler handler);	/* gives the one that was there */
interruptHandler far getProgramVector(int number);

#endif

/* TIMES.H: times and percentages as text, and the order of far arrays: TIMES.C (seg003). LOADPROG.H has its showNewProgram(), 0096 */
#ifndef TIMES_H
#define TIMES_H

#include "AREAS.H"

void far pascal farQuickSort(void far *array, int count, int size, farComparison compare);	/* 036E */
int far pascal compareFarAddresses(address far *a, address far *b);	/* 039F: below 0, 0, above 0 */
char * far percentage(unsigned long part, unsigned long whole);	/* 041A: " 12%". The text is static, as the next */
void far fillText(char *to, char c, int n);		/* 04A6: writes N times C, and a 0 */
char * far longTimeText(unsigned long time, int places);	/* 04CD: ticks as "n.nnn sec"; divides TIME by 10^PLACES */
char * far timeText(unsigned long time);		/* 064F */

#endif

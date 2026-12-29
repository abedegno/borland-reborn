/* TIMES.H: times and percentages as text, and the order of far arrays: TIMES.C. LOADPROG.H has its showNewProgram() */
#ifndef TIMES_H
#define TIMES_H

#include "AREAS.H"

void far pascal farQuickSort(void far *array, int count, int size, farComparison compare);
int far pascal compareFarAddresses(address far *a, address far *b);	/* below 0, 0, above 0 */
char * far percentage(unsigned long part, unsigned long whole);	/* " 12%". The text is static, as the next */
void far fillText(char *to, char c, int n);		/* writes N times C, and a 0: a bar. Those on the screen have: */
#define TIME_BAR	'='
#define COUNT_BAR	0x16				/* a thick dash */
char * far longTimeText(unsigned long time, int places);	/* ticks as "n.nnn sec"; divides TIME by 10^PLACES */
char * far timeText(unsigned long time);

#endif

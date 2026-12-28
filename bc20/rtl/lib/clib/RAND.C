/* opts: -O -Z -k- */
/* RAND.C: rand() and srand(), a linear congruential generator. */
#include <stdlib.h>

#define MULTIPLIER	0x015A4E35L
#define INCREMENT	1

static long seed = 1;

void srand(unsigned newseed)	/* starts the sequence again from newseed */
{
	seed = newseed;
}

int rand(void)	/* the next number of the sequence, 0 to 32767 */
{
	seed = MULTIPLIER * seed + INCREMENT;
	return (int)(seed >> 16) & 0x7FFF;
}

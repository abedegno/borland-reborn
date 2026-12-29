/* a program to profile and debug: TEST [SECONDS] */
#include <stdio.h>
#include <stdlib.h>
#include <dos.h>

int counter;
long total;

void waitTicks(int n)
{
	long far *clock = (long far *)MK_FP(0x40, 0x6C);
	long end;

	for (end = *clock + n; *clock < end; ) ;	/* loops inside the line: only one breakpoint */
}

void rare(void)
{
	total += 1;
}

void often(void)
{
	total += 3;
}

void middle(void)
{
	total += 2;
}

void target(int n)
{
	total += n;
}

void fromRare(void)
{
	target(1);
}

void fromOften(void)
{
	target(2);
}

void fromMiddle(void)
{
	target(3);
}

void lastOne(void)
{
	counter++;
}

int main(int argc, char **argv)
{
	int i;
	FILE *f;

	for (i = 0; i < 2; i++)
		fromRare();
	for (i = 0; i < 30; i++)
		fromOften();
	for (i = 0; i < 10; i++)
		fromMiddle();
	if (argc > 1)
		waitTicks(atoi(argv[1]) * 18);
	f = fopen("TEST.OUT", "w");
	fprintf(f, "%ld\n", total);
	fclose(f);
	f = fopen("NONE.XYZ", "r");
	fprintf(stderr, "to stderr\n");
	lastOne();
	printf("counter %d total %ld\n", counter, total);
	return 0;
}

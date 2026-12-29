/* a program for TD */
#include <stdio.h>
char text[] = "xxaaabyyzz";		/* for the search */
int number = 100;
long big = 100000L;
double hundred = 100.0;
double half = 1.5;
int list[5] = { 1, 2, 3, 4, 5 };
int *pointer = &list[2];
int far *distant = (int far *)&list[2];
int main(void)
{
	number++;
	printf("%d\n", number);
	number++;
	return 0;
}

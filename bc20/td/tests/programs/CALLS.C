/* one function with five callers. The numbers of the calls are in no order */
#include <stdio.h>
int total;
void target(void) { total++; }
void five(void) { target(); }
void fifty(void) { target(); }
void two(void) { target(); }
void thirty(void) { target(); }
void ten(void) { target(); }
int main(void)
{
	int i;
	for (i = 0; i < 5; i++) five();
	for (i = 0; i < 50; i++) fifty();
	for (i = 0; i < 2; i++) two();
	for (i = 0; i < 30; i++) thirty();
	for (i = 0; i < 10; i++) ten();
	return 0;
}

/* HELLO.C: a C module; its object names the default library CS.LIB, which
   TLINK /v finds by itself (padtest input for TLINK). */
#include <stdio.h>
#include <string.h>

static char buf[80];
int counter = 3;

int square(int x) { return x * x; }

int main(int argc, char **argv)
{
	int i;
	strcpy(buf, argc > 1 ? argv[1] : "padtest");
	for (i = 0; i < counter; i++)
		printf("%s %d %d\n", buf, i, square(i));
	return 0;
}

/* opens many files that are not there: FILES N */
#include <stdio.h>
#include <stdlib.h>
#include <fcntl.h>
#include <io.h>

int main(int argc, char **argv)
{
	int i, n = argc > 1 ? atoi(argv[1]) : 10;
	char name[20];

	for (i = 1; i <= n; i++) {
		sprintf(name, "F%04d.XYZ", i);
		open(name, O_RDONLY);
	}
	return 0;
}

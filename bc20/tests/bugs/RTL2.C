/* fread of a text stream with a buffer of n bytes: FREAD n */
#include <stdio.h>
#include <stdlib.h>
int main(int argc, char **argv)
{
    char buffer[10], got[10];
    FILE *f = fopen("DATA.TXT", "r");
    setvbuf(f, buffer, _IOFBF, atoi(argv[1]));
    printf("a buffer of %s: ", argv[1]);
    fflush(stdout);
    printf("%d characters read\n", fread(got, 1, 5, f));
    return argc - argc;
}

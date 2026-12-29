// The library for C++: small mistakes, each with a control beside it.
#include <iostream.h>
#include <iomanip.h>
#include <strstrea.h>
#include <alloc.h>
#include <math.h>
#include <values.h>
#include <stdio.h>
#include <string.h>

static int made;
struct Four { int a, b; Four() { made++; } };

int main()
{
    // an array of more than 64 KB
    made = 0;
    Four *p = new Four[100];
    char *after = new char;
    printf("new Four[100]: %u bytes for it, %d made\n", (unsigned) after - (unsigned) p, made);
    made = 0;
    p = new Four[16385];
    printf("new Four[16385]: %s", p ? "a block" : "NULL");
    if (p) printf(" of %u bytes, %d made", (*((unsigned *) p - 2) & ~1) - 4, made);
    printf(" (right: NULL)\n");

    // numbers out of range, and no number
    int i;
    unsigned u = 1;
    long l = 5;
    istrstream("70000") >> i;
    istrstream("70000") >> u;
    printf("70000 read as an int is %d, as unsigned %u\n", i, u);
    istrstream none("x");
    none >> l;
    printf("x read into a long that was 5: %ld, state %x\n", l, none.rdstate());

    // the end of the stream
    char c = 'c';
    istrstream empty("a");
    empty.get(c);
    empty.get(c);
    printf("get(char&) at the end leaves %d (it was 97)\n", c);

    // mantissas that round to 10
    char text[80];
    static long double numbers[] = { 9.94L, 9.95L, 9.96L };
    for (int n = 0; n < 3; n++) {
        ostrstream line(text, 80);
        line << setiosflags(ios::scientific) << setprecision(1) << numbers[n] << ends;
        printf("%.2Lf in scientific form with one decimal: %s\n", numbers[n], text);
    }
    // infinity
    static unsigned char bits[8] = { 0, 0, 0, 0, 0, 0, 0xF0, 0x7F };
    double infinity;
    memcpy(&infinity, bits, 8);
    printf("infinity: printf gives %f, ", infinity);
    fflush(stdout);
    ostrstream out(text, 80);
    out << infinity << ends;
    printf("a stream %s\n", text);
    return 0;
}

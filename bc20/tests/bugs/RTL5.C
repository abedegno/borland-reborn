/* The screen: writes its results to SCREEN.TXT. With an argument the BIOS writes the screen. */
#include <stdio.h>
#include <conio.h>
#include <string.h>
static char box[4000];
static void row(FILE *f, int y)
{
    int i;
    gettext(1, y, 10, y, box);
    fprintf(f, "   row %d: \"", y);
    for (i = 0; i < 10; i++) fputc(box[2 * i], f);
    fprintf(f, "\"\n");
}
int main(int argc, char **argv)
{
    FILE *f = fopen("SCREEN.TXT", "w");
    int i;
    if (argc > 1) directvideo = 0;
    clrscr();
    window(1, 1, 80, 5);
    for (i = 1; i <= 4; i++) cprintf("line %d\r\n", i);
    cprintf("line 5");
    fprintf(f, "directvideo %s\nbefore\n", directvideo ? "1" : "0");
    for (i = 1; i <= 5; i++) row(f, i);
    cprintf("\r\n");            /* scrolls by one line: the last row should be blank */
    fprintf(f, "after a line feed in the last row\n");
    for (i = 1; i <= 5; i++) row(f, i);
    gotoxy(1, 1);
    delline();
    fprintf(f, "after delline in the first\n");
    for (i = 1; i <= 5; i++) row(f, i);
    fprintf(f, "gettext of a box outside the screen: %d\n", gettext(80, 25, 81, 26, box));
    fprintf(f, "puttext of it: %d\n", puttext(80, 25, 81, 26, box));
    fclose(f);
    return 0;
}

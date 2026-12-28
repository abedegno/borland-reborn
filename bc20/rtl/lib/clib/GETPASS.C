/* opts: -O -Z -k- */
/* GETPASS.C: getpass(), which reads a password */
/* match: -k- leaves out the stack frame of functions that do not need one */
#include <stdio.h>
#include <dos.h>
#include <conio.h>
#define MAXPASS 8

/* throws away the keys typed ahead */
static void emptykeys(void)
{
    bdos(0x0C, 0, 2);
}

/* shows the prompt and reads up to 8 keys without showing them; the result is overwritten
   by the next call */
char *getpass(const char *prompt)
{
    static char password[MAXPASS + 1];
    char *p;
    int i;

    fprintf(stderr, "%s", prompt);
    emptykeys();
    for (p = password, i = 0; i < MAXPASS; i++, p++)
        if ((*p = bdos(7, 0, 0)) == '\r') break;
    *p = '\0';
    bdos(2, '\r', 0);
    bdos(2, '\n', 0);
    emptykeys();
    return password;
}

/* cc: TC201 */
/* opts: -mm -G -O -Z -p */
/* RGETENV.C: getenv() of the library. The value is copied to a buffer that the next call overwrites */
#include <dos.h>
extern unsigned int ENVIRONMENT_SEGMENT;     /* C0.ASM */
static char VALUE[128];

char far * far pascal RTL_GETENV(char far *name)
{
    char far *environment;
    char far *wanted;
    register char *copy;
    environment=MK_FP(ENVIRONMENT_SEGMENT,0);
    while(*environment) {
        wanted=name;
        while(*wanted==*environment) {
            wanted++;
            environment++;
        }
        if(*wanted==0 && *environment=='=') {
            environment++;
            copy=VALUE;
            while(*environment) *copy++=*environment++;
            *copy=0;
            return VALUE;
        }
        /* No match: skip the rest of this entry and its terminator. */
        while(*environment) environment++;
        environment++;
    }
    return 0;
}

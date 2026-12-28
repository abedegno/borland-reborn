/* opts: -O -Z */
/* CTYPE.C: _ctype, the table behind the isalpha, isdigit ... macros */
#include <ctype.h>

#define SP _IS_SP                   /* the space */
#define CS (_IS_CTL | _IS_SP)       /* tab, line feed ...: control characters that are spaces */
#define CT _IS_CTL
#define PU _IS_PUN
#define DI _IS_DIG
#define UP _IS_UPP
#define LO _IS_LOW
#define UX (_IS_UPP | _IS_HEX)      /* A to F */
#define LX (_IS_LOW | _IS_HEX)      /* a to f */

/* one entry for EOF (-1), then one for each character; those from 128 up are all 0 */
char _ctype[257] = {
    0,
    CT, CT, CT, CT, CT, CT, CT, CT, CT, CS, CS, CS, CS, CS, CT, CT,     /* 00 */
    CT, CT, CT, CT, CT, CT, CT, CT, CT, CT, CT, CT, CT, CT, CT, CT,     /* 10 */
    SP, PU, PU, PU, PU, PU, PU, PU, PU, PU, PU, PU, PU, PU, PU, PU,     /* 20 */
    DI, DI, DI, DI, DI, DI, DI, DI, DI, DI, PU, PU, PU, PU, PU, PU,     /* 30 */
    PU, UX, UX, UX, UX, UX, UX, UP, UP, UP, UP, UP, UP, UP, UP, UP,     /* 40 */
    UP, UP, UP, UP, UP, UP, UP, UP, UP, UP, UP, PU, PU, PU, PU, PU,     /* 50 */
    PU, LX, LX, LX, LX, LX, LX, LO, LO, LO, LO, LO, LO, LO, LO, LO,     /* 60 */
    LO, LO, LO, LO, LO, LO, LO, LO, LO, LO, LO, PU, PU, PU, PU, CT      /* 70 */
};

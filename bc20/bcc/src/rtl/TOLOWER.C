/* target: CODE_36_TOLOWER */
/* opts: -mm -G -O -Z -r- -p */
/* Role: run-time library: tolower() using the _ctype table. Entry points: TOLOWER. Map of
   all sources: docs/SOURCE-MAP.md. */
/* Overview: TOLOWER is the C library's tolower, the twin of RTL_TOUPPER
   (RTOUPPER.C): the bit with value 4 (_IS_UPP) of the _CTYPE entry
   (indexed by the character plus 1) marks an upper-case letter, which is changed by adding 32.  Only the
   low byte of value is used.  The caller is STRING_COMPARE_NOCASE (RSTRICMP.C). */
extern unsigned char _CTYPE[];
#define _IS_UPP 4                       /* <ctype.h>: an upper-case letter */
unsigned int far pascal TOLOWER(int value)   /* tolower: returns value in lower case. */
{
    if(_CTYPE[(unsigned char)value+1]&_IS_UPP) return (unsigned char)value+('a'-'A');
    return (unsigned char)value;
}

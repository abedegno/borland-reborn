/* _RTLDLL.H: the data that the run-time library as a DLL, BC30RTL.DLL, keeps for each program that uses it.
   CRTLDLL.LIB has the few functions that are linked into the program itself; they find these data here. What is
   named "other" is not used by them. */
#ifndef ___RTLDLL_H
#define ___RTLDLL_H

#include <stdio.h>

struct _RTLData {
    FILE streams[20];                   /* 0h */
    unsigned openfd[20];                /* 190h: the O_ flags of each handle */
    unsigned nfile;                     /* 1B8h: the number of streams */
    char other1BA[2];
    unsigned notUmask;                  /* 1BCh: the complement of umask()'s mask */
    char other1BE[0x269 - 0x1BE];
    char tempName[0x2BC - 0x269];       /* 269h: tmpnam()'s name; how long it is does not show */
    long startTime;                     /* 2BCh: clock()'s beginning */
    char digits[1];                     /* 2C0h: the result of ecvt() and fcvt(); its length does not show */
};

struct _RTLData far *far pascal __GetRTLInstanceData(void);

#endif

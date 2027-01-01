/* _RTLDLL.H: the data that the run-time library as a DLL, BC30RTL.DLL, keeps for each program that uses it, where the
   ordinary library has global and static variables. The names of the data are Borland's, from the debugging information in the DLL.
   The sources get at them with these macros, which are the variables themselves in the ordinary library:
       _RTLInstanceData(v)     asks for the program's data each time
       _QRTLDataAccess         a declaration, for a function that uses _QRTLInstanceData(v), which asks only once */
#ifndef ___RTLDLL_H
#define ___RTLDLL_H

/* for the definition of a function that programs call in the DLL, in a file that has far functions of its own as well:
   those are not exported, and do not load DS */
#ifdef _RTLDLL
#include <_defs.h>
#endif
#ifndef _FARFUNC
#define _FARFUNC
#endif

#ifdef _RTLDLL

#include <stdio.h>
#include <time.h>
#include <suballoc.h>
#ifdef __cplusplus
#include <new.h>
#else
typedef void (far *pvf)();
#endif

struct _RTLData {
    FILE _streams[20];                  /* 0h */
    unsigned _openfd[20];               /* 190h: the O_ flags of each handle */
    unsigned _nfile;                    /* 1B8h: the number of streams */
    int _fmode;                         /* 1BAh: O_TEXT or O_BINARY */
    int _notUmask;                      /* 1BCh: the complement of umask()'s mask */
    int _doserrno_;                     /* 1BEh */
    pvf _new_handler;                   /* 1C0h */
    char strbuf[161];                   /* 1C4h: strerror()'s message */
    char *Ss;                           /* 265h: where strtok()'s last token ended */
    char _template[13];                 /* 269h: tmpnam()'s name */
    unsigned _tmpnum;                   /* 276h: the number in the last one */
    char a[26];                         /* 278h: asctime()'s result */
    char _DfltZone[4];                  /* 292h: what tzname[0] and */
    char _DfltLight[4];                 /* 296h: tzname[1] point to */
    long timezone_;                     /* 29Ah */
    int daylight_;                      /* 29Eh */
    char *tzname_[2];                   /* 2A0h */
    struct tm tmX;                      /* 2A8h: gmtime()'s and localtime()'s result */
    int errno_;                         /* 2BAh */
    unsigned long _StartTime;           /* 2BCh: clock()'s beginning */
    char _cvtBuf[42];                   /* 2C0h: the result of ecvt() and fcvt() */
    struct TSubAllocClientData subAllocData;    /* 2EAh */
};

#ifdef __cplusplus
extern "C" _RTLData far *far pascal __GetRTLInstanceData(void);
#else
struct _RTLData far *far pascal __GetRTLInstanceData(void);
#endif

#define _RTLInstanceData(v)     (__GetRTLInstanceData()->v)
#define _QRTLDataAccess         struct _RTLData far *rtl = __GetRTLInstanceData();
#define _QRTLInstanceData(v)    (rtl->v)

#else

#define _RTLInstanceData(v)     v
#define _QRTLDataAccess
#define _QRTLInstanceData(v)    v

#endif
#endif

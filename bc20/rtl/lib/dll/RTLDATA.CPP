/* opts: -v -Vs -WDE -2 -O1 -U_BUILDRTLDLL */
/* library: BC30RTL */
/* RTLDATA.CPP: the library's data for each program that uses the DLL, and the functions that give a program its errno,
   stdin, tzname and so on (ERRNO.H, STDIO.H, TIME.H) */
/* match: the order of the #include lines and the places of the statements are Borland's (INSTDATA.CPP says how they are
   known). The DLL also numbers its functions by where the headers declare them. */
#include <windows.h>
#include <stdlib.h>
#include <dos.h>
#include "instdata.h"
#include <time.h>
#include <suballoc.h>
#include <stdarg.h>
#include <stdio.h>
#include <new.h>
#include <_rtldll.h>
#include <fcntl.h>

/* one program's data: the signature, and the variables */
class _RTLDataClass : public TInstanceDataBase, public _RTLData {
public:
    _RTLDataClass();
    void far *operator new(size_t s);
    void operator delete(void far *ptr);
};

/* what the variables are at first */
static _RTLData initValues = {
    {
        { 0, _F_TERM | _F_LBUF | _F_READ, 0 },
        { 0, _F_TERM | _F_LBUF | _F_WRIT, 1 },
        { 0, _F_TERM | _F_WRIT, 2 },
        { 0, _F_TERM | _F_BIN | _F_RDWR, 3 },
        { 0, _F_TERM | _F_BIN | _F_WRIT, 4 },
    },
    {
        O_RDONLY | O_DEVICE,
        O_WRONLY | O_DEVICE,
        O_WRONLY | O_DEVICE,
        O_RDWR | O_BINARY | O_DEVICE,
        O_WRONLY | O_BINARY | O_DEVICE,
        0xFFFF, 0xFFFF, 0xFFFF, 0xFFFF, 0xFFFF, 0xFFFF, 0xFFFF, 0xFFFF,
        0xFFFF, 0xFFFF, 0xFFFF, 0xFFFF, 0xFFFF, 0xFFFF, 0xFFFF,
    },
    20,                                 /* _nfile */
    O_TEXT,                             /* _fmode */
    0xFFFF,                             /* _notUmask */
    0,                                  /* _doserrno_ */
    0,                                  /* _new_handler */
    { 0 },                              /* strbuf */
    0,                                  /* Ss */
    { 0 },                              /* _template */
    0,                                  /* _tmpnum */
    { 0 },                              /* a */
    { 0 },                              /* _DfltZone */
    { 0 },                              /* _DfltLight */
    5 * 3600L,                          /* timezone_: the American east coast */
    1,                                  /* daylight_; the others are 0 */
};

















/* a program's variables, as they are at first */
_RTLDataClass::_RTLDataClass()
{
    register int i;

    *(_RTLData *)this = initValues;
    for (i = 5; i < 20; i++)
        _streams[i].fd = -1;
    for (i = 0; i < 20; i++)
        _streams[i].token = (short)&_streams[i];
    _AH = 0;                            /* the BIOS: the ticks since midnight, in CX:DX */
    geninterrupt(0x1A);
    _StartTime = MAKELONG(_CX, _DX);
    tzname_[0] = _DfltZone;
    tzname_[1] = _DfltLight;
}

void far *_RTLDataClass::operator new(size_t s)
{
    return GlobalLock(GlobalAlloc(GPTR, s));
}

void _RTLDataClass::operator delete(void far *ptr)
{
    HANDLE hMem = (HANDLE)GlobalHandle(HIWORD((DWORD)ptr));
    if (hMem != 0)
        if (GlobalUnlock(hMem))
            GlobalFree(hMem);
}

const int DEFTABLESIZE = 10;            /* so many programs, before the table has to grow */

/* the table of those blocks */
class TRTLDataTable : public TInstanceDataTable {
public:


    TRTLDataTable(int initCount) :
        TInstanceDataTable(initCount) {}
    _RTLDataClass far *GetClientData(HANDLE hTask)
        { return (_RTLDataClass far *)
            TInstanceDataTable::GetClientData(hTask); }
    virtual TInstanceDataBase far *NewEntry();
};

/* makes a program's block */


TInstanceDataBase far *TRTLDataTable::NewEntry()
{
    return new _RTLDataClass;
}
/* the data of the program that is running */
_RTLData far *far pascal _export __GetRTLInstanceData(void)
{
    static TRTLDataTable RTLData(DEFTABLESIZE);
    return RTLData.GetClientData(GetCurrentTask());
}
extern "C" {
int far *far _Cdecl _export __getErrno(void)
{
    return &__GetRTLInstanceData()->errno_;
}

int far *far _Cdecl _export __getDOSErrno(void)
{
    return &__GetRTLInstanceData()->_doserrno_;
}

FILE far *far _Cdecl _export __getStream(int strm)
{
    return &__GetRTLInstanceData()->_streams[strm];
}

struct TSubAllocClientData far *far _Cdecl GetSubAllocClientData(void)
{
    return &__GetRTLInstanceData()->subAllocData;
}

/* the real one: for programs the name is a macro that calls this */
#undef sys_errlist
extern char far *_Cdecl sys_errlist[];

char far *far *far _Cdecl _export __get_sys_errlist(void)
{
    return sys_errlist;
}

#undef sys_nerr
extern int _Cdecl sys_nerr;


int far _Cdecl _export __get_sys_nerr(void)
{
    return sys_nerr;
}

int far *far _Cdecl _export __getDaylight(void)
{
    return &__GetRTLInstanceData()->daylight_;
}

long far *far _Cdecl _export __getTimezone(void)
{
    return &__GetRTLInstanceData()->timezone_;
}

char far *far *far _Cdecl _export __getTzname(void)
{
    return __GetRTLInstanceData()->tzname_;
}

}

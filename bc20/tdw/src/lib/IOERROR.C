/* opts: -B -Tm2 -O -Z */
/* IOERROR.C: __IOerror() turns a DOS error into a value for errno, as it was before Borland C++ 2.0: the released one
   (../../../rtl/lib/clib/IOERROR.C) changes its parameter and has no variable */
#include <errno.h>
#include <_io.h>
int _doserrno = 0;
/* the errno for each DOS error, 0 to 58h; -1 where there is none */
signed char _dosErrorToSV[] = {
    0, EINVAL, ENOENT, ENOENT, EMFILE, EACCES, EBADF, ENOMEM,           /* 00h */
    ENOMEM, ENOMEM, E2BIG, ENOEXEC, EACCES, EINVAL, -1, EXDEV,          /* 08h */
    EACCES, ENOTSAM, ENOENT, -1, -1, -1, -1, -1,                        /* 10h */
    -1, -1, -1, -1, -1, -1, -1, -1,                                     /* 18h */
    EACCES, EACCES, -1, -1, -1, -1, -1, -1,                             /* 20h */
    -1, -1, -1, -1, -1, -1, -1, -1,                                     /* 28h */
    -1, -1, ENODEV, -1, EEXIST, ENOENT, -1, ENODEV,                     /* 30h */
    -1, -1, -1, -1, EINVAL, -1, -1, ENOENT,                             /* 38h */
    ENOENT, EACCES, ENODEV, ENOENT, -1, -1, -1, EINVAL,                 /* 40h */
    -1, -1, -1, -1, -1, -1, -1, -1,                                     /* 48h */
    EEXIST, -1, -1, -1, -1, EEXIST, -1, EINVAL,                         /* 50h */
    -1
};
/* A positive dosErr is a DOS error, kept in _doserrno; a negative one is an errno value with
   its sign changed. A number out of range counts as DOS error 57h, invalid parameter.
   Always returns -1. */
int pascal near __IOerror(int code)
{
    int dosErr = code;

    if (dosErr >= 0) {
        if (dosErr > 0x58)
invalid:
            dosErr = DOS_EINVAL;
        _doserrno = dosErr;
        dosErr = _dosErrorToSV[dosErr];
    } else {
        dosErr = -dosErr;
        if (dosErr > _sys_nerr)
            goto invalid;
        _doserrno = -1;
    }
    errno = dosErr;
    return -1;
}

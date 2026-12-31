/* opts: -O -Z */
/* VAPPV: VAPP for classes with virtual bases: the constructor takes a flag as
   well, 0 so that it builds the bases too. */
#include <stdarg.h>

#ifdef BC30
typedef unsigned COUNT;
#else
typedef int COUNT;
#endif
typedef void (near *NearFunction)();
typedef void (far *FarFunction)();

/* The mode tells how to call the function, which is the last argument:
   bit 0: it is far        bit 1: it is pascal        bit 2: it takes far pointers */
extern "C" void _vector_applyv_(void far *dest, void far *src, unsigned size, COUNT count, unsigned mode, ...)
{
    va_list arguments;
    NearFunction nearFunction;
    FarFunction farFunction;

    va_start(arguments, mode);
    if (mode & 1)
        farFunction = va_arg(arguments, FarFunction);
    else
        nearFunction = va_arg(arguments, NearFunction);
    do {
        switch (mode) {
        case 0:
            ((void (near cdecl *)(void near *, int, void near *)) nearFunction)((void near *)dest, 0, (void near *)src);
            break;
        case 1:
            ((void (far cdecl *)(void near *, int, void near *)) farFunction)((void near *)dest, 0, (void near *)src);
            break;
        case 2:
            ((void pascal (near *)(void near *, int, void near *)) nearFunction)((void near *)dest, 0, (void near *)src);
            break;
        case 3:
            ((void pascal (far *)(void near *, int, void near *)) farFunction)((void near *)dest, 0, (void near *)src);
            break;
        case 4:
            ((void (near cdecl *)(void far *, int, void far *)) nearFunction)(dest, 0, src);
            break;
        case 5:
            ((void (far cdecl *)(void far *, int, void far *)) farFunction)(dest, 0, src);
            break;
        case 6:
            ((void pascal (near *)(void far *, int, void far *)) nearFunction)(dest, 0, src);
            break;
        default:
            ((void pascal (far *)(void far *, int, void far *)) farFunction)(dest, 0, src);
        }
        *(char far **)&dest += size;
        *(char far **)&src += size;
    } while (--count > 0);
}

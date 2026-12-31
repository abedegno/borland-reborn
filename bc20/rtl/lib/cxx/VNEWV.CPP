/* opts: -O -Z */
/* VNEWV: VNEW for classes with virtual bases: the constructor takes a flag as
   well, 0 so that it builds the bases too. */
#include <stdarg.h>
#ifndef TC101
#include <new.h>
#endif

#ifdef BC30
typedef unsigned COUNT;
#else
typedef int COUNT;
#endif
typedef void (near *NearFunction)();
typedef void (far *FarFunction)();

/* The mode tells how to call the function, which is the last argument:
   bit 0: it is far        bit 1: it is pascal        bit 2: it takes far pointers
   bit 4 (3.0): put the number of objects in front of the array */
/* bug: the size of the array is multiplied in 16 bits, without a check. */
extern "C" void far *_vector_vnew_(void far *array, unsigned size, COUNT count, unsigned mode, ...)
{
    va_list arguments;
    NearFunction nearFunction;
    FarFunction farFunction;
#ifdef BC30
    int counted;
#endif
    char far *object;

    va_start(arguments, mode);
    if (mode & 1)
        farFunction = va_arg(arguments, FarFunction);
    else
        nearFunction = va_arg(arguments, NearFunction);
#ifdef BC30
    if (array == 0) {
        counted = mode & 0x10;
        if (counted)
            array = operator new(size * count + sizeof(unsigned));
        else
            array = operator new(size * count);
        if (array == 0)
            return 0;
        if (counted) {
            *(unsigned far *)array = count;
            array = (unsigned far *)array + 1;
        }
    }
    mode &= 7;
    for (object = (char far *)array; count-- > 0; object += size)
#else
    if (array == 0)
        array = operator new(size * count);
    if (array != 0)
        for (object = (char far *)array; --count >= 0; object += size)
#endif
            switch (mode) {
            case 0:
                ((void (near cdecl *)(void near *, int)) nearFunction)((void near *)object, 0);
                break;
            case 1:
                ((void (far cdecl *)(void near *, int)) farFunction)((void near *)object, 0);
                break;
            case 2:
                ((void pascal (near *)(void near *, int)) nearFunction)((void near *)object, 0);
                break;
            case 3:
                ((void pascal (far *)(void near *, int)) farFunction)((void near *)object, 0);
                break;
            case 4:
                ((void (near cdecl *)(void far *, int)) nearFunction)(object, 0);
                break;
            case 5:
                ((void (far cdecl *)(void far *, int)) farFunction)(object, 0);
                break;
            case 6:
                ((void pascal (near *)(void far *, int)) nearFunction)(object, 0);
                break;
            default:
                ((void pascal (far *)(void far *, int)) farFunction)(object, 0);
            }
    return array;
}

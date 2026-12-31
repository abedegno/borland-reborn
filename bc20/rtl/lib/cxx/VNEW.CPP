/* opts: -O -Z */
/* VNEW: makes an array of objects with their constructor, for the compiler. It
   allocates the array if it gets no address. */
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
/* bug (seen by running): the size of the array is multiplied in 16 bits, without a check. */
extern "C" void far *_vector_new_(void far *array, unsigned size, COUNT count, unsigned mode, ...)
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
#if defined(TC101) && defined(__LARGE__)
            switch (_AX = mode) {	/* match: only the large model's module loads it through AX */
#else
            switch (mode) {
#endif
            case 0:
                ((void (near cdecl *)(void near *)) nearFunction)((void near *)object);
                break;
            case 1:
                ((void (far cdecl *)(void near *)) farFunction)((void near *)object);
                break;
            case 2:
                ((void pascal (near *)(void near *)) nearFunction)((void near *)object);
                break;
            case 3:
                ((void pascal (far *)(void near *)) farFunction)((void near *)object);
                break;
            case 4:
                ((void (near cdecl *)(void far *)) nearFunction)(object);
                break;
            case 5:
                ((void (far cdecl *)(void far *)) farFunction)(object);
                break;
            case 6:
                ((void pascal (near *)(void far *)) nearFunction)(object);
                break;
            default:
                ((void pascal (far *)(void far *)) farFunction)(object);
            }
    return array;
}

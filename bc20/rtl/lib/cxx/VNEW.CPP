/* opts: -O -Z */
/* VNEW: makes an array of objects with their constructor, for the compiler. It
   allocates the array if it gets no address. */
#include <stdarg.h>
#include <new.h>

typedef void (near *NearFunction)();
typedef void (far *FarFunction)();

/* The mode tells how to call the function, which is the last argument:
   bit 0: it is far        bit 1: it is pascal        bit 2: it takes far pointers */
/* bug (seen by running): the size of the array is multiplied in 16 bits, without a check. */
extern "C" void far *_vector_new_(void far *array, unsigned size, int count, unsigned mode, ...)
{
    va_list arguments;
    NearFunction nearFunction;
    FarFunction farFunction;
    char far *object;

    va_start(arguments, mode);
    if (mode & 1)
        farFunction = va_arg(arguments, FarFunction);
    else
        nearFunction = va_arg(arguments, NearFunction);
    if (array == 0)
        array = operator new(size * count);
    if (array != 0)
        for (object = (char far *)array; --count >= 0; object += size)
            switch (mode) {
            case 0:
                ((void (near cdecl *)(void near *)) nearFunction)((void near *)object);
                break;
            case 1:
                ((void (far cdecl *)(void near *)) farFunction)((void near *)object);
                break;
            case 2:
                ((void (near pascal *)(void near *)) nearFunction)((void near *)object);
                break;
            case 3:
                ((void (far pascal *)(void near *)) farFunction)((void near *)object);
                break;
            case 4:
                ((void (near cdecl *)(void far *)) nearFunction)(object);
                break;
            case 5:
                ((void (far cdecl *)(void far *)) farFunction)(object);
                break;
            case 6:
                ((void (near pascal *)(void far *)) nearFunction)(object);
                break;
            default:
                ((void (far pascal *)(void far *)) farFunction)(object);
            }
    return array;
}

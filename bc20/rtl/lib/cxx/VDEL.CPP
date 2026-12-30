/* opts: -O -Z */
/* VDEL: destroys an array of objects with their destructor, last one first, for the compiler. */
#include <stdarg.h>
#ifndef TC101
#include <new.h>
#endif

typedef void (near *NearFunction)();
typedef void (far *FarFunction)();

/* The mode tells how to call the function, which is the last argument:
   bit 0: it is far        bit 1: it is pascal        bit 2: it takes far pointers
   bit 3: free the array too */
/* The destructor's second argument, 2, says that virtual bases go too but the memory stays. */
#ifdef TC101
extern "C" void _vector_delete_(void far *array, unsigned size, int count, unsigned mode, ...)
#else
extern "C" void _vector_delete_(void far *array, unsigned size, unsigned count, unsigned mode, ...)
#endif
{
    int release;
    va_list arguments;
    NearFunction nearFunction;
    FarFunction farFunction;
    char far *object;

    release = mode & 8;
    if (array == 0)
        return;
    mode &= 7;
    va_start(arguments, mode);
    if (mode & 1)
        farFunction = va_arg(arguments, FarFunction);
    else
        nearFunction = va_arg(arguments, NearFunction);
#ifdef TC101
    for (object = (char far *)array; --count >= 0; object += size)     /* bug: the first one first */
#else
    for (object = (char far *)array + (count - 1) * size; count-- > 0; object -= size)
#endif
        switch (mode) {
        case 0:
            ((void (near cdecl *)(void near *, int)) nearFunction)((void near *)object, 2);
            break;
        case 1:
            ((void (far cdecl *)(void near *, int)) farFunction)((void near *)object, 2);
            break;
        case 2:
            ((void pascal (near *)(void near *, int)) nearFunction)((void near *)object, 2);
            break;
        case 3:
            ((void pascal (far *)(void near *, int)) farFunction)((void near *)object, 2);
            break;
        case 4:
            ((void (near cdecl *)(void far *, int)) nearFunction)(object, 2);
            break;
        case 5:
            ((void (far cdecl *)(void far *, int)) farFunction)(object, 2);
            break;
        case 6:
            ((void pascal (near *)(void far *, int)) nearFunction)(object, 2);
            break;
        default:
            ((void pascal (far *)(void far *, int)) farFunction)(object, 2);
        }
    if (release)
        operator delete((void *)array);
}

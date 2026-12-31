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
   bit 3: free the array too
   bit 4 (3.0): the number of objects is in front of the array, count is not used */
/* The destructor's second argument, 2, says that virtual bases go too but the memory stays. */
#ifdef TC101
extern "C" void _vector_delete_(void far *array, unsigned size, int count, unsigned mode, ...)
#else
extern "C" void _vector_delete_(void far *array, unsigned size, unsigned count, unsigned mode, ...)
#endif
{
#ifndef BC30
    int release;
#endif
    va_list arguments;
    NearFunction nearFunction;
    FarFunction farFunction;
#ifdef BC30
    int release, counted;
#endif
    char far *object;

    release = mode & 8;
#ifdef BC30
    counted = mode & 0x10;
#endif
    if (array == 0)
        return;
#ifndef BC30
    mode &= 7;
#endif
    va_start(arguments, mode);
    if (mode & 1)
        farFunction = va_arg(arguments, FarFunction);
    else
        nearFunction = va_arg(arguments, NearFunction);
#ifdef BC30
    if (counted)
        count = ((unsigned far *)array)[-1];
    mode &= 7;
#endif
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
    if (release) {
#ifdef BC30
        if (counted)
            array = (unsigned far *)array - 1;
#endif
        operator delete((void *)array);
    }
}

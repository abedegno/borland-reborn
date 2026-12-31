/* opts: -O1 */
/* VNEWN: makes an array of objects with near pointers with their constructor, for the compiler. It allocates the array
   if it gets no address. Gives the array, or 0 if there is no memory. With far data there is no such thing: abort().
   The mode, as for VNEWF: bit 0: the function is far        bit 1: it is pascal
   bit 4: the number of objects is in front of the array        bit 5: their size is there too, before the number
   The constructor is the last argument, 0 if there is none. */
#include <stdarg.h>
#include <stdlib.h>
#include <new.h>

#ifdef VIRTUAL_BASES                    /* VNEWV?: the constructor takes a flag as well, 0 so that it builds the bases too */
#define _vector_new_ _vector_vnew_
#define FLAG    , 0
#define FLAG_   , int
#else
#define FLAG
#define FLAG_
#endif
typedef void (near *NearFunction)();
typedef void (far *FarFunction)();

void near *_vector_new_(void near *array, unsigned size, unsigned count, unsigned mode, ...)
{
#if defined(__TINY__) || defined(__SMALL__) || defined(__MEDIUM__)
    va_list arguments;
    NearFunction nearFunction;
    FarFunction farFunction;
    int call = 1;

    va_start(arguments, mode);
    if (mode & 1) {
        farFunction = va_arg(arguments, FarFunction);
        if (farFunction == 0) call = 0;
    }
    else {
        nearFunction = va_arg(arguments, NearFunction);
        if (nearFunction == 0) call = 0;
    }
    if (array == 0) {
        unsigned header = 0;
        unsigned long total;

        if (mode & 0x10) header = sizeof(unsigned);
        if (mode & 0x20) header += sizeof(unsigned);
        total = size * count + header;          /* bug: worked out in 16 bits, so it is never too large for the test */
        if (total > 0xFFFF) return 0;
        array = operator new((unsigned)total);
        if (array == 0) return 0;
        if (mode & 0x20) {
            *(unsigned near *)array = size;
            array = (unsigned near *)array + 1;
        }
        if (mode & 0x10) {
            *(unsigned near *)array = count;
            array = (unsigned near *)array + 1;
        }
    }
    mode &= 7;
    if (call) {
        char near *object;

        for (object = (char near *)array; count-- > 0; object += size)
            switch (mode) {
            case 0:
                ((void (near cdecl *)(void near * FLAG_)) nearFunction)(object FLAG);
                break;
            case 1:
                ((void (far cdecl *)(void near * FLAG_)) farFunction)(object FLAG);
                break;
            case 2:
                ((void pascal (near *)(void near * FLAG_)) nearFunction)(object FLAG);
                break;
            case 3:
                ((void pascal (far *)(void near * FLAG_)) farFunction)(object FLAG);
                break;
            default:
                abort();
            }
    }
    return array;
#else
    abort();
    return 0;
#endif
}

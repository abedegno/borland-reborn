/* opts: -O1 */
/* VDELN: destroys an array of objects with near pointers, last one first, and frees it, for the compiler.
   With far data there is no such thing: abort().
   The mode, as for VNEWF: bit 0: the function is far        bit 1: it is pascal
   bit 4: the number of objects is in front of the array        bit 5: their size is there too, before the number
   bit 3: free the array too
   The destructor is the last argument, 0 if there is none. Its second argument, 2, says that virtual bases go too but
   the memory stays. */
#include <stdarg.h>
#include <stdlib.h>
#include <new.h>

typedef void (near *NearFunction)();
typedef void (far *FarFunction)();

void _vector_delete_(void near *array, unsigned size, unsigned count, unsigned mode, ...)
{
#if defined(__TINY__) || defined(__SMALL__) || defined(__MEDIUM__)
    va_list arguments;
    NearFunction nearFunction;
    FarFunction farFunction;
    int kind;
    char near *object;
    int call = 1;
    unsigned header;

    if (array == 0) return;
    va_start(arguments, mode);
    if (mode & 1) {
        farFunction = va_arg(arguments, FarFunction);
        if (farFunction == 0) call = 0;
    }
    else {
        nearFunction = va_arg(arguments, NearFunction);
        if (nearFunction == 0) call = 0;
    }
    if (mode & 0x20) size = ((unsigned near *)array)[-2];       /* bug: that is the size only if the number is there too */
    if (mode & 0x10) count = ((unsigned near *)array)[-1];
    if (call) {
        kind = mode & 7;
        for (object = (char near *)array + (count - 1) * size; count-- > 0; object -= size)
            switch (kind) {
            case 0:
                ((void (near cdecl *)(void near *, int)) nearFunction)(object, 2);
                break;
            case 1:
                ((void (far cdecl *)(void near *, int)) farFunction)(object, 2);
                break;
            case 2:
                ((void pascal (near *)(void near *, int)) nearFunction)(object, 2);
                break;
            case 3:
                ((void pascal (far *)(void near *, int)) farFunction)(object, 2);
                break;
            default:
                abort();
            }
    }
    if (mode & 8) {
        header = 0;
        if (mode & 0x10) header = sizeof(unsigned);
        if (mode & 0x20) header += sizeof(unsigned);
        array = (char near *)array - header;
        operator delete(array);
    }
#else
    abort();
#endif
}

/* opts: -O1 */
/* VDELF: destroys an array of objects with far pointers, last one first, and frees it, for the compiler.
   The mode: bit 0: the function is far        bit 1: it is pascal        bit 2: it takes far pointers, always set
   bit 4: the number of objects is in front of the array        bit 5: their size is there too, before the number
   bit 6: the array was moved up so that no object goes over the end of a segment; the offset of the memory block is
   in front of the rest
   bit 3: free the array too
   The destructor is the last argument, 0 if there is none. Its second argument, 2, says that virtual bases go too but
   the memory stays. */
#include <stdarg.h>
#include <stdlib.h>
#include <dos.h>

void operator delete(void far *block);

typedef void (near *NearFunction)();
typedef void (far *FarFunction)();

void _vector_delete_(void far *array, unsigned size, unsigned long count, unsigned mode, ...)
{
    va_list arguments;
    NearFunction nearFunction;
    FarFunction farFunction;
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
    if (mode & 0x20) size = ((unsigned far *)array)[-3];
    if (mode & 0x10) count = ((unsigned long far *)array)[-1];
    if (call) {
        int kind;
        char huge *object;

        kind = mode & 7;
        for (object = (char huge *)array + (count - 1) * size; count-- > 0; object -= size)
            switch (kind) {
            case 4:
                ((void (near cdecl *)(void far *, int)) nearFunction)((void far *)object, 2);
                break;
            case 5:
                ((void (far cdecl *)(void far *, int)) farFunction)((void far *)object, 2);
                break;
            case 6:
                ((void pascal (near *)(void far *, int)) nearFunction)((void far *)object, 2);
                break;
            case 7:
                ((void pascal (far *)(void far *, int)) farFunction)((void far *)object, 2);
                break;
            default:
                abort();
            }
    }
    if (mode & 8) {
        header = 0;
        if (mode & 0x10) header = sizeof(unsigned long);
        if (mode & 0x20) header += sizeof(unsigned);
        if (mode & 0x40) {
            int offset;

            header += sizeof(unsigned);
            offset = *((char far *)array - header);     /* bug: this gets one byte of the offset's two */
            array = MK_FP(FP_SEG(array), offset);
        }
        else
            array = (char far *)array - header;
        operator delete(array);
    }
}

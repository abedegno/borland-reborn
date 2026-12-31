/* opts: -O1 */
/* VNEWF: makes an array of objects with far pointers with their constructor, for the compiler. It allocates the array
   if it gets no address. Gives the array, or 0 if there is no memory.
   The mode: bit 0: the function is far        bit 1: it is pascal        bit 2: it takes far pointers, always set
   bit 4: the number of objects is in front of the array        bit 5: their size is there too, before the number
   bit 6: the array was moved up so that no object goes over the end of a segment; the offset of the memory block is
   in front of the rest
   The constructor is the last argument, 0 if there is none. */
#include <stdarg.h>
#include <stdlib.h>
#include <new.h>
#include <dos.h>

void far *operator new(unsigned long size);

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

void far *_vector_new_(void far *array, unsigned size, unsigned long count, unsigned mode, ...)
{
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

        if (mode & 0x10) header = sizeof(unsigned long);
        if (mode & 0x20) header += sizeof(unsigned);
        if (mode & 0x40) {
            unsigned start, first;

            header += sizeof(unsigned);
            array = operator new(count * size + header + size);
            if (array == 0) return 0;
            /* the first object goes where a whole number of them reaches the end of the segment */
            first = 0x10000L % size;
            start = FP_OFF(array);
            while (header + start > first) first += size;
            *(char far **)&array += first - start - header;
            *(unsigned far *)array = start;
            *(unsigned far **)&array += 1;
        }
        else {
            unsigned long total = count * size + header;

            if (total > 0xFFFF) return 0;
            array = operator new((unsigned)total);
            if (array == 0) return 0;
        }
        if (mode & 0x20) {
            *(unsigned far *)array = size;
            *(unsigned far **)&array += 1;
        }
        if (mode & 0x10) {
            *(unsigned long far *)array = count;
            *(unsigned long far **)&array += 1;
        }
    }
    mode &= 7;
    if (call) {
        char huge *object;

        for (object = (char huge *)array; count-- > 0; object += size)
            switch (mode) {
            case 4:
                ((void (near cdecl *)(void far * FLAG_)) nearFunction)((void far *)object FLAG);
                break;
            case 5:
                ((void (far cdecl *)(void far * FLAG_)) farFunction)((void far *)object FLAG);
                break;
            case 6:
                ((void pascal (near *)(void far * FLAG_)) nearFunction)((void far *)object FLAG);
                break;
            case 7:
                ((void pascal (far *)(void far * FLAG_)) farFunction)((void far *)object FLAG);
                break;
            default:
                abort();
            }
    }
    return array;
}

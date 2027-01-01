/* in BCC: 16 at 0000 */
/* in the IDE: 163 at 112C */
/* opts: -B */
/* STRMFILE.C: the streams of kept tokens in a file of precompiled headers. The tokens are in the kept memory, which is written by
   itself; here is what the compiler knows of a stream, struct Stream. */
#include "TREES.H"
#include "CPP.H"
#include "MEMORY.H"
#include "COMPILER.H"
#include "PCH.H"
#include "STREAM.H"

/* the end of a block is an offset in it: it becomes a distance from its start */
static int far pascal WRITE_STREAM(int (far pascal *write)(void far *from, unsigned size), int number)
{
    struct Stream stream;

    stream = STREAMS[number];
    KEEP_ADDRESS_TO_NUMBER((struct KeepChunk far *far *) &stream.first);
    stream.read_end -= (unsigned) stream.read_pointer;
    KEEP_ADDRESS_TO_NUMBER((struct KeepChunk far *far *) &stream.read_block);
    KEEP_ADDRESS_TO_NUMBER((struct KeepChunk far *far *) &stream.read_pointer);
    stream.write_end -= (unsigned) stream.write_pointer;
    KEEP_ADDRESS_TO_NUMBER((struct KeepChunk far *far *) &stream.write_block);
    KEEP_ADDRESS_TO_NUMBER((struct KeepChunk far *far *) &stream.write_pointer);
    return write(&stream, sizeof(stream));
}

int far pascal WRITE_TOKEN_STREAMS(int (far pascal *write)(void far *from, unsigned size))
{
    return WRITE_STREAM(write, BODY_STREAM) || WRITE_STREAM(write, TEMPLATE_STREAM) ? 1 : 0;
}

static int far pascal READ_STREAM(int (far pascal *read)(void far *to, unsigned size), int number)
{
    struct Stream stream;

    if (read(&stream, sizeof(stream)))
        return 1;
    KEEP_NUMBER_TO_ADDRESS((void far *far *) &stream.first);
    KEEP_NUMBER_TO_ADDRESS((void far *far *) &stream.read_block);
    KEEP_NUMBER_TO_ADDRESS((void far *far *) &stream.read_pointer);
    stream.read_end += (unsigned) stream.read_pointer;
    KEEP_NUMBER_TO_ADDRESS((void far *far *) &stream.write_block);
    KEEP_NUMBER_TO_ADDRESS((void far *far *) &stream.write_pointer);
    stream.write_end += (unsigned) stream.write_pointer;
    STREAMS[number] = stream;
    return 0;
}

int far pascal READ_TOKEN_STREAMS(int (far pascal *read)(void far *to, unsigned size))
{
    return READ_STREAM(read, BODY_STREAM) || READ_STREAM(read, TEMPLATE_STREAM) ? 1 : 0;
}

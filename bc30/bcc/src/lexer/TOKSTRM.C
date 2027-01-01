/* segment: 35 at 02EB */
/* in BCC: 35 at 02EB */
/* TOKSTRM.C: tokens that are kept to be read again: the bodies of templates and of functions inside a class.
   A stream is a list of blocks. Each token is a byte with its kind and, for some kinds, what belongs to it:
     a name                     its address
     a qualified name           all of the token's value
     a constant                 its value and the byte with its type
     a string                   its length, then parts: the length of a part and its characters
     TOK_STREAM_LINE, _FILE     what to add to the line; the new file
     TOK_STREAM_DECLARATION     file, line and position in the file of the declaration that the tokens belong to, for the debugger
     TOK_STREAM_NEXT_BLOCK      go on with the next block
   Numbers take one byte up to 7Fh, two (the first with 80h set) up to 7FFEh, else FFFFh and four bytes. */
#define TOKSTRM_C
#include "TREES.H"
#include "CPP.H"
#include "DIAG.H"
#include "INPUT.H"
#include "MEMORY.H"
#include "RTL.H"
#include "TOKEN.H"
#include "COMPILER.H"

#define TOK_STREAM_NEXT_BLOCK 0x86
#define TOK_STREAM_ADD_LINE   0x87
#define TOK_STREAM_NEW_FILE   0x88
#define TOK_STREAM_NEXT_PART  0x89
#define TOK_STREAM_DECLARATION 0x8A

struct StreamBlock {
    struct StreamBlock far *next;
    byte data[1];
};
typedef struct StreamBlock far *BLOCK;

struct Stream {
    int line;                           /* 0h: where reading has come to */
    int file;
    unsigned block_size;                /* 4h */
    char w6[4];
    BLOCK first;                        /* Ah */
    BLOCK read_block;                   /* Eh */
    byte far *read_pointer;             /* 12h */
    unsigned read_end;                  /* 16h */
    BLOCK write_block;                  /* 18h */
    byte far *write_pointer;            /* 1Ch */
    unsigned write_end;                 /* 20h */
    unsigned long length;               /* 22h */
    char w26[8];
    byte used;                          /* 2Eh */
    byte kept;                          /* 2Fh: in the memory that goes into a precompiled header */
    int w30;
    byte being_read;                    /* 32h */
    byte being_written;
    int number;                         /* 34h */
    int previous;                       /* 36h: the one that was read before */
    struct Stream far *next_saved;      /* 38h */
};

#define STREAMS_COUNT   10

unsigned READING_STREAM;                     /* how many streams are being read, one inside another */
int RECORDING_STREAM;                   /* more than 0 while tokens are kept */
int NEXT_ONE_IS_KEPT;                   /* the token in NEXT_ONE has been recorded */
unsigned STRING_LEFT;                   /* characters of a string that have not been read, */
static unsigned part_left;              /* and those of its present part */

static struct Stream streams[STREAMS_COUNT];
/* a stream that is read a second time inside itself is saved here */
static int saved_count;
static struct Stream far *saved;
static struct Stream far *free_saved;

/* the one that is being written */
static struct Stream near *writer;
static int written_line, written_file;
static unsigned long written_length;
static BLOCK write_block;
static byte far *write_pointer;
static unsigned write_end;
static unsigned write_room;

/* the one that is being read */
static struct Stream near *reader;
static BLOCK read_block;
static byte far *read_pointer;
static unsigned read_end;

static unsigned long long_number;

static int near pascal GET_BYTE(void);

void far pascal INIT_TOKEN_STREAMS(void)
{
    register struct Stream near *stream;
    register int i;

    RTL_MEMSET(streams, 0, sizeof(streams));
    for (i = 0, stream = streams; i < STREAMS_COUNT; i++, stream++) {
        stream->number = i;
        stream->block_size = 128;
    }
    streams[0].block_size <<= 2;
    streams[1].block_size <<= 2;
    free_saved = saved = 0;
    saved_count = 0;
}

/* returns the number of a free stream, or -1 */
int far pascal NEW_TOKEN_STREAM(int kept)
{
    register struct Stream near *stream;
    register int i;

    for (i = 0, stream = streams; i < STREAMS_COUNT; i++, stream++) {
        if (stream->used == 0) {
            stream->used = 1;
            stream->w30 = 0;
            stream->kept = kept;
            return i;
        }
    }
    return -1;
}

/* goes on writing in the next block. Blocks of an earlier use are used again */
static void near pascal NEXT_WRITE_BLOCK(void)
{
    BLOCK block;
    unsigned size;

    if (!(write_block && (block = write_block->next, block))) {
        if (write_block) {
            *write_pointer = TOK_STREAM_NEXT_BLOCK;
            written_length += write_end - (unsigned) write_pointer;
        }
        size = writer->block_size;
        if (writer->kept) {
            unsigned far *kept;

            size += 2;
            kept = KEEP_ALLOC(size + 1, KEEP_TOKENS);
            *kept = size + 1;
            block = (BLOCK) (kept + 1);
        } else
            block = HEAP_ALLOC(size + 1);
        block->next = 0;
        if (write_block)
            write_block->next = block;
        else
            writer->first = block;
        writer->write_block = block;
        write_block = block;
    }
    write_block = block;
    write_pointer = block->data;
    write_end = (unsigned) block + writer->block_size;
    write_room = write_end - (unsigned) write_pointer;
}

static void near pascal PUT_BYTE(int value)
{
    if (!write_room)
        NEXT_WRITE_BLOCK();
    *write_pointer++ = value;
    write_room--;
    written_length++;
}

/* the caller has seen to it that there is room */
static void near pascal PUT_BYTES(void near *from, unsigned count)
{
    RTL_MEMMOVE(write_pointer, from, count);
    write_pointer += count;
    write_room -= count;
    written_length += count;
}

static void near pascal PUT_INT(unsigned value)
{
    if (value < 0x80)
        PUT_BYTE(value);
    else if (value < 0x7FFF) {
        PUT_BYTE(value >> 8 | 0x80);
        PUT_BYTE(value & 0xFF);
    } else {
        long_number = value;
        PUT_BYTE(0xFF);
        PUT_BYTE(0xFF);
        PUT_BYTES(&long_number, 4);
    }
}

/* always two bytes, so that it can be changed later */
static void near pascal PUT_TWO_BYTES(unsigned value)
{
    PUT_BYTE(value >> 8 | 0x80);
    PUT_BYTE(value & 0xFF);
}

static void near pascal PUT_LONG(unsigned long value)
{
    if (value < 0x7FFF)
        PUT_INT(value);
    else {
        long_number = value;
        PUT_BYTE(0xFF);
        PUT_BYTE(0xFF);
        PUT_BYTES(&long_number, 4);
    }
}

/* strings that follow each other are kept as one */
static void near pascal PUT_STRING(void)
{
    int far *length_at;
    int far *part_at;
    register int part;
    register int length;
    int c;

    if (write_room < 5)
        NEXT_WRITE_BLOCK();
    PUT_BYTE(TOKEN.kind);
    length_at = (int far *) write_pointer;
    PUT_TWO_BYTES(0);
    length = 0;
    part_at = (int far *) write_pointer;
    PUT_TWO_BYTES(0);
    part = 0;
    RECORDING_STREAM = 0;
    do {
        while ((c = READ_STREAM_CHAR()) != -1) {
            if (!write_room) {
                *part_at = part;
                PUT_BYTE(TOK_STREAM_NEXT_PART);
                part_at = (int far *) write_pointer;
                PUT_TWO_BYTES(0);
                part = 0;
            }
            length++;
            part++;
            PUT_BYTE(c);
        }
    } while (NEXT_TOKEN() == TOK_STRING);
    RECORDING_STREAM = 1;
    UNREAD_TOKEN();
    TOKEN.kind = TOK_STRING;
    *length_at = length;
    *part_at = part;
}

/* adds the current token to the stream that is being written */
void far pascal RECORD_TOKEN(void)
{
    if (TOKEN.line != written_line) {
        if (write_room < 7)
            NEXT_WRITE_BLOCK();
        PUT_BYTE(TOK_STREAM_ADD_LINE);
        PUT_INT(TOKEN.line - written_line);
        written_line = TOKEN.line;
    }
    if (TOKEN.file != written_file) {
        if (write_room < 7)
            NEXT_WRITE_BLOCK();
        PUT_BYTE(TOK_STREAM_NEW_FILE);
        PUT_INT(written_file = TOKEN.file);
    }
    if (TOKEN.kind < TOK_IDENT || TOKEN.kind > TOK_STRING) {
        PUT_BYTE(TOKEN.kind);
        return;
    }
    switch (TOKEN.kind) {
    case TOK_IDENT:
        if (write_room < 5)
            NEXT_WRITE_BLOCK();
        PUT_BYTE(TOKEN.kind);
        PUT_BYTES(&TOKEN.value.name, 4);
        break;
    case TOK_QUALIFIED_IDENT:
        if (write_room < 17)
            NEXT_WRITE_BLOCK();
        PUT_BYTE(TOKEN.kind);
        PUT_BYTES(&TOKEN.value.name, 4);
        PUT_BYTES(&TOKEN.value.w0[4], 4);
        PUT_BYTES(&TOKEN.value.w0[8], 4);
        PUT_BYTES(&TOKEN.value.w0[12], 2);
        PUT_BYTES(&TOKEN.value.w0[14], 2);
        break;
    case TOK_CHAR_CONST:
    case TOK_INT_CONST:
        if (write_room < 8)
            NEXT_WRITE_BLOCK();
        PUT_BYTE(TOKEN.kind);
        PUT_LONG(TOKEN.value.number);
        PUT_BYTES(&TOKEN.type, 1);
        break;
    case TOK_FLOAT_CONST:
        if (write_room < 12)
            NEXT_WRITE_BLOCK();
        PUT_BYTE(TOKEN.kind);
        PUT_BYTES(TOKEN.value.real, 10);
        PUT_BYTES(&TOKEN.type, 1);
        break;
    case TOK_STRING:
        PUT_STRING();
        break;
    }
}

/* begins to keep tokens, the current one first, behind what the stream already holds.
   Returns the place of that token plus 1, which REPLAY_TOKENS takes */
unsigned long far pascal START_RECORDING(int number)
{
    unsigned long start;

    writer = &streams[number];
    writer->being_written = 1;
    start = writer->length;
    written_length = start;
    written_line = 0;
    written_file = 0;
    write_block = writer->write_block;
    write_pointer = writer->write_pointer;
    write_end = writer->write_end;
    written_length = writer->length;
    write_room = write_end - (unsigned) write_pointer;
    RECORDING_STREAM++;
    if (writer->kept) {
        if (write_room < 20)
            NEXT_WRITE_BLOCK();
        PUT_BYTE(TOK_STREAM_DECLARATION);
        PUT_INT(DECLARATION_FILE);
        PUT_INT(DECLARATION_LINE);
        PUT_LONG(DECLARATION_POSITION);
    }
    NEXT_TOKEN = TAKE_NEXT_ONE;
    RECORD_TOKEN();
    return start + 1;
}

static int near pascal GET_BYTE(void)
{
    if ((unsigned) read_pointer == read_end) {
        read_block = read_block->next;
        read_pointer = read_block->data;
        read_end = (unsigned) read_block + reader->block_size;
    }
    return *read_pointer++;
}

static void near pascal GET_BYTES(char near *to, int count)
{
    do
        *to++ = GET_BYTE();
    while ((count = count - 1) != 0);
}

static int near pascal GET_INT(void)
{
    unsigned value;

    value = GET_BYTE();
    if (value < 0x80)
        return value;
    value = (value & 0x7F) << 8 | GET_BYTE();
    if (value < 0x7FFF)
        return value;
    GET_BYTES((char near *) &long_number, 4);
    return long_number;
}

/* a number that the writer has put in later */
static unsigned near pascal GET_WORD(void)
{
    unsigned low;

    low = GET_BYTE();
    return GET_BYTE() << 8 | low;
}

static unsigned long near pascal GET_LONG(void)
{
    unsigned value;

    value = GET_BYTE();
    if (value < 0x80)
        return value;
    value = (value & 0x7F) << 8 | GET_BYTE();
    if (value < 0x7FFF)
        return value;
    GET_BYTES((char near *) &long_number, 4);
    return long_number;
}

/* the next character of the string that was read last, or -1 */
int far pascal READ_KEPT_CHAR(void)
{
    if (!STRING_LEFT)
        return -1;
    if (!part_left) {
        GET_BYTE();                     /* TOK_STREAM_NEXT_PART */
        part_left = GET_WORD();
    }
    part_left--;
    STRING_LEFT--;
    return GET_BYTE();
}

/* reads the next token of the stream; at its end goes back to what was read before */
void far pascal READ_KEPT_TOKEN(void)
{
    register struct Stream near *stream;
    int kept;
    int previous;
    BLOCK first;
    BLOCK next;
    BLOCK block;

    while (STRING_LEFT)
        READ_KEPT_CHAR();
    for (;;) {
        TOKEN.kind = GET_BYTE();
        switch (TOKEN.kind) {
        case TOK_QUALIFIED_IDENT:
            GET_BYTES(&TOKEN.value.w0[0], 4);
            GET_BYTES(&TOKEN.value.w0[4], 4);
            GET_BYTES(&TOKEN.value.w0[8], 4);
            GET_BYTES(&TOKEN.value.w0[12], 2);
            GET_BYTES(&TOKEN.value.w0[14], 2);
            return;
        case TOK_IDENT:
            GET_BYTES((char near *) &TOKEN.value.name, 4);
            return;
        case TOK_CHAR_CONST:
        case TOK_INT_CONST:
            TOKEN.value.number = GET_LONG();
            GET_BYTES((char near *) &TOKEN.type, 1);
            return;
        case TOK_FLOAT_CONST:
            GET_BYTES(TOKEN.value.real, 10);
            GET_BYTES((char near *) &TOKEN.type, 1);
            return;
        case TOK_STRING:
            STRING_LEFT = GET_WORD();
            part_left = GET_WORD();
            return;
        case TOK_STREAM_ADD_LINE:
            TOKEN.line += GET_INT();
            MESSAGE_LINE = CURRENT_LINE = TOKEN.line;
            break;
        case TOK_STREAM_NEW_FILE:
            CURRENT_FILE = TOKEN.file = GET_INT();
            MESSAGE_FILE = NAME_OF_FILE(TOKEN.file);
            break;
        default:
            return;
        case TOK_STREAM_NEXT_BLOCK:
            read_end = (unsigned) read_pointer;
            break;
        case TOK_STREAM_END:
            stream = reader;
            kept = reader->kept;
            reader->being_read = 0;
            if (!kept) {
                /* only the first block stays */
                first = stream->first;
                stream->used = 0;
                stream->length = 0;
                stream->write_pointer = first->data;
                stream->write_end = (unsigned) first + stream->block_size;
                if ((next = first->next) != 0) {
                    stream->write_block = first;
                    do {
                        block = next;
                        next = next->next;
                        HEAP_FREE(block);
                    } while (next);
                    first->next = 0;
                }
            }
            if (!--READING_STREAM) {
                if (!RECORDING_STREAM)
                    NEXT_TOKEN = READ_TOKEN;
                if (kept)
                    TOKEN.kind = TOK_EOF;
                else
                    READ_TOKEN();
                return;
            }
            previous = stream->previous;
            if (saved_count && saved->number == stream->number) {
                *reader = *saved;
                saved->next_saved = free_saved;
                free_saved = saved;
                saved = reader->next_saved;
                saved_count--;
            }
            stream = reader = &streams[previous];
            read_block = stream->read_block;
            read_pointer = stream->read_pointer;
            read_end = stream->read_end;
            CURRENT_LINE = TOKEN.line = stream->line;
            TOKEN.file = stream->file;
            if (kept) {
                TOKEN.kind = TOK_EOF;
                return;
            }
            break;
        }
    }
}

/* ends the stream that is being written */
void far pascal STOP_RECORDING(void)
{
    if (NEXT_ONE.kind != TOK_NONE && !NEXT_ONE_IS_KEPT) {
        TOKEN = NEXT_ONE;
        RECORD_TOKEN();
    }
    PUT_BYTE(TOK_STREAM_END);
    if (writer->kept)
        *write_pointer = TOK_STREAM_NEXT_BLOCK;
    RECORDING_STREAM--;
    writer->write_block = write_block;
    writer->write_pointer = write_pointer;
    writer->write_end = write_end;
    writer->length = written_length;
    writer->being_written = 0;
}

/* reads the tokens from a place that START_RECORDING has returned. What was being read goes on afterwards */
void far pascal REPLAY_TOKENS(int number, unsigned long place)
{
    int previous;
    struct Stream far *copy;
    unsigned block_data;

    if (READING_STREAM) {
        reader->read_block = read_block;
        reader->read_pointer = read_pointer;
        reader->read_end = read_end;
        reader->line = TOKEN.line;
        reader->file = TOKEN.file;
        previous = reader->number;
    }
    if (READING_STREAM >= STREAMS_COUNT) {
        do {
            if (!CURRENT_EXPANSION->function)
                REPORT_ERROR(MSG_TEMPLATES_TOO_DEEP, (char far *) SPELL_STRUCT(CURRENT_EXPANSION->type));
            CURRENT_EXPANSION = CURRENT_EXPANSION->outer;
        } while (CURRENT_EXPANSION);
        REPORT_FATAL(MSG_OUT_OF_MEMORY);
    }
    READING_STREAM++;
    reader = &streams[number];
    if (reader->being_read) {
        if (free_saved) {
            copy = free_saved;
            free_saved = copy->next_saved;
        } else
            copy = HEAP_ALLOC(sizeof(struct Stream));
        *copy = *reader;
        copy->next_saved = saved;
        saved = copy;
        saved_count++;
    }
    reader->being_read = 1;
    reader->previous = previous;
    block_data = reader->block_size - 4;
    read_block = reader->first;
    place--;
    while (place > block_data) {
        place -= block_data;
        read_block = read_block->next;
    }
    read_pointer = read_block->data + (unsigned) place;
    read_end = (unsigned) read_block->data + block_data;
    TOKEN.line = 0;
    TOKEN.file = 0;
    NEXT_TOKEN = TAKE_NEXT_ONE;
    if (reader->kept) {
        while (GET_BYTE() == TOK_STREAM_NEXT_BLOCK)
            read_end = (unsigned) read_pointer;
        DECLARATION_FILE = GET_INT();
        DECLARATION_LINE = GET_INT();
        DECLARATION_POSITION = GET_LONG();
    }
    NEXT_ONE.kind = TOK_NONE;
    NEXT_TOKEN();
}

/* ends the stream that is being written and reads it from its start */
void far pascal READ_TOKENS_AGAIN(void)
{
    int number = writer->number;

    STOP_RECORDING();
    REPLAY_TOKENS(number, 1);
}

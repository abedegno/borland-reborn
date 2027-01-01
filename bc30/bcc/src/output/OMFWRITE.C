/* in BCC: 62 at 0000 */
/* in the IDE: 143 at 0000 */
/* opts in the IDE: -K -b- */
/* OMFWRITE.C: writes the object file. A record is put together in RECORD_BUFFER, and OBJ_WRITE_RECORD writes it with its type,
   length and checksum; what may be longer than the buffer goes to the file directly (BEGIN_RECORD, PUT_BYTE, END_RECORD). When
   the output is for TASM, the records for the debugger become ?debug lines there. OBJ_FINISH_OUTPUT writes all that is only known
   at the end: the names, segments, symbols, the data of every segment with its fixups, and the lines. */
#define OMFWRITE_C
#include "OUTPUT.H"
#include "OMF.H"
#include "RTL.H"
#include "OPTIONS.H"
#include "FILES.H"

static unsigned CHECKSUM;
char near *RECORD_END;                  /* where the next byte of the record goes */

/* by FIX_...: the first byte of an entry in FIXUPP, without the high bits of the offset */
static char FIXUP_CODES[] = {
    0xC4, 0xC4, 0, 0xC8, 0, 0xC4, 0x84, 0xCC, 0xCC, 0xC8, 0xC8, 0xC4, 0, 0, 0, 0, 0xC4
};
#define FIXUP_FAR_FUNCTION 0xD4         /* for overlays and Windows; probably the linker may then send it through an entry thunk */

static void near pascal BEGIN_RECORD(char type, unsigned length);
static void near pascal PUT_BYTE(byte value);
static void near pascal END_RECORD(void);

#define START_RECORD() RECORD_END = RECORD_BUFFER
#define ADD_BYTE(value) *RECORD_END = (byte) (value), RECORD_END++
#define ADD_WORD(value) *(unsigned near *) RECORD_END = (value), RECORD_END += 2

void far pascal OBJ_RESET_RECORD(void)
{
    START_RECORD();
}

void far pascal OBJ_PUT_BYTE(byte value)
{
    ADD_BYTE(value);
}

/* an index: one byte, or from 128 on two with the highest bit set */
void far pascal OBJ_PUT_INDEX(unsigned value)
{
    if (value > 127) {
        OBJ_PUT_BYTE(0x80 | value >> 8);
        value &= 0xFF;
    }
    OBJ_PUT_BYTE(value);
}

int far pascal OBJ_RECORD_LENGTH(void)
{
    return RECORD_END - RECORD_BUFFER;
}

void far pascal OBJ_PUT_NAME(char far *text)
{
    OBJ_PUT_BYTE(STRING_LENGTH(text));
    while (*text)
        OBJ_PUT_BYTE(*text++);
}

void far pascal OBJ_PUT_WORD(unsigned value)
{
    OBJ_PUT_BYTE(value);
    OBJ_PUT_BYTE(value >> 8);
}

/* writes the record in the buffer, if there is something in it */
void far pascal OBJ_WRITE_RECORD(char type)
{
    int length = RECORD_END - RECORD_BUFFER;
    char far *p;

    if (length > 0) {
        if (ASSEMBLY_OUTPUT) {
            WRITE_DEBUG_BYTES(length);
            return;
        }
        BEGIN_RECORD(type, length + 1);
        p = RECORD_BUFFER;
        while (RECORD_END > (char near *) p) {
            PUT_BYTE(*p);
            p++;
        }
        END_RECORD();
        START_RECORD();
    }
}

/* keeps an offset in the code for OBJ_FLUSH_QUEUED_WORDS */
void far pascal OBJ_QUEUE_WORD(unsigned word)
{
    register unsigned place;

    place = TABLE_EXTEND(&CODE_OFFSETS, 2);
    *(unsigned far *) MK_FP(CODE_OFFSETS.segment, place) = word;
}

/* writes them, 1024 in a record */
void far pascal OBJ_FLUSH_QUEUED_WORDS(void)
{
    register unsigned place;
    int count;

    if (CODE_OFFSETS.used) {
        START_RECORD();
        ADD_WORD(COM_CODE_OFFSETS);
        OBJ_PUT_INDEX(SEGMENT(SELECTED_SEGMENT, number));
        count = 0;
        for (place = 0; place < CODE_OFFSETS.used; place += 2) {
            if (count > 1023) {
                OBJ_WRITE_RECORD(OMF_COMENT);
                START_RECORD();
                ADD_WORD(COM_CODE_OFFSETS);
                OBJ_PUT_INDEX(SEGMENT(SELECTED_SEGMENT, number));
                count = 0;
            }
            ADD_WORD(*(unsigned far *) MK_FP(CODE_OFFSETS.segment, place));
            count++;
        }
        OBJ_WRITE_RECORD(OMF_COMENT);
        CODE_OFFSETS.free = 0;
        CODE_OFFSETS.used = 0;
    }
}

/* names the source file that the next lines are from: its number, and the first time its name and date */
void far pascal OBJ_WRITE_FILE_ENTRY(register unsigned record)
{
    int highest = 0;
    union { long value; byte bytes[4]; } time;
    char name[80];
    register struct SourceFile near *other;

    START_RECORD();
    ADD_WORD(COM_SOURCE_FILE);
    if (SOURCE_FILE(record, first_record))
        record = SOURCE_FILE(record, first_record);
    if (!SOURCE_FILE(record, debug_number)) {
        for (other = FIRST_SOURCE_FILE; (unsigned) other < SOURCE_FILES.used; other++)
            if (SOURCE_FILE(other, debug_number) > highest)
                highest = SOURCE_FILE(other, debug_number);
        SOURCE_FILE(record, debug_number) = highest + 1;
    }
    OBJ_PUT_INDEX(SOURCE_FILE(record, debug_number));
    if (!SOURCE_FILE(record, named)) {
        OBJ_PUT_NAME(SOURCE_FILE(record, name));
        STRING_COPY(name, SOURCE_FILE(record, name));
        time.value = FILE_TIME(name);
        ADD_BYTE(time.bytes[0]);
        ADD_BYTE(time.bytes[1]);
        ADD_BYTE(time.bytes[2]);
        ADD_BYTE(time.bytes[3]);
        SOURCE_FILE(record, named) = 1;
    }
    OBJ_WRITE_RECORD(OMF_COMENT);
}

/* the lines: segment after segment, and in each all files that have some there */
static void near pascal WRITE_LINE_NUMBERS(void)
{
    int count, left;
    unsigned group, found;
    register struct SourceFile near *file;
    register struct Line near *line;

    count = 0;
    LAST_FILE_NUMBER = 0;
    for (file = FIRST_SOURCE_FILE; (unsigned) file < SOURCE_FILES.used; file++) {
        if (SOURCE_FILE(file, line_count) || SOURCE_FILE(file, used)) {
            count = 1;
            break;
        }
        SOURCE_FILE(file, serial) = 0;
    }
    if (!count && SOURCE_FILES.used > 2)
        OBJ_WRITE_FILE_ENTRY(2);
    else
        for (;;) {
            unsigned segment = 0xFFFF;
            struct SourceFile near *record;

            file = 0;
            for (record = FIRST_SOURCE_FILE; (unsigned) record < SOURCE_FILES.used; record++)
                if ((SOURCE_FILE(record, line_count) || SOURCE_FILE(record, used)) && SOURCE_FILE(record, segment) < segment) {
                    file = record;
                    segment = SOURCE_FILE(record, segment);
                }
            if (!file)
                break;
            for (; (unsigned) file < SOURCE_FILES.used; file++) {
                if (!SOURCE_FILE(file, line_count) && SOURCE_FILE(file, used) == 0 || SOURCE_FILE(file, segment) != segment)
                    continue;
                left = SOURCE_FILE(file, line_count);
                SOURCE_FILE(file, line_count) = 0;
                SOURCE_FILE(file, used) = 0;
                OBJ_WRITE_FILE_ENTRY((unsigned) file);
                if (!left)
                    continue;
                count = 0;
                found = FIND_SEGMENT(SOURCE_FILE(file, segment));
                if (found && SEGMENT(found, group))
                    group = GROUP(SEGMENT(found, group), number);
                else
                    group = 0;
                START_RECORD();
                OBJ_PUT_INDEX(group);
                OBJ_PUT_INDEX(SOURCE_FILE(file, segment));
                line = SOURCE_FILE(file, first_line);
                while (--left >= 0) {
                    if (count >= 1000) {
                        OBJ_WRITE_RECORD(OMF_LINNUM);
                        START_RECORD();
                        OBJ_PUT_INDEX(group);
                        OBJ_PUT_INDEX(SOURCE_FILE(file, segment));
                        count = 0;
                    }
                    ADD_WORD(LINE(line, line));
                    ADD_WORD(LINE(line, offset));
                    line++;
                    count++;
                }
                OBJ_WRITE_RECORD(OMF_LINNUM);
            }
        }
}

/* the beginning of the file */
void far pascal OBJ_WRITE_MODULE_HEADER(char far *name)
{
    START_RECORD();
    OBJ_PUT_NAME(name);
    OBJ_WRITE_RECORD(OMF_THEADR);
    START_RECORD();
    ADD_WORD(COM_TRANSLATOR);
    OBJ_PUT_NAME("TC86 Borland Turbo C++ 3.00");
    OBJ_WRITE_RECORD(OMF_COMENT);
    START_RECORD();
    ADD_WORD(COM_DEBUG_VERSION);
    ADD_WORD(3);
    OBJ_WRITE_RECORD(OMF_COMENT);
    if (OPTION_OVERLAY_CODE) {
        START_RECORD();
        ADD_WORD(COM_OVERLAY);
        ADD_BYTE(1);
        ADD_WORD('TD');
        OBJ_WRITE_RECORD(OMF_COMENT);
    }
}

/* name and time of a file that was read, for MAKE */
void far pascal OBJ_WRITE_DEPENDENCY(char far *name)
{
    unsigned length;
    char far *p;
    union { long value; byte bytes[4]; } time;

#ifdef IDE
    time.value = FILE_TIME(name);
    ADD_PROJECT_DEPENDENCY(name, time.value);
#endif
    if (OPTION_NO_AUTODEPEND != 0)
        return;
    length = STRING_LENGTH(name);
    BEGIN_RECORD(OMF_COMENT, length + 8);
    PUT_BYTE(0);
    PUT_BYTE(COM_DEPENDENCY >> 8);
#ifndef IDE
    time.value = FILE_TIME(name);
#endif
    PUT_BYTE(time.bytes[0]);
    PUT_BYTE(time.bytes[1]);
    PUT_BYTE(time.bytes[2]);
    PUT_BYTE(time.bytes[3]);
    PUT_BYTE(length);
    p = name;
    while (*p) {
        PUT_BYTE(*p);
        p++;
    }
    END_RECORD();
}

static void near pascal WRITE_SEGMENT_DATA(unsigned segment);

/* everything after the code. The strings of the program come last in the data. LNAMES has an empty name, then name and class of
   each segment, then the groups; so the names of a segment are 2n and 2n+1. */
void far pascal OBJ_FINISH_OUTPUT(void)
{
    long total;
    int name;
    unsigned count, place, strings;
    register unsigned segment;
    register unsigned group;

    OBJ_SELECT_SEGMENT(DATA_SEGMENT);
    OBJ_DEFINE_SYMBOL(GET_STRING_SYMBOL());
    strings = SEGMENT(SELECTED_SEGMENT, size);
    place = 0;
    count = 0;
    while (count < STRING_POOL.used) {
        OBJ_PUT_DATA_BYTE(*(byte far *) MK_FP(STRING_POOL.segment, place));
        place++;
        count++;
    }
    {
        unsigned long done;

        START_RECORD();
        ADD_WORD(COM_OPTIMIZED);
        done = OPTIMIZATIONS_DONE;
        ADD_WORD(done);
        ADD_WORD(done >> 16);
        OBJ_WRITE_RECORD(OMF_COMENT);
    }
    if (!(char) OPTION_NO_AUTODEPEND) {
        START_RECORD();
        ADD_WORD(COM_DEPENDENCY);
        OBJ_WRITE_RECORD(OMF_COMENT);
    }
    START_RECORD();
    ADD_WORD(COM_COMPILER);
    ADD_BYTE(CPP_OPTION ? 5 : 1);
    ADD_BYTE(MEMORY_MODEL | OPTION_UNDERSCORES << 3);
    OBJ_WRITE_RECORD(OMF_COMENT);
    START_RECORD();
    ADD_BYTE(0);
    for (segment = FIRST_SEGMENT; segment; segment = SEGMENT(segment, next)) {
        if (SEGMENT(segment, parent))
            continue;
        OBJ_PUT_NAME(SEGMENT(segment, name));
        OBJ_PUT_NAME(SEGMENT(segment, class_name));
    }
    for (group = FIRST_GROUP; group; group = GROUP(group, next))
        OBJ_PUT_NAME(GROUP(group, name));
    OBJ_WRITE_RECORD(OMF_LNAMES);
    name = 2;
    for (segment = FIRST_SEGMENT; segment; segment = SEGMENT(segment, next)) {
        if (SEGMENT(segment, parent))
            continue;
        START_RECORD();
        if (SEGMENT(segment, alignment) == 16)
            SEGMENT(segment, alignment) = 3;
        ADD_BYTE((SEGMENT(segment, alignment) << 5) + (SEGMENT(segment, size) == 0x10000L ? 2 : 0) + 8);
        ADD_WORD(SEGMENT(segment, size));
#ifdef IDE
        {
            int number = name / 2 - 1;
            unsigned class_segment = FP_SEG(SEGMENT(segment, class_name));

            SET_PROJECT_SEGMENT(&class_segment, (unsigned) SEGMENT(segment, class_name), number, SEGMENT(segment, size),
                SEGMENT(segment, last_line));
        }
#endif
        OBJ_PUT_INDEX(name);
        OBJ_PUT_INDEX(name + 1);
        ADD_BYTE(1);
        OBJ_WRITE_RECORD(OMF_SEGDEF);
        name += 2;
    }
    for (segment = FIRST_SEGMENT; segment; segment = SEGMENT(segment, next)) {
        if (!SEGMENT(segment, parent))
            continue;
        START_RECORD();
        OBJ_PUT_NAME(SEGMENT(segment, name));
        ADD_BYTE(0);
        OBJ_PUT_INDEX(SEGMENT(segment, parent) & ~SEGMENT_COMMON);
        if (SEGMENT(segment, size) <= 128)
            ADD_BYTE(SEGMENT(segment, size));
        else {
            ADD_BYTE(COMDEF_WORD);
            ADD_WORD(SEGMENT(segment, size));
        }
        OBJ_WRITE_RECORD(OMF_COMDEF);
    }
    for (group = FIRST_GROUP; group; group = GROUP(group, next), name++) {
        START_RECORD();
        OBJ_PUT_INDEX(name);
        total = 0;
        for (segment = FIRST_SEGMENT; segment; segment = SEGMENT(segment, next))
            if (SEGMENT(segment, group) == group) {
                total += SEGMENT(segment, size);
                ADD_BYTE(0xFF);
                OBJ_PUT_INDEX(SEGMENT(segment, number));
            }
        if (total > 0x10000L) {
            char text[64];

            STRING_COPY(text, GROUP(group, name));
            REPORT_FATAL(MSG_GROUP_OVERFLOWED, (char far *) text);
        }
        OBJ_WRITE_RECORD(OMF_GRPDEF);
    }
    WRITE_OBJ_SYMBOLS(strings);
    for (segment = FIRST_SEGMENT; segment; segment = SEGMENT(segment, next))
        WRITE_SEGMENT_DATA(segment);
    WRITE_LINE_NUMBERS();
    START_RECORD();
    ADD_BYTE(0);
    OBJ_WRITE_RECORD(OMF_MODEND);
}

/* what is done at the end of a function: nothing in an object file */
void far pascal OBJ_END_PROC(void)
{
}

static void near pascal ADD_FIXUP_ENTRY(unsigned segment, unsigned block, unsigned relocation);

/* the data of a segment: one LEDATA for each block, and behind it the FIXUPP, which is made first, since it changes the data */
static void near pascal WRITE_SEGMENT_DATA(register unsigned segment)
{
    unsigned block, left, length, start, place, total;
    register unsigned relocation;

    total = 0;
    for (block = SEGMENT(segment, first_block); block; block = DATA_BLOCK(block, next)) {
        length = left = DATA_BLOCK(block, length);
        START_RECORD();
        for (relocation = DATA_BLOCK(block, relocations); relocation; relocation = RELOCATION(relocation, next))
            ADD_FIXUP_ENTRY(segment, block, relocation);
        if (SEGMENT(segment, number) > 127) {
            BEGIN_RECORD(OMF_LEDATA, left + 5);
            PUT_BYTE(SEGMENT(segment, number) >> 8 | 0x80);
        } else
            BEGIN_RECORD(OMF_LEDATA, left + 4);
        PUT_BYTE(SEGMENT(segment, number));
        start = DATA_BLOCK(block, start);
        PUT_BYTE(start & 0xFF);
        PUT_BYTE(start >> 8);
        place = start - SEGMENT(segment, data_start);
        while (left > 0) {
            left--;
            PUT_BYTE(*(byte far *) MK_FP(*SEGMENT(segment, data), place));
            place++;
        }
        END_RECORD();
        OBJ_WRITE_RECORD(OMF_FIXUPP);
        total += length;                /* match: nobody reads it */
    }
}

/* adds to the word at an offset in a block: the part of an address that is known already */
static void near pascal ADD_TO_DATA(register unsigned segment, register unsigned block, unsigned offset, unsigned number)
{
    unsigned place;

    offset += DATA_BLOCK(block, start);
    place = offset - SEGMENT(segment, data_start);
    *(unsigned far *) MK_FP(*SEGMENT(segment, data), place) += number;
}

/* the frame and target of something in a segment that is known here */
#define ADD_TARGET(segment) \
    if (SEGMENT(segment, group)) { \
        ADD_BYTE(FIXDAT_GROUP_SEGMENT); \
        OBJ_PUT_INDEX(GROUP(SEGMENT(segment, group), number)); \
    } else \
        ADD_BYTE(FIXDAT_SEGMENT)

/* one entry of a FIXUPP. A near call inside the segment needs none: it is finished here. */
static void near pascal ADD_FIXUP_ENTRY(register unsigned segment, unsigned block, unsigned relocation)
{
    SYMBOL symbol = RELOCATION_SYMBOL(relocation);
    unsigned kind;
    int code;
    unsigned offset, distance;
    unsigned target;

    offset = RELOCATION(relocation, offset);
    kind = RELOCATION(relocation, kind);
    if (kind == FIX_RELATIVE) {
        if (SYMBOL_CLASS(symbol) != SC_EXTERN) {
            distance = SYMBOL_OFFSET(symbol);
            if (SYMBOL_SEGMENT(symbol) == SEGMENT(segment, number))
                distance -= DATA_BLOCK(block, start) + offset + 2;
            ADD_TO_DATA(segment, block, offset, distance);
            if (SYMBOL_SEGMENT(symbol) == SEGMENT(segment, number))
                return;
        }
    } else if (kind == FIX_OFFSET || kind == FIX_FAR_POINTER) {
        if (SYMBOL_CLASS(symbol) != SC_EXTERN)
            ADD_TO_DATA(segment, block, offset, SYMBOL_OFFSET(symbol));
    } else if (kind == FIX_HERE) {
        ADD_TO_DATA(segment, block, offset, DATA_BLOCK(block, start) + offset);
    } else if (kind == FIX_NUMBER && symbol) {
        ADD_TO_DATA(segment, block, offset, (unsigned) symbol);
        symbol = 0;
    }
    code = FIXUP_CODES[kind];
    if ((OPTION_OVERLAY_CODE || WINDOWS_MODE) && kind == FIX_OFFSET && ELEMENT_KIND(symbol) == TK_FUNCTION &&
        TYPE_ATTRIBUTES(SYMBOL_TYPE(symbol)) & FF_FAR)
        code = FIXUP_FAR_FUNCTION;
    ADD_BYTE(code | offset >> 8);
    ADD_BYTE(offset & 0xFF);
    if (kind == FIX_BLOCK) {
        ADD_TO_DATA(segment, block, offset, *(unsigned far *) symbol);
        ADD_TARGET(segment);
        ADD_BYTE(SEGMENT(segment, number));
        return;
    } else if (kind == FIX_NUMBER || kind == FIX_HERE) {
        ADD_TARGET(segment);
        OBJ_PUT_INDEX(SEGMENT(segment, number));
        return;
    } else if (RELOCATION(relocation, kind) == FIX_DATA_SEGMENT) {
        target = FIND_SEGMENT(DATA_SEGMENT);
        ADD_TARGET(target);
        OBJ_PUT_INDEX(SEGMENT(target, number));
        return;
    } else if (RELOCATION(relocation, kind) == FIX_EMULATOR) {
        ADD_BYTE(FIXDAT_HERE_EXTERN);
        OBJ_PUT_INDEX(SYMBOL_OFFSET(symbol));
        return;
    }
    switch (SYMBOL_CLASS(symbol)) {
    case SC_EXTERN:
        target = FIND_SEGMENT(SYMBOL_SEGMENT(symbol));
        if (SYMBOL_SEGMENT(symbol) == SEGMENT_NONE || !SEGMENT(target, group))
            ADD_BYTE(FIXDAT_EXTERN);
        else {
            ADD_BYTE(FIXDAT_GROUP_EXTERN);
            OBJ_PUT_INDEX(GROUP(SEGMENT(target, group), number));
        }
        OBJ_PUT_INDEX(SYMBOL_OFFSET(symbol));
        break;
    case SC_GLOBAL:
    case SC_STATIC:
    case SC_BLOCK_STATIC:
        target = FIND_SEGMENT(SYMBOL_SEGMENT(symbol));
        ADD_TARGET(target);
        OBJ_PUT_INDEX(SEGMENT(target, number));
        break;
    }
}

/* a record that goes to the file at once; the length counts the checksum */
static void near pascal BEGIN_RECORD(char type, unsigned length)
{
    CHECKSUM = 0;
    PUT_BYTE(type);
    PUT_BYTE(length & 0xFF);
    PUT_BYTE(length >> 8);
}

static void near pascal PUT_BYTE(byte value)
{
    CHECKSUM += value;
    OUTPUT_CHAR(value);
}

static void near pascal END_RECORD(void)
{
    register unsigned last = -CHECKSUM & 0xFF;

    PUT_BYTE(last);
}

char near *far pascal OBJ_RECORD_BUFFER(void)
{
    return RECORD_BUFFER;
}

/* in BCC: 62 at 0E5D */
/* in the IDE: 143 at 0F09 */
/* opts in the IDE: -K -b- */
/* OBJSEGS.C: the segments and groups of the program that is compiled, and the data of each until OBJ_FINISH_OUTPUT writes it. One
   segment is selected, and data goes to it. The bytes of a segment lie in one piece of memory that grows by 1 KB; its blocks say
   which of them make a record. A segment without blocks only has a size. While the code of a function is being made the bytes go
   to OBJ_PUT_CODE_BYTE instead. */
#include "OUTPUT.H"
#include "OMF.H"

/* the number of a segment, new or known already; with no group, 'group_name' is 0 */
int far pascal DEFINE_SEGMENT(int alignment, char far *name, char far *group_name, char far *class_name)
{
    register unsigned segment, group;

    if (group_name) {
        group = FIRST_GROUP;
        while (group) {
            if (STRING_COMPARE(GROUP(group, name), group_name) == 0)
                break;
            group = GROUP(group, next);
        }
        if (!group) {
            group = TABLE_EXTEND(&SEGMENTS, sizeof(struct Group));
            GROUP_COUNT++;
            GROUP(group, number) = GROUP_COUNT;
            GROUP(group, name) = group_name;
            GROUP(group, next) = 0;
            if (FIRST_GROUP == 0)
                FIRST_GROUP = group;
            else
                GROUP(LAST_GROUP, next) = group;
            LAST_GROUP = group;
        }
    } else
        group = 0;
    segment = FIRST_SEGMENT;
    while (segment) {
        if (STRING_COMPARE(SEGMENT(segment, name), name) == 0 && SEGMENT(segment, group) == group) {
            if (SEGMENT(segment, class_name) == class_name)
                return SEGMENT(segment, number);
            if (SEGMENT(segment, class_name) && class_name && STRING_COMPARE(SEGMENT(segment, class_name), class_name) == 0)
                return SEGMENT(segment, number);
        }
        segment = SEGMENT(segment, next);
    }
    segment = TABLE_EXTEND(&SEGMENTS, sizeof(struct Segment));
    RTL_MEMSET(MK_FP(SEGMENTS.segment, segment), 0, sizeof(struct Segment));
    SEGMENT(segment, name) = name;
    SEGMENT(segment, class_name) = class_name;
    SEGMENT_COUNT++;
    SEGMENT(segment, number) = SEGMENT_COUNT;
    SEGMENT(segment, group) = group;
    SEGMENT(segment, alignment) = alignment;
    SEGMENT(segment, parent) = 0;
    if (FIRST_SEGMENT)
        SEGMENT(LAST_SEGMENT, next) = segment;
    else
        FIRST_SEGMENT = segment;
    LAST_SEGMENT = segment;
    return SEGMENT_COUNT;
}

#ifdef IDE
/* keeps the number of the source's last line in the record of the code segment, for the IDE's count of lines */
void far pascal SET_CODE_SEGMENT_LAST_LINE(unsigned line)
{
    SEGMENT(FIND_SEGMENT(1), last_line) = line;
}
#endif

/* a segment that several files can have: it gets its number from outside and does not count */
int far pascal DEFINE_COMMON_SEGMENT(register int number, int parent, int alignment, char far *name)
{
    int count;

    count = SEGMENT_COUNT;
    DEFINE_SEGMENT(alignment, name, 0, 0);
    SEGMENT_COUNT = count;
    SEGMENT(LAST_SEGMENT, number) = number;
    SEGMENT(LAST_SEGMENT, parent) = parent;
    return number;
}

/* data goes to this segment from now on, with 0 to the same as before; the number of the one before */
int far pascal OBJ_SELECT_SEGMENT(register int number)
{
    int old = SELECTED_SEGMENT_NUMBER;

    if (!number)
        return old;
    SELECTED_SEGMENT_COPY = SELECTED_SEGMENT = FIND_SEGMENT(number);
    SELECTED_SEGMENT_NUMBER = number;
    return old;
}

unsigned long far pascal CURRENT_SEGMENT_SIZE(void)
{
    return SEGMENT(SELECTED_SEGMENT, size);
}

/* the record of a segment, 0 when there is none */
unsigned far pascal FIND_SEGMENT(int number)
{
    register unsigned segment;

    segment = FIRST_SEGMENT;
    while (segment) {
        if (SEGMENT(segment, number) == number)
            return segment;
        segment = SEGMENT(segment, next);
    }
    return 0;
}

unsigned far pascal ADD_DATA_BLOCK(register unsigned segment)
{
    unsigned block;

    block = TABLE_EXTEND(&DATA_BLOCKS, sizeof(struct DataBlock));
    RTL_MEMSET(MK_FP(DATA_BLOCKS.segment, block), 0, sizeof(struct DataBlock));
    DATA_BLOCK(block, start) = SEGMENT(segment, size);
    DATA_BLOCK(block, next) = 0;
    if (SEGMENT(segment, first_block))
        DATA_BLOCK(SEGMENT(segment, last_block), next) = block;
    else
        SEGMENT(segment, first_block) = block;
    SEGMENT(segment, last_block) = block;
    return block;
}

/* a line of a source file begins here. The lines of a file stand together in the table; when another one has lines behind them,
   the file gets a new record. The offset is counted from the start of the fragment, which may still move. */
void far pascal OBJ_ADD_LINE_NUMBER(unsigned serial, unsigned number)
{
    register struct SourceFile near *file, near *other;
    register struct Line near *entry;
    struct Line near *last;
    unsigned offset;

    file = (struct SourceFile near *) FIND_SOURCE_FILE(serial);
    if (!file)
        return;
    for (other = file + 1; (unsigned) other < SOURCE_FILES.used; other++)
        if (SOURCE_FILE(other, line_count) != 0) {
            other = (struct SourceFile near *) TABLE_EXTEND(&SOURCE_FILES, sizeof(struct SourceFile));
            SOURCE_FILE(other, name) = SOURCE_FILE(file, name);
            SOURCE_FILE(other, segment) = CODE_SEGMENT;
            SOURCE_FILE(other, first_record) = SOURCE_FILE(file, first_record);
            SOURCE_FILE(other, line_count) = 0;
            SOURCE_FILE(other, named) = 0;
            SOURCE_FILE(other, used) = 0;
            SOURCE_FILE(other, serial) = SOURCE_FILE(file, serial);
            SOURCE_FILE(other, debug_number) = SOURCE_FILE(file, debug_number);
            file = other;
            break;
        }
    offset = SEGMENT(SELECTED_SEGMENT, size);
    last = (struct Line near *) LINE_NUMBERS.used;
    if (SOURCE_FILE(file, line_count) == 0)
        SOURCE_FILE(file, first_line) = (struct Line near *) LINE_NUMBERS.used;
    else if (SOURCE_FILE(file, first_line) < last) {
        last--;
        if (LINE(last, line) == number)
            return;
        if (LINE(last, line) > number)
            for (entry = SOURCE_FILE(file, first_line); entry <= last; entry++) {
                if (LINE(entry, line) == number || LINE(entry, offset) == offset)
                    return;
            }
    }
    entry = (struct Line near *) TABLE_EXTEND(&LINE_NUMBERS, sizeof(struct Line));
    SOURCE_FILE(file, line_count)++;
    LINE(entry, line) = number;
    LINE(entry, offset) = offset;
    if (SOURCE_FILE(file, debug_number) == 0)
        NUMBER_SOURCE_FILE(file);
    if (FRAGMENT(CURRENT_CODE_FRAGMENT, line_count) == 0)
        FRAGMENT(CURRENT_CODE_FRAGMENT, lines) = (unsigned) entry;
    FRAGMENT(CURRENT_CODE_FRAGMENT, line_count)++;
    LINE(entry, offset) -= FRAGMENT(CURRENT_CODE_FRAGMENT, start);
}

/* a fixup for the bytes that come next. They must not be divided between two blocks. */
void far pascal ADD_RELOCATION(enum FixupKind kind, SYMBOL symbol)
{
    register unsigned block, record;
    unsigned segment;

    segment = SELECTED_SEGMENT;
    if (SEGMENT(segment, first_block) == 0)
        block = ADD_DATA_BLOCK(segment);
    else
        block = SEGMENT(segment, last_block);
    if (kind == FIX_FAR_POINTER) {
        if (DATA_BLOCK(block, length) > 0x3FC)
            block = ADD_DATA_BLOCK(segment);
    } else if (kind == FIX_EMULATOR || kind == FIX_OFFSET) {
        if (DATA_BLOCK(block, length) > 0x3F8)
            block = ADD_DATA_BLOCK(segment);
    } else if (DATA_BLOCK(block, length) > 0x3FE)
        block = ADD_DATA_BLOCK(segment);
    record = TABLE_EXTEND(&RELOCATIONS, sizeof(struct Relocation));
    TABLE_EXTEND(&RELOCATION_SYMBOLS, sizeof(struct Relocation));
    RELOCATION(record, kind) = kind;
    RELOCATION(record, offset) = DATA_BLOCK(block, length);
    RELOCATION_SYMBOL(record) = symbol;
    RELOCATION(record, next) = DATA_BLOCK(block, relocations);
    DATA_BLOCK(block, relocations) = record;
}

/* zeros; in a segment without data only room for them */
void far pascal OBJ_RESERVE_BYTES(register unsigned count)
{
    unsigned segment = SELECTED_SEGMENT;
    long size;

    if (SEGMENT(segment, first_block) == 0) {
        size = SEGMENT(segment, size) + count;
        if (size > 0x10000L)
            REPORT_FATAL(MSG_TOO_MUCH_GLOBAL_DATA, SEGMENT(segment, name));
        SEGMENT(segment, size) = size;
    } else
        while (count) {
            count--;
            OBJ_PUT_DATA_BYTE(0);
        }
}

/* makes the size even for an alignment of 2 or more */
void far pascal OBJ_ALIGN_SEGMENT(int alignment)
{
    register unsigned segment;

    if (alignment < 2)
        return;
    segment = SELECTED_SEGMENT;
    if (CODE_OUTPUT_FLAGS & CODEF_IN_CODE) {
        if (SEGMENT(segment, size) & 1)
            OBJ_PUT_CODE_BYTE(0);
    } else if (SEGMENT(segment, first_block) == 0) {
        SEGMENT(segment, size) += 1;
        SEGMENT(segment, size) &= ~1L;
    } else if (SEGMENT(segment, size) & 1)
        OBJ_PUT_DATA_BYTE(0);
}

void far pascal OBJ_PUT_DATA_BYTE(char value)
{
    unsigned place, offset;
    unsigned size;
    unsigned segment;
    register unsigned block;

    segment = SELECTED_SEGMENT;
    if (CODE_OUTPUT_FLAGS & CODEF_IN_CODE) {
        OBJ_PUT_CODE_BYTE(value);
        return;
    }
    block = SEGMENT(segment, last_block);
    if (!block || DATA_BLOCK(block, length) >= 0x400)
        block = ADD_DATA_BLOCK(segment);
    if (SEGMENT(segment, data) == 0) {
        SEGMENT(segment, data) = NEWHANDLE(0x400);
        SEGMENT(segment, data_start) = DATA_BLOCK(block, start) + DATA_BLOCK(block, length);
    }
    offset = DATA_BLOCK(block, start) + DATA_BLOCK(block, length);
    place = offset - SEGMENT(segment, data_start);
    if ((place & 0x3FF) == 0) {
        size = place + 0x400;
        if (size == 0)
            size = 0xFFFF;
        SETBLOCKSIZE(SEGMENT(segment, data), size);
    }
    *(byte far *) MK_FP(*SEGMENT(segment, data), place) = value;
    DATA_BLOCK(block, length)++;
    if (SEGMENT(segment, size) >= 0x10000L)
        REPORT_FATAL(MSG_TOO_MUCH_GLOBAL_DATA, SEGMENT(segment, name));
    SEGMENT(segment, size)++;
}

/* a symbol is here */
void far pascal OBJ_DEFINE_SYMBOL(SYMBOL symbol)
{
    register unsigned segment;

    segment = SELECTED_SEGMENT;
    SET_SYMBOL_SEGMENT(symbol, SEGMENT(segment, number));
    SET_SYMBOL_OFFSET(symbol, SEGMENT(segment, size));
}

/* the address of a block of the function, as a word in the code */
void far pascal OBJ_JUMP_TO_BLOCK(register unsigned block)
{
    ADD_JUMP(JUMP_ADDRESS, block, BLOCK(block, flags) & BLOCKF_JUMP_FIXED);
    START_NEXT_FRAGMENT();
}

void far pascal OBJ_PUT_NEAR_ADDRESS(SYMBOL symbol, int offset, int segment_only)
{
    if (segment_only)
        ADD_RELOCATION(FIX_SEGMENT, symbol);
    else
        ADD_RELOCATION(FIX_OFFSET, symbol);
    OBJ_PUT_DATA_BYTE(offset);
    OBJ_PUT_DATA_BYTE((unsigned) offset >> 8);
}

void far pascal OBJ_PUT_FAR_ADDRESS(SYMBOL symbol, int offset)
{
    ADD_RELOCATION(FIX_FAR_POINTER, symbol);
    OBJ_PUT_DATA_BYTE(offset);
    OBJ_PUT_DATA_BYTE((unsigned) offset >> 8);
    OBJ_PUT_DATA_BYTE(0);
    OBJ_PUT_DATA_BYTE(0);
}

int far pascal ANY_SEGMENT_HAS_DATA(void)
{
    register unsigned segment;

    segment = FIRST_SEGMENT;
    while (segment) {
        if (SEGMENT(segment, size))
            return 1;
        segment = SEGMENT(segment, next);
    }
    return 0;
}

/* registers that the function may change */
void far pascal MARK_USED_REGISTERS(unsigned registers)
{
    USED_REGISTERS |= registers;
}

/* what the object file calls a segment and its group */
void far pascal SEGMENT_AND_GROUP_NUMBER(int number, unsigned far *group, unsigned far *segment_number)
{
    register unsigned segment;

    segment = FIND_SEGMENT(number);
    *group = SEGMENT(segment, group) ? GROUP(SEGMENT(segment, group), number) : 0;
    *segment_number = SEGMENT(segment, number);
}

unsigned long far pascal SELECTED_SEGMENT_SIZE(void)
{
    return SEGMENT(SELECTED_SEGMENT, size);
}

int far pascal FLOATING_POINT_USED(void)
{
    return CODE_OUTPUT_FLAGS & CODEF_FLOAT_USED ? 1 : 0;
}

unsigned long far pascal SEGMENT_SIZE(int number)
{
    return SEGMENT(FIND_SEGMENT(number), size);
}

/* ends a block with a jump of this kind that stays as it is */
void far pascal FIX_BLOCK_JUMP(register unsigned block, int jump)
{
    BLOCK(block, jump) = jump;
    BLOCK(block, flags) |= BLOCKF_JUMP_FIXED;
}

char far *far pascal NAME_OF_FILE(int serial)
{
    return SOURCE_FILE(FIND_SOURCE_FILE(serial), name);
}

/* calls a function for each record of a table of source files, as they are in a precompiled header (probably) */
void far pascal FOR_EACH_SOURCE_FILE(void (far pascal *function)(char far *record), char far *records, unsigned end)
{
    (unsigned) records += 2;
    while ((unsigned) records < end) {
        function(records);
        (unsigned) records += sizeof(struct SourceFile);
    }
}

/* the source files of a precompiled header: the main file is another one now */
void far pascal RENAME_SOURCE_FILES(void (far pascal *function)(void far *record), char far *old_name, char far *new_name)
{
    register struct SourceFile near *file = FIRST_SOURCE_FILE;

    SOURCE_FILE(file, name) = new_name;
    for (file++; (unsigned) file < SOURCE_FILES.used; file++) {
        if (SOURCE_FILE(file, serial) > LAST_FILE_NUMBER)
            LAST_FILE_NUMBER = SOURCE_FILE(file, serial);
        function(MK_FP(SOURCE_FILES.segment, file));
        if (SOURCE_FILE(file, name) == old_name)
            SOURCE_FILE(file, name) = new_name;
    }
}

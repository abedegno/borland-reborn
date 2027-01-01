/* in BCC: 63 at 15A5 */
/* in the IDE: 144 at 163E */
/* opts in the IDE: -K -b- -d */
/* opts: -d */
/* ASMDATA.C: the output as text for TASM: segments, data and labels. Segments and their sizes are kept as for an object file (see
   OBJSEGS.C); the first block of a segment only tells here that it has data. */
#include "OUTPUT.H"
#include "OPTIONS.H"
#include "KIND.H"
#include "SYMCLASS.H"

static void near pascal END_SEGMENT(void);

int TEXT_SEGMENT = -1;
/* long and long double have a smaller type than they need; with COMM that is too little room (only read in the code) */
char far *ASM_TYPE_NAMES[] = {
    "byte", "byte",                     /* char */
    "word", "word", "word", "word",     /* short, int */
    "word", "word",                     /* long */
    "dword", "qword", "qword",          /* float, double, long double */
    "word",                             /* void */
    "word", "word", "dword", "dword",   /* pointers */
    0,                                  /* arrays: their elements count */
    "far",                              /* functions */
    "word", "word", "word"
};

/* data goes to this segment from now on, with 0 to none; the number of the one before for 0, of this one otherwise */
int far pascal ASM_SELECT_SEGMENT(int number)
{
    int old, parent;
    register unsigned segment;

    if (!(CODEGEN_FLAGS & CGF_HEADER_WRITTEN))
        EMIT_ASM_HEADER();
    if (SELECTED_SEGMENT_NUMBER == number)
        return number;
    TEXT_SEGMENT = -1;
    END_SEGMENT();
    old = SELECTED_SEGMENT_NUMBER;
    if (number == 0) {
        SELECTED_SEGMENT_NUMBER = 0;
        return old;
    }
    number = OBJ_SELECT_SEGMENT(number);
    segment = SELECTED_SEGMENT;
    parent = SEGMENT(SELECTED_SEGMENT, parent) & 0x7FFF;
    if (parent)
        segment = FIND_SEGMENT(parent);
    PUT_CODE_STRING(SEGMENT(segment, name));
    PUT_CODE_STRING("\tsegment ");
    if (SEGMENT(segment, alignment) == 16)
        PUT_CODE_STRING("para");
    else if (SEGMENT(segment, alignment) > 1)
        PUT_CODE_STRING("word");
    else
        PUT_CODE_STRING("byte");
    PUT_CODE_STRING(" public ");
    if (*SEGMENT(segment, class_name)) {
        PUT_CODE_CHAR('\'');
        PUT_CODE_STRING(SEGMENT(segment, class_name));
        PUT_CODE_CHAR('\'');
    }
    PUT_CODE_STRING("\r\n");
    TEXT_SEGMENT = SEGMENT(segment, number);
    if (parent) {
        PUT_CODE_STRING(SEGMENT(SELECTED_SEGMENT, name));
        PUT_CODE_STRING("\tsegment\tvirtual\r\n");
    }
    return number;
}

void far pascal ASM_RESERVE_BYTES(unsigned count)
{
    register unsigned segment = SELECTED_SEGMENT;
    long size;

    size = SEGMENT(SELECTED_SEGMENT, size) + count;
    if (size > 0x10000L)
        REPORT_FATAL(MSG_TOO_MUCH_GLOBAL_DATA, SEGMENT(segment, name));
    SEGMENT(segment, size) = size;
    PUT_CODE_STRING("\tdb\t");
    EMIT_DECIMAL(count);
    PUT_CODE_STRING(SEGMENT(segment, first_block) ? " dup (0)\r\n" : " dup (?)\r\n");
}

void far pascal ASM_ALIGN_SEGMENT(int alignment)
{
    if (alignment >= 2 && (SEGMENT(SELECTED_SEGMENT, size) & 1))
        ASM_RESERVE_BYTES(1);
}

void far pascal ASM_PUT_DATA_BYTE(char value)
{
    register unsigned segment = SELECTED_SEGMENT;

    if (SEGMENT(SELECTED_SEGMENT, size) >= 0x10000L)
        REPORT_FATAL(MSG_TOO_MUCH_GLOBAL_DATA, SEGMENT(segment, name));
    SEGMENT(segment, size)++;
    SEGMENT(segment, first_block) = 1;
    PUT_CODE_STRING("\tdb\t");
    EMIT_SIGNED_DECIMAL((byte) value);
    PUT_CODE_STRING("\r\n");
}

/* the symbol begins here */
void far pascal ASM_DEFINE_SYMBOL(SYMBOL symbol)
{
    register unsigned segment;

    OBJ_DEFINE_SYMBOL(symbol);
    if (SYMBOL_CLASS(symbol) == SC_GLOBAL || SYMBOL_CLASS(symbol) == SC_STATIC) {
        if (ELEMENT_KIND(symbol) == TK_FUNCTION) {
            PUT_CODE_STRING("\tassume\tcs:");
            segment = FIND_SEGMENT(CODE_SEGMENT);
            if ((int) SEGMENT(segment, parent) > 0)
                segment = FIND_SEGMENT(SEGMENT(segment, parent));
            PUT_CODE_STRING(SEGMENT(segment, group) ? GROUP(SEGMENT(segment, group), name) : SEGMENT(segment, name));
            PUT_CODE_STRING("\r\n");
            PUT_SYMBOL_NAME(symbol);
            PUT_CODE_STRING("\tproc\t");
            if (TYPE_ATTRIBUTES(SYMBOL_TYPE(symbol)) & 1)
                PUT_CODE_STRING("far");
            else
                PUT_CODE_STRING("near");
        } else {
            PUT_SYMBOL_NAME(symbol);
            PUT_CODE_STRING("\tlabel\t");
            PUT_CODE_STRING(ASM_TYPE_NAMES[ELEMENT_KIND(symbol) - 1]);
        }
        PUT_CODE_STRING("\r\n");
    }
}

void far pascal ASM_END_PROC(void)
{
    PUT_SYMBOL_NAME(CODE_FUNCTION.symbol);
    PUT_CODE_STRING("\tendp\r\n");
}

void far pascal ASM_PUT_NEAR_ADDRESS(SYMBOL symbol, register int offset, int segment_only)
{
    SEGMENT(SELECTED_SEGMENT, size) += 2;
    if (SEGMENT(SELECTED_SEGMENT, size) > 0x10000L)
        REPORT_FATAL(MSG_TOO_MUCH_GLOBAL_DATA, SEGMENT(SELECTED_SEGMENT, name));
    SEGMENT(SELECTED_SEGMENT, first_block) = 1;
    PUT_CODE_STRING("\tdw\t");
    if (segment_only)
        PUT_CODE_STRING("seg ");
    EMIT_GROUP_PREFIX(symbol);
    PUT_SYMBOL_NAME(symbol);
    if (offset) {
        PUT_CODE_CHAR('+');
        EMIT_DECIMAL(offset);
    }
    PUT_CODE_STRING("\r\n");
}

void far pascal ASM_PUT_FAR_ADDRESS(SYMBOL symbol, register int offset)
{
    SEGMENT(SELECTED_SEGMENT, size) += 4;
    if (SEGMENT(SELECTED_SEGMENT, size) > 0x10000L)
        REPORT_FATAL(MSG_TOO_MUCH_GLOBAL_DATA, SEGMENT(SELECTED_SEGMENT, name));
    SEGMENT(SELECTED_SEGMENT, first_block) = 1;
    PUT_CODE_STRING("\tdd\t");
    EMIT_GROUP_PREFIX(symbol);
    PUT_SYMBOL_NAME(symbol);
    if (offset) {
        PUT_CODE_CHAR('+');
        EMIT_DECIMAL(offset);
    }
    PUT_CODE_STRING("\r\n");
}

/* a place in the function in work that a table of a switch stands at */
void far pascal ASM_DEFINE_LOCAL_LABEL(unsigned label)
{
    PUT_CODE_CHAR('@');
    EMIT_DECIMAL(FUNCTION_NUMBER);
    PUT_CODE_STRING("@C");
    EMIT_DECIMAL(label);
    PUT_CODE_STRING("\tlabel\tword\r\n");
}

/* the address of a block as a word of a table */
void far pascal ASM_JUMP_TO_BLOCK(register unsigned block)
{
    ADD_JUMP(JUMP_ADDRESS, block, BLOCK(block, flags) & BLOCKF_JUMP_FIXED);
    START_NEXT_FRAGMENT();
}

/* marks a source line in the text of the function: FFh, 1, the number as four letters, and if it is in the file where the function
   starts */
void far pascal ASM_ADD_LINE_NUMBER(unsigned file, register unsigned line)
{
    unsigned record;

    record = FIND_SOURCE_FILE(file);
    if (!record)
        return;
    if (OPTION_DEBUG && LAST_LINE_FILE != record) {
        OBJ_WRITE_FILE_ENTRY(record);
        LAST_LINE_FILE = record;
    }
    PUT_CODE_CHAR(0xFF);
    PUT_CODE_CHAR(1);
#define PUT_LETTER(shift) PUT_CODE_CHAR(((line >> shift) & 15) + 'a')
    PUT_LETTER(12);
    PUT_LETTER(8);
    PUT_LETTER(4);
    PUT_LETTER(0);
    PUT_CODE_CHAR((file == CODE_FUNCTION.file) + '0');
}

static void near pascal END_SEGMENT(void)
{
    unsigned parent;

    if (SELECTED_SEGMENT) {
        PUT_CODE_STRING(SEGMENT(SELECTED_SEGMENT, name));
        PUT_CODE_STRING("\tends\r\n");
        if (SEGMENT(SELECTED_SEGMENT, parent)) {
            parent = FIND_SEGMENT(SEGMENT(SELECTED_SEGMENT, parent) & 0x7FFF);
            PUT_CODE_STRING(SEGMENT(parent, name));
            PUT_CODE_STRING("\tends\r\n");
        }
        SELECTED_SEGMENT = 0;
        TEXT_SEGMENT = 0;
    }
}

void far pascal EMIT_SIGNED_DECIMAL(int value)
{
    if (value < 0) {
        PUT_CODE_CHAR('-');
        value = -value;
    }
    EMIT_DECIMAL(value);
}

void far pascal EMIT_DECIMAL(register unsigned value)
{
    if (value / 10)
        EMIT_DECIMAL(value / 10);
    PUT_CODE_CHAR(value % 10 + '0');
}

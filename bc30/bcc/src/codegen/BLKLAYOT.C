/* in BCC: 59 at 0C03 */
/* opts: -d -O-g */
/* BLKLAYOT.C: the last stage of the code of a function. Its bytes (for -S its text) are kept in pieces, each with one jump at most
   and that at its end, so a jump can become shorter without a change in the pieces. Jumps are long at first; when the function is
   complete, those that do not go far become short, and everything goes to the output. */
#include "OUTPUT.H"
#include "RTL.H"
#include "INPUT.H"
#include "OPTIONS.H"
#include "DIAG.H"
#include "MSG.H"

#define MSG_MEMBER_EXPECTED 0xD9        /* Member identifier expected */
#define FIRST_FRAGMENT      2
#define JUMP_ADDRESS_WORD   (JUMP_SHORT | JUMP_ADDRESS)
#define LINE_MARK           0xFF        /* in the text: 1, the line in letters from `a', and 0 or 1 follow */
#define VARIABLE_MARK       0x1A        /* in an asm statement: a variable, in letters from `a' */

static unsigned LOCAL_LABEL = 0;        /* numbers the labels @@1, @@2 in the text */
static unsigned LAST_LINE = 0xFFFF;

static char near *JUMP_NAMES[] = {
    0, "jmp", "jl", "jg", "jb", "ja", "jle", "jge", "jbe", "jae", "je", "jne", "jc", "jnc", "jo", "jno", "js", "jns", "jp", "jnp",
    "loopz", "loopnz", "jcxz", "loop"
};
/* the opcodes of the short jumps, by JUMP_... */
static byte JUMP_OPCODES[] = {
    0, 0xEB, 0x7C, 0x7F, 0x72, 0x77, 0x7E, 0x7D, 0x76, 0x73, 0x74, 0x75, 0x72, 0x73, 0x70, 0x71, 0x78, 0x79, 0x7A, 0x7B,
    0xE1, 0xE0, 0xE3, 0xE2
};

unsigned CURRENT_CODE_FRAGMENT;

void far pascal BEGIN_ECHO(unsigned line, int file, long position);
void far pascal ECHO_LINES(unsigned line);
void far pascal END_ECHO(void);
void far pascal OUTPUT_TEXT(char far *text);
void far pascal OUTPUT_CHAR(char c);
extern void (far pascal *LINE_NUMBER_HOOK)(int file, unsigned line);    /* 843A */
void far pascal EMIT_DECIMAL(unsigned value);                   /* 63:1BFB */
void far pascal EMIT_SIGNED_DECIMAL(int value);                 /* 63:1BDC */
int far pascal INVERTED_JUMP(unsigned jump);                 /* 60:0C8D */
void far pascal OBJ_FRAGMENT_LABEL(unsigned offset);            /* 41:05E0 */
void far pascal OBJ_FRAGMENT_NODE(SYMBOL symbol);               /* 41:063C */
void far pascal EMIT_LOCALS_DEBUG(void);                        /* 41:0AB0 */
void far pascal OBJ_QUEUE_WORD(unsigned offset);                /* 62:00F7 */
void far pascal OBJ_FLUSH_QUEUED_WORDS(void);                   /* 62:0117 */
void far pascal ADD_DATA_BLOCK(unsigned segment);
void far pascal ADD_RELOCATION(unsigned kind, SYMBOL target);   /* 62:127E */
void far pascal OBJ_PUT_DATA_BYTE(char value);                  /* 62:144D */
int far pascal ASM_ASSEMBLE_STATEMENT(char far *far *text, unsigned length, int is_186);        /* 19:0000 */
char far *far pascal REGISTER_NAME(byte reg, byte kind);
void far pascal PUT_SYMBOL_NAME(SYMBOL symbol);                     /* writes its name */

/* a new function */
void far pascal BEGIN_CODE_STREAM(void)
{
    LAST_LINE = 0;
    FRAGMENTS.free = 0;
    FRAGMENTS.used = FIRST_FRAGMENT;
    FIXUPS.free = 0;
    FIXUPS.used = 2;
    CODE_BYTES.used = 0;
    CODE_BYTES.free = 0;
    SELECT_SEGMENT(CODE_FUNCTION.segment);
    NEW_CODE_FRAGMENT();
    CODE_OUTPUT_FLAGS |= CODEF_IN_CODE;
}

void far pascal NEW_CODE_FRAGMENT(void)
{
    CURRENT_CODE_FRAGMENT = TABLE_EXTEND(&FRAGMENTS, sizeof(struct Fragment));
    FRAGMENT(CURRENT_CODE_FRAGMENT, start) = SEGMENT(SELECTED_SEGMENT, size);
    FRAGMENT(CURRENT_CODE_FRAGMENT, code) = CODE_BYTES.used;
    FRAGMENT(CURRENT_CODE_FRAGMENT, fixup_count) = 0;
    FRAGMENT(CURRENT_CODE_FRAGMENT, fixups) = FIXUPS.used;
    FRAGMENT(CURRENT_CODE_FRAGMENT, next) = 0;
    FRAGMENT(CURRENT_CODE_FRAGMENT, jump) = JUMP_SHORT;
    FRAGMENT(CURRENT_CODE_FRAGMENT, line_count) = 0;
    FRAGMENT(CURRENT_CODE_FRAGMENT, w18) = 0;
    FRAGMENT(CURRENT_CODE_FRAGMENT, flags) = 0;
}

void far pascal CLOSE_CODE_FRAGMENT(void)
{
    if (FRAGMENT(CURRENT_CODE_FRAGMENT, fixup_count) != FRAGMENT_MARK) {
        FRAGMENT(CURRENT_CODE_FRAGMENT, size) = (unsigned) SEGMENT(SELECTED_SEGMENT, size) - FRAGMENT(CURRENT_CODE_FRAGMENT, start);
        if (ASSEMBLY_OUTPUT)
            FRAGMENT(CURRENT_CODE_FRAGMENT, fixup_count) = CODE_BYTES.used - FRAGMENT(CURRENT_CODE_FRAGMENT, code);
    }
}

/* begins a new piece, but not when the present one is still empty */
void far pascal START_NEXT_FRAGMENT(void)
{
    register unsigned previous;

    if (FRAGMENT(CURRENT_CODE_FRAGMENT, start) != SEGMENT(SELECTED_SEGMENT, size) ||
        FRAGMENT(CURRENT_CODE_FRAGMENT, fixup_count) == FRAGMENT_MARK) {
        previous = CURRENT_CODE_FRAGMENT;
        CLOSE_CODE_FRAGMENT();
        NEW_CODE_FRAGMENT();
        FRAGMENT(previous, next) = CURRENT_CODE_FRAGMENT;
    }
}

/* the next bytes depend on the address of a symbol or block */
void far pascal ADD_FIXUP(unsigned kind, SYMBOL target)
{
    register unsigned fixup;

    fixup = TABLE_EXTEND(&FIXUPS, sizeof(struct Fixup));
    FIXUP(fixup, offset) = (unsigned) SEGMENT(SELECTED_SEGMENT, size) - FRAGMENT(CURRENT_CODE_FRAGMENT, start);
    FIXUP(fixup, target) = (unsigned long) target;
    FIXUP(fixup, kind) = kind;
    FRAGMENT(CURRENT_CODE_FRAGMENT, fixup_count)++;
}

/* for the debugger: a scope begins here */
void far pascal OBJ_ENTER_SCOPE(void)
{
    START_NEXT_FRAGMENT();
    FRAGMENT(CURRENT_CODE_FRAGMENT, fixup_count) = FRAGMENT_MARK;
    FRAGMENT(CURRENT_CODE_FRAGMENT, mark) = 0xFFFFL;
    START_NEXT_FRAGMENT();
}

/* and here ends the scope of these symbols */
void far pascal OBJ_LEAVE_SCOPE(SYMBOL symbol)
{
    if (ASSEMBLY_OUTPUT) {
        OBJ_FRAGMENT_NODE(symbol);
        return;
    }
    START_NEXT_FRAGMENT();
    FRAGMENT(CURRENT_CODE_FRAGMENT, fixup_count) = FRAGMENT_MARK;
    FRAGMENT(CURRENT_CODE_FRAGMENT, mark) = (unsigned long) symbol;
    START_NEXT_FRAGMENT();
}

void far pascal OBJ_DEFINE_LOCAL_LABEL(unsigned block)
{
    DEFINE_LABEL(block);
}

/* ends the present piece with a jump. It gets its long form, unless there is none or IS_SHORT says so. */
void far pascal ADD_JUMP(unsigned jump, unsigned block, int is_short)
{
    int size = 2;

    if (jump == JUMP_ADDRESS)
        FRAGMENT(CURRENT_CODE_FRAGMENT, flags) |= FRAGF_ADDRESS;
    if (jump == JUMP_ADDRESS || (int) jump >= JUMP_LOOPZ && (int) jump <= JUMP_LOOP || is_short) {
        jump |= JUMP_SHORT;
        jump &= ~JUMP_NEAR;
    } else
        size = jump == JUMP_JMP ? 3 : 5;
    FRAGMENT(CURRENT_CODE_FRAGMENT, jump) = jump;
    SEGMENT(SELECTED_SEGMENT, size) += (unsigned) size;
    if (BLOCK_EXTRA(block, fragment) != 0xFFFF)
        FRAGMENT(CURRENT_CODE_FRAGMENT, jump_target) = BLOCK_EXTRA(block, fragment);
    else {
        FRAGMENT(CURRENT_CODE_FRAGMENT, jump_target) = BLOCK_INFO(block, pending_jumps);
        BLOCK_INFO(block, pending_jumps) = CURRENT_CODE_FRAGMENT;
    }
}

/* the code of a block begins here */
void far pascal DEFINE_LABEL(register unsigned block)
{
    unsigned next;

    START_NEXT_FRAGMENT();
    BLOCK_EXTRA(block, fragment) = CURRENT_CODE_FRAGMENT;
    block = BLOCK_INFO(block, pending_jumps);
    while (block) {
        next = FRAGMENT(block, jump_target);
        FRAGMENT(block, jump_target) = CURRENT_CODE_FRAGMENT;
        block = next;
    }
}

#define CODE_BYTE(place)    (*(byte far *) MK_FP(CODE_BYTES.segment, place))

/* the function as text, for -S */
static void near pascal WRITE_ASM_LISTING(void)
{
    unsigned fragment, jump, remaining;
    register unsigned place, line;
    unsigned i;

    BEGIN_ECHO(CODE_FUNCTION.line, CODE_FUNCTION.file, CODE_FUNCTION.position);
    for (fragment = FIRST_FRAGMENT; fragment; fragment = FRAGMENT(fragment, next)) {
        if (FRAGMENT(fragment, flags) & FRAGF_LABELLED) {
            OUTPUT_CHAR('@');
            EMIT_DECIMAL(FUNCTION_NUMBER);
            OUTPUT_CHAR('@');
            EMIT_DECIMAL(fragment);
            OUTPUT_TEXT(":\r\n");
        }
        jump = FRAGMENT(fragment, jump);
        remaining = FRAGMENT(fragment, fixup_count);
        place = FRAGMENT(fragment, code);
        while (remaining--)
            if (CODE_BYTE(place) == LINE_MARK) {
                place++;
                remaining--;
                switch (CODE_BYTE(place++)) {
                case 1:
                    line = 0;
                    for (i = 0; i < 4; i++) {
                        line = (line << 4) + CODE_BYTE(place) - 'a';
                        place++;
                    }
                    if (!COMPILE_VIA_ASSEMBLY)
                        if (CODE_BYTE(place) != '0')
                            ECHO_LINES(line);
                    place++;
                    remaining -= 5;
                    if (line == LAST_LINE)
                        break;
                    LAST_LINE = line;
                    if (OPTION_LINE_NUMBERS || OPTION_DEBUG) {
                        OUTPUT_TEXT("\t?debug\tL ");
                        EMIT_DECIMAL(line);
                        OUTPUT_TEXT("\r\n");
                    }
                }
            } else
                OUTPUT_CHAR(CODE_BYTE(place++));
        place = 0;
        if (jump & JUMP_KIND_MASK) {
            OUTPUT_CHAR('\t');
            if (jump == JUMP_ADDRESS_WORD)
                OUTPUT_TEXT("dw\t");
            else if (jump & JUMP_SHORT || jump == JUMP_JMP || (jump & ~(JUMP_NEAR | JUMP_FAR)) == JUMP_JMP) {
                OUTPUT_TEXT(JUMP_NAMES[jump & JUMP_KIND_MASK]);
                OUTPUT_CHAR('\t');
                if (jump & JUMP_SHORT)
                    OUTPUT_TEXT("short ");
                else if (jump & JUMP_NEAR)
                    OUTPUT_TEXT("near ptr ");
                else if (jump & JUMP_FAR)
                    OUTPUT_TEXT("far ptr ");
            } else {
                /* a long conditional jump: the opposite one goes around a JMP */
                OUTPUT_TEXT(JUMP_NAMES[INVERTED_JUMP(jump)]);
                OUTPUT_TEXT("\t@@");
                EMIT_DECIMAL(LOCAL_LABEL);
                OUTPUT_TEXT("\r\n");
                PUT_CODE_STRING("\tjmp\t");
                place = 1;
            }
            OUTPUT_TEXT("@");
            EMIT_DECIMAL(FUNCTION_NUMBER);
            OUTPUT_CHAR('@');
            EMIT_DECIMAL(FRAGMENT(fragment, jump_target));
            OUTPUT_TEXT("\r\n");
            if (place) {
                OUTPUT_TEXT("@@");
                EMIT_DECIMAL(LOCAL_LABEL++);
                OUTPUT_TEXT(":\r\n");
            }
        }
    }
    END_ECHO();
}

/* the function as bytes and relocations of the object file */
static void near pascal WRITE_OBJECT_CODE(void)
{
    register unsigned fixup, fragment;
    unsigned first_mark;

    first_mark = 1;
    fragment = FIRST_FRAGMENT;
    SEGMENT(SELECTED_SEGMENT, size) = FRAGMENT(FIRST_FRAGMENT, start);
    for (; fragment; fragment = FRAGMENT(fragment, next)) {
        unsigned jump;
        int displacement;
        unsigned left, chunk, fixup_count, done, place, size;

        if (FRAGMENT(fragment, fixup_count) == FRAGMENT_MARK) {
            if (FRAGMENT(fragment, mark) == 0xFFFFL) {
                OBJ_FRAGMENT_LABEL(FRAGMENT(fragment, start));
                if (first_mark) {
                    if (OPTION_DEBUG)
                        EMIT_LOCALS_DEBUG();
                    first_mark = 0;
                }
            } else
                OBJ_FRAGMENT_NODE((SYMBOL) FRAGMENT(fragment, mark));
            continue;
        }
        if (OPTION_DEBUG && FRAGMENT(fragment, size) && !(FRAGMENT(fragment, flags) & FRAGF_ADDRESS))
            OBJ_QUEUE_WORD(FRAGMENT(fragment, start));
        jump = FRAGMENT(fragment, jump);
        if (jump == JUMP_SHORT)
            size = 0;
        else if (jump == JUMP_ADDRESS_WORD)
            size = 2;
        else if (jump & JUMP_SHORT)
            size = 2;
        else if (jump == JUMP_JMP)
            size = 3;
        else
            size = 5;
        left = FRAGMENT(fragment, size) - size;
        fixup = FRAGMENT(fragment, fixups);
        fixup_count = FRAGMENT(fragment, fixup_count);
        place = FRAGMENT(fragment, code);
        done = 0;
        while (left) {
            if (fixup_count)
                chunk = FIXUP(fixup, offset) - done;
            else
                chunk = left;
            done += chunk;
            left -= chunk;
            while (chunk--)
                OBJ_PUT_DATA_BYTE(CODE_BYTE(place++));
            if (fixup_count) {
                if (FIXUP(fixup, kind) == FIX_BLOCK_OFFSET && FIXUP(fixup, target)) {
                    unsigned target;

                    target = FIXUP(fixup, target);
                    target = BLOCK_EXTRA(target, fragment);
                    FIXUP(fixup, target) = FRAGMENT(target, start);
                }
                /* two relocations for the emulator in a row must not be torn apart by the end of a record */
                if (fixup_count >= 2 && FIXUP(fixup, kind) == FIX_EMULATOR &&
                    FIXUP(fixup + sizeof(struct Fixup), kind) == FIX_EMULATOR &&
                    FIXUP(fixup + sizeof(struct Fixup), offset) == FIXUP(fixup, offset) + 1 &&
                    SEGMENT(SELECTED_SEGMENT, first_block) &&
                    ((unsigned far *) MK_FP(DATA_BLOCKS.segment, SEGMENT(SELECTED_SEGMENT, last_block)))[1] >= 1016)
                    ADD_DATA_BLOCK(SELECTED_SEGMENT);
                ADD_RELOCATION(FIXUP(fixup, kind), (SYMBOL) FIXUP(fixup, target));
                fixup += sizeof(struct Fixup);
                fixup_count--;
            }
        }
        if (jump == JUMP_SHORT)
            continue;
        displacement = FRAGMENT(FRAGMENT(fragment, jump_target), start) - (FRAGMENT(fragment, start) + FRAGMENT(fragment, size));
        if (jump == JUMP_ADDRESS_WORD) {
            displacement = FRAGMENT(FRAGMENT(fragment, jump_target), start);
            ADD_RELOCATION(FIX_BLOCK_OFFSET, 0);
            OBJ_PUT_DATA_BYTE(displacement);
            OBJ_PUT_DATA_BYTE(displacement >> 8);
        } else if (jump & JUMP_SHORT) {
            OBJ_PUT_DATA_BYTE(JUMP_OPCODES[jump & ~JUMP_SHORT]);
            OBJ_PUT_DATA_BYTE(displacement);
        } else {
            if (jump != JUMP_JMP) {
                OBJ_PUT_DATA_BYTE(JUMP_OPCODES[INVERTED_JUMP(jump)]);
                OBJ_PUT_DATA_BYTE(3);
            }
            OBJ_PUT_DATA_BYTE(0xE9);
            OBJ_PUT_DATA_BYTE(displacement);
            OBJ_PUT_DATA_BYTE(displacement >> 8);
        }
    }
    if (OPTION_DEBUG)
        OBJ_FLUSH_QUEUED_WORDS();
}

/* the end of the function: makes jumps short, as long as that brings others in reach, and writes it */
void far pascal SHRINK_JUMPS_AND_EMIT(void)
{
    char changed, failed;
    unsigned start, saved;
    unsigned fragment, jump;

    CLOSE_CODE_FRAGMENT();
    do {
        saved = 0;
        changed = failed = 0;
        for (fragment = FIRST_FRAGMENT; fragment; fragment = FRAGMENT(fragment, next)) {
            unsigned target, size;
            int displacement;

            FRAGMENT(fragment, start) -= saved;
            if (FRAGMENT(fragment, fixup_count) == FRAGMENT_MARK)
                continue;
            jump = FRAGMENT(fragment, jump);
            if (jump & JUMP_KIND_MASK)
                FRAGMENT(FRAGMENT(fragment, jump_target), flags) |= FRAGF_LABELLED;
            if (jump & (JUMP_SHORT | JUMP_NEAR | JUMP_FAR))
                continue;
            start = FRAGMENT(fragment, start);
            target = FRAGMENT(FRAGMENT(fragment, jump_target), start);
            if (target > start)
                target -= saved + 3;
            displacement = target - (start + FRAGMENT(fragment, size) - 3);
            if (jump == JUMP_JMP) {
                displacement -= 2;
                if (target > start)
                    displacement += 2;
            }
            if (displacement >= -128 && displacement < 127) {
                changed = 1;
                size = jump == JUMP_JMP ? 1 : 3;
                FRAGMENT(fragment, jump) |= JUMP_SHORT;
                if (OPTION_DEBUG) {
                    /* what lies behind it moves */
                    unsigned range, end;

                    end = FRAGMENT(fragment, start) + FRAGMENT(fragment, size);
                    for (range = 0; range < LIFETIMES.used; range += sizeof(struct LiveRange)) {
                        if (LIVE_RANGE(range, first) + FRAGMENT(FIRST_FRAGMENT, start) >= end)
                            LIVE_RANGE(range, first) -= size;
                        if (LIVE_RANGE(range, last) + FRAGMENT(FIRST_FRAGMENT, start) >= end)
                            LIVE_RANGE(range, last) -= size;
                    }
                }
                FRAGMENT(fragment, size) -= size;
                saved += size;
            } else
                failed = 1;
        }
    } while (changed && failed);
    for (fragment = FIRST_FRAGMENT; fragment; fragment = FRAGMENT(fragment, next))
        if (FRAGMENT(fragment, line_count)) {
            unsigned count, line;

            line = FRAGMENT(fragment, lines);
            for (count = FRAGMENT(fragment, line_count); count; count--) {
                ((unsigned far *) MK_FP(LINE_NUMBERS.segment, line))[1] += FRAGMENT(fragment, start);
                line += 4;
            }
        }
    CODE_OUTPUT_FLAGS &= ~CODEF_IN_CODE;
    if (ASSEMBLY_OUTPUT)
        WRITE_ASM_LISTING();
    else
        WRITE_OBJECT_CODE();
}

/* text for -S: the code of a function is kept until it is complete */
void far pascal PUT_CODE_CHAR(int c)
{
    if (CODE_OUTPUT_FLAGS & CODEF_IN_CODE && SEGMENT(SELECTED_SEGMENT, number) == CODE_SEGMENT) {
        if (CODE_BYTES.used >= CODE_BYTES.size)
            *(char far *) MK_FP(CODE_BYTES.segment, TABLE_EXTEND(&CODE_BYTES, 1)) = c;
        else {
            *(char far *) MK_FP(CODE_BYTES.segment, CODE_BYTES.used) = c;
            CODE_BYTES.used++;
        }
        return;
    }
    OUTPUT_CHAR(c);
}

/* An asm statement: the built-in assembler does it, or for -S it goes into the text. The parser calls this first without OUTPUT
   for a statement in a function, which only finds the errors. */
void far pascal EMIT_ASM_STATEMENT(char far *text, int output)
{
    char far *cursor;
    union {
        char far *text;
        long value;
        unsigned variable;
    } data;
    char buffer[512];

    if (output)
        CODE_OUTPUT_FLAGS |= CODEF_ASM_OUTPUT;
    else if (ASSEMBLY_OUTPUT == 0) {
        if (ERROR_COUNT)
            return;
        CODE_OUTPUT_FLAGS &= ~CODEF_ASM_OUTPUT;
    } else
        return;
    for (cursor = text; CHAR_TYPES[*cursor] & 1 && *cursor; cursor++)
        ;
    if (*cursor) {
        if (*cursor == '\r')
            return;
        if (!ASSEMBLY_OUTPUT) {
            unsigned i, line;
            int result;

            data.text = buffer;
            STRING_COPY(data.text, text);
            if ((byte) *data.text == LINE_MARK && *++data.text == 1) {
                line = 0;
                for (i = 0; i < 4; i++) {
                    ++data.text;
                    line = (line << 4) + *data.text - 'a';
                }
                ++data.text;
                if (line != LAST_LINE) {
                    LAST_LINE = line;
                    if (OPTION_LINE_NUMBERS || OPTION_DEBUG)
                        LINE_NUMBER_HOOK(CODE_FUNCTION.file, line);
                }
            }
            ++data.text;
            result = ASM_ASSEMBLE_STATEMENT(&data.text, STRING_LENGTH(data.text), TARGET_CPU == 0 ? 0 : 1);
            if (result && result < 0)
                switch (result) {
                case -1:
                    REPORT_ERROR(MSG_EXPRESSION_SYNTAX);
                    return;
                case -2:
                    REPORT_ERROR(MSG_ASM_STACK_OVERFLOW);
                    return;
                case -4:
                    REPORT_ERROR(MSG_MEMORY_REFERENCE);
                    return;
                case -5:
                    REPORT_ERROR(MSG_CONSTANT_REQUIRED);
                    return;
                case -6:
                    REPORT_ERROR(MSG_TYPE_NAME_EXPECTED);
                    return;
                case -7:
                    REPORT_ERROR(MSG_CANNOT_ADD_SUBTRACT);
                    return;
                case -8:
                    REPORT_ERROR(MSG_INVALID_REGISTER);
                    return;
                case -10:
                    REPORT_ERROR(MSG_CHAR_CONSTANT_LENGTH);
                    return;
                case -9:
                case -11:
                    REPORT_ERROR(MSG_INCORRECT_NUMBER);
                    return;
                case -12:
                case -3:
                    REPORT_ERROR(MSG_INVALID_COMBINATION);
                    return;
                case -13:
                    REPORT_ERROR(MSG_286_INSTRUCTIONS);
                    return;
                case -14:
                    REPORT_ERROR(MSG_DIVISION_ZERO);
                    return;
                case -15:
                    REPORT_ERROR(MSG_MEMBER_EXPECTED);
                    return;
                }
            return;
        }
        while (*text)
            if (*text == VARIABLE_MARK) {
                unsigned variable;
                int i;

                text++;
                data.value = 0;
                for (i = 0; i < 8; i++) {
                    data.value = (data.value << 4) + *text - 'a';
                    text++;
                }
                variable = data.variable;
                if (VARIABLE(data.variable, storage) == SC_STATIC || VARIABLE(data.variable, storage) == SC_BLOCK_STATIC)
                    PUT_SYMBOL_NAME(VARIABLE(variable, symbol));
                else if (VARIABLE(variable, flags) & VARF_IN_REGISTER)
                    PUT_CODE_STRING(REGISTER_NAME(VARIABLE(variable, register_),
                                              VARIABLE(variable, kind) <= TK_UCHAR ? TK_UCHAR : TK_UINT));
                else {
                    i = VARIABLE(variable, offset);
                    PUT_CODE_STRING("[bp");
                    if (i) {
                        if (i > 0)
                            PUT_CODE_CHAR('+');
                        EMIT_SIGNED_DECIMAL(i);
                    }
                    PUT_CODE_CHAR(']');
                }
            } else {
                PUT_CODE_CHAR(*text);
                text++;
            }
        PUT_CODE_STRING("\r\n");
        SEGMENT(SELECTED_SEGMENT, size) += 6;       /* nobody knows how long the instruction is */
    }
}

void far pascal PUT_CODE_STRING(char far *text)
{
    if (CODE_OUTPUT_FLAGS & CODEF_IN_CODE && SEGMENT(SELECTED_SEGMENT, number) == CODE_SEGMENT) {
        while (*text)
            PUT_CODE_CHAR(*text++);
        return;
    }
    OUTPUT_TEXT(text);
}

/* for the debugger: where the code has a variable in its register, 0 and 0 for nowhere */
void far pascal GET_REGISTER_RANGE(unsigned variable, unsigned far *first, unsigned far *last)
{
    unsigned range;

    if (!GLOBAL_REGISTERS) {
        *first = 0xFFFF;
        *last = 0xFFFF;
        return;
    }
    for (range = 0; range < LIFETIMES.used; range += sizeof(struct LiveRange))
        if (LIVE_RANGE(range, variable) == variable) {
            *first = LIVE_RANGE(range, first);
            *last = LIVE_RANGE(range, last);
            return;
        }
    *first = *last = 0;
}

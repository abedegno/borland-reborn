/* in BCC: 63 at 0000 */
/* in the IDE: 144 at 0000 */
/* opts in the IDE: -K -b- -d */
/* ASMTEXT.C: the output as text for TASM (-S, -B): the start and the end of the file, instructions, and what else an object file
   would get from OMFWRITE.C and ASMCODE.C. ASMDATA.C has the segments and the data. */
/* opts: -d */
#include "OUTPUT.H"
#include "OPERAND.H"
#include "OPTIONS.H"
#include "FILES.H"
#include "RTL.H"
#include "MEMORY.H"
#include "KIND.H"
#include "EXPROP.H"
#include "SYMCLASS.H"

unsigned LAST_LINE_FILE;

static struct OutputHooks ASM_HOOKS = {
    ASM_WRITE_DEPENDENCY, ASM_DEFINE_SYMBOL, ASM_ALIGN_SEGMENT, ASM_SELECT_SEGMENT, ASM_RESERVE_BYTES, ASM_PUT_DATA_BYTE,
    ASM_PUT_NEAR_ADDRESS, ASM_PUT_FAR_ADDRESS, ASM_FINISH_OUTPUT, ASM_ADD_LINE_NUMBER, ASM_PUT_INSTRUCTION, ASM_ENTER_SCOPE,
    ASM_LEAVE_SCOPE, ASM_LOAD_DATA_SEGMENT, ASM_END_PROC, ASM_DEFINE_LABEL, ASM_ADD_JUMP, ASM_JUMP_TO_BLOCK,
    ASM_DEFINE_LOCAL_LABEL, ASM_SWITCH_JUMP, ASM_JUMP_CS_BX, ASM_LOAD_SWITCH_TABLE, ASM_PUSH_RETURN_ADDRESS,
    ASM_THIS_ADJUST_THUNK, ASM_VIRTUAL_CALL_THUNK, ASM_VIRTUAL_BASE_THUNK
};
/* for each OPS_... the type that stands for operands of that size */
static char OPERAND_KINDS[] = {
    TK_UNDEFINED, TK_CHAR, TK_INT, TK_LONG, TK_FLOAT, TK_DOUBLE, TK_LDOUBLE
};

static void near pascal WRITE_GROUP(unsigned group);
int near pascal INSTRUCTION_SIZE(int insn);
static int near pascal OPERAND_SIZE(struct Operand near *operand, int insn);
static int near pascal OPERAND_KIND(int insn);
static void near pascal WRITE_OPERAND(struct Operand near *operand, int kind);

/* the name of the group of a segment, or its own when it has none */
#define GROUP_NAME(segment) (SEGMENT(segment, group) ? GROUP(SEGMENT(segment, group), name) : SEGMENT(segment, name))

void far pascal EMIT_HEX_BYTE(register int value)
{
    register int digit;

    digit = (unsigned) value >> 4 & 15;
    PUT_CODE_CHAR(digit < 10 ? digit + '0' : digit + 'A' - 10);
    digit = value & 15;
    PUT_CODE_CHAR(digit < 10 ? digit + '0' : digit + 'A' - 10);
}

void far pascal ASM_ENTER_SCOPE(void)
{
    PUT_CODE_STRING("\t?debug\tB\r\n");
}

void far pascal ASM_LEAVE_SCOPE(SCOPE scope)
{
    OBJ_LEAVE_SCOPE(scope);
    PUT_CODE_STRING("\t?debug\tE\r\n");
}

void far pascal ASM_DEFINE_LABEL(unsigned label)
{
    DEFINE_LABEL(label);
}

void far pascal ASM_ADD_JUMP(int jump, unsigned target, int fixed)
{
    ADD_JUMP(jump, target, fixed);
}

/* a second entry of a virtual function, for calls through a base that does not lie at the start of the object: it adds the distance
   to 'this' on the stack and jumps to the function */
void far pascal ASM_THIS_ADJUST_THUNK(SYMBOL thunk, SYMBOL function, int adjustment, register int is_far, int this_offset)
{
    register unsigned segment;

    PUT_CODE_STRING("\tassume\tcs:");
    segment = FIND_SEGMENT(CODE_SEGMENT);
    if ((int) SEGMENT(segment, parent) > 0)
        segment = FIND_SEGMENT(SEGMENT(segment, parent));
    PUT_CODE_STRING(GROUP_NAME(segment));
    PUT_CODE_STRING("\r\n");
    OBJ_DEFINE_SYMBOL(thunk);
    PUT_SYMBOL_NAME(thunk);
    PUT_CODE_STRING("\tlabel\t");
    if (TYPE_ATTRIBUTES(SYMBOL_TYPE(thunk)) & 1)
        PUT_CODE_STRING("far");
    else
        PUT_CODE_STRING("near");
    PUT_CODE_STRING("\r\n");
    PUT_CODE_STRING("\tmov\tbx,sp\r\n");
    PUT_CODE_STRING("\tadd\tword ptr ");
    PUT_CODE_STRING("ss:");
    PUT_CODE_STRING("[bx+");
    EMIT_DECIMAL(this_offset + (is_far ? 4 : 2));
    PUT_CODE_STRING("],");
    EMIT_DECIMAL(adjustment);
    PUT_CODE_STRING(is_far ? "\r\n\tjmp\tfar ptr " : "\r\n\tjmp\tnear ptr ");
    PUT_SYMBOL_NAME(function);
    PUT_CODE_STRING("\r\n");
}

/* the same for a virtual base: the distance also has a part that the word before the base holds */
void far pascal ASM_VIRTUAL_BASE_THUNK(SYMBOL thunk, SYMBOL function, int adjustment, int is_far, register int this_offset, int far_this)
{
    register unsigned segment;

    PUT_CODE_STRING("\tassume\tcs:");
    segment = FIND_SEGMENT(CODE_SEGMENT);
    if ((int) SEGMENT(segment, parent) > 0)
        segment = FIND_SEGMENT(SEGMENT(segment, parent));
    PUT_CODE_STRING(GROUP_NAME(segment));
    PUT_CODE_STRING("\r\n");
    OBJ_DEFINE_SYMBOL(thunk);
    PUT_SYMBOL_NAME(thunk);
    PUT_CODE_STRING("\tlabel\t");
    if (TYPE_ATTRIBUTES(SYMBOL_TYPE(thunk)) & 1)
        PUT_CODE_STRING("far");
    else
        PUT_CODE_STRING("near");
    PUT_CODE_STRING("\r\n");
    this_offset += is_far ? 4 : 2;
    PUT_CODE_STRING("\tmov\tbx,sp\r\n");
    PUT_CODE_STRING(far_this ? "\tles\tbx, dword ptr " : "\tmov\tbx, word ptr ");
    PUT_CODE_STRING("ss:");
    PUT_CODE_STRING("[bx+");
    EMIT_DECIMAL(this_offset);
    PUT_CODE_STRING("]\r\n");
    PUT_CODE_STRING("\tmov\tax, ");
    if (far_this)
        PUT_CODE_STRING("es:");
    PUT_CODE_STRING("[bx-2]\r\n");
    PUT_CODE_STRING("\tadd\tax, ");
    EMIT_DECIMAL(adjustment);
    PUT_CODE_STRING("\r\n");
    PUT_CODE_STRING("\tmov\tbx,sp\r\n");
    PUT_CODE_STRING("\tadd\t");
    PUT_CODE_STRING("ss:");
    PUT_CODE_STRING("[bx+");
    EMIT_DECIMAL(this_offset);
    PUT_CODE_STRING("], ax\r\n");
    PUT_CODE_STRING(is_far ? "\tjmp\tfar ptr " : "\tjmp\tnear ptr ");
    PUT_SYMBOL_NAME(function);
    PUT_CODE_STRING("\r\n");
}

/* the file is created, and text is the output from now on */
void far pascal ASM_OPEN_OUTPUT(char far *source_name)
{
    static char path[80];

    STRING_COPY(path, OUTPUT_NAME);
    HOOKS = ASM_HOOKS;
#ifdef IDE
    if (!(FNSPLIT(path, 0, 0, 0, 0) & HAS_EXTENSION)) {
#else
    if (!(CODE_OUTPUT_FLAGS & CODEF_PATH_GIVEN)) {
#endif
        STRING_APPEND(path, ".asm");
        OUTPUT_NAME = MALLOC(STRING_LENGTH(path) + 1);
        STRING_COPY(OUTPUT_NAME, path);
    }
    if (CREATE_OUTPUT(path) == -1)
        REPORT_FATAL(MSG_CANNOT_CREATE, path);
    if (TARGET_CPU == 1) {
        PUT_CODE_STRING("\t.286\r\n");
        if (FLOAT_MODE == FLOAT_8087)
            PUT_CODE_STRING("\t.287\r\n");
    } else if (TARGET_CPU == 2) {
        PUT_CODE_STRING("\t.286p\r\n");
        if (FLOAT_MODE == FLOAT_8087)
            PUT_CODE_STRING("\t.287\r\n");
    }
    PUT_CODE_STRING("\tifndef\t??version\r\n?debug\tmacro\r\n\tendm\r\n");
#ifdef IDE
    PUT_CODE_STRING("publicdll macro\tname\r\n\tpublic\tname\r\n\tendm\r\n\tendif\r\n");
#else
    PUT_CODE_STRING("publicdll macro\tname\r\n\tpublic\tname\r\n\tendm\r\n"
                    "$comm\tmacro\tname,dist,size,count\r\n\tcomm\tdist name:BYTE:count*size\r\n\tendm\r\n"
                    "\telse\r\n"
                    "$comm\tmacro\tname,dist,size,count\r\n\tcomm\tdist name[size]:BYTE:count\r\n\tendm\r\n"
                    "\tendif\r\n");
#endif
    PUT_CODE_STRING("\t?debug\tV ");
    PUT_CODE_STRING("300h");
    PUT_CODE_STRING("\r\n");
    PUT_CODE_STRING("\t?debug\tS \"");
    PUT_CODE_STRING(source_name);
    PUT_CODE_STRING("\"\r\n");
}

static void near pascal WRITE_GROUP(unsigned group)
{
    register int any = 0;
    register unsigned segment = FIRST_SEGMENT;

    PUT_CODE_STRING(GROUP(group, name));
    PUT_CODE_STRING("\tgroup\t");
    while (segment) {
        if (SEGMENT(segment, group) == group) {
            if (any)
                PUT_CODE_CHAR(',');
            PUT_CODE_STRING(SEGMENT(segment, name));
            any = 1;
        }
        segment = SEGMENT(segment, next);
    }
    PUT_CODE_STRING("\r\n");
}

/* groups, ASSUME, and labels where the segments for data start; written before the first segment */
void far pascal EMIT_ASM_HEADER(void)
{
    register unsigned group, segment;

    CODEGEN_FLAGS |= CGF_HEADER_WRITTEN;
    ASM_SELECT_SEGMENT(CODE_SEGMENT);
    ASM_SELECT_SEGMENT(0);
    for (group = FIRST_GROUP; group; group = GROUP(group, next)) {
        GROUP(group, number) = 0;
        WRITE_GROUP(group);
    }
    PUT_CODE_STRING("\tassume\tcs:");
    segment = FIND_SEGMENT(CODE_SEGMENT);
    PUT_CODE_STRING(GROUP_NAME(segment));
    PUT_CODE_STRING(",ds:");
    segment = FIND_SEGMENT(DATA_SEGMENT);
    PUT_CODE_STRING(GROUP_NAME(segment));
    PUT_CODE_STRING("\r\n");
    ASM_SELECT_SEGMENT(DATA_SEGMENT);
    PUT_CODE_STRING("d@\tlabel\tbyte\r\nd@w\tlabel\tword\r\n");
    ASM_SELECT_SEGMENT(BSS_SEGMENT);
    PUT_CODE_STRING("b@\tlabel\tbyte\r\nb@w\tlabel\tword\r\n");
    LAST_LINE_FILE = 0;
}

#define STRING_BYTE(offset) (*(char far *) MK_FP(STRING_POOL.segment, offset))

/* the rest of the file: groups that got segments late, the strings of the program and external names */
void far pascal ASM_FINISH_OUTPUT(void)
{
    unsigned group, index;
    register unsigned offset;

    PUT_CODE_STRING("\t?debug\tC E9\r\n");
    for (group = FIRST_GROUP; group; group = GROUP(group, next))
        if (GROUP(group, number))
            WRITE_GROUP(group);
    PUT_CODE_STRING("\t?debug\tC FA");
    {
        unsigned long done = OPTIMIZATIONS_DONE;

        EMIT_HEX_BYTE(done);
        EMIT_HEX_BYTE(done >> 8);
        EMIT_HEX_BYTE(done >> 16);
        EMIT_HEX_BYTE(done >> 24);
    }
    PUT_CODE_STRING("\r\n");
    ASM_SELECT_SEGMENT(DATA_SEGMENT);
    PUT_CODE_STRING("s@\tlabel\tbyte\r\n");
    offset = 0;
    for (index = 0; index < STRING_POOL.used; index++) {
        PUT_CODE_STRING("\tdb\t");
        if (STRING_BYTE(offset) >= ' ' && STRING_BYTE(offset) <= '~' && STRING_BYTE(offset) != '\'') {
            int count;

            PUT_CODE_CHAR('\'');
            PUT_CODE_CHAR(STRING_BYTE(offset));
            for (count = 0; count < 60; count++) {
                if (index + 1 == STRING_POOL.used || STRING_BYTE(offset + 1) < ' ' || STRING_BYTE(offset + 1) > '~' || STRING_BYTE(offset + 1) == '\'')
                    break;
                offset++;
                index++;
                PUT_CODE_CHAR(STRING_BYTE(offset));
            }
            PUT_CODE_CHAR('\'');
        } else
            EMIT_SIGNED_DECIMAL(STRING_BYTE(offset));
        PUT_CODE_STRING("\r\n");
        offset++;
    }
    ASM_SELECT_SEGMENT(CODE_SEGMENT);
    if (CODEGEN_FLAGS & CGF_DGROUP_NEEDED)
        PUT_CODE_STRING("\textrn\tDGROUP@:word\r\n");
    ASM_SELECT_SEGMENT(0);
    if (CODE_OUTPUT_FLAGS & CODEF_FLOAT_USED)
        PUT_CODE_STRING("\textrn\t__turboFloat:word\r\n");
    WRITE_ASM_EXTERNALS();
    PUT_CODE_STRING("\tend\r\n\x1A");
}

/* the jump through the table of a switch; 'label' is its local label */
void far pascal ASM_SWITCH_JUMP(unsigned label)
{
    PUT_CODE_STRING("\tjmp\tword ptr cs:@");
    EMIT_DECIMAL(FUNCTION_NUMBER);
    PUT_CODE_STRING("@C");
    EMIT_DECIMAL(label);
    PUT_CODE_STRING("[bx]\r\n");
    SEGMENT(SELECTED_SEGMENT, size) += 5;
}

void far pascal ASM_LOAD_SWITCH_TABLE(unsigned label)
{
    PUT_CODE_STRING("\tmov\tbx,offset ");
    PUT_CODE_CHAR('@');
    EMIT_DECIMAL(FUNCTION_NUMBER);
    PUT_CODE_STRING("@C");
    EMIT_DECIMAL(label);
    PUT_CODE_STRING("\r\n");
}

/* the segment of the data, in a register. A tiny program has no relocations, so it finds the number in its code. */
void far pascal ASM_LOAD_DATA_SEGMENT(byte reg)
{
    register unsigned segment;

    if (MEMORY_MODEL == 0) {
        PUT_CODE_STRING("\tmov\t");
        PUT_CODE_STRING(REGISTER_NAME(reg, TK_UINT));
        PUT_CODE_STRING(",cs:DGROUP@\r\n");
        CODEGEN_FLAGS |= CGF_DGROUP_NEEDED;
    } else {
        PUT_CODE_STRING("\tmov\t");
        PUT_CODE_STRING(REGISTER_NAME(reg, TK_UINT));
        PUT_CODE_STRING(",");
        segment = FIND_SEGMENT(DATA_SEGMENT);
        if (SEGMENT(segment, group))
            PUT_CODE_STRING(GROUP(SEGMENT(segment, group), name));
        else
            PUT_CODE_STRING(SEGMENT(segment, name));
        PUT_CODE_STRING("\r\n");
    }
}

void far pascal ASM_JUMP_CS_BX(int displacement)
{
    PUT_CODE_STRING("\tjmp\tword ptr cs:[bx+");
    EMIT_DECIMAL(displacement);
    PUT_CODE_STRING("]\r\n");
    SEGMENT(SELECTED_SEGMENT, size) += 5;
}

/* the address behind the jump that comes next */
void far pascal ASM_PUSH_RETURN_ADDRESS(void)
{
    if (TARGET_CPU == 0)
        PUT_CODE_STRING("\tmov\tcx,offset $+7\r\n\tpush\tcx\r\n");
    else
        PUT_CODE_STRING("\tpush\toffset $+6\r\n");
}

/* the time and the name of a source file, as OBJ_WRITE_DEPENDENCY writes them, in hexadecimal */
void far pascal ASM_WRITE_DEPENDENCY(char far *name)
{
    long time;
    int segment;
    char far *text;
    int length;
    register int count;

    if (OPTION_NO_AUTODEPEND)
        return;
    length = STRING_LENGTH(name);
    segment = TEXT_SEGMENT;
    TEXT_SEGMENT = -1;
    PUT_CODE_STRING("\t?debug\tC ");
    EMIT_HEX_BYTE(0xE9);
    time = FILE_TIME(name);
    EMIT_HEX_BYTE(((char near *) &time)[0]);
    EMIT_HEX_BYTE(((char near *) &time)[1]);
    EMIT_HEX_BYTE(((char near *) &time)[2]);
    EMIT_HEX_BYTE(((char near *) &time)[3]);
    EMIT_HEX_BYTE(length);
    text = name;
    count = 0;
    for (;;) {
        EMIT_HEX_BYTE(*text);
        text++;
        if (*text == 0)
            break;
        count++;
        if (count > 20) {
            PUT_CODE_STRING("+\r\n\t?debug\tC ");
            count = 0;
        }
    }
    PUT_CODE_STRING("\r\n");
    TEXT_SEGMENT = segment;
}

/* how many bytes TASM will make of it; the sizes of segments come from this */
int near pascal INSTRUCTION_SIZE(register int insn)
{
    int length;
    struct Operation near *operation = &OPERATIONS[insn];
    int size;

    size = OPERAND_SIZE(&FIRST_OPERAND, insn) + OPERAND_SIZE(&SECOND_OPERAND, insn);
    if (insn == OP_FWAIT && FLOAT_MODE == FLOAT_EMULATOR)
        size++;
    length = operation->length;
    if (length == -1) {
        if (FIRST_OPERAND.kind == OPK_REGISTER)
            return size + 1;
        else
            return size + 2;
    } else if (length == -2) {
        if (SECOND_OPERAND.kind == OPK_IMMEDIATE && FIRST_OPERAND.kind == OPK_REGISTER && FIRST_OPERAND.base == REG_AX) {
            if (operation->result_size == 2)
                return 3;
            else
                return 2;
        } else
            return size + 2;
    } else
        return size + length;
}

static int near pascal OPERAND_SIZE(register struct Operand near *operand, int insn)
{
    struct Operation near *operation = &OPERATIONS[insn];
    int size;

    switch (operand->kind) {
    case OPK_IMMEDIATE:
        if (operation->result_size == 0)
            return 1;
        if ((operation->flags & OPF_SHORT_IMMEDIATE) == 0)
            return 2;
        if (operand->value > 127 || operand->value < -128)
            return 2;
        else
            return 1;
    case OPK_OFFSET:
    case OPK_SEGMENT:
        return 2;
    case OPK_MEMORY:
        size = 0;
        if (operand->segment != NO_REGISTER)
            size++;
        if (operand->symbol)
            size += 2;
        else if (operand->base == NO_REGISTER && operand->index == NO_REGISTER)
            size += 2;
        else if (operand->value < -128 || operand->value > 127)
            size += 2;
        else if (operand->value)
            size++;
        return size;
    default:
        return 0;
    }
}

/* a line with an instruction that has the operands FIRST_OPERAND and SECOND_OPERAND */
void far pascal ASM_PUT_INSTRUCTION(register int insn)
{
    struct Operation near *operation;
    int kind;

    SEGMENT(SELECTED_SEGMENT, size) += INSTRUCTION_SIZE(insn);
    operation = &OPERATIONS[insn];
    PUT_CODE_CHAR('\t');
    if (insn == OP_CALL_FAR) {
        SYMBOL function = FIRST_OPERAND.symbol;

        if (MEMORY_MODEL == 0 || function && SYMBOL_CLASS(function) != SC_EXTERN && SYMBOL_SEGMENT(function) == CODE_FUNCTION.segment) {
            PUT_CODE_STRING("push\tcs\r\n\tcall\t");
            WRITE_OPERAND(&FIRST_OPERAND, TK_FUNCTION);
            PUT_CODE_STRING("\r\n");
            return;
        }
    } else if (insn == OP_RETF && !(CODE_FUNCTION.flags & 1)) {
        PUT_CODE_STRING("db\t0cbh\r\n");       /* TASM would make it a near one: the procedure is near */
        return;
    } else if (insn >= OP_REP && insn <= OP_REPNZ) {
        PUT_CODE_STRING(operation->mnemonic);
        PUT_CODE_CHAR(' ');
        return;
    } else if (operation->flags & OPF_FPU) {
        if (insn >= OP_FCOMP_FLT && insn <= OP_FCOMP_LDBL && FIRST_OPERAND.kind == OPK_NONE) {
            PUT_CODE_STRING("fcompp\r\n");
            return;
        }
        if (SECOND_OPERAND.kind == OPK_REGISTER) {
            PUT_CODE_STRING(operation->mnemonic);
            PUT_CODE_STRING("p\tst(");
            EMIT_DECIMAL(FIRST_OPERAND.base);
            PUT_CODE_STRING("),st( 0 )\r\n");
            return;
        }
    }
    PUT_CODE_STRING(operation->mnemonic);
    PUT_CODE_CHAR('\t');
    switch (insn) {
    case OP_PUSH_B:
    case OP_PUSH_W:
        SP_OFFSET += 2;
        break;
    case OP_POP:
        SP_OFFSET -= 2;
        break;
    case OP_RETF:
    case OP_RET:
        if (SECOND_OPERAND.kind)
            EMIT_DECIMAL(SECOND_OPERAND.value);
        PUT_CODE_STRING("\r\n");
        return;
    case OP_DW_ADDRESS:
    case OP_DD_ADDRESS:
    case OP_DW_SEGMENT:
    case OP_DW_OFFSET:
        if (FIRST_OPERAND.kind != OPK_IMMEDIATE)
            EMIT_GROUP_PREFIX(FIRST_OPERAND.symbol);
        WRITE_OPERAND(&FIRST_OPERAND, TK_UNDEFINED);
        PUT_CODE_STRING("\r\n");
        return;
    case OP_FLD1:
        break;
    case OP_FLD_ST:
    case OP_FFREE:
        PUT_CODE_STRING("st(");
        EMIT_DECIMAL(FIRST_OPERAND.base);
        PUT_CODE_STRING(")\r\n");
        return;
    case OP_FADD_FLT:
    case OP_FADD_DBL:
    case OP_FADD_LDBL:
    case OP_FSUB_FLT:
    case OP_FSUB_DBL:
    case OP_FSUB_LDBL:
    case OP_FSUBR_FLT:
    case OP_FSUBR_DBL:
    case OP_FSUBR_LDBL:
    case OP_FMUL_FLT:
    case OP_FMUL_DBL:
    case OP_FMUL_LDBL:
    case OP_FDIV_FLT:
    case OP_FDIV_DBL:
    case OP_FDIV_LDBL:
    case OP_FDIVR_FLT:
    case OP_FDIVR_DBL:
    case OP_FDIVR_LDBL:
        if (FIRST_OPERAND.kind == OPK_REGISTER) {
            PUT_CODE_STRING("st(0),st(");
            EMIT_DECIMAL(FIRST_OPERAND.base);
            PUT_CODE_STRING(")\r\n");
            return;
        }
        break;
    case OP_FCOMP_FLT:
    case OP_FCOMP_DBL:
    case OP_FCOMP_LDBL:
        if (FIRST_OPERAND.kind == OPK_REGISTER) {
            PUT_CODE_STRING("st(");
            EMIT_DECIMAL(FIRST_OPERAND.base);
            PUT_CODE_STRING(")\r\n");
            return;
        }
        break;
    case OP_ENTER:
        EMIT_DECIMAL(SECOND_OPERAND.value);
        PUT_CODE_STRING(",0\r\n");
        return;
    case OP_INT:
        EMIT_DECIMAL(FIRST_OPERAND.value);
        PUT_CODE_STRING("\r\n");
        return;
    case OP_IMUL_W_CONST:
        WRITE_OPERAND(&THIRD_ASM_OPERAND, OPERAND_KIND(insn));
        PUT_CODE_CHAR(',');
        WRITE_OPERAND(&FIRST_OPERAND, OPERAND_KIND(insn));
        PUT_CODE_CHAR(',');
        WRITE_OPERAND(&SECOND_OPERAND, OPERAND_KIND(insn));
        PUT_CODE_STRING("\r\n");
        return;
    case OP_IMUL_W:
        if (FIRST_OPERAND.kind == OPK_IMMEDIATE)
            PUT_CODE_STRING("ax,ax,");
        /* fall through */
    case OP_IMUL_B:
    case OP_IDIV_B:
    case OP_IDIV_W:
    case OP_DIV_W:
    case OP_MOD_W:
    case OP_IMOD_B:
    case OP_IMOD_W:
        WRITE_OPERAND(&SECOND_OPERAND, OPERAND_KIND(insn));
        PUT_CODE_STRING("\r\n");
        return;
    case OP_CALL_FAR_PTR:
        WRITE_OPERAND(&FIRST_OPERAND, TK_LONG);
        PUT_CODE_STRING("\r\n");
        return;
    case OP_CALL_FAR:
        WRITE_OPERAND(&FIRST_OPERAND, TK_ENUM);
        PUT_CODE_STRING("\r\n");
        return;
    case OP_CALL_NEAR:
        WRITE_OPERAND(&FIRST_OPERAND, TK_FUNCTION);
        PUT_CODE_STRING("\r\n");
        return;
    }
    if (insn == OP_FILD_D)
        kind = TK_LONG;
    else
        kind = OPERAND_KIND(insn);
    if (OPERATIONS[insn].left_class == 1)
        WRITE_OPERAND(&FIRST_OPERAND, TK_CHAR);
    else
        WRITE_OPERAND(&FIRST_OPERAND, kind);
    if (SECOND_OPERAND.kind) {
        PUT_CODE_CHAR(',');
        if (OPERATIONS[insn].right_class == 7 || OPERATIONS[insn].right_class == 1)
            kind = TK_CHAR;
        WRITE_OPERAND(&SECOND_OPERAND, kind);
    }
    PUT_CODE_STRING("\r\n");
}

/* a pointer to a virtual function points to such code: it takes the function from the table of the object and jumps to it.
   'vtable_offset' is where the object has the address of the table, 'slot' where the table has that of the function. */
void far pascal ASM_VIRTUAL_CALL_THUNK(unsigned vtable_offset, unsigned slot, unsigned this_offset, register int far_this, register int far_vtable, int is_far)
{
    PUT_CODE_STRING("\tmov\tbx,sp\r\n");
    PUT_CODE_STRING(far_this ? "\tles\tbx, " : "\tmov\tbx, ");
    PUT_CODE_STRING("ss:");
    PUT_CODE_STRING("[bx+");
    EMIT_DECIMAL(this_offset + (is_far ? 4 : 2));
    PUT_CODE_STRING("]\r\n");
    PUT_CODE_STRING(far_vtable ? "\tles\tbx, " : "\tmov\tbx, ");
    PUT_CODE_STRING(far_this ? "es:[bx+" : "[bx+");
    EMIT_DECIMAL(vtable_offset);
    PUT_CODE_STRING("]\r\n");
    PUT_CODE_STRING(is_far ? "\tjmp\tdword ptr " : "\tjmp\tword ptr ");
    PUT_CODE_STRING(far_vtable ? "es:[bx+" : "ds:[bx+");
    EMIT_DECIMAL(slot);
    PUT_CODE_STRING("]\r\n");
}

static int near pascal OPERAND_KIND(int insn)
{
    return OPERAND_KINDS[OPERATIONS[insn].operand_size];
}

/* kind: with TK_ENUM a far function, TK_UNDEFINED writes no "ptr" */
static void near pascal WRITE_OPERAND(register struct Operand near *operand, int kind)
{
    int any = 0;
    int number;
    unsigned segment;

    switch (operand->kind) {
    case OPK_REGISTER:
        if (KIND_FLAGS[kind] & KF_REAL) {
            PUT_CODE_STRING("st(");
            EMIT_DECIMAL(operand->base);
            PUT_CODE_STRING(")");
        } else
            PUT_CODE_STRING(REGISTER_NAME(operand->base, kind <= TK_UCHAR ? TK_UCHAR : TK_UINT));
        break;
    case OPK_IMMEDIATE:
        if (kind > TK_UCHAR)
            EMIT_DECIMAL(operand->value);
        else
            EMIT_DECIMAL(operand->value & 0xFF);
        break;
    case OPK_OFFSET:
        PUT_CODE_STRING("offset ");
        EMIT_GROUP_PREFIX(operand->symbol);
        if (operand->symbol) {
            PUT_SYMBOL_NAME(operand->symbol);
            any = 1;
        }
        if (operand->value) {
            if (any && operand->value)
                PUT_CODE_CHAR('+');
            EMIT_DECIMAL(operand->value);
        }
        break;
    case OPK_SEGMENT:
        number = SYMBOL_SEGMENT(operand->symbol);
        if (SYMBOL_CLASS(operand->symbol) == SC_STATIC && ELEMENT_KIND(operand->symbol) != TK_FUNCTION && number != -1) {
            segment = number == 0 ? FIND_SEGMENT(DATA_SEGMENT) : FIND_SEGMENT(number);
            if (SEGMENT(segment, group))
                PUT_CODE_STRING(GROUP(SEGMENT(segment, group), name));
            else
                PUT_CODE_STRING(SEGMENT(segment, name));
        } else {
            PUT_CODE_STRING("seg ");
            if (operand->symbol)
                PUT_SYMBOL_NAME(operand->symbol);
        }
        break;
    case OPK_MEMORY:
        if (kind != TK_UNDEFINED) {
            switch (kind) {
            case TK_CHAR:
            case TK_UCHAR:
                PUT_CODE_STRING("byte");
                break;
            case TK_DOUBLE:
                PUT_CODE_STRING("qword");
                break;
            case TK_FLOAT:
                PUT_CODE_STRING("dword");
                break;
            case TK_LDOUBLE:
                PUT_CODE_STRING("tbyte");
                break;
            case TK_ENUM:
                PUT_CODE_STRING("far");
                break;
            case TK_FUNCTION:
                PUT_CODE_STRING("near");
                break;
            case TK_LONG:
                PUT_CODE_STRING("dword");
                break;
            default:
                PUT_CODE_STRING("word");
                break;
            }
            PUT_CODE_STRING(" ptr ");
        }
        if (operand->segment != NO_REGISTER) {
            PUT_CODE_STRING(REGISTER_NAME(operand->segment, TK_UINT));
            PUT_CODE_CHAR(':');
        } else
            EMIT_GROUP_PREFIX(operand->symbol);
        if (operand->symbol) {
            PUT_SYMBOL_NAME(operand->symbol);
            any = 1;
        } else if (operand->base == NO_REGISTER && operand->index == NO_REGISTER) {
            if (operand->segment == NO_REGISTER)
                PUT_CODE_STRING("ds:");
            PUT_CODE_CHAR('[');
            EMIT_DECIMAL(operand->value);
            PUT_CODE_CHAR(']');
            return;
        }
        if (operand->base != NO_REGISTER || operand->index != NO_REGISTER) {
            PUT_CODE_CHAR('[');
            any = 0;
            if (operand->base != NO_REGISTER) {
                PUT_CODE_STRING(REGISTER_NAME(operand->base, TK_UINT));
                any = 1;
            }
            if (operand->index != NO_REGISTER) {
                if (any)
                    PUT_CODE_CHAR('+');
                PUT_CODE_STRING(REGISTER_NAME(operand->index, TK_UINT));
                any = 1;
            }
            if (operand->value) {
                if (any && operand->value > 0)
                    PUT_CODE_CHAR('+');
                EMIT_SIGNED_DECIMAL(operand->value);
            }
            PUT_CODE_CHAR(']');
        } else if (operand->value) {
            if (any)
                PUT_CODE_CHAR('+');
            EMIT_DECIMAL(operand->value);
        }
    }
}

/* "GROUP:" before the name of a symbol whose segment is in a group */
void far pascal EMIT_GROUP_PREFIX(SYMBOL symbol)
{
    register unsigned segment;

    if (!symbol)
        return;
    segment = FIND_SEGMENT(SYMBOL_SEGMENT(symbol));
    if (segment && SEGMENT(segment, group)) {
        PUT_CODE_STRING(GROUP(SEGMENT(segment, group), name));
        PUT_CODE_CHAR(':');
    }
}

/* a byte in the code of a function */
void far pascal ASM_PUT_CODE_BYTE(byte value)
{
    PUT_CODE_STRING("\tdb\t");
    EMIT_SIGNED_DECIMAL(value);
    PUT_CODE_STRING("\r\n");
}

/* a variable without a value that other files can have too: COMM, or the macro $comm for arrays and structures */
void far pascal EMIT_COMM_DECLARATION(SYMBOL symbol, register int is_far, register int size, unsigned long count)
{
    if (count == 1 && (size == 1 || size == 2 || size == 4 || size == 8 || size == 10)) {
        PUT_CODE_STRING("\tcomm\t");
        PUT_CODE_STRING(is_far ? "far " : "near ");
        PUT_SYMBOL_NAME(symbol);
        PUT_CODE_CHAR(':');
        PUT_CODE_STRING(ASM_TYPE_NAMES[ELEMENT_KIND(symbol) - 1]);
    } else {
        PUT_CODE_STRING("\t$comm\t");
        PUT_SYMBOL_NAME(symbol);
        PUT_CODE_CHAR(',');
        PUT_CODE_STRING(is_far ? "far," : "near,");
        EMIT_DECIMAL(size);
        PUT_CODE_CHAR(',');
        if (count >= 0x10000) {
            EMIT_HEX_BYTE(count >> 24);
            EMIT_HEX_BYTE(count >> 16);
            EMIT_HEX_BYTE(count >> 8);
            EMIT_HEX_BYTE(count);
            PUT_CODE_CHAR('H');
        } else
            EMIT_DECIMAL(count);
    }
}

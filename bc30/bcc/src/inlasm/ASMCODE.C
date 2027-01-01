/* in BCC: 61 at 0000 */
/* ASMCODE.C: the output as code: turns an instruction (a number of OPERATIONS and the operands of OPERAND.H) into bytes. ASMTEXT.C
   has a function for each of these that writes text. Addresses that are not known yet become fixups.
   8087 instructions begin with an FWAIT and have fixups to names like FIDRQQ: with the library of the emulator the linker turns them
   into interrupts. */
#include "OUTPUT.H"
#include "OPERAND.H"
#include "OMF.H"
#include "OPTIONS.H"
#include "RTL.H"
#include "MEMORY.H"
#include "SYMCLASS.H"

static struct OutputHooks OBJ_HOOKS = {
    OBJ_WRITE_DEPENDENCY, OBJ_DEFINE_SYMBOL, OBJ_ALIGN_SEGMENT, OBJ_SELECT_SEGMENT, OBJ_RESERVE_BYTES, OBJ_PUT_DATA_BYTE,
    OBJ_PUT_NEAR_ADDRESS, OBJ_PUT_FAR_ADDRESS, OBJ_FINISH_OUTPUT, OBJ_ADD_LINE_NUMBER, OBJ_PUT_INSTRUCTION, OBJ_ENTER_SCOPE,
    OBJ_LEAVE_SCOPE, OBJ_LOAD_DATA_SEGMENT, OBJ_END_PROC, OBJ_DEFINE_LABEL, OBJ_ADD_JUMP, OBJ_JUMP_TO_BLOCK,
    OBJ_DEFINE_LOCAL_LABEL, OBJ_SWITCH_JUMP, OBJ_JUMP_CS_BX, OBJ_LOAD_SWITCH_TABLE, OBJ_PUSH_RETURN_ADDRESS,
    OBJ_THIS_ADJUST_THUNK, OBJ_VIRTUAL_CALL_THUNK, OBJ_VIRTUAL_BASE_THUNK
};
/* the 8086's numbers of the registers REG_AX to REG_SP */
static char REGISTER_CODES[] = { 0, 4, 2, 6, 3, 7, 1, 5, 6, 7, 5, 4 };

static void near pascal ADD_FIXUP_OF_KIND(char kind, SYMBOL symbol);
static char near pascal SEGMENT_OVERRIDE(struct Operand near *operand);
static int near pascal SEGMENT_CODE(char reg);
static int near pascal PUT_IMMEDIATE_FORM(int insn, struct Operation far *operation);
static void near pascal PUT_IMMEDIATE(int is_word);
static void near pascal PUT_MODRM(struct Operand near *operand, unsigned modrm);

#define BYTE_SIGNED(value) ((value) <= 127 && (value) >= -128)

void far pascal OBJ_PUT_CODE_BYTE(char value)
{
    if (CODE_BYTES.used >= CODE_BYTES.size)
        *(char far *) MK_FP(CODE_BYTES.segment, TABLE_EXTEND(&CODE_BYTES, 1)) = value;
    else {
        *(char far *) MK_FP(CODE_BYTES.segment, CODE_BYTES.used) = value;
        CODE_BYTES.used++;
    }
    SEGMENT(SELECTED_SEGMENT, size)++;
}

void far pascal OBJ_PUT_CODE_WORD(register unsigned value)
{
    if (CODE_BYTES.used + 1 >= CODE_BYTES.size)
        *(unsigned far *) MK_FP(CODE_BYTES.segment, TABLE_EXTEND(&CODE_BYTES, 2)) = value;
    else {
        *(unsigned far *) MK_FP(CODE_BYTES.segment, CODE_BYTES.used) = value;
        CODE_BYTES.used += 2;
    }
    SEGMENT(SELECTED_SEGMENT, size) += 2;
}

static int near pascal REGISTER_CODE(char reg)
{
    return REGISTER_CODES[reg];
}

/* a pointer to a virtual function points to such code: see ASM_VIRTUAL_CALL_THUNK */
void far pascal OBJ_VIRTUAL_CALL_THUNK(unsigned vtable_offset, unsigned slot, unsigned this_offset, register int far_this,
                                       register int far_vtable, int is_far)
{
    int modrm;

    OBJ_PUT_DATA_BYTE(0x8B);            /* MOV BX,SP */
    OBJ_PUT_DATA_BYTE(0xDC);
    OBJ_PUT_DATA_BYTE(0x36);            /* LES or MOV BX,SS:[BX+this_offset] */
    if (far_this)
        OBJ_PUT_DATA_BYTE(0xC4);
    else
        OBJ_PUT_DATA_BYTE(0x8B);
    this_offset += is_far ? 4 : 2;
    if (this_offset > 127) {
        OBJ_PUT_DATA_BYTE(0x9F);
        OBJ_PUT_DATA_BYTE(this_offset);
        OBJ_PUT_DATA_BYTE(this_offset >> 8);
    } else {
        OBJ_PUT_DATA_BYTE(0x5F);
        OBJ_PUT_DATA_BYTE(this_offset);
    }
    if (far_this)                       /* LES or MOV BX,[BX+vtable_offset] */
        OBJ_PUT_DATA_BYTE(0x26);
    if (far_vtable)
        OBJ_PUT_DATA_BYTE(0xC4);
    else
        OBJ_PUT_DATA_BYTE(0x8B);
    if (vtable_offset > 127) {
        OBJ_PUT_DATA_BYTE(0x8F);        /* only read in the code: this is CX; 9Fh would be BX as in the other two cases */
        OBJ_PUT_DATA_BYTE(vtable_offset);
        OBJ_PUT_DATA_BYTE(vtable_offset >> 8);
    } else if (vtable_offset) {
        OBJ_PUT_DATA_BYTE(0x5F);
        OBJ_PUT_DATA_BYTE(vtable_offset);
    } else
        OBJ_PUT_DATA_BYTE(0x1F);
    if (far_vtable)                     /* JMP [BX+slot] */
        OBJ_PUT_DATA_BYTE(0x26);
    modrm = is_far ? 8 : 0;
    OBJ_PUT_DATA_BYTE(0xFF);
    if (slot > 127) {
        OBJ_PUT_DATA_BYTE(modrm + 0xA7);
        OBJ_PUT_DATA_BYTE(slot);
        OBJ_PUT_DATA_BYTE(slot >> 8);
    } else if (slot) {
        OBJ_PUT_DATA_BYTE(modrm + 0x67);
        OBJ_PUT_DATA_BYTE(slot);
    } else
        OBJ_PUT_DATA_BYTE(modrm + 0x27);
}

void far pascal OBJ_DEFINE_LABEL(unsigned label)
{
    DEFINE_LABEL(label);
}

void far pascal OBJ_ADD_JUMP(int jump, unsigned target, int fixed)
{
    ADD_JUMP(jump, target, fixed);
}

static void near pascal ADD_OFFSET_FIXUP(SYMBOL symbol)
{
    ADD_FIXUP_OF_KIND(FIX_OFFSET, symbol);
}

static void near pascal ADD_FAR_CALL_FIXUP(SYMBOL symbol)
{
    ADD_FIXUP_OF_KIND(FIX_FAR_POINTER, symbol);
}

static void near pascal ADD_NEAR_CALL_FIXUP(SYMBOL symbol)
{
    ADD_FIXUP_OF_KIND(FIX_RELATIVE, symbol);
}

static void near pascal ADD_SEGMENT_FIXUP(SYMBOL symbol)
{
    ADD_FIXUP_OF_KIND(FIX_SEGMENT, symbol);
}

static void near pascal ADD_FIXUP_OF_KIND(char kind, SYMBOL symbol)
{
    ADD_FIXUP(kind, symbol);
}

/* see ASM_THIS_ADJUST_THUNK */
void far pascal OBJ_THIS_ADJUST_THUNK(SYMBOL thunk, SYMBOL function, int adjustment, register int is_far, int this_offset)
{
    OBJ_DEFINE_SYMBOL(thunk);
    OBJ_PUT_DATA_BYTE(0x8B);            /* MOV BX,SP */
    OBJ_PUT_DATA_BYTE(0xDC);
    OBJ_PUT_DATA_BYTE(0x36);            /* ADD SS:[BX+this_offset],adjustment */
    if (adjustment > 127 || adjustment < -128)
        OBJ_PUT_DATA_BYTE(0x81);
    else
        OBJ_PUT_DATA_BYTE(0x83);
    this_offset += is_far ? 4 : 2;
    if (this_offset > 127) {
        OBJ_PUT_DATA_BYTE(0x87);
        OBJ_PUT_DATA_BYTE(this_offset);
        OBJ_PUT_DATA_BYTE(this_offset >> 8);
    } else {
        OBJ_PUT_DATA_BYTE(0x47);
        OBJ_PUT_DATA_BYTE(this_offset);
    }
    if (adjustment > 127 || adjustment < -128) {
        OBJ_PUT_DATA_BYTE(adjustment);
        OBJ_PUT_DATA_BYTE(adjustment >> 8);
    } else
        OBJ_PUT_DATA_BYTE(adjustment);
    if (is_far) {
        OBJ_PUT_DATA_BYTE(0xEA);
        OBJ_PUT_FAR_ADDRESS(function, 0);
    } else {
        OBJ_PUT_DATA_BYTE(0xE9);
        ADD_RELOCATION(FIX_RELATIVE, function);
        OBJ_PUT_DATA_BYTE(0);
        OBJ_PUT_DATA_BYTE(0);
    }
}

/* see ASM_VIRTUAL_BASE_THUNK */
void far pascal OBJ_VIRTUAL_BASE_THUNK(SYMBOL thunk, SYMBOL function, int adjustment, register int is_far, int this_offset,
                                       register int far_this)
{
    OBJ_DEFINE_SYMBOL(thunk);
    OBJ_PUT_DATA_BYTE(0x8B);            /* MOV BX,SP */
    OBJ_PUT_DATA_BYTE(0xDC);
    OBJ_PUT_DATA_BYTE(0x36);            /* LES or MOV BX,SS:[BX+this_offset] */
    if (far_this)
        OBJ_PUT_DATA_BYTE(0xC4);
    else
        OBJ_PUT_DATA_BYTE(0x8B);
    this_offset += is_far ? 4 : 2;
    if (this_offset > 127) {
        OBJ_PUT_DATA_BYTE(0x9F);
        OBJ_PUT_DATA_BYTE(this_offset);
        OBJ_PUT_DATA_BYTE(this_offset >> 8);
    } else {
        OBJ_PUT_DATA_BYTE(0x5F);
        OBJ_PUT_DATA_BYTE(this_offset);
    }
    if (far_this)                       /* MOV AX,[BX-2] */
        OBJ_PUT_DATA_BYTE(0x26);
    OBJ_PUT_DATA_BYTE(0x8B);
    OBJ_PUT_DATA_BYTE(0x47);
    OBJ_PUT_DATA_BYTE(0xFE);
    OBJ_PUT_DATA_BYTE(0x05);            /* ADD AX,adjustment */
    OBJ_PUT_DATA_BYTE(adjustment);
    OBJ_PUT_DATA_BYTE(adjustment >> 8);
    OBJ_PUT_DATA_BYTE(0x8B);            /* MOV BX,SP */
    OBJ_PUT_DATA_BYTE(0xDC);
    OBJ_PUT_DATA_BYTE(0x36);            /* ADD SS:[BX+this_offset],AX */
    OBJ_PUT_DATA_BYTE(0x01);
    if (this_offset > 127) {
        OBJ_PUT_DATA_BYTE(0x87);
        OBJ_PUT_DATA_BYTE(this_offset);
        OBJ_PUT_DATA_BYTE(this_offset >> 8);
    } else {
        OBJ_PUT_DATA_BYTE(0x47);
        OBJ_PUT_DATA_BYTE(this_offset);
    }
    if (is_far) {
        OBJ_PUT_DATA_BYTE(0xEA);
        OBJ_PUT_FAR_ADDRESS(function, 0);
    } else {
        OBJ_PUT_DATA_BYTE(0xE9);
        ADD_RELOCATION(FIX_RELATIVE, function);
        OBJ_PUT_DATA_BYTE(0);
        OBJ_PUT_DATA_BYTE(0);
    }
}

/* the file is created, and an object file is the output from now on */
void far pascal OBJ_OPEN_OUTPUT(char far *source_name)
{
    static char path[80];

    STRING_COPY(path, OUTPUT_NAME);
    HOOKS = OBJ_HOOKS;
    if (!(CODE_OUTPUT_FLAGS & CODEF_PATH_GIVEN)) {
        STRING_APPEND(path, ".obj");
        OUTPUT_NAME = MALLOC(STRING_LENGTH(path) + 1);
        STRING_COPY(OUTPUT_NAME, path);
    }
    if (CREATE_OUTPUT(path) == -1)
        REPORT_FATAL(MSG_CANNOT_CREATE, path);
    OBJ_WRITE_MODULE_HEADER(source_name);
}

/* JMP CS:[BX+table] */
void far pascal OBJ_SWITCH_JUMP(unsigned label)
{
    OBJ_PUT_CODE_BYTE(0x2E);
    OBJ_PUT_CODE_BYTE(0xFF);
    OBJ_PUT_CODE_BYTE(0xA7);
    ADD_FIXUP_OF_KIND(FIX_NUMBER, (SYMBOL) (unsigned long) label);
    OBJ_PUT_CODE_WORD(0);
}

/* MOV BX,table */
void far pascal OBJ_LOAD_SWITCH_TABLE(unsigned label)
{
    OBJ_PUT_CODE_BYTE(0xBB);
    ADD_FIXUP_OF_KIND(FIX_NUMBER, (SYMBOL) (unsigned long) label);
    OBJ_PUT_CODE_WORD(0);
}

/* the segment of the data, in BP, or else in AX. A tiny program has no relocations, so it finds the number in its code. */
void far pascal OBJ_LOAD_DATA_SEGMENT(byte reg)
{
    if (MEMORY_MODEL == 0) {
        OBJ_PUT_CODE_BYTE(0x2E);
        OBJ_PUT_CODE_BYTE(0x8B);
        OBJ_PUT_CODE_BYTE((reg == REG_BP ? 0x28 : 0) + 6);
        ADD_OFFSET_FIXUP(DECLARE_NAMED_GLOBAL("DGROUP@", 1));
        OBJ_PUT_CODE_WORD(0);
    } else {
        OBJ_PUT_CODE_BYTE(reg == REG_BP ? 0xBD : 0xB8);
        ADD_FIXUP_OF_KIND(FIX_DATA_SEGMENT, 0);
        OBJ_PUT_CODE_WORD(0);
    }
}

/* the address behind the jump that comes next */
void far pascal OBJ_PUSH_RETURN_ADDRESS(void)
{
    if (TARGET_CPU == 0) {
        OBJ_PUT_CODE_BYTE(0xB9);
        ADD_FIXUP_OF_KIND(FIX_HERE, 0);
        OBJ_PUT_CODE_WORD(6);
        EMIT_INSN_REG(OP_PUSH_W, REG_CX);
    } else {
        OBJ_PUT_CODE_BYTE(0x68);
        ADD_FIXUP_OF_KIND(FIX_HERE, 0);
        OBJ_PUT_CODE_WORD(5);
    }
}

void far pascal OBJ_JUMP_CS_BX(int displacement)
{
    OBJ_PUT_CODE_BYTE(0x2E);
    OBJ_PUT_CODE_BYTE(0xFF);
    if (displacement < 128) {
        OBJ_PUT_CODE_BYTE(0x67);
        OBJ_PUT_CODE_BYTE(displacement);
    } else {
        OBJ_PUT_CODE_BYTE(0xA7);
        OBJ_PUT_CODE_WORD(displacement);
    }
}

/* a fixup to a name that the library of the emulator defines */
void far pascal ADD_NAMED_FIXUP(char near *name)
{
    ADD_FIXUP_OF_KIND(FIX_EMULATOR, DECLARE_NAMED_GLOBAL(name, 1));
}

/* the instruction with the operands FIRST_ASM_OPERAND and SECOND_ASM_OPERAND. The codes of an Operation are a byte that comes first
   (of 8087 instructions two bytes without operands), then the instruction's own code or what goes into its ModRM byte, then the
   code of another form. */
void far pascal OBJ_PUT_INSTRUCTION(register int insn)
{
    SYMBOL symbol;
    int code, modrm;
    char segment;
    register struct Operation near *operation;

    operation = &OPERATIONS[insn];
    segment = SEGMENT_OVERRIDE(&FIRST_ASM_OPERAND);
    if (segment == NO_REGISTER)
        segment = SEGMENT_OVERRIDE(&SECOND_ASM_OPERAND);
    if (!(operation->flags & OPF_FPU)) {
        if (segment != NO_REGISTER)
            OBJ_PUT_CODE_BYTE(SEGMENT_CODE(segment) + 0x26);
        if (operation->code)
            OBJ_PUT_CODE_BYTE(operation->code);
    }
    switch (insn) {
    case OP_NOP:
        OBJ_PUT_CODE_BYTE(0x90);
        break;
    case OP_DW_SEGMENT:
    case OP_DW_OFFSET:
        PUT_IMMEDIATE(1);
        break;
    case OP_DW_ADDRESS:
        OBJ_PUT_NEAR_ADDRESS(FIRST_ASM_OPERAND.symbol, FIRST_ASM_OPERAND.value, 0);
        break;
    case OP_DD_ADDRESS:
        OBJ_PUT_FAR_ADDRESS(FIRST_ASM_OPERAND.symbol, FIRST_ASM_OPERAND.value);
        break;
    case OP_DB:
        OBJ_PUT_CODE_BYTE(FIRST_ASM_OPERAND.value);
        break;
    case OP_INT:
        if (FIRST_ASM_OPERAND.value == 3)
            OBJ_PUT_CODE_BYTE(0xCC);
        else {
            OBJ_PUT_CODE_BYTE(0xCD);
            OBJ_PUT_CODE_BYTE(FIRST_ASM_OPERAND.value);
        }
        break;
    case OP_IN_B:
    case OP_IN_W:
        if (SECOND_ASM_OPERAND.kind == OPK_IMMEDIATE) {
            OBJ_PUT_CODE_BYTE(insn == OP_IN_B ? 0xE4 : 0xE5);
            OBJ_PUT_CODE_BYTE(SECOND_ASM_OPERAND.value);
        } else
            OBJ_PUT_CODE_BYTE(insn == OP_IN_B ? 0xEC : 0xED);
        break;
    case OP_OUT_B:
    case OP_OUT_W:
        if (FIRST_ASM_OPERAND.kind != OPK_REGISTER) {
            OBJ_PUT_CODE_BYTE(insn == OP_OUT_B ? 0xE6 : 0xE7);
            OBJ_PUT_CODE_BYTE(FIRST_ASM_OPERAND.value);
        } else
            OBJ_PUT_CODE_BYTE(insn == OP_OUT_B ? 0xEE : 0xEF);
        break;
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
    case OP_FCHS:
    case OP_FILD_W:
    case OP_FILD_D:
    case OP_FILD_Q:
    case OP_FISTP_W:
    case OP_FISTP_D:
    case OP_FISTP_Q:
    case OP_FIST_W:
    case OP_FIST_D:
    case OP_FIST_Q:
    case OP_FLD_FLT:
    case OP_FLD_DBL:
    case OP_FLD_LDBL:
    case OP_FST_FLT:
    case OP_FST_DBL:
    case OP_FSTP_FLT:
    case OP_FSTP_DBL:
    case OP_FSTP_LDBL:
    case OP_FCOMP_FLT:
    case OP_FCOMP_DBL:
    case OP_FCOMP_LDBL:
    case OP_FTST_FLT:
    case OP_FTST_DBL:
    case OP_FTST_LDBL:
    case OP_FLDZ:
    case OP_FLD1:
    case OP_FLD_ST:
    case OP_FFREE:
    case OP_FDECSTP:
    case OP_FSTSW:
    case OP_FPOP:
    case OP_FXCH:
    case OP_FABS:
        switch (segment) {
        case REG_DS:
            ADD_NAMED_FIXUP("FIARQQ");
            OBJ_PUT_CODE_BYTE(0x9B);
            ADD_NAMED_FIXUP("FJARQQ");
            OBJ_PUT_CODE_BYTE(0x3E);
            break;
        case REG_ES:
            ADD_NAMED_FIXUP("FIERQQ");
            OBJ_PUT_CODE_BYTE(0x9B);
            OBJ_PUT_CODE_BYTE(0x26);
            break;
        case REG_SS:
            ADD_NAMED_FIXUP("FISRQQ");
            OBJ_PUT_CODE_BYTE(0x9B);
            ADD_NAMED_FIXUP("FJSRQQ");
            OBJ_PUT_CODE_BYTE(0x36);
            break;
        case REG_CS:
            ADD_NAMED_FIXUP("FICRQQ");
            OBJ_PUT_CODE_BYTE(0x9B);
            ADD_NAMED_FIXUP("FJCRQQ");
            OBJ_PUT_CODE_BYTE(0x2E);
            break;
        default:
            ADD_NAMED_FIXUP("FIDRQQ");
            OBJ_PUT_CODE_BYTE(0x9B);
        }
        if (FIRST_ASM_OPERAND.kind == OPK_NONE)
            OBJ_PUT_CODE_WORD(operation->code);
        else if (FIRST_ASM_OPERAND.kind == OPK_REGISTER) {
            if (SECOND_ASM_OPERAND.kind == OPK_REGISTER)
                OBJ_PUT_CODE_WORD(operation->code - 0x100 + (FIRST_ASM_OPERAND.base << 8));
            else
                OBJ_PUT_CODE_WORD(operation->second_code + (FIRST_ASM_OPERAND.base << 8));
        } else {
            OBJ_PUT_CODE_BYTE(operation->third_code);
            PUT_MODRM(&FIRST_ASM_OPERAND, operation->third_code >> 8);
        }
        break;
    case OP_FWAIT:
        ADD_NAMED_FIXUP("FIWRQQ");
        OBJ_PUT_CODE_WORD(0x9B90);
        break;
    case OP_ENTER:
        OBJ_PUT_CODE_WORD(SECOND_ASM_OPERAND.value);
        OBJ_PUT_CODE_BYTE(0);
        break;
    case OP_DEC_B:
        OBJ_PUT_CODE_BYTE(0xFE);
        PUT_MODRM(&FIRST_ASM_OPERAND, 8);
        break;
    case OP_DEC_W:
        if (FIRST_ASM_OPERAND.kind == OPK_REGISTER)
            OBJ_PUT_CODE_BYTE(REGISTER_CODE(FIRST_ASM_OPERAND.base) + 0x48);
        else {
            OBJ_PUT_CODE_BYTE(0xFF);
            PUT_MODRM(&FIRST_ASM_OPERAND, 8);
        }
        break;
    case OP_INC_B:
        OBJ_PUT_CODE_BYTE(0xFE);
        PUT_MODRM(&FIRST_ASM_OPERAND, 0);
        break;
    case OP_INC_W:
        if (FIRST_ASM_OPERAND.kind == OPK_REGISTER)
            OBJ_PUT_CODE_BYTE(REGISTER_CODE(FIRST_ASM_OPERAND.base) + 0x40);
        else {
            OBJ_PUT_CODE_BYTE(0xFF);
            PUT_MODRM(&FIRST_ASM_OPERAND, 0);
        }
        break;
    case OP_POPF:
        STACK_DEPTH -= 2;
        break;
    case OP_PUSHF:
        STACK_DEPTH += 2;
        break;
    case OP_POP:
        STACK_DEPTH -= 2;
        if (FIRST_ASM_OPERAND.kind == OPK_REGISTER) {
            if (FIRST_ASM_OPERAND.base >= REG_ES && FIRST_ASM_OPERAND.base <= REG_SS)
                OBJ_PUT_CODE_BYTE(SEGMENT_CODE(FIRST_ASM_OPERAND.base) + 7);
            else
                OBJ_PUT_CODE_BYTE(REGISTER_CODE(FIRST_ASM_OPERAND.base) + 0x58);
        } else {
            OBJ_PUT_CODE_BYTE(0x8F);
            PUT_MODRM(&FIRST_ASM_OPERAND, 0);
        }
        break;
    case OP_PUSH_W:
        STACK_DEPTH += 2;
        if (FIRST_ASM_OPERAND.kind == OPK_REGISTER) {
            if (FIRST_ASM_OPERAND.base >= REG_ES && FIRST_ASM_OPERAND.base <= REG_SS)
                OBJ_PUT_CODE_BYTE(SEGMENT_CODE(FIRST_ASM_OPERAND.base) + 6);
            else
                OBJ_PUT_CODE_BYTE(REGISTER_CODE(FIRST_ASM_OPERAND.base) + 0x50);
        } else if (FIRST_ASM_OPERAND.kind == OPK_IMMEDIATE) {
            code = FIRST_ASM_OPERAND.value;
            if (BYTE_SIGNED(FIRST_ASM_OPERAND.value)) {
                OBJ_PUT_CODE_BYTE(0x6A);
                OBJ_PUT_CODE_BYTE(code);
            } else {
                OBJ_PUT_CODE_BYTE(0x68);
                OBJ_PUT_CODE_WORD(code);
            }
        } else if (FIRST_ASM_OPERAND.kind == OPK_OFFSET || FIRST_ASM_OPERAND.kind == OPK_SEGMENT) {
            OBJ_PUT_CODE_BYTE(0x68);
            SECOND_ASM_OPERAND = FIRST_ASM_OPERAND;
            PUT_IMMEDIATE(0);
        } else {
            OBJ_PUT_CODE_BYTE(0xFF);
            PUT_MODRM(&FIRST_ASM_OPERAND, 0x30);
        }
        break;
    case OP_NEG_B:
    case OP_NEG_W:
    case OP_NOT_B:
    case OP_NOT_W:
        PUT_MODRM(&FIRST_ASM_OPERAND, operation->second_code);
        break;
    case OP_IMUL_W_CONST:
        code = SECOND_ASM_OPERAND.value;
        if (BYTE_SIGNED(SECOND_ASM_OPERAND.value)) {
            OBJ_PUT_CODE_BYTE(0x6B);
            OBJ_PUT_CODE_BYTE((REGISTER_CODE(THIRD_ASM_OPERAND.base) << 3) + REGISTER_CODE(FIRST_ASM_OPERAND.base) + 0xC0);
            OBJ_PUT_CODE_BYTE(code);
        } else {
            OBJ_PUT_CODE_BYTE(0x69);
            OBJ_PUT_CODE_BYTE((REGISTER_CODE(THIRD_ASM_OPERAND.base) << 3) + REGISTER_CODE(FIRST_ASM_OPERAND.base) + 0xC0);
            OBJ_PUT_CODE_WORD(code);
        }
        break;
    case OP_IMUL_B:
    case OP_IDIV_B:
    case OP_IDIV_W:
    case OP_DIV_B:
    case OP_DIV_W:
    case OP_MOD_B:
    case OP_MOD_W:
    case OP_IMOD_B:
    case OP_IMOD_W:
        PUT_MODRM(&SECOND_ASM_OPERAND, operation->second_code);
        break;
    case OP_IMUL_W:
        if (FIRST_ASM_OPERAND.kind == OPK_IMMEDIATE) {
            code = FIRST_ASM_OPERAND.value;
            if (BYTE_SIGNED(FIRST_ASM_OPERAND.value)) {
                OBJ_PUT_CODE_BYTE(0x6B);
                OBJ_PUT_CODE_BYTE(0xC0);
                OBJ_PUT_CODE_BYTE(code);
            } else {
                OBJ_PUT_CODE_BYTE(0x69);
                OBJ_PUT_CODE_BYTE(0xC0);
                OBJ_PUT_CODE_WORD(code);
            }
        } else {
            OBJ_PUT_CODE_BYTE(0xF7);
            PUT_MODRM(&SECOND_ASM_OPERAND, operation->second_code);
        }
        break;
    case OP_MOV_B:
        if (SECOND_ASM_OPERAND.kind == OPK_IMMEDIATE) {
            if (FIRST_ASM_OPERAND.kind == OPK_REGISTER)
                OBJ_PUT_CODE_BYTE(REGISTER_CODE(FIRST_ASM_OPERAND.base) + 0xB0);
            else {
                OBJ_PUT_CODE_BYTE(0xC6);
                PUT_MODRM(&FIRST_ASM_OPERAND, 0);
            }
            PUT_IMMEDIATE(0);
            break;
        }
        code = 0x88;
        if (FIRST_ASM_OPERAND.kind == OPK_REGISTER) {
            if (SECOND_ASM_OPERAND.kind == OPK_REGISTER && SECOND_ASM_OPERAND.base >= REG_ES && SECOND_ASM_OPERAND.base <= REG_SS) {
                OBJ_PUT_CODE_BYTE(0x8C);
                PUT_MODRM(&FIRST_ASM_OPERAND, SEGMENT_CODE(SECOND_ASM_OPERAND.base));
                break;
            }
            if (FIRST_ASM_OPERAND.base == REG_AX && SECOND_ASM_OPERAND.kind != OPK_REGISTER && SECOND_ASM_OPERAND.base == NO_REGISTER
                && SECOND_ASM_OPERAND.index == NO_REGISTER) {
                PUT_MODRM(&SECOND_ASM_OPERAND, 0x9A);   /* with the 6 that it adds A0h: MOV AL,address */
                break;
            }
            code += 2;
            modrm = REGISTER_CODE(FIRST_ASM_OPERAND.base) << 3;
        } else {
            if (SECOND_ASM_OPERAND.base == REG_AX && FIRST_ASM_OPERAND.base == NO_REGISTER && FIRST_ASM_OPERAND.index == NO_REGISTER) {
                PUT_MODRM(&FIRST_ASM_OPERAND, 0x9C);
                break;
            }
            modrm = REGISTER_CODE(SECOND_ASM_OPERAND.base) << 3;
            SECOND_ASM_OPERAND = FIRST_ASM_OPERAND;
        }
        OBJ_PUT_CODE_BYTE(code);
        PUT_MODRM(&SECOND_ASM_OPERAND, modrm);
        break;
    case OP_MOV_W:
        if (SECOND_ASM_OPERAND.kind == OPK_IMMEDIATE || SECOND_ASM_OPERAND.kind == OPK_OFFSET || SECOND_ASM_OPERAND.kind == OPK_SEGMENT) {
            if (FIRST_ASM_OPERAND.kind == OPK_REGISTER) {
                code = REGISTER_CODE(FIRST_ASM_OPERAND.base) + 0xB8;
                OBJ_PUT_CODE_BYTE(code);
            } else {
                OBJ_PUT_CODE_BYTE(0xC7);
                PUT_MODRM(&FIRST_ASM_OPERAND, 0);
            }
            PUT_IMMEDIATE(1);
            break;
        }
        code = 0x89;
        if (FIRST_ASM_OPERAND.kind == OPK_REGISTER) {
            if (FIRST_ASM_OPERAND.base >= REG_ES && FIRST_ASM_OPERAND.base <= REG_SS) {
                OBJ_PUT_CODE_BYTE(0x8E);
                PUT_MODRM(&SECOND_ASM_OPERAND, SEGMENT_CODE(FIRST_ASM_OPERAND.base));
                break;
            }
            if (SECOND_ASM_OPERAND.kind == OPK_REGISTER && SECOND_ASM_OPERAND.base >= REG_ES && SECOND_ASM_OPERAND.base <= REG_SS) {
                OBJ_PUT_CODE_BYTE(0x8C);
                PUT_MODRM(&FIRST_ASM_OPERAND, SEGMENT_CODE(SECOND_ASM_OPERAND.base));
                break;
            }
            if (FIRST_ASM_OPERAND.base == REG_AX && SECOND_ASM_OPERAND.kind != OPK_REGISTER && SECOND_ASM_OPERAND.base == NO_REGISTER
                && SECOND_ASM_OPERAND.index == NO_REGISTER) {
                PUT_MODRM(&SECOND_ASM_OPERAND, 0x9B);
                break;
            }
            code += 2;
            modrm = REGISTER_CODE(FIRST_ASM_OPERAND.base) << 3;
        } else {
            if (SECOND_ASM_OPERAND.base >= REG_ES && SECOND_ASM_OPERAND.base <= REG_SS) {
                OBJ_PUT_CODE_BYTE(0x8C);
                PUT_MODRM(&FIRST_ASM_OPERAND, SEGMENT_CODE(SECOND_ASM_OPERAND.base));
                break;
            }
            if (SECOND_ASM_OPERAND.base == REG_AX && FIRST_ASM_OPERAND.base == NO_REGISTER && FIRST_ASM_OPERAND.index == NO_REGISTER) {
                PUT_MODRM(&FIRST_ASM_OPERAND, 0x9D);
                break;
            }
            modrm = REGISTER_CODE(SECOND_ASM_OPERAND.base) << 3;
            SECOND_ASM_OPERAND = FIRST_ASM_OPERAND;
        }
        OBJ_PUT_CODE_BYTE(code);
        PUT_MODRM(&SECOND_ASM_OPERAND, modrm);
        break;
    case OP_TEST_B:
    case OP_TEST_W:
        if (PUT_IMMEDIATE_FORM(insn, operation))
            break;
        OBJ_PUT_CODE_BYTE(operation->second_code);
        if (FIRST_ASM_OPERAND.kind == OPK_REGISTER)
            PUT_MODRM(&SECOND_ASM_OPERAND, REGISTER_CODE(FIRST_ASM_OPERAND.base) << 3);
        else
            PUT_MODRM(&FIRST_ASM_OPERAND, REGISTER_CODE(SECOND_ASM_OPERAND.base) << 3);
        break;
    case OP_ADD_B_CARRY:
    case OP_ADD_W_CARRY:
    case OP_ADD_B:
    case OP_ADD_W:
    case OP_ADC_B:
    case OP_ADC_W:
    case OP_SUB_B_CARRY:
    case OP_SUB_W_CARRY:
    case OP_SUB_B:
    case OP_SUB_W:
    case OP_SBB_B:
    case OP_SBB_W:
    case OP_AND_B:
    case OP_AND_W:
    case OP_OR_B:
    case OP_OR_W:
    case OP_XOR_B:
    case OP_XOR_W:
    case OP_CMP_B:
    case OP_CMP_W:
    case OP_XCHG:
        if (PUT_IMMEDIATE_FORM(insn, operation))
            break;
        code = operation->second_code;
        if (FIRST_ASM_OPERAND.kind == OPK_REGISTER) {
            OBJ_PUT_CODE_BYTE(code + 2);
            PUT_MODRM(&SECOND_ASM_OPERAND, REGISTER_CODE(FIRST_ASM_OPERAND.base) << 3);
        } else {
            OBJ_PUT_CODE_BYTE(code);
            PUT_MODRM(&FIRST_ASM_OPERAND, REGISTER_CODE(SECOND_ASM_OPERAND.base) << 3);
        }
        break;
    case OP_LEA:
    case OP_LDS:
    case OP_LES:
        PUT_MODRM(&SECOND_ASM_OPERAND, REGISTER_CODE(FIRST_ASM_OPERAND.base) << 3);
        break;
    case OP_SHL_B:
    case OP_SHL_W:
    case OP_SHR_B:
    case OP_SHR_W:
    case OP_SAR_B:
    case OP_SAR_W:
    case OP_RCR_W:
    case OP_RCL_W:
    case OP_ROL_W:
    case OP_ROR_W:
        if (SECOND_ASM_OPERAND.kind == OPK_IMMEDIATE && SECOND_ASM_OPERAND.value != 1)
            code = 0xC0;
        else {
            code = 0xD0;
            if (SECOND_ASM_OPERAND.kind != OPK_IMMEDIATE)
                code += 2;
        }
        OBJ_PUT_CODE_BYTE(code + operation->second_code);
        PUT_MODRM(&FIRST_ASM_OPERAND, operation->third_code);
        if (SECOND_ASM_OPERAND.kind == OPK_IMMEDIATE && SECOND_ASM_OPERAND.value != 1)
            OBJ_PUT_CODE_BYTE(SECOND_ASM_OPERAND.value);
        break;
    case OP_RETF:
    case OP_RET:
        if (SECOND_ASM_OPERAND.kind != OPK_NONE) {
            OBJ_PUT_CODE_BYTE(operation->second_code);
            OBJ_PUT_CODE_WORD(SECOND_ASM_OPERAND.value);
        } else
            OBJ_PUT_CODE_BYTE(operation->third_code);
        break;
    case OP_CALL_NEAR_PTR:
    case OP_CALL_FAR_PTR:
        if (FIRST_ASM_OPERAND.kind == OPK_REGISTER)
            OBJ_PUT_CODE_BYTE(REGISTER_CODE(FIRST_ASM_OPERAND.base) + 0xD0);
        else
            PUT_MODRM(&FIRST_ASM_OPERAND, operation->second_code);
        break;
    case OP_CALL_NEAR:
        symbol = FIRST_ASM_OPERAND.symbol;
        OBJ_PUT_CODE_BYTE(0xE8);
        ADD_NEAR_CALL_FIXUP(symbol);
        OBJ_PUT_CODE_WORD(0);
        break;
    case OP_CALL_FAR:
        symbol = FIRST_ASM_OPERAND.symbol;
        if (MEMORY_MODEL && (!symbol || SYMBOL_CLASS(FIRST_ASM_OPERAND.symbol) == SC_EXTERN || SYMBOL_SEGMENT(symbol) != CODE_FUNCTION.segment)) {
            OBJ_PUT_CODE_BYTE(0x9A);
            ADD_FAR_CALL_FIXUP(symbol);
            OBJ_PUT_CODE_WORD(0);
            OBJ_PUT_CODE_WORD(0);
        } else {
            OBJ_PUT_CODE_BYTE(0x0E);
            OBJ_PUT_CODE_BYTE(0xE8);
            ADD_NEAR_CALL_FIXUP(symbol);
            OBJ_PUT_CODE_WORD(0);
        }
        break;
    }
}

static char near pascal SEGMENT_OVERRIDE(register struct Operand near *operand)
{
    if (operand->kind == OPK_MEMORY)
        return operand->segment;
    else
        return NO_REGISTER;
}

/* a segment register as bits 3 and 4 of a byte; 26h more is the prefix, 6 more PUSH */
static int near pascal SEGMENT_CODE(char reg)
{
    switch (reg) {
    case REG_ES:
        return 0;
    case REG_SS:
        return 0x10;
    case REG_DS:
        return 0x18;
    case REG_CS:
        return 8;
    default:
        return 8;
    }
}

/* the instruction, when its second operand is a constant; 0 when that is something else */
static int near pascal PUT_IMMEDIATE_FORM(int insn, struct Operation far *operation)
{
    int form;

    switch (SECOND_ASM_OPERAND.kind) {
    case OPK_OFFSET:
    case OPK_SEGMENT:
    case OPK_IMMEDIATE:
        /* match: the same test twice, perhaps once for AX and once for AL, which have the same number */
        if (FIRST_ASM_OPERAND.kind == OPK_REGISTER && (FIRST_ASM_OPERAND.base == REG_AX || FIRST_ASM_OPERAND.base == REG_AX)) {
            OBJ_PUT_CODE_BYTE(operation->third_code);
            form = operation->second_code & 1;
        } else {
            form = SECOND_ASM_OPERAND.value & 0xFF80;
            if (SECOND_ASM_OPERAND.kind == OPK_IMMEDIATE && (operation->flags & 0x8000L) && (form == 0 || form == -128))
                form = 2;               /* a byte that is made a word with its sign */
            else
                form = 0;
            form = form + (operation->second_code & 1);
            if (insn >= OP_TEST_B) {
                OBJ_PUT_CODE_BYTE(form + 0xF6);
                PUT_MODRM(&FIRST_ASM_OPERAND, 0);
            } else {
                OBJ_PUT_CODE_BYTE(form + 0x80);
                PUT_MODRM(&FIRST_ASM_OPERAND, operation->second_code & 0xFFFE);
            }
        }
        PUT_IMMEDIATE(form);
        return 1;
    }
    return 0;
}

/* the constant SECOND_ASM_OPERAND; a number is a byte unless is_word is 1 */
static void near pascal PUT_IMMEDIATE(int is_word)
{
    switch (SECOND_ASM_OPERAND.kind) {
    case OPK_IMMEDIATE:
        OBJ_PUT_CODE_BYTE(SECOND_ASM_OPERAND.value);
        if (is_word == 1)
            OBJ_PUT_CODE_BYTE(SECOND_ASM_OPERAND.value >> 8);
        break;
    case OPK_OFFSET:
        ADD_OFFSET_FIXUP(SECOND_ASM_OPERAND.symbol);
        OBJ_PUT_CODE_WORD(SECOND_ASM_OPERAND.value);
        break;
    case OPK_MEMORY:
        if (SECOND_ASM_OPERAND.symbol)
            ADD_OFFSET_FIXUP(SECOND_ASM_OPERAND.symbol);
        OBJ_PUT_CODE_WORD(SECOND_ASM_OPERAND.value);
        break;
    default:
        ADD_SEGMENT_FIXUP(SECOND_ASM_OPERAND.symbol);
        OBJ_PUT_CODE_WORD(0);
    }
}

/* the ModRM byte for an operand and its displacement; 'modrm' has the other register or more of the instruction */
static void near pascal PUT_MODRM(register struct Operand near *operand, unsigned modrm)
{
    unsigned mod;

    if (operand->kind == OPK_REGISTER) {
        OBJ_PUT_CODE_BYTE(REGISTER_CODE(operand->base) + modrm + 0xC0);
        return;
    }
    if (operand->base == NO_REGISTER && operand->index == NO_REGISTER) {
        modrm += 6;
        mod = 0x80;
    } else {
        if (operand->symbol || operand->value > 127 || operand->value < -128)
            mod = 0x80;
        else if (operand->value)
            mod = 0x40;
        else if (operand->base == REG_BP && operand->index == NO_REGISTER)
            mod = 0x40;
        else
            mod = 0;
        modrm |= mod;
        if (operand->index == REG_DI)
            modrm |= 1;
        if (operand->base == REG_BP)
            modrm |= 2;
        if (operand->index == NO_REGISTER || operand->base == NO_REGISTER) {
            modrm |= 4;
            if (operand->base == REG_BX)
                modrm |= 3;
        }
    }
    OBJ_PUT_CODE_BYTE(modrm);
    if (mod == 0x80) {
        if (operand->symbol)
            ADD_OFFSET_FIXUP(operand->symbol);
        OBJ_PUT_CODE_WORD(operand->value);
    } else if (mod == 0x40)
        OBJ_PUT_CODE_BYTE(operand->value);
}

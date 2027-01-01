/* CODE.H: the code of a function between the parser and the object file. The records lie in segments of their own, which grow;
   a record is known by its offset there. */
#ifndef CODE_H
#define CODE_H
#include "TREES.H"
#include "CPP.H"
#include "COMPILER.H"
#include "OPCODE.H"

#ifndef MK_FP
#define MK_FP(segment, offset) ((void _seg *) (segment) + (void near *) (offset))
#endif
/* a field of a record in a table. The place of the field is reckoned first: the code shows that Borland's did that, too. */
#define FIELD(table, type, record, field) \
    (*((void _seg *) (table).segment + &((struct type near *) (record))->field))

/* TABLE.C: a segment that grows, for records of one kind */
struct Table {
    unsigned segment;
    unsigned size;                      /* how large the segment is */
    unsigned used;
    unsigned free;                      /* the first record that was given back; its first word is the next one */
};
unsigned far pascal TABLE_NEW(struct Table far *table, unsigned size);     /* a used record, or a new one */
unsigned far pascal TABLE_EXTEND(struct Table far *table, unsigned size);  /* always at the end */
void far pascal TABLE_FREE(struct Table far *table, unsigned record);
void far pascal NEWBLOCK(struct Table far *table, unsigned size);        /* 5:000C: its first memory */

/* Operations. Number n has its parts at 2 * n in five segments; NEXT_OPERATION is the number of the next one. The operands are
   numbers of other operations, a variable, or a value, as the flags of OPERATIONS say. */
extern struct Table TABLE_8159, TABLE_80CA;             /* not known yet */
extern struct Table OPCODES, RIGHT_OPERANDS, OP_REGISTERS, LEFT_OPERANDS, OP_FLAG_WORDS;
extern unsigned NEXT_OPERATION;
extern unsigned FPU_SLOT_MASK;                                  /* 813F: places of the 8087 that variables have; always 0 (probably) */
#define OPCODE(op)      (*(unsigned far *) MK_FP(OPCODES.segment, op))
#define LEFT(op)        (*(unsigned far *) MK_FP(LEFT_OPERANDS.segment, op))
#define RIGHT(op)       (*(unsigned far *) MK_FP(RIGHT_OPERANDS.segment, op))
#define OP_REGISTER(op) (*(unsigned far *) MK_FP(OP_REGISTERS.segment, op))
#define OP_REG(op)      (*(byte far *) MK_FP(OP_REGISTERS.segment, op))         /* its low byte: REG_... */
#define OP_REG_CLASS(op) (*(byte far *) MK_FP(OP_REGISTERS.segment, (op) + 1))  /* its high byte */
#define OP_FLAGS(op)    (*(unsigned far *) MK_FP(OP_FLAG_WORDS.segment, op))

struct Operation {
    char near *mnemonic;
    signed char length;
    unsigned long flags;                /* 3h: OPF_... */
    byte result_size;                   /* 7h: OPS_... */
    byte operand_size;
    byte left_class, right_class, result_class;     /* 9h: which registers */
    byte wC;
    unsigned code;                      /* Dh: what these mean depends on the instruction; see ASMCODE.C */
    unsigned second_code;               /* Fh */
    unsigned third_code;                /* 11h */
};
extern struct Operation OPERATIONS[];

/* the operations that have a value: one, or two for a value of two words */
struct Value {
    unsigned low, high;
};

/* Blocks: pieces of code without a jump or a label inside, and what begins and ends a scope. A block has its parts at the same
   offset in three segments. */
extern struct Table BLOCKS, BLOCK_DATA, BLOCK_INFOS;
struct Block {
    int kind;                           /* BLOCK_... */
    unsigned flags;                     /* 2h: BLOCKF_... */
    unsigned first;                     /* 4h: the number of its first operation; of a scope's the registers in use in it */
    unsigned count;                     /* 6h: of operations */
    unsigned jump;                      /* 8h: JUMP_..., at its end */
    unsigned next, previous;            /* Ah */
    unsigned target;                    /* Eh: of the jump; of a scope's start the scope around it, of its end its start */
};
struct BlockData {
    unsigned w0, w2;
    void far *data;                     /* 4h: a scope, the cases of a switch, or the text of an asm statement */
    unsigned used_registers;            /* 8h: by the scope */
    unsigned fragment;                  /* Ah: its first piece of finished code; FFFFh for none */
    unsigned wC, wE;
};
struct BlockInfo {
    unsigned weight;                    /* how often it runs, as a guess from the loops around it */
    unsigned w2, w4, w6, w8;
    union {
        struct {
            unsigned inner, sibling;    /* Ah: scopes: the first one inside, the next one beside it */
        } scope;
        struct Value selector;          /* of a switch */
    } u;
    unsigned wE;
};
#define BLOCK(block, field)         FIELD(BLOCKS, Block, block, field)
#define BLOCK_EXTRA(block, field)   FIELD(BLOCK_DATA, BlockData, block, field)
#define BLOCK_INFO(block, field)    FIELD(BLOCK_INFOS, BlockInfo, block, field)
#define BLOCK_SIZE      0x10

/* the function in work */
struct CodeFunction {
    SYMBOL symbol;
    int segment;                        /* 4h */
    int file, line;                     /* 6h: where it starts */
    unsigned long position;             /* Ah */
    unsigned first_block, last_block;   /* Eh */
    unsigned return_label;              /* 12h */
    unsigned locals_size;               /* 14h */
    unsigned w16;
    unsigned header_size;               /* 18h: what lies between BP and the parameters, as 2.0's FRAME_HEADER_SIZE (probably) */
    unsigned outer_scope;               /* 1Ah: the block where its first scope starts */
    TYPE result;                        /* 1Ch */
    struct Param far *params;           /* 20h */
    byte convention;                    /* 24h */
    unsigned flags;                     /* 25h */
    unsigned w27;
};
extern struct CodeFunction CODE_FUNCTION;
extern unsigned FUNCTION_NUMBER;        /* 8135 */
extern unsigned CURRENT_BLOCK;          /* 8137: operations go to it */
extern unsigned USED_REGISTERS, CLAIMED_REGISTERS;      /* 813B */
extern unsigned CURRENT_SCOPE_BLOCK;    /* 8147 */
extern unsigned THIS_VARIABLE;          /* 81E2 */

/* FLOWBLK.C */
unsigned far pascal NEW_LABEL(void);
unsigned far pascal NEW_ASM_BLOCK(char far *text, int unused, int file, unsigned line);
unsigned far pascal NEW_SWITCH_BLOCK(EXPR selector, int file, int line, int end_file, int end_line);
void far pascal SET_SWITCH_CASES(unsigned chain, unsigned default_label, void far *cases);
unsigned far pascal NEW_EXPRESSION_BLOCK(EXPR value, int file, int line, int end_file, int end_line);
unsigned far pascal NEW_JUMP_BLOCK(unsigned target, int file, int line, int end_file, int end_line);
unsigned far pascal NEW_RETURN_BLOCK(EXPR value, int file, int line, int end_file, int end_line);
unsigned far pascal NEW_BRANCH_BLOCK(int sense, EXPR condition, unsigned target, int file, int line, int end_file, int end_line);
void far pascal INSERT_BLOCK_CHAIN(unsigned after, unsigned chain, unsigned weight);
unsigned far pascal INSERT_BLOCK_BEFORE(unsigned block, unsigned inserted);
void far pascal MARK_BLOCK_1(unsigned block);
void far pascal KEEP_BLOCK_APART(unsigned block);
EXPR far pascal COUNT_NEEDED_REGISTERS(EXPR expr);
void far pascal JOIN_BLOCK_CHAINS(unsigned first, unsigned second);
void far pascal GENERATE_FUNCTION(int file, int line);

unsigned far pascal NEW_BLOCK(void);

int cdecl __abs__(int number);           /* the compiler makes code for it */
#define abs(number) __abs__(number)

/* what COUNT_NEEDED_REGISTERS says of an expression: how many registers it takes (less than 0: the left operand comes first),
   and of an argument the register where it goes: its number + 1 (less than 0: its value is there already, 0: on the stack) */
#define NEEDED_REGISTERS(node)  (*(signed char far *) &(node)->w6)
#define ARGUMENT_REGISTER(node) (((signed char far *) &(node)->w6)[1])

/* CGEXPR.C */
struct Value far pascal GENERATE_EXPRESSION(EXPR expr, int want_value);
void far pascal GENERATE_RETURN_VALUE(EXPR value);
void far pascal EMIT_TEST_ZERO(EXPR node);
signed char far pascal SEGMENT_REGISTER_CODE(int segment);
void far pascal EMIT_COMPARE(EXPR node, unsigned target);
void far pascal GENERATE_STACK_CHECK(void);
int far pascal PUSH_STRUCT_VALUE(EXPR node);
int far pascal IS_SIMPLE_ADDRESS(EXPR node);
int far pascal NEEDS_OTHER_SEGMENT(EXPR node);
void far pascal EMIT_HELPER_CALL(char near *name, unsigned registers);
void far pascal EMIT_OPERATOR_HELPER(EXPR node);

/* CGOPER.C and EXPROPS (probably CODEOP.C) */
struct Value far pascal GENERATE_OPERATOR(EXPR node);          /* 2:154C */
int far pascal CODE_OP_FOR_NODE(EXPR node);                     /* 53:1DA3 */
extern byte LEAF_OPCODE_KIND_OFFSET[];                          /* 4F75: from OP_VAR_B on, by TK_... */
extern byte OPER_OPCODE_KIND_OFFSET[];                          /* 4F8B: the same for other operations */
int far pascal POWER_OF_TWO(unsigned long number);              /* less than 0 when it is not a power of 2 */

/* BITFIELD.C */
struct Value far pascal GENERATE_BITFIELD_LOAD(EXPR node);
struct Value far pascal GENERATE_BITFIELD_STORE(EXPR field, EXPR source, int want_value);
struct Value far pascal GENERATE_BITFIELD_OP_ASSIGN(EXPR node, int want_value);
struct Value far pascal GENERATE_BITFIELD_INC_DEC(EXPR node, int want_value);

/* CGCALL.C */
struct Value far pascal GENERATE_CALL(EXPR node, int want_value);

/* INTRINS.C */
void far pascal LOAD_DESTINATION(struct Value address);        /* ES:DI */
int far pascal LOAD_SOURCE(struct Value address);              /* DS:SI; not 0 when DS was pushed */
int far pascal LOAD_COUNT(unsigned count);                     /* CX, in words; 1 a byte is left, -1 perhaps one */
void far pascal EMIT_STRING_MOVE(int operation, int odd);
int far pascal IS_STRING_CONSTANT(EXPR node);
struct Value far pascal GENERATE_INTRINSIC_CALL(EXPR call, int want_value);

/* SAVEREGS.C: the 8087 */
int far pascal SWAP_OPERAND_OPCODE(int op);
unsigned far pascal GEN_FPU_BINARY_OP(EXPR node, unsigned left, unsigned right);
void far pascal GEN_FPU_COMPARE(unsigned left, unsigned right);
unsigned far pascal GEN_FPU_STORE(unsigned target, unsigned source);
unsigned far pascal PUSH_FLOAT_ARGUMENT(EXPR node);
unsigned far pascal GEN_FLOAT_POSTINC_DEC(EXPR node, int want_value);
unsigned far pascal EMIT_FLOAT_CONSTANT(EXPR node);
void far pascal RESOLVE_STACK_BALANCE(void);
void far pascal RESET_TEMP_POOL(void);
unsigned far pascal FLOAT_TEMP_NODE(int kind, unsigned offset);
void far pascal SPILL_EVAL_STACK_TO_TEMPS(unsigned op_index);
unsigned far pascal FPU_STACK_OPERAND_OR_ZERO(unsigned op);
void far pascal POP_EVAL_STACK_OPERANDS(unsigned slot, unsigned op_index);
void far pascal PUSH_EVAL_STACK(unsigned op);
void far pascal SET_FPU_DEPTH(unsigned slot);
int far pascal FREE_FPU_REGISTERS(void);
void far pascal EMIT_FPU_OP_ON_OPERAND(unsigned insn, unsigned operand);
int far pascal REMAP_JUMP_KIND(unsigned kind);
void far pascal EMIT_FPU_SLOT_FILLS(void);
void far pascal EMIT_FPU_SLOT_DROPS(int returns_real);

/* what must happen to registers before an operation; in the order of the operations. A block knows where its first record is:
   BlockData.w2 */
struct RegisterHistory {
    byte action;                        /* HIST_... */
    byte w1;
    byte register_;                     /* 2h: REG_..., or whether the next instruction gets its operands the other way round */
    unsigned operation;                 /* 3h: before this one; of those after the last one of a block, less than 0 */
    unsigned value;                     /* 5h: the operation with the value */
    unsigned partner;                   /* 7h: another register, or a variable */
};
extern struct Table REGISTER_HISTORY;                           /* 80EA */
#define HISTORY(record, field)  FIELD(REGISTER_HISTORY, RegisterHistory, record, field)

/* FRAME.C (the names are those of 2.0) */
void far pascal ASSIGN_LOCAL_OFFSETS(unsigned scope, int offset, int large);   /* 57:0E77 */
void far pascal ASSIGN_PARAM_OFFSETS(void);                     /* 57:1158 */

/* EMITINSN.C (the names are those of 2.0) */
void far pascal EMIT_INSN_NO_OPERANDS(int insn);                /* 60:0000 */
void far pascal EMIT_INSN_REG(int insn, byte reg);              /* 60:010E */
void far pascal EMIT_INSN_NODE(int insn, unsigned op);          /* 60:012D */
void far pascal EMIT_INSN_NODE_REG(int insn, unsigned op, byte reg);    /* 60:01F9 */

/* what the symbols and the types say (segment 40; the names are guesses from what they return) */
TYPE far pascal TYPE_OF_KIND(int kind);                         /* 40:000A */
int far pascal TYPE_ATTRIBUTES(TYPE type);                      /* 40:001F */
int far pascal CALL_KIND(TYPE function);                        /* 40:0052: CALL_KIND_... */
int far pascal POINTER_SEGMENT(TYPE pointer);                   /* 40:0062: PM_... */
int far pascal COUNT_PARAMETERS(TYPE function);                 /* 40:0072: 7FFFh without a prototype */
int far pascal ELEMENT_KIND(SYMBOL symbol);                     /* 40:00FD: its kind, of an array that of the elements */
int far pascal SYMBOL_OFFSET(SYMBOL symbol);                     /* 40:016E */
int far pascal SYMBOL_SEGMENT(SYMBOL symbol);                   /* 40:01BB */
int far pascal SYMBOL_CLASS(SYMBOL symbol);                     /* 40:023E: SC_... */
TYPE far pascal SYMBOL_TYPE(SYMBOL symbol);                     /* 40:026E */
SYMBOL far pascal GET_STRING_SYMBOL(void);                      /* 40:02AE */
int far pascal IS_THIS(SYMBOL symbol);                          /* 40:02BA */
int far pascal IS_OPERATOR_DELETE(SYMBOL symbol);               /* 40:02E6 */
int far pascal IS_MEMBER(SYMBOL symbol);                        /* 40:031E */
int far pascal HAS_MORE_FLAG_8(SYMBOL symbol);                  /* 40:035B */

/* Type.mode of a function */
#define CALL_KIND_CDECL     0
#define CALL_KIND_PASCAL    1                                   /* probably */
#define CALL_KIND_FASTCALL  3
#define CALL_KIND_INTERRUPT 4

/* segments and the state of the code of the function in work */
int far pascal FIND_SEGMENT(int segment);                       /* 62:107D: its record in SEGMENTS */
struct Segment { char w0[0x13]; char far *name; };
extern struct Table SEGMENTS;                                   /* 83AE */
#define SEGMENT(record, field)   FIELD(SEGMENTS, Segment, record, field)
extern unsigned CODE_OUTPUT_FLAGS;                                     /* 810A */
#define CODEF_FLOAT_USED 0x02
extern unsigned CODEGEN_FLAGS;                           /* 8398 */
#define CGF_DEFAULT_CODE 0x08                                   /* its code segment has the usual name */
#define CGF_ALLOCA      0x10                                    /* it calls alloca */
#define CGF_FPU_OFF     0x20                                    /* FREE_FPU_REGISTERS says 0 (probably) */
#define CGF_TEMPORARY_ARGUMENT 0x40                             /* GENERATE_ARGUMENT_TEMPORARY was needed */
extern unsigned long OPTIMIZATIONS_DONE;                             /* 814D: bits for what the file has; written into it (probably) */
extern struct Table STRING_POOL;                                /* 80FA: the text of the strings */
extern byte STACK_BALANCE_NEEDED;                               /* 83A1 */

/* Variables of a function */
extern struct Table VARIABLES;
struct Variable {
    SYMBOL symbol;                      /* 0 for a temporary one */
    unsigned scope;                     /* 4h: the block where its scope begins */
    unsigned w6;
    int kind;                           /* 8h: TK_... */
    byte register_;                     /* Ah: REG_..., with VARF_IN_REGISTER */
    byte preferred_register;            /* Bh: FFh for none */
    int segment;                        /* Ch */
    TYPE type;                          /* Eh */
    byte storage;                       /* 12h: SC_... */
    byte flags;                         /* 13h: VARF_... */
    int offset;                         /* 14h: from BP (probably) */
    unsigned use_count;                 /* 16h: with the weight of the blocks, as the next two */
    unsigned segment_uses;              /* 18h: as the segment of an address */
    unsigned index_uses;                /* 1Ah: as an address */
    unsigned shift_uses;                /* 1Ch: as the count of a shift */
    unsigned w1E;
    unsigned excluded;                  /* 20h: registers that it cannot have */
    unsigned w22, w24;
};
#define VARIABLE(variable, field)   FIELD(VARIABLES, Variable, variable, field)

/* REGVARS.C: the place of a symbol in VARIABLES, with symbol 0 that of a new temporary one of the kind TK_... */
int far pascal FIND_OR_ADD_VARIABLE(SYMBOL symbol, int kind, byte flags);

/* CODENODE.C: a new operation; its number */
unsigned far pascal NEW_OPERATION(int opcode, byte flags, unsigned left, unsigned right);
unsigned far pascal NEW_VARIABLE_OPERATION(int opcode, SYMBOL symbol, unsigned offset, byte flags);
unsigned far pascal NEW_KNOWN_VARIABLE_OPERATION(int opcode, unsigned variable, unsigned offset);
unsigned far pascal NEW_CONSTANT_OPERATION(int opcode, long value);
void far pascal MARK_VARIABLE_ACCESS(unsigned block);

/* EMITINSN.C: writes an instruction; each function is for one form of operands. 'op' is the number of an operation. */
void far pascal EMIT_INSN_NO_OPERANDS(int insn);
void far pascal EMIT_INSN_STACK_REG(int insn, int offset, byte reg);    /* [BP+offset], reg */
void far pascal EMIT_INSN_REG_STACK(int insn, byte reg, int offset);
void far pascal EMIT_INSN_VARIABLE_REG(int insn, unsigned variable, byte reg);
void far pascal EMIT_INSN_REG(int insn, byte reg);
void far pascal EMIT_INSN_NODE(int insn, unsigned op);
void far pascal EMIT_INSN_REG_REG(int insn, signed char to, signed char from);
void far pascal EMIT_INSN_REG_NODE(int insn, byte reg, unsigned op);
void far pascal EMIT_INSN_REG_IMM(int insn, byte reg, int number);
void far pascal EMIT_INSN_NODE_REG(int insn, unsigned op, byte reg);
void far pascal EMIT_INSN_NODE_NODE(int insn, unsigned left, unsigned right);
void far pascal EMIT_INSN_NODE_IMM(int insn, unsigned op, int number);
void far pascal EMIT_INSN_REG_NODE_IMM(int insn, byte reg, unsigned op, int number);
void far pascal EMIT_INSN_LOCAL(int insn, unsigned variable);
int far pascal INVERTED_JUMP(int jump);
#endif

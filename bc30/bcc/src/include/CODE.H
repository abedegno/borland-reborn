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

/* Operations. Number n has its parts at 2 * n in five segments; NEXT_OPERATION is the number of the next one. The operands are
   numbers of other operations, a variable, or a value, as the flags of OPERATIONS say. */
extern struct Table TABLE_8159, TABLE_80CA;             /* not known yet */
extern struct Table OPCODES, RIGHT_OPERANDS, OP_REGISTERS, LEFT_OPERANDS, OP_FLAG_WORDS;
extern unsigned NEXT_OPERATION;
#define OPCODE(op)      (*(unsigned far *) MK_FP(OPCODES.segment, op))
#define LEFT(op)        (*(unsigned far *) MK_FP(LEFT_OPERANDS.segment, op))
#define RIGHT(op)       (*(unsigned far *) MK_FP(RIGHT_OPERANDS.segment, op))
#define OP_REGISTER(op) (*(unsigned far *) MK_FP(OP_REGISTERS.segment, op))
#define OP_FLAGS(op)    (*(unsigned far *) MK_FP(OP_FLAG_WORDS.segment, op))

/* The place of an operation in the five segments. Borland's functions have such places in near pointers, and so they have the
   places of variables, blocks and the other records: with -Og BCC uses a value again that was read with an unsigned variable as
   the place, but not one that was read with a pointer. */
typedef struct OperationRegister near *OPERATION;
#define OPERATION_AT(number)    ((OPERATION) ((number) * 2))

/* OP_REGISTER in its two parts */
struct OperationRegister {
    byte reg;                           /* the register of its value */
    byte register_class;                /* the class of registers that the value may be in */
};
#define OP_REG(op) (((struct OperationRegister far *) MK_FP(OP_REGISTERS.segment, op))->reg)
#define OP_REG_CLASS(op)      (((byte far *) MK_FP(OP_REGISTERS.segment, op))[1])
#define CLASS_ES        0x15
#define CLASS_DS        0x21
/* leaves a function when the operation has an entry in TABLE_80CA */
#define RETURN_IF_80CA(number, result) { \
        register unsigned entry = (number) * 2; \
        if (entry < TABLE_80CA.used && *(unsigned far *) MK_FP(TABLE_80CA.segment, entry)) \
            return result; \
    }

/* the variable that the value of an operation will be put into, if there is one in TABLE_80CA; the place is that of OPERATION_AT */
#define TARGET_AT(number)       ((struct Variable near * near *) ((number) * 2))
#define TARGET_VARIABLE(target) (*(struct Variable near * far *) MK_FP(TABLE_80CA.segment, target))

struct Operation {
    char near *mnemonic;
    signed char length;
    unsigned long flags;                /* 3h: OPF_... */
    byte result_size;                   /* 7h: OPS_... */
    byte operand_size;
    byte left_class, right_class, result_class;     /* 9h: which registers */
    byte destroys;                      /* Ch: which registers, a place in REGISTER_SETS */
    byte code[2];                       /* Dh */
    byte second_code[2];                /* Fh */
    byte third_code[2];                 /* 11h */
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
    unsigned w0;
    unsigned history;                   /* 2h: the entries of REGISTER_HISTORY for it start here */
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
    unsigned locals_size;               /* 14h: of the variables on the stack */
    unsigned params_size;               /* 16h */
    unsigned header_size;               /* 18h: what is between BP and the return address */
    unsigned outer_scope;               /* 1Ah: the block where its first scope starts */
    TYPE result;                        /* 1Ch */
    struct Param far *params;           /* 20h */
    byte convention;                    /* 24h */
    unsigned flags;                     /* 25h: CF_... */
    unsigned code_start;                /* 27h: where its code starts in the segment */
};
#define CF_FAR          0x01
#define CF_LOAD_DS      0x02            /* _loadds */
#define CF_SAVE_ALL     0x10            /* _saveregs */
#define CF_KEEP_AX      0x20            /* the code that loads DS saves AX (not known why) */
#define CF_OVERLAY      0x40            /* BP is marked for the overlay manager */
#define CF_EXPORT       0x80
#define CF_FRAME        0x100           /* BP has been set up */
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

/* CGEXPR.C */
struct Value far pascal GENERATE_EXPRESSION(EXPR expr, int want_value);
void far pascal GENERATE_RETURN_VALUE(EXPR value);
void far pascal GENERATE_STACK_CHECK(void);

/* Variables of a function */
extern struct Table VARIABLES;
struct Variable {
    SYMBOL symbol;                      /* 0 for a temporary one */
    unsigned scope;                     /* 4h: the block where its scope begins */
    unsigned index;                     /* 6h: its number among the candidates for a register */
    int kind;                           /* 8h: TK_... */
    byte register_;                     /* Ah: REG_..., with VARF_IN_REGISTER */
    byte preferred_register;            /* Bh: FFh for none */
    int segment;                        /* Ch */
    TYPE type;                          /* Eh */
    byte storage;                       /* 12h: SC_... */
    byte flags;                         /* 13h: VARF_... */
    unsigned offset;                    /* 14h: from BP */
    unsigned use_count;                 /* 16h: with the weight of the blocks, as the next two */
    unsigned segment_uses;              /* 18h: as the segment of an address */
    unsigned index_uses;                /* 1Ah: as an address */
    unsigned shift_uses;                /* 1Ch: as the count of a shift */
    unsigned w1E;
    unsigned excluded;                  /* 20h: registers that it cannot have */
    unsigned first_op, last_op;         /* 22h: where it is in its register: the numbers of two operations */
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

/* CODEPASS.C */
extern unsigned RESULT_REGISTERS;       /* 86E0: what the result of a _fastcall function is in */
extern unsigned PARAMETER_REGISTERS;        /* 86E2: what its parameters come in */
void far pascal CHOOSE_FASTCALL_REGISTERS(void);
void far pascal SIMPLIFY_CONSTANT_OPERATIONS(void);
unsigned far pascal FREE_REGISTER_MASK(void);
unsigned far pascal BLOCK_FREE_REGISTERS(unsigned block);
int far pascal ALLOCATABLE_REGISTERS_MASK(void);
int far pascal BYTE_REGISTERS_MASK(void);
int far pascal REGISTER_HINT_CODE(char reg, unsigned size);
int far pascal REGISTER_CLASS_FOR_SIZE(int size, int register_class);
int far pascal USES_REGISTERS(unsigned registers, unsigned op);
int far pascal IS_COPY_OR_LONG_MEM_PAIR(unsigned op);
int far pascal IS_LONG_MEM_PAIR(unsigned op);
void far pascal MAP_SEGMENTS_MARK_OPERANDS(void);
void far pascal MARK_OPERANDS_AGAIN(void);

extern byte CLASS_IS_WORD[];            /* 4F07: whether a register class has word registers */
/* 8398, of the function in work */
extern unsigned CODEGEN_FLAGS;
#define CGF_USES_VARARGS 0x04
#define CGF_DEFAULT_CODE 0x08          /* the code segment has its default name */
#define CGF_SP_MOVED     0x10          /* the program took memory from the stack (64:0740) */
#define CGF_CALLS        0x20          /* the function calls others */
int far pascal KIND_OF_TYPE(TYPE type);          /* its kind */
int far pascal IS_MEMBER(SYMBOL symbol);      /* whether it is a member of a class */
int far pascal IS_STATIC_MEMBER(SYMBOL symbol);      /* whether a member is static */
int far pascal IS_OPERATOR_DELETE(SYMBOL symbol);

/* the segments that are being made */
extern struct Table SEGMENTS;           /* 83AE */
struct Segment {
    unsigned w0, w2, w4, w6, w8, wA, wC;
    unsigned position;                  /* Eh: where the next byte goes */
};
extern unsigned SELECTED_SEGMENT;        /* 838E */
#define SEGMENT(segment, field) FIELD(SEGMENTS, Segment, segment, field)

/* REGALLOC.C has the conflicts between register variables in this table; when they have their registers, FRAME.C and others put
   the parts of the code there where each variable is in its register, for the debugger */
extern struct Table REGISTER_DATA;      /* 80B2 */
struct LiveRange {
    unsigned variable;
    unsigned start, end;                /* from the start of the function; 0 for its end */
};
#define LIVE_RANGE(range, field) FIELD(REGISTER_DATA, LiveRange, range, field)

/* hooks for the object file or the assembler text. The first one stands for 2.0's BYTE_HOOK and so on; the names with BEGIN and
   SWITCH say what EMITFUNC.C wants from them. */
extern void (far pascal *EMIT_INSTRUCTION)(int insn);                           /* 843E: with FIRST_OPERAND and SECOND_OPERAND */
extern void (far pascal *BEGIN_BLOCK)(unsigned block);                          /* 8452 */
extern void (far pascal *EMIT_JUMP)(unsigned jump, unsigned target, int is_fixed);      /* 8456 */
extern void (far pascal *EMIT_SWITCH_TABLE_JUMP)(unsigned table);               /* 8462 */
extern void (far pascal *EMIT_SWITCH_JUMP)(unsigned value);                     /* 8466: OP_SWITCH_JUMP */
extern void (far pascal *EMIT_SWITCH_TABLE)(unsigned value);                    /* 846A: OP_SWITCH_TABLE */
extern void (far pascal *EMIT_RETURN_ADDRESS)(void);                            /* 846E: before a call that is made with RETF */
extern void (far pascal *EMIT_LINE_NUMBER)(int file, int line);                 /* 843A */
extern void (far pascal *ENTER_DEBUG_SCOPE)(void);                              /* 8442 */
extern void (far pascal *LEAVE_DEBUG_SCOPE)(unsigned long position);            /* 8446 */
extern void (far pascal *EMIT_LOAD_DGROUP)(byte reg);                           /* 844A */
extern void (far pascal *END_FUNCTION)(void);                                   /* 844E */
void far pascal EMIT_LOCALS_DEBUG(void);              /* the variables for the debugger, in assembler text (2.0) */
void far pascal sub_40_0137(SYMBOL symbol);     /* sets SYMF_ASSIGNED */
void far pascal SET_SYMBOL_OFFSET(SYMBOL symbol, int offset);         /* its place in the stack, in Symbol.value */
TYPE far pascal SYMBOL_TYPE(SYMBOL symbol);     /* its type */
TYPE far pascal TYPE_OF_KIND(int kind);          /* the basic type of this kind */

/* EMITINSN.C: one instruction. Operands are registers, variables in the stack by their offset, operations and constants. */
void far pascal EMIT_INSN_NO_OPERANDS(int insn);
void far pascal EMIT_INSN_STACK_REG(int insn, int offset, byte reg);
void far pascal EMIT_INSN_REG_STACK(int insn, byte reg, int offset);
void far pascal EMIT_INSN_VARIABLE_REG(int insn, unsigned variable, char reg);
void far pascal EMIT_INSN_REG(int insn, byte reg);
void far pascal EMIT_INSN_NODE(int insn, unsigned op);
void far pascal EMIT_INSN_REG_REG(int insn, char to, char from);
void far pascal EMIT_INSN_REG_NODE(int insn, byte reg, unsigned op);
void far pascal EMIT_INSN_REG_IMM(int insn, byte reg, unsigned value);
void far pascal EMIT_INSN_NODE_REG(int insn, unsigned op, byte reg);
void far pascal EMIT_INSN_NODE_NODE(int insn, unsigned left, unsigned right);
void far pascal EMIT_INSN_NODE_IMM(int insn, unsigned op, unsigned value);
void far pascal EMIT_INSN_LOCAL(int insn, unsigned variable);
void far pascal EMIT_INSN_REG_NODE_IMM(int insn, byte reg, unsigned op, unsigned value);        /* 60:025C */
struct AsmOperand {
    int kind;                           /* 0 for none, 1 a register; more in EMITINSN.C */
    byte index, scale, reg;
    unsigned offset;
    unsigned long symbol;               /* (not sure) */
};
extern struct AsmOperand FIRST_OPERAND, SECOND_OPERAND;         /* 86F3 and 86FE, for EMIT_INSTRUCTION */
extern struct AsmOperand DEFERRED_OPERAND;      /* 86E8: what will be loaded into ES */
extern byte FWAIT_PENDING;               /* 839C: FWAIT is to be written before the next instruction */
extern byte ES_LOAD_DEFERRED;           /* 839D: the load of ES from DEFERRED_OPERAND */

/* SAVEREGS.C */
extern byte STACK_BALANCE_NEEDED;       /* 83A1: SP moves while the function runs, so it needs BP */
void far pascal EMIT_FPU_SLOT_FILLS(void);
void far pascal EMIT_FPU_SLOT_DROPS(unsigned returns_real);

unsigned far pascal REMAP_JUMP_KIND(unsigned jump);                         /* 55:1C45: for operands the other way round */
int far pascal SWAP_OPERAND_OPCODE(int opcode);                             /* 55:1276 */
void far pascal EMIT_FPU_OP_ON_OPERAND(int opcode, unsigned op);            /* 55:1B71 */
int far pascal FPU_STACK_OPERAND_OR_ZERO(unsigned op);                      /* 55:197E */

/* ASMTEXT.C */
void far pascal EMIT_ASM_STATEMENT(char far *text, int w);                  /* 59:1636 */

/* EMITFUNC.C */
extern unsigned HISTORY_CURSOR;         /* 86DD */
extern char OPERANDS_SWAPPED;           /* 86DC */
extern unsigned long OUTER_SCOPE_END;   /* 86D8: where the code of the outer scope ends */
void far pascal EMIT_FUNCTION_BODY(int file, int line);

/* FRAME.C */
extern unsigned PUSHED_REGISTERS_SIZE;  /* 83A2 */
extern int SP_OFFSET;                   /* 83A4: from BP */
extern unsigned PARAMS_OFFSET;       /* 839A: the offset of the first parameter */
void far pascal EMIT_PROLOGUE(void);
void far pascal EMIT_EPILOGUE(int file, int line, int is_last);
void far pascal CLEAR_VARIABLE_TABLE(void);
unsigned far pascal ASSIGN_LOCAL_OFFSETS(unsigned block, unsigned offset, int large);
void far pascal COMPUTE_PARAMS_SIZE(void);
void far pascal ASSIGN_PARAM_OFFSETS(void);

/* REGALLOC.C */
struct RegisterHistory {                   /* what happens to a value between two operations */
    byte action;                        /* HIST_... */
    byte is_word;
    byte reg;                           /* the register that it goes to */
    unsigned before;                    /* 3h: the number of the operation that follows */
    unsigned value;                     /* 5h: the operation that made the value */
    unsigned partner;                   /* 7h: HIST_EXCHANGE: the other value */
};
extern struct Table REGISTER_HISTORY;   /* 80EA */
#define HISTORY(move, field)  FIELD(REGISTER_HISTORY, RegisterHistory, move, field)
struct LiveValue {
    unsigned op;                        /* the number of the operation that made it */
    unsigned uses;                      /* that are still to come */
};
extern struct Table LIVE_VALUES;        /* 80F2 */
#define LIVE_VALUE(live, field)     FIELD(LIVE_VALUES, LiveValue, live, field)
extern struct LiveValue near *LIVE_VALUE_SPILL_END; /* 8143: the values before it are on the stack */
extern struct LiveValue near *LIVE_VALUE_END; /* 8145 */
extern int CANDIDATE_COUNT;             /* 8149: of variables that may get a register */
extern int SET_SIZE;                    /* 814B: how many bytes a set of them takes, one bit for each */
extern unsigned CLASS_REGISTERS[];      /* 4EC3: the registers of each class */
extern unsigned REGISTER_SETS[];        /* 4F29: for Operation.destroys */
extern unsigned HIGH_BYTE_REGISTERS;    /* 52DC: REGS_HIGH_BYTES */
extern unsigned LOW_BYTE_REGISTERS;     /* 52DE: REGS_GENERAL */
void far pascal ALLOCATE_REGISTERS(int pass);
int far pascal USES_REGISTER_VARIABLE(unsigned registers, unsigned number);
byte far pascal GET_ASSIGNED_REGISTER(unsigned number);
byte far pascal HIGH_BIT_INDEX(unsigned value);
void far pascal ADD_TO_SET(byte far *set, byte far *other);
unsigned far pascal REFINE_ADDRESS_CLASS(unsigned register_class, unsigned other);   /* REFINE_ADDRESS_CLASS (2.0) */

/* 69: which variables have a value that is still needed. For each block it makes a list of accesses, from the last one, and the
   set of variables whose values are needed at its start. */
extern struct Table LIVENESS;           /* 80C2 */
struct Access {
    unsigned number;                    /* of the operation */
    unsigned variable;
};
#define ACCESS(access, field)       FIELD(LIVENESS, Access, access, field)
unsigned far pascal sub_69_0AB4(unsigned block, unsigned far *accesses);    /* the set */

/* SAVEREGS.C: the 8087 stack */
void far pascal POP_EVAL_STACK_OPERANDS(OPERATION op, unsigned number);      /* 55:1A62 */
void far pascal PUSH_EVAL_STACK(unsigned number);                           /* 55:1AF2 */
void far pascal SET_FPU_DEPTH(OPERATION op);
void far pascal SPILL_EVAL_STACK_TO_TEMPS(unsigned number);                 /* 55:190A */

/* two options that the files of the back end read with a sign */
#define SIGNED_MODEL            (*(char near *) &MEMORY_MODEL)
#define SIGNED_OVERLAY_CODE     (*(char near *) &OPTION_OVERLAY_CODE)
/* a member function whose object is at DS:SI */
#define HAS_THIS_IN_REGISTER() \
    (THIS_IN_REGISTER && IS_MEMBER(CODE_FUNCTION.symbol) && !IS_STATIC_MEMBER(CODE_FUNCTION.symbol))
/* the same when pointers to data are near, so that DS has to be saved: the models medium, large and huge */
#define THIS_CHANGES_DS() \
    (THIS_IN_REGISTER && (SIGNED_MODEL == MODEL_MEDIUM || SIGNED_MODEL >= MODEL_LARGE) && \
     IS_MEMBER(CODE_FUNCTION.symbol) && !IS_STATIC_MEMBER(CODE_FUNCTION.symbol))
#endif

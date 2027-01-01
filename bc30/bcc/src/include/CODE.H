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
unsigned far pascal TABLE_NEW(struct Table far *table, unsigned size);/* a used record, or a new one */
unsigned far pascal TABLE_EXTEND(struct Table far *table, unsigned size);/* always at the end */
void far pascal TABLE_FREE(struct Table far *table, unsigned record);
void far pascal TABLE_TRIM(struct Table far *table, unsigned spare);/* gives room back, but for so many bytes */
/* the memory library: the segment of a new table, and another size for it */
void far pascal NEWBLOCK(struct Table far *table, unsigned size);
void far pascal SETBLOCKSIZE(struct Table far *table, unsigned size);
void far pascal DISPOSEBLOCK(struct Table far *table);
#define INIT_TABLE(table, first) \
    (table).used = (table).size = (first); \
    (table).free = 0; \
    NEWBLOCK(&(table), first)

/* Operations. Number n has its parts at 2 * n in five segments; NEXT_OPERATION is the number of the next one. The operands are
   numbers of other operations, a variable, or a value, as the flags of OPERATIONS say. */
extern struct Table TABLE_8159;         /* not known yet */
extern struct Table TABLE_80CA;         /* a word for every operation: 0 or a variable that is in use there (see VARUSES.C) */
extern struct Table OPCODES, RIGHT_OPERANDS, OP_REGISTERS, LEFT_OPERANDS, OP_FLAG_WORDS;
extern unsigned NEXT_OPERATION;
extern unsigned FPU_SLOT_MASK;          /* 813F: places of the 8087 that variables have; always 0 (probably) */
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
    int jump;                           /* 8h: JUMP_..., at its end */
    unsigned next, previous;            /* Ah */
    unsigned target;                    /* Eh: of the jump; of a scope's start the scope around it, of its end its start */
};
struct BlockData {
    unsigned references;                /* how many jumps lead here; 7FFFh for a block that has to stay */
    unsigned history;                   /* 2h: its first record in REGISTER_HISTORY */
    void far *data;                     /* 4h: a scope, the cases of a switch, or the text of an asm statement */
    unsigned used_registers;            /* 8h: by the scope */
    unsigned fragment;                  /* Ah: its first piece of finished code; FFFFh for none */
    unsigned arrivals;                  /* Ch: CROSSJMP.C: a list of the blocks that go on here */
    unsigned next_arrival;              /* Eh: in such a list */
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
    unsigned pending_jumps;             /* Eh: pieces of code with a jump to it, until it has its place (BLKLAYOT.C) */
};
#define BLOCK(block, field)         FIELD(BLOCKS, Block, block, field)
#define BLOCK_EXTRA(block, field)   FIELD(BLOCK_DATA, BlockData, block, field)
#define BLOCK_INFO(block, field)    FIELD(BLOCK_INFOS, BlockInfo, block, field)
#define BLOCK_SIZE      0x10

/* the cases of a switch: a list of these */
struct SwitchCase {
    struct SwitchCase far *next;
    long value;                         /* 4h */
    unsigned target;                    /* 8h: the block */
};

/* the function in work */
struct CodeFunction {
    SYMBOL symbol;
    int segment;                        /* 4h */
    int file, line;                     /* 6h: where it starts */
    unsigned long position;             /* Ah */
    unsigned first_block, last_block;   /* Eh */
    unsigned return_label;              /* 12h */
    unsigned locals_size;               /* 14h: of the variables in the stack */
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
extern unsigned USED_REGISTERS, CLAIMED_REGISTERS;              /* 813B */
extern unsigned CURRENT_SCOPE_BLOCK;    /* 8147 */
extern unsigned THIS_VARIABLE;          /* 81E2 */

/* BYTEPOOL.C: the strings of the program, before they are written */
extern struct Table STRING_POOL;        /* 80FA */
/* BACKINIT.C */
extern struct Table SOURCE_FILES;       /* 80DA: see SRCSEGS.C */
unsigned far pascal FIND_SOURCE_FILE(unsigned serial);
extern struct Table LIVE_VALUES, REGISTER_HISTORY, LINE_NUMBERS, LIVENESS, REGISTER_DATA, TABLE_80BA;
void far pascal INIT_CODEGEN_POOLS(char far *file);             /* 53:190E: the tables of the output, and the file */
void far pascal RESET_TEMP_POOL(void);  /* 55:1824 (the name is a guess) */

/* segment 40: small functions that know the records of symbols and types */
TYPE far pascal TYPE_OF_KIND(int kind);                           /* 40:000A */
int far pascal TYPE_ATTRIBUTES(TYPE type);                      /* 40:001F: of a function FF_... */
TYPE far pascal SYMBOL_TYPE(SYMBOL symbol);                     /* 40:026E */
int far pascal KIND_OF_TYPE(TYPE type); /* 40:00F0 */
void far pascal SET_SYMBOL_VARIABLE(SYMBOL symbol, unsigned variable);/* 40:01F1: its place in VARIABLES, 0 for none */
unsigned far pascal GET_SYMBOL_VARIABLE(SYMBOL symbol);         /* 40:0219 */
int far pascal SYMBOL_SEGMENT(SYMBOL symbol);                   /* 40:01BB */
int far pascal SYMBOL_CLASS(SYMBOL symbol);                     /* 40:023E: SC_... */
void far pascal SET_SYMBOL_REGISTER(SYMBOL symbol, int reg);    /* 40:0280: for the debugger */
int far pascal IS_THIS(SYMBOL symbol);  /* 40:02BA: the object of a member function */

/* FLOWBLK.C */
unsigned far pascal NEW_BLOCK(void);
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

int cdecl __abs__(int number);          /* the compiler makes code for it */
#define abs(number) __abs__(number)

/* what COUNT_NEEDED_REGISTERS says of an expression: how many registers it takes (less than 0: the left operand comes first),
   and of an argument the register where it goes: its number + 1 (less than 0: its value is there already, 0: on the stack) */
#define NEEDED_REGISTERS(node)  (*(signed char far *) &(node)->w6)
#define ARGUMENT_REGISTER(node) (((signed char far *) &(node)->w6)[1])
int far pascal NEGATE_COMPARISON(int op);                       /* EOP_NE for EOP_EQ, and so on */
int far pascal SWAP_COMPARISON(int op); /* the same comparison with the operands exchanged */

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
unsigned far pascal CODE_OP_FOR_NODE(EXPR node);                /* 53:1DA3 */
extern byte LEAF_OPCODE_KIND_OFFSET[];  /* 4F75: from OP_VAR_B on, by TK_... */
extern byte OPER_OPCODE_KIND_OFFSET[];  /* 4F8B: the same for other operations */
int far pascal POWER_OF_TWO(unsigned long number);              /* less than 0 when it is not a power of 2 */

/* BITFIELD.C */
struct Value far pascal GENERATE_BITFIELD_LOAD(EXPR node);
struct Value far pascal GENERATE_BITFIELD_STORE(EXPR field, EXPR source, int want_value);
struct Value far pascal GENERATE_BITFIELD_OP_ASSIGN(EXPR node, int want_value);
struct Value far pascal GENERATE_BITFIELD_INC_DEC(EXPR node, int want_value);

/* CGCALL.C */
struct Value far pascal GENERATE_CALL(EXPR node, int want_value);

/* INTRINS.C */
void far pascal LOAD_DESTINATION(struct Value address);         /* ES:DI */
int far pascal LOAD_SOURCE(struct Value address);               /* DS:SI; not 0 when DS was pushed */
int far pascal LOAD_COUNT(unsigned count);                      /* CX, in words; 1 a byte is left, -1 perhaps one */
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
   BlockData.history */
struct RegisterHistory {
    byte action;                        /* HIST_... */
    byte is_word;
    byte register_;                     /* 2h: REG_..., or whether the next instruction gets its operands the other way round */
    unsigned operation;                 /* 3h: before this one; of those after the last one of a block, less than 0 */
    unsigned value;                     /* 5h: the operation with the value */
    unsigned partner;                   /* 7h: another register, or a variable */
};
#define HISTORY(record, field)  FIELD(REGISTER_HISTORY, RegisterHistory, record, field)

/* FRAME.C (the names are those of 2.0) */
void far pascal ASSIGN_LOCAL_OFFSETS(unsigned scope, int offset, int large);/* 57:0E77 */
void far pascal ASSIGN_PARAM_OFFSETS(void);                     /* 57:1158 */

/* EMITINSN.C (the names are those of 2.0) */
void far pascal EMIT_INSN_NO_OPERANDS(int insn);                /* 60:0000 */
void far pascal EMIT_INSN_REG(int insn, byte reg);              /* 60:010E */
void far pascal EMIT_INSN_NODE(int insn, unsigned op);          /* 60:012D */
void far pascal EMIT_INSN_NODE_REG(int insn, unsigned op, byte reg);/* 60:01F9 */

/* what the symbols and the types say (segment 40; the names are guesses from what they return) */
int far pascal CALL_KIND(TYPE function);                        /* 40:0052: CALL_KIND_... */
int far pascal POINTER_SEGMENT(TYPE pointer);                   /* 40:0062: PM_... */
int far pascal COUNT_PARAMETERS(TYPE function);                 /* 40:0072: 7FFFh without a prototype */
int far pascal ELEMENT_KIND(SYMBOL symbol);                     /* 40:00FD: its kind, of an array that of the elements */
int far pascal SYMBOL_OFFSET(SYMBOL symbol);                    /* 40:016E */
SYMBOL far pascal GET_STRING_SYMBOL(void);                      /* 40:02AE */
int far pascal IS_OPERATOR_DELETE(SYMBOL symbol);               /* 40:02E6 */
int far pascal IS_MEMBER(SYMBOL symbol);                        /* 40:031E */
int far pascal IS_STATIC_MEMBER(SYMBOL symbol);                  /* 40:035B */

/* Type.mode of a function */
#define CALL_KIND_CDECL     0
#define CALL_KIND_PASCAL    1                                   /* probably */
#define CALL_KIND_FASTCALL  3
#define CALL_KIND_INTERRUPT 4

/* segments and the state of the code of the function in work */
unsigned far pascal FIND_SEGMENT(int segment);                  /* 62:107D: its record in SEGMENTS */
extern struct Table SEGMENTS;           /* 83AE */
extern unsigned CODE_OUTPUT_FLAGS;      /* 810A */
extern unsigned CODEGEN_FLAGS;          /* 8398 */
#define CGF_DEFAULT_CODE 0x08                                   /* its code segment has the usual name */
#define CGF_SP_MOVED      0x10                                    /* it calls alloca */
#define CGF_CALLS     0x20                                    /* FREE_FPU_REGISTERS says 0 (probably) */
#define CGF_TEMPORARY_ARGUMENT 0x40                             /* GENERATE_ARGUMENT_TEMPORARY was needed */
extern unsigned long OPTIMIZATIONS_DONE;                        /* 814D: a bit for each kind of optimization that changed something; the end of the output has them (probably) */
extern byte STACK_BALANCE_NEEDED;       /* 83A1 */

/* Variables of a function */
extern struct Table VARIABLES;
struct Variable {
    SYMBOL symbol;                      /* 0 for a temporary one */
    unsigned scope;                     /* 4h: the block where its scope begins */
    int number;                         /* 6h: which bit is for it in the rows of REGISTER_DATA */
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

/* CGDRIVER.C */
void far pascal INIT_SWITCH_TABLES(void);
void far pascal LOWER_SWITCHES(void);

/* what GENERATE_FUNCTION does one after the other; see there for the order, and when. The first ones are in 51 to 59 (each list
   of a file that is written has its own prototypes, too), the sub_66 to sub_69 are the optimizations of -O2. */
void far pascal BEGIN_CODE_STREAM(void);                        /* 59:0C03 */
void far pascal CHOOSE_FASTCALL_REGISTERS(void);                /* 58:0000: for __fastcall */
extern unsigned PARAMETER_REGISTERS, RESULT_REGISTERS;          /* 86E2, 86E0: of a __fastcall function */
void far pascal SIMPLIFY_CONSTANT_OPERATIONS(void);
void far pascal MAP_SEGMENTS_MARK_OPERANDS(void);               /* 58:0995 */
void far pascal TALLY_WEIGHTED_USES(void);                      /* 52:135E */
void far pascal ALLOCATE_REGISTERS(int pass);                   /* 51:0000 */
void far pascal ASSIGN_REGISTER_VARIABLES(void);                /* 52:0000 */
void far pascal MARK_OPERANDS_AGAIN(void);
void far pascal ELIMINATE_REDUNDANT_LOADS(void);                /* 53:0A6B */
void far pascal COMPUTE_PARAMS_SIZE(void);                      /* 57:10C0 */
void far pascal EMIT_PROLOGUE(void);    /* 57:0618 */
void far pascal EMIT_FUNCTION_BODY(int file, int line);         /* 56:0000 */
void far pascal EMIT_EPILOGUE(int file, int line, int w6);      /* 57:0AD2 */
void far pascal EMIT_SWITCH_TABLES(void);                       /* 59:0BD5 */
void far pascal SHRINK_JUMPS_AND_EMIT(void);                    /* 59:1430 */
void far pascal RELEASE_VARIABLE_TABLE(void);                   /* 52:09C9 */
void far pascal CLEAR_VARIABLE_TABLE(void);                     /* 57:0E61 */
void far pascal sub_67_18E9(void);
void far pascal sub_68_2AEA(void);
void far pascal sub_68_2D2F(void);
void far pascal sub_66_49F3(void);
void far pascal sub_69_102C(void);
void far pascal sub_69_159A(void);

/* JUMPOPT.C */
void far pascal RESOLVE_JUMP_TARGETS(void);
void far pascal IMPROVE_JUMPS(void);
void far pascal IMPROVE_SWITCH_CASES(void);
int far pascal IS_BLOCK_EMPTY(unsigned block);
int far pascal INVERT_JUMP_CONDITION(unsigned jump);
void far pascal UNLINK_BLOCK(unsigned block);
/* takes away an operation whose value is not used, and its operands; 1 when it is gone (69:041C) */
int far pascal sub_69_041C(unsigned operation);
extern int FLAG_9490;                   /* for it: how far it goes with OP_SELECT */

/* SWITCH.C */
extern unsigned SWITCH_TABLES;          /* 86E4: the tables of the switch statements, by Block.next: records like those of blocks */
#define CASE_COUNT(table)       BLOCK_EXTRA(table, used_registers)      /* of a table: how many cases */
#define SWITCH_TABLE(block)     BLOCK_EXTRA(block, used_registers)      /* of a switch: its table */
extern void (far pascal *EMIT_LABEL_WORD_HOOK)(unsigned block); /* 845A: the offset of a block, as a word of data */
extern void (far pascal *DEFINE_NODE_LABEL_HOOK)(unsigned block);/* 845E */
void far pascal LOWER_SWITCH(unsigned block);

/* BLKLAYOT.C: the finished code of a function: pieces with at most one jump, at the end of each */
extern struct Table FRAGMENTS, FIXUPS, CODE_BYTES;              /* 837A, 8372, 8382 */
extern unsigned CURRENT_CODE_FRAGMENT;  /* 86E6 */
struct Fragment {
    unsigned next;
    unsigned code;                      /* 2h: its first byte in CODE_BYTES */
    unsigned size;                      /* 4h: with the jump */
    unsigned long mark;                 /* 6h: of a mark: a SYMBOL, or FFFFh where a scope begins */
    unsigned start;                     /* Ah: its offset in the segment */
    unsigned jump;                      /* Ch: JUMP_... */
    unsigned jump_target;               /* Eh: the piece where it goes; while that is not known the next one in Block.pending_jumps */
    unsigned fixups;                    /* 10h: the first one */
    unsigned fixup_count;               /* 12h: FRAGMENT_MARK for a mark; for -S the length of the text */
    unsigned lines;                     /* 14h: the first one in LINE_NUMBERS */
    unsigned line_count;                /* 16h */
    unsigned w18;
    unsigned flags;                     /* 1Ah: FRAGF_... */
};
#define FRAGMENT(fragment, field)   FIELD(FRAGMENTS, Fragment, fragment, field)
#define FRAGMENT_MARK   0xFFFF          /* no code, only a place: a scope begins, or the symbol is for the debugger */
#define FRAGF_LABELLED  1               /* a jump goes here */
#define FRAGF_ADDRESS   2               /* ends with the address of a label */
struct Fixup {
    unsigned offset;                    /* in the piece of code */
    unsigned long target;               /* 2h: a SYMBOL, or a block for FIX_BLOCK_OFFSET */
    unsigned kind;                      /* 6h: FIX_... */
};
#define FIXUP(fixup, field)         FIELD(FIXUPS, Fixup, fixup, field)
#define FIX_BLOCK_OFFSET 5              /* an offset in the segment itself */
#define FIX_EMULATOR    11              /* for the 8087 emulator */
/* the registers that a variable is in, one after the other, in the same table as the sets of bits before */
struct LiveRange {
    unsigned variable;
    unsigned first, last;               /* 2h: offsets in the code of the function */
};
#define LIVE_RANGE(range, field)    FIELD(REGISTER_DATA, LiveRange, range, field)
#define CODEF_PATH_GIVEN  0x01          /* the output file was named on the command line */
#define CODEF_FLOAT_USED  0x02
#define CODEF_IN_CODE     0x04          /* bytes go to the code of the function in work */
#define CODEF_ASM_OUTPUT  0x08          /* the built-in assembler gives its bytes out; without it, it only looks for errors */
void far pascal NEW_CODE_FRAGMENT(void);
void far pascal CLOSE_CODE_FRAGMENT(void);
void far pascal START_NEXT_FRAGMENT(void);
void far pascal ADD_FIXUP(unsigned kind, SYMBOL target);
void far pascal OBJ_ENTER_SCOPE(void);
void far pascal OBJ_LEAVE_SCOPE(SYMBOL symbol);
void far pascal OBJ_DEFINE_LOCAL_LABEL(unsigned block);
void far pascal ADD_JUMP(unsigned jump, unsigned block, int is_short);
void far pascal DEFINE_LABEL(unsigned block);
void far pascal PUT_CODE_CHAR(int c);
void far pascal EMIT_ASM_STATEMENT(char far *text, int output);
void far pascal PUT_CODE_STRING(char far *text);
void far pascal GET_REGISTER_RANGE(unsigned variable, unsigned far *first, unsigned far *last);

/* CROSSJMP.C: common ends of blocks become one block */
extern int CROSS_JUMP_CHANGED;          /* 81E4: a block has nothing left, so there may be more to find */
void far pascal CROSS_JUMP_PASS(void);

/* CODEPASS.C: sets of registers, as in REGS_... */
unsigned far pascal FREE_REGISTER_MASK(void);                       /* 58:068D */
unsigned far pascal BYTE_REGISTERS(void);                       /* 58:06E0 */
extern unsigned SEGMENT_REGISTERS, INDEX_REGISTERS, WORD_ONLY_REGISTERS, COUNT_REGISTERS;/* 52D4: ES; BX, SI, DI; SI, DI; CX */
extern unsigned CLAIMED_FPU_REGISTERS;  /* 813F */

/* Which variables are in use at the same time: REGISTER_DATA has the places of CANDIDATE_COUNT variables, a word each, and for each of them
   a row of SET_SIZE bytes with a bit for every variable */
extern int CANDIDATE_COUNT;                  /* 8149 */
extern unsigned SET_SIZE;          /* 814B */
extern unsigned LIVE_VARIABLES, LIVE_ROWS;                      /* 81D7: where the two begin */

/* REGVARS.C: the place of a symbol in VARIABLES, with symbol 0 that of a new temporary one of the kind TK_... */
int far pascal FIND_OR_ADD_VARIABLE(SYMBOL symbol, int kind, byte flags);

/* CODENODE.C: a new operation; its number */
unsigned far pascal NEW_OPERATION(int opcode, byte flags, unsigned left, unsigned right);
unsigned far pascal NEW_VARIABLE_OPERATION(int opcode, SYMBOL symbol, unsigned offset, byte flags);
unsigned far pascal NEW_KNOWN_VARIABLE_OPERATION(int opcode, unsigned variable, unsigned offset);
unsigned far pascal NEW_CONSTANT_OPERATION(int opcode, long value);
void far pascal MARK_VARIABLE_ACCESS(unsigned block);

/* EMITINSN.C: writes an instruction; each function is for one form of operands. 'op' is the number of an operation. */
void far pascal EMIT_INSN_STACK_REG(int insn, int offset, byte reg);/* [BP+offset], reg */
void far pascal EMIT_INSN_REG_STACK(int insn, byte reg, int offset);
void far pascal EMIT_INSN_VARIABLE_REG(int insn, unsigned variable, byte reg);
void far pascal EMIT_INSN_REG_REG(int insn, signed char to, signed char from);
void far pascal EMIT_INSN_REG_NODE(int insn, byte reg, unsigned op);
void far pascal EMIT_INSN_REG_IMM(int insn, byte reg, int number);
void far pascal EMIT_INSN_NODE_NODE(int insn, unsigned left, unsigned right);
void far pascal EMIT_INSN_NODE_IMM(int insn, unsigned op, int number);
void far pascal EMIT_INSN_REG_NODE_IMM(int insn, byte reg, unsigned op, int number);
void far pascal EMIT_INSN_LOCAL(int insn, unsigned variable);
int far pascal INVERTED_JUMP(int jump);
#endif

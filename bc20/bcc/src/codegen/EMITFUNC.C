/* target: ovr162_STAOV0F3 */
/* opts: -mm -y -G -O -Z -p -Y */
/* Role: code generation: the instruction emitter: walks a function's blocks and turns their
   code ops into x86 instructions. Entry points: EMIT_FUNCTION_BODY. Map of all sources:
   docs/SOURCE-MAP.md. */
/* Overview: last step of the per-function back end (called from GENERATE_FUNCTION_CODE,
   CGDRIVER.C, after register allocation and the jump and peephole passes). It walks the
   function's flow-block list from CODE_BLOCK_LIST_HEAD through CNODE_NEXT and, for each
   block, tells the output layer a block starts (BLOCK_START_HOOK), points
   REGISTER_HISTORY_CURSOR at the block's register history, and emits by block kind:
   code blocks (0) through EMIT_BLOCK_INSTRUCTIONS plus the block's closing jump, inline
   assembler blocks (5) through EMIT_ASM_STATEMENT, scope entry (1) and exit (2) blocks as
   debug-information hooks when OPTION_SOURCE_DEBUG is set, and switch blocks (4). Label
   blocks (3) emit nothing here. The EMIT() macro hands the block's jump to BLOCK_JUMP_HOOK
   (jump kind, target block, and a flag that is true for a conditional jump whose block
   has CNODE_FLAGS 0x100, 'jump fixed'). The block pointer lives in block for the whole loop;
   the _ES loads and '_AX=_AX' lines are shapes kept for byte matching.
   Field names to watch: a kind 5 block keeps its asm statement at offset 0x12, read here
   through CNODE_SCOPE_INFO, and a jump-table switch block keeps its table record (made by
   LOWER_SWITCH_JUMP_TABLE, SWITCH.C) at offset 0x14, read through CNODE_SCOPE_OWN_REGS;
   both names belong to scope blocks and only share the offset. */

/* This file was one object at Borland: its seven functions follow each other in the overlay
   without padding, and calls between them are to static functions. */
#include <dos.h>
#include "RTL.H"
#include "DATA.H"
#include "FIELDS.H"
#include "OPCODE.H"
#include "SYMCLASS.H"
#include "POOL.H"
#include "IDE.H"

/* An entry of CODE_OP_INFO_TABLE seen from 3 bytes earlier (DS:3F98 and DS:3F9B). */
struct Descriptor {
    unsigned char prefix[3];
    long flags;
    unsigned char operand_size;         /* 1 byte, 2 word */
    unsigned char reserved[5];
    unsigned int index;                 /* the helper's number in the table of names */
    unsigned char tail[4];
};
extern struct Descriptor OPCODE_DESCRIPTOR_TABLE[];

extern unsigned int FLOW_BLOCK_POOL_SEG;
extern unsigned char OPTION_SOURCE_DEBUG;
extern void (far pascal *BLOCK_START_HOOK)(unsigned int);
extern void (far pascal *BLOCK_JUMP_HOOK)(unsigned int,unsigned int,int);
extern void (far pascal *SCOPE_ENTER_DEBUG_HOOK)(void);
extern void (far pascal *SCOPE_EXIT_DEBUG_HOOK)(unsigned int);
extern void (far pascal *RETURN_BLOCK_WORD20_HOOK)(unsigned int);
extern void far pascal EMIT_ASM_STATEMENT(unsigned int);
extern void far pascal EMIT_INSN_REG_IMM(unsigned int,unsigned char,unsigned int);
struct Operand { unsigned int kind; signed char index,scale,reg; unsigned int offset,symbol; };
extern unsigned int FLOW_BLOCK_POOL_SEG; extern unsigned int VARIABLE_TABLE_SEG;
extern unsigned char OPTION_TARGET_CPU,OPTION_OPTIMIZE_SPEED,FWAIT_PENDING,ES_LOAD_DEFERRED;
extern signed char SWAP_OPCODE_FLAG;
extern unsigned int FIRST_ASM_OPERAND;
extern struct Operand SECOND_ASM_OPERAND,ES_LOAD_DEFERRED_OPERAND;
extern void (far pascal *BYTE_HOOK)(unsigned char);
extern void (far pascal *LINE_NUMBER_HOOK)(unsigned int,unsigned int);
extern void (far pascal *EMIT_INSTRUCTION_HOOK)(unsigned int);
extern void (far pascal *EMIT_OP_AF_HOOK)(unsigned int);
extern void (far pascal *EMIT_OP_B0_HOOK)(unsigned int);
extern void (far pascal *EMIT_OP_76_HOOK)(void);
extern signed char far pascal GET_ASSIGNED_REGISTER(unsigned int);
extern unsigned int far pascal REMAP_JUMP_KIND(unsigned int);
extern void far pascal EMIT_FPU_OP_ON_OPERAND(unsigned int,unsigned int);
extern unsigned int far pascal SWAP_OPERAND_OPCODE(unsigned int);
extern int far pascal FPU_STACK_OPERAND_OR_ZERO(unsigned int);
extern void far pascal EMIT_INSN_NO_OPERANDS(unsigned int);
extern void far pascal EMIT_INSN_NODE(unsigned int,unsigned int);
extern void far pascal EMIT_INSN_REG(unsigned int,unsigned char);
extern void far pascal EMIT_INSN_NODE_IMM(unsigned int,unsigned int,unsigned int);
extern void far pascal EMIT_INSN_NODE_NODE(unsigned int,unsigned int,unsigned int);
extern void far pascal EMIT_INSN_REG_NODE(unsigned int,unsigned char,unsigned int);
extern void far pascal EMIT_INSN_REG_REG(unsigned int,unsigned char,unsigned char);
extern signed char OPTION_MEMORY_MODEL,NEAR_HELPER_CALLS;
extern unsigned int (far pascal *DECLARE_NAMED_GLOBAL_HOOK)(char near *,unsigned int);
extern unsigned int far pascal FIND_OR_ADD_VARIABLE(unsigned int,unsigned char,unsigned char);
extern void far pascal EMIT_INSN_LOCAL(unsigned int,unsigned int);

static void near pascal EMIT_BLOCK_INSTRUCTIONS(unsigned int);
static void near pascal EMIT_HELPER_CALL_FOR_NODE(unsigned int,struct Descriptor near *);
static void near pascal EMIT_REG_ASSIGNED_BINARY(unsigned int,struct Descriptor near *);
static void near pascal EMIT_EVAL_STACK_INSN(unsigned int);
static int near pascal REG_MOVE_OPCODE(int);
static void near pascal EMIT_REGISTER_HISTORY(unsigned int);

#define EMIT() BLOCK_JUMP_HOOK(CNODE_W(block,CNODE_JUMP_KIND),CNODE_W(block,CNODE_TARGET),((CNODE_W(block,CNODE_JUMP_KIND)&0xF8FF)!=1 && (CNODE_W(block,CNODE_FLAGS)&0x100)))
#define FLAGS (*((unsigned long near *)(description+OP_INFO_FLAGS)))
#define HINT description[OP_INFO(7)]
#define VALUE (*((unsigned long far *)MK_FP(CODE_OPERAND_POOL_SEG,cursor)))
#define ARG(r) (*((unsigned int far *)MK_FP(CODE_OPERAND_POOL_SEG,(r))))
#define SYMBOL_FLAGS(r) VAR_B(r,VAR_FLAGS)

/* EMIT_FUNCTION_BODY: emits the code of the current function, block by block (see the
   overview). Sets OUTER_SCOPE_EXIT_VALUE when the outermost scope closes at the end. */
void far pascal EMIT_FUNCTION_BODY(void)
{
    unsigned int block;
    OUTER_SCOPE_EXIT_VALUE=0;
    for (block=CODE_BLOCK_LIST_HEAD;block;) {
        BLOCK_START_HOOK(block);
        REGISTER_HISTORY_CURSOR=CNODE_W(block,CNODE_HISTORY);
        if (CTRL_BREAK_SEEN) ABORT_AFTER_BREAK();
        switch (CNODE_W(block,CNODE_KIND)) {
        case 5:
            EMIT_ASM_STATEMENT(*((unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG,block+CNODE_ASM_TEXT)));
            if (CNODE_W(block,CNODE_JUMP_KIND)&0xF8FF) {
                EMIT();
            }
            break;
        case 1:
            if (OPTION_SOURCE_DEBUG) SCOPE_ENTER_DEBUG_HOOK();
            break;
        /* Scope exit. When it is the last block (no next block, or the next is block 2, probably
           the function's return label) its scope value is kept in OUTER_SCOPE_EXIT_VALUE for the
           epilogue instead of going to SCOPE_EXIT_DEBUG_HOOK now. */
        case 2:
            if (OPTION_SOURCE_DEBUG) {
                _DI=CNODE_W(block,CNODE_NEXT);
                if (!_DI || _DI==2) {
                    OUTER_SCOPE_EXIT_VALUE=CNODE_W(CNODE_W(block,CNODE_SCOPE_ENTRY),CNODE_SCOPE_INFO);
                } else {
                    SCOPE_EXIT_DEBUG_HOOK(CNODE_W(CNODE_W(block,CNODE_SCOPE_ENTRY),CNODE_SCOPE_INFO));
                }
            }
            break;
        case 0:
            EMIT_BLOCK_INSTRUCTIONS(block);
            if (CNODE_W(block,CNODE_JUMP_KIND)&0xF8FF) {
                EMIT();
            }
            break;
        /* Switch block: its selector code, then either a jump table (CNODE_FLAGS 2: emit 0x45
           with register 4 and 1, probably SHL BX,1 to scale the index to words, and let
           RETURN_BLOCK_WORD20_HOOK emit the jump through the table record at offset 0x14)
           or the ordinary closing jump. */
        case 4:
            EMIT_BLOCK_INSTRUCTIONS(block);
            if (CNODE_W(block,CNODE_FLAGS)&2) {
                EMIT_INSN_REG_IMM(OP_SHL_W,4,1);
                RETURN_BLOCK_WORD20_HOOK(*((unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG,block+CNODE_SWITCH_TABLE)));
            } else {
                EMIT();
            }
        }
        block=CNODE_W(block,CNODE_NEXT);
    }
}

/* Overview: the heart of the instruction emitter overlay (ovr162). EMIT_FUNCTION_BODY
   calls EMIT_BLOCK_INSTRUCTIONS for each code or switch block once registers are
   allocated; it walks the block's run of code ops and turns each into x86 instructions
   through the EMIT_INSN_* builders (EMITINSN.C), which fill FIRST_ASM_OPERAND and
   SECOND_ASM_OPERAND and pass an instruction number to EMIT_INSTRUCTION_HOOK (object
   bytes or assembly text). Code-op numbers and instruction numbers share one numbering,
   so a plain op is often emitted with its own opcode as the instruction number.
   Before each op the register history for it is replayed (EMIT_REGISTER_HISTORY), so moves, pushes and spills the allocator recorded come out in place.
   Per op, cursor is the op's record offset (number*4) and description points at its
   CODE_OP_INFO_TABLE entry minus 3; the macros read that entry: FLAGS is the op's flag
   long, HINT its operand-size byte (1 byte, 2 word, so HINT+(OP_MOV_B-1) is MOV byte 0x9B or MOV
   word 0x9C), and VALUE the long operand of a constant op.
   COP_FLAGS bits used: 1 the op is folded into its parent's operand (no code of its own),
   2 the op works in place on its left operand (a store, or e.g. 'OR memory,x'; NEW_CODE_NODE
   then marks that operand folded), 8 its result is used, 0x40 dead, 0x80 already done.
   Register numbers, probably (from EMITINSN.C and the cases here): 0 AX (1 AH), 2 DX,
   4 BX, 6 CX, 8 SI, 9 DI, 10 BP, 11 SP, 12 ES, 13 DS, 14 CS, 15 SS. Instruction numbers,
   probably: 0x94 PUSH, 0x7F POP, 0x95 LEA, 0x96 LES, 0x9B/0x9C MOV, 0x1F ADD word,
   0x57 FWAIT. */

/* EMIT_BLOCK_INSTRUCTIONS: emits all code ops of flow block 'node' (FLOW_BLOCK_POOL_SEG
   offset), setting CURRENT_INSN_INDEX to each op number in turn. Ops folded into an
   operand or dead are skipped except line marks (op 1), which go to LINE_NUMBER_HOOK
   (file, line). Called from EMIT_FUNCTION_BODY directly. */
static void near pascal EMIT_BLOCK_INSTRUCTIONS(unsigned int node)
{
#ifdef TC101
    unsigned int next,operand,child;
    unsigned int count,number,symbol;
    signed char saved,saved2;
#else
    unsigned int count,number,symbol;
    signed char saved,saved2;
    unsigned int next,child,operand;
#endif
    unsigned int cursor;
    unsigned char near *description;
    count=CNODE_W(node,CNODE_OP_COUNT);
    number=CNODE_W(node,CNODE_FIRST_OP);
    cursor=number*4;
    for (;count;--count,++number,cursor+=4) {
        CURRENT_INSN_INDEX=number;
        EMIT_REGISTER_HISTORY(number);
        if (COP_B(cursor,COP_FLAGS)&0x41) {
            if (COP_B(cursor,COP_OPCODE)==OP_LINE)
                LINE_NUMBER_HOOK(OPND_W(cursor,OPND_LEFT),OPND_W(cursor,OPND_SOURCE_LINE));
            continue;
        }
        description=CODE_OP_INFO_TABLE-OP_INFO_FLAGS+COP_B(cursor,COP_OPCODE)*OP_INFO_SIZE;
        /* Table flag 0x2000: the op never produces code. Flag 0x1000: done by a run-time helper. */
        if (FLAGS&0x2000L) continue;
        if (FLAGS&0x1000L) {
            EMIT_HELPER_CALL_FOR_NODE(cursor,(struct Descriptor near *)description);
            continue;
        }
        switch (COP_B(cursor,COP_OPCODE)) {
        /* Register ops: the value is in the fixed register OPND_LEFT; move it when the allocator
           gave the op another register. */
        case OP_REG_B: case OP_REG_W:
            if ((COP_B(cursor,COP_FLAGS)&8)==0) break;
            if (FAR_SC(CODE_OP_POOL_SEG,cursor,COP_REGISTER)!=OPND_W(cursor,OPND_LEFT))
                EMIT_INSN_REG_REG(REG_MOVE_OPCODE(COP_B(cursor,COP_OPCODE)),COP_B(cursor,COP_REGISTER),OPND_B(cursor,OPND_LEFT));
            break;
        case OP_SWITCH_JUMP:
            EMIT_OP_AF_HOOK(OPND_W(cursor,OPND_LEFT));
            break;
        /* Stack adjust after a call (VALUE bytes): ADD SP,n, or when optimising for size and n
           is 2 or 4, one or two POP CX instead (shorter). */
        case OP_DROP_ARGS:
            if (VALUE) {
                if (OPTION_OPTIMIZE_SPEED || VALUE>4UL)
                    EMIT_INSN_REG_IMM(OP_ADD_W,11,OPND_W(cursor,OPND_LEFT));
                else {
                    if (VALUE>2UL) EMIT_INSN_REG(OP_POP,6);
                    EMIT_INSN_REG(OP_POP,6);
                }
            }
            break;
        /* 0x73 is probably PUSHF (INTRINS.C pushes the flags with it before an interrupt
           call through a vector); when its value is used it is popped into the result
           register. 0x74 (probably POPF) re-reads the flags the same way. */
        case OP_PUSHF:
            EMIT_INSN_NO_OPERANDS(OP_PUSHF);
            if (COP_B(cursor,COP_FLAGS)&8) EMIT_INSN_REG(OP_POP,COP_B(cursor,COP_REGISTER));
            break;
#ifndef TC101
        case OP_POPF:
            EMIT_INSN_NO_OPERANDS(OP_POPF);
            if (COP_B(cursor,COP_FLAGS)&8) {
                EMIT_INSN_NO_OPERANDS(OP_PUSHF);
                EMIT_INSN_REG(OP_POP,COP_B(cursor,COP_REGISTER));
            }
            break;
#endif
        /* Probably INT n (INTRINS.C builds op 0x72 from a constant interrupt number): the op
           becomes a constant (op 10) and is emitted as its own immediate operand. */
        case OP_INT:
            COP_B(cursor,COP_OPCODE)=OP_CONST_W;
            EMIT_INSN_NODE(OP_INT,number);
            break;
        case OP_COPY_B: case OP_COPY_W: case OP_COPY_W_SAME:
            if (COP_B(cursor,COP_FLAGS)&8) EMIT_INSN_REG_NODE(HINT+(OP_MOV_B-1),COP_B(cursor,COP_REGISTER),OPND_W(cursor,OPND_LEFT));
            break;
        case OP_LEA:
            if ((COP_B(cursor,COP_FLAGS)&8)==0) break;
            EMIT_INSN_REG_NODE(COP_B(cursor,COP_OPCODE),COP_B(cursor,COP_REGISTER),OPND_W(cursor,OPND_LEFT));
            break;
        case OP_VARARGS:
            if ((COP_B(cursor,COP_FLAGS)&8)==0) break;
            saved2=COP_B(cursor,COP_REGISTER);
            COP_B(cursor,COP_REGISTER)=0xFF;
            EMIT_INSN_REG_NODE(OP_LEA,saved2,number);
            COP_B(cursor,COP_REGISTER)=saved2;
            break;
        /* Raw bytes, probably from __emit__: 0x7A one byte, 0x79 two bytes (low, high). */
        case OP_DB:
            BYTE_HOOK(OPND_B(cursor,OPND_LEFT));
            break;
        case OP_DW:
            BYTE_HOOK(OPND_B(cursor,OPND_LEFT));
            BYTE_HOOK(VALUE>>8);
            break;
        case OP_DW_SEGMENT: case OP_DW_OFFSET:
            EMIT_INSN_NODE(COP_B(cursor,COP_OPCODE),number);
            break;
        /* Load: MOV word into the result register. COP_REGISTER is cleared around the call so
           EMIT_INSN_REG_NODE sees the op as a memory operand, not as the register itself. */
        case OP_VAR_W_HIGH:
            if ((COP_B(cursor,COP_FLAGS)&8)==0) break;
            saved=COP_B(cursor,COP_REGISTER);
            COP_B(cursor,COP_REGISTER)=0xFF;
            EMIT_INSN_REG_NODE(OP_MOV_W,saved,number);
            COP_B(cursor,COP_REGISTER)=saved;
            break;
        /* Load of a far pointer's segment word into ES (12) followed by an op that loads its
           offset: merge the two into one LES. The next op is marked done (0x40), its history is
           replayed now, and this op becomes op 22 so its operand no longer adds 2 (see
           OPERAND_FROM_NODE). The 'else' branch cannot run inside case 27. */
        case OP_MEM_W_HIGH:
            if ((COP_B(cursor,COP_FLAGS)&8)==0) break;
            next=cursor+4;
            saved=COP_B(cursor,COP_REGISTER);
            COP_B(cursor,COP_REGISTER)=0xFF;
            if ((COP_B(next,COP_FLAGS)&0x49)==8 && saved==12) {
                COP_B(next,COP_FLAGS)|=0x40;
                EMIT_REGISTER_HISTORY(number+1);
                if (COP_B(cursor,COP_OPCODE)==OP_MEM_W_HIGH) COP_B(cursor,COP_OPCODE)=OP_MEM_W;
                else {
                    OPND_W(cursor,OPND_RIGHT)-=2;
                }
                EMIT_INSN_REG_NODE(OP_LES,COP_B(next,COP_REGISTER),number);
            } else EMIT_INSN_REG_NODE(OP_MOV_W,saved,number);
            COP_B(cursor,COP_REGISTER)=saved;
            break;
        case OP_MEM_B: case OP_MEM_W:
            if ((COP_B(cursor,COP_FLAGS)&8)==0) break;
            saved=COP_B(cursor,COP_REGISTER);
            COP_B(cursor,COP_REGISTER)=0xFF;
            EMIT_INSN_REG_NODE(HINT+(OP_MOV_B-1),saved,number);
            COP_B(cursor,COP_REGISTER)=saved;
            break;
        /* 0xAF and 0xB0 are switch-table ops (SWITCH.C LOWER_SWITCH_TABLE_SCAN); their code comes
           from output hooks. */
        case OP_SWITCH_TABLE:
            EMIT_OP_B0_HOOK(OPND_W(cursor,OPND_LEFT));
            break;
        case OP_NEED_REGS: case OP_SPILL_REGS: case OP_ARGS_DROPPED:
            break;
        case OP_FLD_ST:
            if (COP_B(cursor,COP_FLAGS)&8) EMIT_INSN_REG(COP_B(cursor,COP_OPCODE),OPND_B(cursor,OPND_LEFT));
            break;
        case OP_FFREE: case OP_FDECSTP:
            EMIT_INSN_REG(COP_B(cursor,COP_OPCODE),OPND_B(cursor,OPND_LEFT));
            break;
        case OP_FSTSW:
            EMIT_INSN_NODE(COP_B(cursor,COP_OPCODE),OPND_W(cursor,OPND_LEFT));
            break;
        case OP_FPU_TOP:
            if ((COP_B(cursor,COP_FLAGS)&8)==0) EMIT_INSN_NO_OPERANDS(OP_FPOP);
            break;
        case OP_FPOP: case OP_FXCH:
            EMIT_INSN_NO_OPERANDS(COP_B(cursor,COP_OPCODE));
            break;
        case OP_TO_FPU_TOP:
            break;
        /* Op 3 (probably a sequence whose value is its left operand): when unused and the right
           operand is on the 8087 stack, emit 0x90 (probably discards that value); when used,
           move the left operand's register into the result register. */
        case OP_SEQUENCE:
            if ((COP_B(cursor,COP_FLAGS)&8)==0 && FPU_STACK_OPERAND_OR_ZERO(OPND_W(OPND_W(cursor,OPND_RIGHT)<<2,OPND_LEFT)))
                EMIT_INSN_NO_OPERANDS(OP_FPOP);
            else if (COP_B(cursor,COP_FLAGS)&8) {
                saved=GET_ASSIGNED_REGISTER(OPND_W(cursor,OPND_LEFT));
                if (COP_B(cursor,COP_REGISTER)!=saved)
                    EMIT_INSN_REG_REG(OP_MOV_W,COP_B(cursor,COP_REGISTER),saved);
            }
            break;
        case OP_MEM_FLT: case OP_MEM_DBL: case OP_MEM_LDBL:
            if (COP_B(cursor,COP_FLAGS)&8) EMIT_INSN_NODE(HINT+(OP_FLD_FLT-4),number);
            break;
        /* 8087 compares (GEN_FPU_COMPARE, SAVEREGS.C). With a memory right operand the compare
           takes it directly; otherwise the operand-less form is used and, unless the operands
           were swapped by a reload (SWAP_OPCODE_FLAG), the block's conditional jump kind goes
           through REMAP_JUMP_KIND. */
        case OP_FCOMP_FLT: case OP_FCOMP_DBL: case OP_FCOMP_LDBL:
            if (OPND_W(cursor,OPND_RIGHT) && (COP_B(OPND_W(cursor,OPND_RIGHT)<<2,COP_FLAGS)&1))
                EMIT_INSN_NODE(COP_B(cursor,COP_OPCODE),OPND_W(cursor,OPND_RIGHT));
            else {
                if (!SWAP_OPCODE_FLAG && (CNODE_W(node,CNODE_JUMP_KIND)&0xF8FF))
                    CNODE_W(node,CNODE_JUMP_KIND)=REMAP_JUMP_KIND(CNODE_W(node,CNODE_JUMP_KIND));
                EMIT_INSN_NO_OPERANDS(COP_B(cursor,COP_OPCODE));
            }
            SWAP_OPCODE_FLAG=0;
            break;
        case OP_SELECT:
            break;
        /* Zero-extend a byte: MOV the high half (register+1, e.g. AH) to 0. */
        case OP_ZERO_EXTEND:
            saved=COP_B(cursor,COP_REGISTER);
            ++saved;
            EMIT_INSN_REG_IMM(OP_MOV_B,saved,0);
            break;
        case OP_CBW: case OP_CWD:
            EMIT_INSN_NO_OPERANDS(COP_B(cursor,COP_OPCODE));
            break;
        /* Address of a variable: for an auto or parameter (VAR_SYMBOL_KIND 5 or 6) emit LEA of
           its frame slot (the op is turned into leaf op 16 for the operand); globals go to the
           default path. */
        case OP_VAR_ADDRESS:
            if ((COP_B(cursor,COP_FLAGS)&8)==0) break;
            symbol=OPND_W(cursor,OPND_VARIABLE);
            if (VAR_B(symbol,VAR_SYMBOL_KIND)!=SC_AUTO && VAR_B(symbol,VAR_SYMBOL_KIND)!=SC_PARAM) goto default_case;
            saved2=COP_B(cursor,COP_REGISTER);
            COP_B(cursor,COP_REGISTER)=0xFF;
            COP_B(cursor,COP_OPCODE)=OP_VAR_W;
            EMIT_INSN_REG_NODE(OP_LEA,saved2,number);
            COP_B(cursor,COP_REGISTER)=saved2;
            break;
        /* Probably a far call through a pointer when the target is not a simple memory operand:
           PUSH CS, the hook's part, push the two pointer words, then 0xA1 (probably RETF, which
           jumps to the pushed address). Otherwise falls into 0x75 with a memory operand. */
        case OP_CALL_FAR_PTR:
            operand=OPND_W(cursor,OPND_LEFT)*4;
            if ((COP_B(operand,COP_FLAGS)&1)==0) {
                EMIT_INSN_REG(OP_PUSH_W,14);
                EMIT_OP_76_HOOK();
                EMIT_INSN_NODE(OP_PUSH_W,OPND_W(cursor,OPND_RIGHT));
                EMIT_INSN_NODE(OP_PUSH_W,OPND_W(cursor,OPND_LEFT));
                EMIT_INSN_NO_OPERANDS(OP_RETF);
                break;
            }
        case OP_CALL_NEAR_PTR:
            EMIT_INSN_NODE(COP_B(cursor,COP_OPCODE),OPND_W(cursor,OPND_LEFT));
            break;
        /* Direct near or far call of the symbol in OPND_LEFT. */
        case OP_CALL_NEAR: case OP_CALL_FAR:
            saved2=COP_B(cursor,COP_REGISTER);
            COP_B(cursor,COP_REGISTER)=0xFF;
            OPND_W(cursor,OPND_RIGHT)=0;
            EMIT_INSN_NODE(COP_B(cursor,COP_OPCODE),number);
            COP_B(cursor,COP_REGISTER)=saved2;
            break;
        /* Shifts and rotates by a constant: the 8086 (OPTION_TARGET_CPU 0) has no shift by an
           immediate count above 1, so emit 'count' shifts by 1, then move the result if the op
           and its left operand ended up in different registers. */
        case OP_SHL_B: case OP_SHL_W: case OP_SHR_B: case OP_SHR_W: case OP_SAR_B: case OP_SAR_W: case OP_RCR_W: case OP_RCL_W: case OP_ROL_W: case OP_ROR_W: {
            unsigned int amount;

            child=OPND_W(cursor,OPND_RIGHT)*4;
            if (COP_B(child,COP_OPCODE)==OP_CONST_B && (COP_B(child,COP_FLAGS)&1) && OPTION_TARGET_CPU==0) {
                amount=OPND_W(child,OPND_LEFT);
                while (amount>0) {
                    EMIT_INSN_NODE_IMM(COP_B(cursor,COP_OPCODE),OPND_W(cursor,OPND_LEFT),1);
                    --amount;
                }
                if ((COP_B(cursor,COP_FLAGS)&10)==10) {
                    amount=GET_ASSIGNED_REGISTER(OPND_W(cursor,OPND_LEFT));
                    if (FAR_SC(CODE_OP_POOL_SEG,cursor,COP_REGISTER)!=amount)
                        EMIT_INSN_REG_NODE(HINT+(OP_MOV_B-1),COP_B(cursor,COP_REGISTER),OPND_W(cursor,OPND_LEFT));
                }
                break;
            }
        }
        /* Generic path, by the op's table flags: 2 an 8087 op, 9 a load of a leaf, otherwise an
           integer op emitted in one of the shapes reg,operand / reg / operand,operand / operand /
           no operands, depending on which operands it has and whether its result is used. */
        default:
default_case:
            if (FLAGS&2L) {
                if (FLAGS&1L) {
                    if (COP_B(cursor,COP_FLAGS)&8) EMIT_INSN_NODE(HINT+(OP_FLD_FLT-4),number);
                } else if (COP_B(cursor,COP_FLAGS)&2) {
                    if (COP_B(cursor,COP_FLAGS)&8)
                        EMIT_EVAL_STACK_INSN(cursor);
                    else if (COP_B(cursor,COP_FLAGS)&0x80)
                        EMIT_INSN_NO_OPERANDS(OP_FPOP);
                    else if (FLAGS&4L)
                        EMIT_INSN_NODE(COP_B(cursor,COP_OPCODE),OPND_W(cursor,OPND_LEFT));
                    else
                        EMIT_FPU_OP_ON_OPERAND(COP_B(cursor,COP_OPCODE),OPND_W(cursor,OPND_LEFT));
                } else {
                    if (OPND_W(cursor,OPND_RIGHT) && (COP_B(OPND_W(cursor,OPND_RIGHT)<<2,COP_FLAGS)&1))
                        EMIT_INSN_NODE(COP_B(cursor,COP_OPCODE),OPND_W(cursor,OPND_RIGHT));
                    else if (SWAP_OPCODE_FLAG)
                        EMIT_INSN_NO_OPERANDS(SWAP_OPERAND_OPCODE(COP_B(cursor,COP_OPCODE)));
                    else
                        EMIT_INSN_NO_OPERANDS(COP_B(cursor,COP_OPCODE));
                    if ((COP_B(cursor,COP_FLAGS)&8)==0)
                        EMIT_INSN_NO_OPERANDS(OP_FPOP);
                }
                SWAP_OPCODE_FLAG=0;
                break;
            }
            if (FLAGS&9L) {
                if ((COP_B(cursor,COP_FLAGS)&8)==0) {
                    if (count>1) break;
                    if ((CNODE_W(node,CNODE_JUMP_KIND)&0xF8FF)==1 || (CNODE_W(node,CNODE_JUMP_KIND)&0xF8FF)==0) break;
                    EMIT_INSN_NODE_IMM(HINT+(OP_CMP_B-1),number,0);
                    break;
                }
                saved=COP_B(cursor,COP_REGISTER);
                COP_B(cursor,COP_REGISTER)=0xFF;
                EMIT_INSN_REG_NODE(HINT+(OP_MOV_B-1),saved,number);
                COP_B(cursor,COP_REGISTER)=saved;
                break;
            }
            saved=GET_ASSIGNED_REGISTER(OPND_W(cursor,OPND_LEFT));
            if ((COP_B(cursor,COP_FLAGS)&2)==0) {
                if (COP_B(cursor,COP_FLAGS)&8) {
                    if (OPND_W(cursor,OPND_RIGHT))
                        EMIT_INSN_REG_NODE(COP_B(cursor,COP_OPCODE),COP_B(cursor,COP_REGISTER),OPND_W(cursor,OPND_RIGHT));
                    else if (OPND_W(cursor,OPND_LEFT))
                        EMIT_INSN_REG(COP_B(cursor,COP_OPCODE),COP_B(cursor,COP_REGISTER));
                    else
                        EMIT_INSN_NO_OPERANDS(COP_B(cursor,COP_OPCODE));
                } else if (OPND_W(cursor,OPND_RIGHT))
                    EMIT_INSN_NODE_NODE(COP_B(cursor,COP_OPCODE),OPND_W(cursor,OPND_LEFT),OPND_W(cursor,OPND_RIGHT));
                else if (OPND_W(cursor,OPND_LEFT))
                    EMIT_INSN_NODE(COP_B(cursor,COP_OPCODE),OPND_W(cursor,OPND_LEFT));
                else
                    EMIT_INSN_NO_OPERANDS(COP_B(cursor,COP_OPCODE));
                break;
            }
            if (COP_B(cursor,COP_FLAGS)&8) {
                if (OPND_W(cursor,OPND_RIGHT))
                    EMIT_REG_ASSIGNED_BINARY(cursor,(struct Descriptor near *)description);
                else if (OPND_W(cursor,OPND_LEFT))
                    EMIT_INSN_NODE(COP_B(cursor,COP_OPCODE),OPND_W(cursor,OPND_LEFT));
                else
                    EMIT_INSN_NO_OPERANDS(COP_B(cursor,COP_OPCODE));
                break;
            }
            if (COP_B(cursor,COP_FLAGS)&0x80) break;
            if (OPND_W(cursor,OPND_RIGHT))
                EMIT_INSN_NODE_NODE(COP_B(cursor,COP_OPCODE),OPND_W(cursor,OPND_LEFT),OPND_W(cursor,OPND_RIGHT));
            else if (OPND_W(cursor,OPND_LEFT))
                EMIT_INSN_NODE(COP_B(cursor,COP_OPCODE),OPND_W(cursor,OPND_LEFT));
            else
                EMIT_INSN_NO_OPERANDS(COP_B(cursor,COP_OPCODE));
        }
    }
    /* Block end: flush a pending FWAIT and a deferred 'MOV ES,memory' (see
       EMIT_INSN_OPTIMIZED), then replay the history entries tagged with the negated last op
       number, which belong after the block's ops. */
    if (FWAIT_PENDING) {
        FIRST_ASM_OPERAND=0;
        SECOND_ASM_OPERAND.kind=0;
        EMIT_INSTRUCTION_HOOK(OP_FWAIT);
        FWAIT_PENDING=0;
    }
    if (ES_LOAD_DEFERRED) {
        FIRST_ASM_OPERAND=1;
        FIRST_OPERAND_REG=12;
        SECOND_ASM_OPERAND=ES_LOAD_DEFERRED_OPERAND;
        EMIT_INSTRUCTION_HOOK(OP_MOV_W);
        ES_LOAD_DEFERRED=0;
    }
    EMIT_REGISTER_HISTORY(-number);
}

/* Overview: part of the instruction emitter overlay (ovr162). Some code ops have no inline
   x86 form and are done by a call to a run-time helper (CODE_OP_INFO_TABLE flag 0x1000,
   tested in EMIT_BLOCK_INSTRUCTIONS). This file turns such a code op into a call: it makes
   the op a leaf op (16) naming the helper symbol, emits the call, then puts back the op's
   assigned register. 'Descriptor' is the op's CODE_OP_INFO_TABLE entry seen from 3 bytes
   earlier (the caller passes CODE_OP_INFO_TABLE-OP_INFO_FLAGS+opcode*OP_INFO_SIZE), so 'index' is the word at
   offset 10 of the entry: the helper's number in a table of near name pointers at DS:5338.
   Instruction numbers used: 0x94 probably PUSH, 0x77 near CALL, 0x78 far CALL; register 14
   is probably CS (see EMIT_INSN_REG_REG, which moves segment registers 12 and up through
   the stack). */

/* EMIT_HELPER_CALL_FOR_NODE: rewrites code op 'node' (its CODE_OP_POOL_SEG offset, op
   number*4) into a call of the run-time helper named by descriptor->index and emits the
   call for the op CURRENT_INSN_INDEX. The helper symbol is declared through
   DECLARE_NAMED_GLOBAL_HOOK and entered in the variable table by FIND_OR_ADD_VARIABLE.
   The op's opcode and operands are overwritten for good; only COP_REGISTER is restored.
   Called from EMIT_BLOCK_INSTRUCTIONS. */
#ifdef TC101
static void near pascal EMIT_HELPER_CALL_FOR_NODE(register unsigned int node,
                               struct Descriptor near *descriptor)
#else
static void near pascal EMIT_HELPER_CALL_FOR_NODE(register unsigned int node,
                               register struct Descriptor near *descriptor)
#endif
{
    unsigned char saved;
#ifdef TC101
    COP_B(node,COP_OPCODE)=OP_VAR_W;
    saved=COP_B(node,COP_REGISTER);
#else
    saved=COP_B(node,COP_REGISTER);
    COP_B(node,COP_OPCODE)=OP_VAR_W;
#endif
    /* Clear the register so EMIT_INSN_NODE emits a memory/symbol operand, not a register. */
    COP_B(node,COP_REGISTER)=0xFF;
    OPND_W(node,OPND_LEFT)=FIND_OR_ADD_VARIABLE(DECLARE_NAMED_GLOBAL_HOOK(((char near * near *)(STR_SLXMUL))[descriptor->index],1),0,16);
    OPND_W(node,OPND_RIGHT)=0;
    /* Tiny model: push CS and make a near call, so a helper that returns far still works
       inside the single segment. Otherwise a near or far call as NEAR_HELPER_CALLS says. */
    if(OPTION_MEMORY_MODEL==MM_TINY) {
        EMIT_INSN_REG(OP_PUSH_W,14);
        EMIT_INSN_NODE(OP_CALL_NEAR,CURRENT_INSN_INDEX);
    } else if(NEAR_HELPER_CALLS)
        EMIT_INSN_NODE(OP_CALL_NEAR,CURRENT_INSN_INDEX);
    else
        EMIT_INSN_NODE(OP_CALL_FAR,CURRENT_INSN_INDEX);
    COP_B(node,COP_REGISTER)=saved;
}

/* Overview: part of the instruction emitter overlay (ovr162). EMIT_BLOCK_INSTRUCTIONS calls
   EMIT_REG_ASSIGNED_BINARY for a two-operand
   integer op that works in place on its left operand (COP_FLAGS 2) and whose result is
   also used (COP_FLAGS 8), such as an assignment used as a value. It looks at
   which registers the allocator gave the two operands (GET_ASSIGNED_REGISTER, 0xFF for
   none) and the result (COP_REGISTER), emits the operation, and adds a register move
   when the result must end up in a different register. 'Descriptor' is the op's
   CODE_OP_INFO_TABLE entry seen from 3 bytes earlier, so operand_size is the op's size
   byte (1 byte, 2 word) and operand_size+(OP_MOV_B-1) gives MOV byte (0x9B) or MOV word (0x9C), probably.
   Every pool read reloads _ES first; the explicit _ES loads, the comma expressions inside
   call arguments and the empty statement 'node=node' are shapes kept for byte matching.
   Note: ES_B(node,OPND_LEFT) read while ES holds CODE_OP_POOL_SEG is the op's opcode byte
   (offset 0, the same as COP_OPCODE), not an operand. */

/* EMIT_REG_ASSIGNED_BINARY: emits binary op 'node' (CODE_OP_POOL_SEG offset) using the
   registers already assigned to its operands; 'descriptor' is its op table entry (see the
   overview). */
static void near pascal EMIT_REG_ASSIGNED_BINARY(register unsigned int node,
                               register struct Descriptor near *descriptor)
{
    unsigned char right,left;
    right=GET_ASSIGNED_REGISTER(OPND_W(node,OPND_RIGHT));
    left=GET_ASSIGNED_REGISTER(OPND_W(node,OPND_LEFT));
    /* Table flag 4: the op writes its result into its left operand (set by NEW_CODE_NODE,
       which marks such a left operand with COP_FLAGS 4). Emit 'op left,right' unless
       COP_FLAGS 0x80 says it is already done, then copy the new value into the result
       register: from the right operand's register when it has one, else from the left
       operand. */
    if((*((unsigned long near *)(CODE_OP_INFO_TABLE+COP_B(node,COP_OPCODE)*OP_INFO_SIZE))&4L)!=0L) {
        if((COP_B(node,COP_FLAGS)&0x80)==0)
            EMIT_INSN_NODE_NODE(COP_B(node,COP_OPCODE),(OPND_W(node,OPND_LEFT)),OPND_W(node,OPND_RIGHT));
        if(COP_B(node,COP_REGISTER)!=right) {
            if(right!=0xFF) EMIT_INSN_REG_REG(descriptor->operand_size+(OP_MOV_B-1),COP_B(node,COP_REGISTER),right);
            else {
                EMIT_INSN_REG_NODE(descriptor->operand_size+(OP_MOV_B-1),(COP_B(node,COP_REGISTER)),
                           (OPND_W(node,OPND_LEFT)));
                /* Preserve the separate original call without emitting code. */
                node=node;
            }
        }
    } else if(left!=0xFF) {
        /* Left operand in a register: operate on that register, then move it into the result
           register when the two differ. */
        EMIT_INSN_REG_NODE(COP_B(node,COP_OPCODE),left,(OPND_W(node,OPND_RIGHT)));
        if(COP_B(node,COP_REGISTER)!=left) EMIT_INSN_REG_REG(descriptor->operand_size+(OP_MOV_B-1),COP_B(node,COP_REGISTER),left);
    } else {
        /* Left operand not in a register: operate in memory and load the result register from
           the left operand; with no result register just emit the op. */
        if(COP_B(node,COP_REGISTER)!=0xFF) {
            EMIT_INSN_NODE_NODE(COP_B(node,OPND_LEFT),(OPND_W(node,OPND_LEFT)),OPND_W(node,OPND_RIGHT));
            EMIT_INSN_REG_NODE(descriptor->operand_size+(OP_MOV_B-1),(COP_B(node,COP_REGISTER)),
                       (OPND_W(node,OPND_LEFT)));
        } else {
            EMIT_INSN_REG_NODE(COP_B(node,COP_OPCODE),left,(OPND_W(node,OPND_RIGHT)));
        }
    }
}

/* Overview: part of the instruction emitter overlay (ovr162). EMIT_BLOCK_INSTRUCTIONS calls
   this for an op whose table entry marks it as an 8087 operation (CODE_OP_INFO_TABLE flag 2)
   when the op has COP_FLAGS 2 and 8 set (it works in place on its left operand, and its
   result is used again). ARG(r) is the op's left operand word (OPND_LEFT), and
   SYMBOL_FLAGS(r) is the VAR_FLAGS byte of a variable-table entry (bit 2: the variable
   lives in a register). Op 0x6C is the floating store built by GEN_FPU_STORE and
   GEN_FLOAT_POSTINC_DEC (SAVEREGS.C), probably a store-and-pop; 0x68 is probably the
   matching store without pop. For other ops the code relies on the instruction numbering:
   with OPTION_FAST_FLOAT one instruction 'op-2' is emitted, otherwise 'op' followed by
   'op-5'. Which mnemonics those are is not visible here. */

/* EMIT_EVAL_STACK_INSN: emits the instruction(s) for floating op 'node' (CODE_OP_POOL_SEG
   offset) whose value must stay on the 8087 stack because it is used again. Does nothing
   for an op with COP_FLAGS 0x80. Called from EMIT_BLOCK_INSTRUCTIONS directly. */
static void near pascal EMIT_EVAL_STACK_INSN(register unsigned int node)
{
    register unsigned int child;
    unsigned int symbol;
    if((COP_B(node,COP_FLAGS)&0x80)!=0) return;
    if(COP_B(node,COP_OPCODE)==OP_FSTP_LDBL) {
        /* A store whose target is a variable leaf (table flag 1) held in a register: one
           instruction 0x68 does it. Otherwise first emit 0x8C with register 0 (probably a copy of
           the stack top, so the stored value stays on the stack) and then the store itself. */
        child=ARG(node)*4;
        if((*((unsigned long near *)(CODE_OP_INFO_TABLE+COP_B(child,COP_OPCODE)*OP_INFO_SIZE))&1L)!=0L) {
            symbol=ARG(child);
            if((SYMBOL_FLAGS(symbol)&2)!=0) {
                EMIT_INSN_NODE(OP_FST_FLT,ARG(node));
                return;
            }
        }
        EMIT_INSN_REG(OP_FLD_ST,0);
        EMIT_INSN_NODE(COP_B(node,COP_OPCODE),ARG(node));
    } else if(OPTION_FAST_FLOAT!=0) {
        EMIT_INSN_NODE(COP_B(node,COP_OPCODE)-2,ARG(node));
    } else {
        EMIT_INSN_NODE(COP_B(node,COP_OPCODE),ARG(node));
        EMIT_INSN_NODE(COP_B(node,COP_OPCODE)-5,ARG(node));
    }
}

/* Overview: one small helper of the emitter. OPCODE_DESCRIPTOR_TABLE is the same table of 19
   bytes per op as CODE_OP_INFO_TABLE, seen from 3 bytes earlier, so 'flags' is the op's flag
   long and operand_size its operand-size byte (EMIT_BLOCK_INSTRUCTIONS reads the same byte as
   HINT). Instruction numbers and code-op numbers share one numbering: 0x9B and 0x9C are
   probably the byte and word forms of MOV (HINT+(OP_MOV_B-1)). */

/* REG_MOVE_OPCODE: returns the register-to-register move instruction for code op 'kind':
   0x9B (probably MOV byte) when the op's operand size is 1, otherwise 0x9C (probably MOV
   word). Used by EMIT_BLOCK_INSTRUCTIONS for register ops 7 and 8 whose value sits in a
   different register from the one the allocator gave the op. */
static int near pascal REG_MOVE_OPCODE(int kind)
{
    if(OPCODE_DESCRIPTOR_TABLE[kind].operand_size!=1) return OP_MOV_W;
    else return OP_MOV_B;
}

/* Overview: part of the instruction emitter overlay (ovr162). The register allocator
   (REGALLOC.C RECORD_REGISTER_MOVE) and the 8087 stack code (SAVEREGS.C) do not change
   the code ops when a value has to move; they append 9-byte entries to
   REG_HISTORY_POOL_SEG, each tagged with the op number before which it happens
   (RHIST_INSN_INDEX). While emitting, REGISTER_HISTORY_CURSOR walks these entries in
   step with the ops: EMIT_FUNCTION_BODY sets it to a block's CNODE_HISTORY and
   EMIT_BLOCK_INSTRUCTIONS calls EMIT_REGISTER_HISTORY before each op and once more with
   the negated last op number for the block's closing entries. Replaying an entry emits
   the x86 instruction and updates COP_REGISTER of the moved op so later operands see the
   new place. Instruction numbers used, probably: 0x9A XCHG, 0x94 PUSH, 0x7F POP, 0x9B/0x9C
   MOV byte/word, 0x6C store and 0x67 load of an 8087 value to/from a temporary (both
   through EMIT_INSN_LOCAL). */

/* EMIT_REGISTER_HISTORY: emits every history entry at REGISTER_HISTORY_CURSOR tagged with
   op number 'index', advancing the cursor past them. Action 5 (reload) also sets
   SWAP_OPCODE_FLAG from the entry's RHIST_REGISTER byte, which then tells the emitter to
   use the operand-swapped form of the next instruction (SWAP_OPERAND_OPCODE). */
static void near pascal EMIT_REGISTER_HISTORY(unsigned int index)
{
    register unsigned int node;
    unsigned char saved;
    while(REGISTER_HISTORY_CURSOR<HISTORY_END_OFFSET &&
          (RHIST_W(REGISTER_HISTORY_CURSOR,RHIST_INSN_INDEX))==index) {
        node=RHIST_W(REGISTER_HISTORY_CURSOR,RHIST_VALUE_OP)*4;
        saved=RHIST_B(REGISTER_HISTORY_CURSOR,RHIST_REGISTER);
        switch((int)RHIST_B(REGISTER_HISTORY_CURSOR,RHIST_ACTION)) {
        /* Exchange: swap the registers of the value op and its partner op (RHIST_PARTNER). */
        case 6:
            EMIT_INSN_REG_REG(OP_XCHG,saved,(COP_B(node,COP_REGISTER)));
            _AL=COP_B(node,COP_REGISTER);
            _BX=RHIST_W(REGISTER_HISTORY_CURSOR,RHIST_PARTNER);
            _BX<<=2;
            COP_B(_BX,COP_REGISTER)=_AL;
            COP_B(node,COP_REGISTER)=saved;
            break;
        /* Push: save the value's register on the stack. */
        case 1:
            EMIT_INSN_REG(OP_PUSH_W,(COP_B(node,COP_REGISTER)));
            break;
        /* Pop: the value comes back from the stack into register 'saved'. */
        case 2:
            COP_B(node,COP_REGISTER)=saved;
            EMIT_INSN_REG(OP_POP,saved);
            break;
        /* Move: copy the value into register 'saved'; RHIST_IS_WORD picks MOV word or byte. */
        case 3:
            EMIT_INSN_REG_REG((RHIST_B(REGISTER_HISTORY_CURSOR,RHIST_IS_WORD)&1) ? OP_MOV_W : OP_MOV_B,saved,
                       (COP_B(node,COP_REGISTER)));
            COP_B(node,COP_REGISTER)=saved;
            break;
        /* Spill: store an 8087 stack value into its temporary (RHIST_PARTNER). */
        case 4:
            EMIT_INSN_LOCAL(OP_FSTP_LDBL,(RHIST_W(REGISTER_HISTORY_CURSOR,RHIST_PARTNER)));
            break;
        /* Reload: load the spilled 8087 value back from its temporary. */
        case 5:
            EMIT_INSN_LOCAL(OP_FLD_LDBL,(RHIST_W(REGISTER_HISTORY_CURSOR,RHIST_PARTNER)));
            SWAP_OPCODE_FLAG=saved;
        }
        REGISTER_HISTORY_CURSOR+=RHIST_SIZE;
    }
}

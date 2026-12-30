/* target: ovr161_C104UNIT */
/* Role: instruction emitters (EMIT_INSN_*). Entry points: EMIT_INSN_NO_OPERANDS,
   EMIT_INSN_STACK_REG, EMIT_INSN_REG_STACK, EMIT_INSN_REG, EMIT_INSN_NODE,
   EMIT_INSN_REG_REG, EMIT_INSN_REG_NODE, EMIT_INSN_REG_IMM (+5 more). Map of all sources:
   docs/SOURCE-MAP.md. */
/* opts: -mm -y -G -O -Z -p -Y */
/* Overview: the bottom of the code generator's emit path. Every instruction the back end
   produces goes through one of the EMIT_INSN_* builders here: each fills the two operand
   records FIRST_ASM_OPERAND and SECOND_ASM_OPERAND (the same records the inline assembler
   uses) and passes an instruction number to EMIT_INSN_OPTIMIZED, which applies a few
   last-moment rewrites and calls EMIT_INSTRUCTION_HOOK (object bytes or assembly text,
   chosen by the output layer). Callers: EMITFUNC.C, FRAME.C, SAVEREGS.C and others.
   An operand record (struct Operand) is 9 bytes: the kind (OPK_: none, register, offset
   of a symbol plus displacement, segment of a symbol, immediate, memory), the segment
   override register (FIRST_OPERAND_SEG_REG), the index register, the base or plain
   register (FIRST_OPERAND_REG), the displacement or immediate (FIRST_OPERAND_VALUE) and
   the symbol; REG_NONE means no register. Registers are the REG_ numbers and
   instructions the OP_ numbers of code ops (OPCODE.H).
   OPERAND_FROM_NODE turns a code op (with its assigned register, variable, frame offset
   or address arithmetic) into an operand record; ADD_NODE_TO_OPERAND folds address
   arithmetic (constants, variables, OP_ADD_W additions) into one record. */
#include <dos.h>
#include "VERSION.H"
#include "RTL.H"
#include "DATA.H"
#include "OPCODE.H"
#include "SYMCLASS.H"
#include "POOL.H"

struct Operand {
    unsigned int kind;
    signed char segment_reg,index_reg,base_reg;
    int number;
    unsigned int symbol;
};
extern struct Operand FIRST_ASM_OPERAND,SECOND_ASM_OPERAND;
/* the same record through OW and OB of OPERAND_FROM_NODE */
#define O_KIND      0
#define O_SEG_REG   2
#define O_INDEX_REG 3
#define O_REG       4
#ifdef TC101
#define O_VALUE     (5+WORD_PAD)
#define O_SYMBOL    (7+WORD_PAD)
#else
#define O_VALUE     5
#define O_SYMBOL    7
#endif


void far pascal EMIT_INSN_NO_OPERANDS(unsigned int insn);
static void near pascal EMIT_INSN_OPTIMIZED(register int insn);

/* EMIT_INSN_NO_OPERANDS: emits instruction 'insn' (an OP_ number) with no operands. */
void far pascal EMIT_INSN_NO_OPERANDS(unsigned int insn)
{
    FIRST_ASM_OPERAND.kind = OPK_NONE;
    SECOND_ASM_OPERAND.kind = OPK_NONE;
    EMIT_INSN_OPTIMIZED(insn);
}


void far pascal EMIT_INSN_STACK_REG(unsigned int insn, unsigned int offset, unsigned char reg);

/* EMIT_INSN_STACK_REG: emits instruction 'insn' with operands [BP+offset] (BP as base,
   no index, no segment override) and register 'reg'. */
void far pascal EMIT_INSN_STACK_REG(unsigned int insn, unsigned int offset, unsigned char reg)
{
    RTL_MEMSET(&FIRST_ASM_OPERAND, 0, sizeof(struct Operand));
    FIRST_OPERAND_INDEX_REG = REG_NONE;
    FIRST_OPERAND_SEG_REG = REG_NONE;
    FIRST_ASM_OPERAND.kind = OPK_MEMORY;
    FIRST_OPERAND_REG = REG_BP;
    FIRST_OPERAND_VALUE = offset;
    SECOND_ASM_OPERAND.kind = OPK_REGISTER;
    SECOND_OPERAND_REG = reg;
    EMIT_INSN_OPTIMIZED(insn);
}




#ifdef TC101
extern unsigned int VARIABLE_TABLE_SEG;

/* EMIT_INSN_VARIABLE_REG: emits instruction 'insn' with variable-table entry 'variable',
   in its register or in memory, as the first operand and register 'reg' (REG_NONE for
   none) as the second. Only 1.01 has it; nothing calls it. */
void far pascal EMIT_INSN_VARIABLE_REG(unsigned int insn, unsigned int variable, unsigned char reg)
{
    if (VAR_B(variable, VAR_FLAGS) & VARF_IN_REGISTER) {
        FIRST_ASM_OPERAND.kind = OPK_REGISTER;
        FIRST_OPERAND_REG = VAR_B(variable, VAR_REGISTER);
    } else {
        RTL_MEMSET(&FIRST_ASM_OPERAND, 0, sizeof(struct Operand));
        FIRST_ASM_OPERAND.kind = OPK_MEMORY;
        FIRST_OPERAND_REG = REG_BP;
        FIRST_OPERAND_INDEX_REG = REG_NONE;
        FIRST_OPERAND_SEG_REG = REG_NONE;
        FIRST_OPERAND_VALUE = VAR_W(variable, VAR_FRAME_OFFSET);
    }
    if (reg != REG_NONE) {
        SECOND_ASM_OPERAND.kind = OPK_REGISTER;
        SECOND_OPERAND_REG = reg;
    } else
        SECOND_ASM_OPERAND.kind = OPK_NONE;
    EMIT_INSN_OPTIMIZED(insn);
}
#else
void far pascal EMIT_INSN_REG_STACK(unsigned int insn, unsigned char reg, unsigned int offset);

/* EMIT_INSN_REG_STACK: the reverse order: register 'reg', then [BP+offset]. */
void far pascal EMIT_INSN_REG_STACK(unsigned int insn, unsigned char reg, unsigned int offset)
{
    RTL_MEMSET(&SECOND_ASM_OPERAND, 0, sizeof(struct Operand));
    SECOND_OPERAND_INDEX_REG = REG_NONE;
    SECOND_OPERAND_SEG_REG = REG_NONE;
    SECOND_ASM_OPERAND.kind = OPK_MEMORY;
    SECOND_OPERAND_REG = REG_BP;
    SECOND_OPERAND_VALUE = offset;
    FIRST_ASM_OPERAND.kind = OPK_REGISTER;
    FIRST_OPERAND_REG = reg;
    EMIT_INSN_OPTIMIZED(insn);
}
#endif


void far pascal EMIT_INSN_REG(unsigned int insn, unsigned char reg);

/* EMIT_INSN_REG: emits instruction 'insn' with the single register operand 'reg'. */
void far pascal EMIT_INSN_REG(unsigned int insn, unsigned char reg)
{
    FIRST_ASM_OPERAND.kind = OPK_REGISTER;
    FIRST_OPERAND_REG = reg;
    SECOND_ASM_OPERAND.kind = OPK_NONE;
    EMIT_INSN_OPTIMIZED(insn);
}


void far pascal EMIT_INSN_NODE(unsigned int insn, unsigned int op);
static void near pascal OPERAND_FROM_NODE(char near *output,unsigned int node);

/* EMIT_INSN_NODE: emits instruction 'insn' whose one operand is code op 'op' (the
   number of the op), converted by OPERAND_FROM_NODE. */
void far pascal EMIT_INSN_NODE(unsigned int insn, unsigned int op)
{
    OPERAND_FROM_NODE((char near *)&FIRST_ASM_OPERAND, op);
    SECOND_ASM_OPERAND.kind = OPK_NONE;
    EMIT_INSN_OPTIMIZED(insn);
}


void far pascal EMIT_INSN_REG_REG(unsigned int insn, signed char dest, signed char source);

/* EMIT_INSN_REG_REG: emits 'insn' with register operands 'dest' (destination) and
   'source'. When both are segment registers (REG_ES and up) the 8086 has no such move,
   so it becomes PUSH source, POP dest, or nothing if they are the same. */
void far pascal EMIT_INSN_REG_REG(unsigned int insn, signed char dest, signed char source)
{
    if (dest >= REG_ES && source >= REG_ES) {
#ifdef TC101
        EMIT_INSN_REG(OP_PUSH_W,(unsigned char)source);
        EMIT_INSN_REG(OP_POP,(unsigned char)dest);
#else
        if (dest != source) {
            EMIT_INSN_REG(OP_PUSH_W,(unsigned char)source);
            EMIT_INSN_REG(OP_POP,(unsigned char)dest);
        }
#endif
        return;
    }
    FIRST_ASM_OPERAND.kind = OPK_REGISTER;
    FIRST_OPERAND_REG = dest;
    SECOND_ASM_OPERAND.kind = OPK_REGISTER;
    SECOND_OPERAND_REG = source;
    EMIT_INSN_OPTIMIZED(insn);
}


void far pascal EMIT_INSN_REG_NODE(unsigned int insn,unsigned char reg,unsigned int op);
/* EMIT_INSN_REG_NODE: emits 'insn' with register 'reg' and code op 'op'. When the op
   turns out to sit in a register it goes through EMIT_INSN_REG_REG so segment-register
   moves are handled. */
void far pascal EMIT_INSN_REG_NODE(unsigned int insn,unsigned char reg,unsigned int op)
{
#ifndef TC101
    register unsigned int number=insn;
#endif
    FIRST_ASM_OPERAND.kind=OPK_REGISTER;
    FIRST_OPERAND_REG=reg;
    OPERAND_FROM_NODE((char near *)&SECOND_ASM_OPERAND,op);
#ifdef TC101
    EMIT_INSN_OPTIMIZED(insn);
#else
    if(SECOND_ASM_OPERAND.kind==OPK_REGISTER) EMIT_INSN_REG_REG(number,FIRST_OPERAND_REG,SECOND_OPERAND_REG);
    else EMIT_INSN_OPTIMIZED(number);
#endif
}


void far pascal EMIT_INSN_REG_IMM(unsigned int insn, unsigned char reg, unsigned int immediate);

/* EMIT_INSN_REG_IMM: emits 'insn' with register 'reg' and immediate 'immediate'. */
void far pascal EMIT_INSN_REG_IMM(unsigned int insn, unsigned char reg, unsigned int immediate)
{
    FIRST_ASM_OPERAND.kind = OPK_REGISTER;
    FIRST_OPERAND_REG = reg;
    SECOND_ASM_OPERAND.kind = OPK_IMMEDIATE;
    SECOND_OPERAND_VALUE = immediate;
    EMIT_INSN_OPTIMIZED(insn);
}


void far pascal EMIT_INSN_NODE_REG(unsigned int insn, unsigned int op, unsigned char reg);

/* EMIT_INSN_NODE_REG: emits 'insn' with code op 'op' then register 'reg'. */
void far pascal EMIT_INSN_NODE_REG(unsigned int insn, unsigned int op, unsigned char reg)
{
    OPERAND_FROM_NODE((char near *)&FIRST_ASM_OPERAND, op);
    SECOND_ASM_OPERAND.kind = OPK_REGISTER;
    SECOND_OPERAND_REG = reg;
    EMIT_INSN_OPTIMIZED(insn);
}


void far pascal EMIT_INSN_NODE_NODE(unsigned int insn, unsigned int left, unsigned int right);

/* EMIT_INSN_NODE_NODE: emits instruction 'insn' with code ops 'left' (first operand)
   and 'right' (second operand). */
void far pascal EMIT_INSN_NODE_NODE(unsigned int insn, unsigned int left, unsigned int right)
{
    OPERAND_FROM_NODE((char near *)&FIRST_ASM_OPERAND, left);
    OPERAND_FROM_NODE((char near *)&SECOND_ASM_OPERAND, right);
    EMIT_INSN_OPTIMIZED(insn);
}


void far pascal EMIT_INSN_NODE_IMM(unsigned int insn, unsigned int op, unsigned int immediate);

/* EMIT_INSN_NODE_IMM: emits 'insn' with code op 'op' and immediate 'immediate'. */
void far pascal EMIT_INSN_NODE_IMM(unsigned int insn, unsigned int op, unsigned int immediate)
{
    OPERAND_FROM_NODE((char near *)&FIRST_ASM_OPERAND, op);
    SECOND_ASM_OPERAND.kind = OPK_IMMEDIATE;
    SECOND_OPERAND_VALUE = immediate;
    EMIT_INSN_OPTIMIZED(insn);
}


void far pascal EMIT_INSN_LOCAL(unsigned int insn, unsigned int variable);
extern unsigned int VARIABLE_TABLE_SEG;


/* EMIT_INSN_LOCAL: emits 'insn' with one operand, the frame slot [BP+offset] of
   variable-table entry 'variable' (VAR_FRAME_OFFSET). Used for 8087 spill temporaries
   (EMITFUNC.C). */
#ifdef TC101
void far pascal EMIT_INSN_LOCAL(unsigned int insn, unsigned int variable)
#else
void far pascal EMIT_INSN_LOCAL(unsigned int insn, register unsigned int variable)
#endif
{
    RTL_MEMSET(&FIRST_ASM_OPERAND, 0, sizeof(struct Operand));
    FIRST_ASM_OPERAND.kind = OPK_MEMORY;
    FIRST_OPERAND_REG = REG_BP;
    FIRST_OPERAND_INDEX_REG = REG_NONE;
    FIRST_OPERAND_SEG_REG = REG_NONE;
    FIRST_OPERAND_VALUE = *((unsigned int far *)MK_FP(VARIABLE_TABLE_SEG, variable + VAR_FRAME_OFFSET));
    SECOND_ASM_OPERAND.kind = OPK_NONE;
    EMIT_INSN_OPTIMIZED(insn);
}


static void near pascal EMIT_PENDING_FWAIT(register unsigned int insn);
extern struct Operand  ES_LOAD_DEFERRED_OPERAND;
extern signed char FWAIT_PENDING,ES_LOAD_DEFERRED;
extern void (far pascal *EMIT_INSTRUCTION_HOOK)(unsigned int);

/* EMIT_INSN_OPTIMIZED: last-moment rewrites of instruction 'insn' with the operands
   already in FIRST_ASM_OPERAND/SECOND_ASM_OPERAND, then the output hook. Two
   instructions are held back instead of emitted at once:
   - a 'MOV ES,memory' (OP_COPY_W, OP_COPY_W_SAME or OP_MOV_W with REG_ES and a memory
     operand) is kept in ES_LOAD_DEFERRED_OPERAND; if the next instruction is MOV word
     reg,[same address-2] the pair becomes LES reg,[address], otherwise the held move is
     emitted first (the current operands are saved around it);
   - FWAIT is only noted in FWAIT_PENDING and emitted by EMIT_PENDING_FWAIT before the
     next instruction that needs it.
   The other rewrites are size optimisations: CMP reg,0 becomes OR reg,reg, MOV reg,0
   becomes XOR reg,reg, a move of a register to itself is dropped, ADD/SUB by 1, -1 (and
   2 for word registers) become INC/DEC instructions, a byte PUSH is a word PUSH, and
   OP_ARGS_DROPPED and 0xB1 emit nothing. */
static void near pascal EMIT_INSN_OPTIMIZED(register int insn)
{
    unsigned char saved[3*sizeof(struct Operand)];
    if(ES_LOAD_DEFERRED) {
        if(insn==OP_MOV_W && ES_LOAD_DEFERRED_OPERAND.base_reg==SECOND_ASM_OPERAND.base_reg &&
           ES_LOAD_DEFERRED_OPERAND.index_reg==SECOND_ASM_OPERAND.index_reg && ES_LOAD_DEFERRED_OPERAND.segment_reg==SECOND_ASM_OPERAND.segment_reg &&
           ES_LOAD_DEFERRED_OPERAND.symbol==SECOND_ASM_OPERAND.symbol && SECOND_ASM_OPERAND.number+2==ES_LOAD_DEFERRED_OPERAND.number)
            insn=OP_LES;
        else {
            RTL_MEMMOVE(saved,&FIRST_ASM_OPERAND,3*sizeof(struct Operand));
            FIRST_ASM_OPERAND.kind=OPK_REGISTER;
            FIRST_OPERAND_REG=REG_ES;
            SECOND_ASM_OPERAND=ES_LOAD_DEFERRED_OPERAND;
            EMIT_INSTRUCTION_HOOK(OP_MOV_W);
            RTL_MEMMOVE(&FIRST_ASM_OPERAND,saved,3*sizeof(struct Operand));
        }
        ES_LOAD_DEFERRED=0;
    }
    switch(insn) {
#ifdef IDE   /* the IDE names the shift instructions here, BCC three other numbers */
    case OP_SHL_B: case OP_SHL_W: case OP_SHR_B: case OP_SHR_W: case OP_SAR_B: case OP_SAR_W: case OP_RCR_W: case OP_RCL_W:
        break;
#else
    case OP_SELECT:
        break;
    case OP_LINE:
        break;
    case OP_NOP:
        break;
#endif
    case OP_FWAIT:
        FWAIT_PENDING=1;
        return;
    case OP_CMP_B: case OP_CMP_W:
        if(FIRST_ASM_OPERAND.kind==OPK_REGISTER && SECOND_ASM_OPERAND.kind==OPK_IMMEDIATE && SECOND_ASM_OPERAND.number==0) {
            insn+=OP_OR_B-OP_CMP_B;
            SECOND_ASM_OPERAND.kind=OPK_REGISTER;
            SECOND_ASM_OPERAND.base_reg=FIRST_OPERAND_REG;
        }
        break;
    case OP_PUSH_B:
        insn=OP_PUSH_W;
        break;
    case OP_COPY_W: case OP_COPY_W_SAME: case OP_MOV_W:
        if(FIRST_ASM_OPERAND.kind==OPK_REGISTER && FIRST_OPERAND_REG==REG_ES && SECOND_ASM_OPERAND.kind==OPK_MEMORY) {
            ES_LOAD_DEFERRED_OPERAND=SECOND_ASM_OPERAND;
            ES_LOAD_DEFERRED=1;
            return;
        }
        if(FIRST_ASM_OPERAND.kind==OPK_REGISTER && SECOND_ASM_OPERAND.kind==OPK_IMMEDIATE && SECOND_ASM_OPERAND.number==0) {
            insn=OP_XOR_W;
            SECOND_ASM_OPERAND.kind=OPK_REGISTER;
            SECOND_ASM_OPERAND.base_reg=FIRST_OPERAND_REG;
            break;
        }
    case OP_COPY_B: case OP_MOV_B:
        /* MOV between registers: drop a move to the same register; a byte move whose source is
           SI or above (no byte form) is made a word MOV. The self-assignment of
           FIRST_OPERAND_REG does nothing; both BCC.EXE and BC.EXE have it. */
        if(FIRST_ASM_OPERAND.kind==OPK_REGISTER && SECOND_ASM_OPERAND.kind==OPK_REGISTER) {
            if((signed char)FIRST_OPERAND_REG==SECOND_ASM_OPERAND.base_reg) return;
            if(insn==OP_MOV_W || insn==OP_COPY_W) break;
            if(SECOND_ASM_OPERAND.base_reg>7) {
                insn=OP_MOV_W;
                FIRST_OPERAND_REG=FIRST_OPERAND_REG;
            }
        }
        break;
    /* ADD byte/word by 1 -> INC; word register by 2 -> two INCs (one emitted by the
       recursive call, one by the normal path); by -1 -> DEC. */
    case OP_ADD_B: case OP_ADD_W:
        if(SECOND_ASM_OPERAND.kind==OPK_IMMEDIATE) {
            if(SECOND_ASM_OPERAND.number==1) {
                SECOND_ASM_OPERAND.kind=OPK_NONE;
                insn+=OP_INC_B-OP_ADD_B;
            } else if(SECOND_ASM_OPERAND.number==2 && FIRST_ASM_OPERAND.kind==OPK_REGISTER && insn==OP_ADD_W) {
                SECOND_ASM_OPERAND.kind=OPK_NONE;
                insn+=OP_INC_B-OP_ADD_B;
                EMIT_INSN_OPTIMIZED(insn);
            } else if(SECOND_ASM_OPERAND.number==-1) {
                SECOND_ASM_OPERAND.kind=OPK_NONE;
                insn+=OP_DEC_B-OP_ADD_B;
            }
        }
        break;
    /* SUB byte/word: the same with INC and DEC exchanged. */
    case OP_SUB_B: case OP_SUB_W:
        if(SECOND_ASM_OPERAND.kind==OPK_IMMEDIATE) {
            if(SECOND_ASM_OPERAND.number==1) {
                SECOND_ASM_OPERAND.kind=OPK_NONE;
                insn+=OP_DEC_B-OP_SUB_B;
            } else if(SECOND_ASM_OPERAND.number==2 && FIRST_ASM_OPERAND.kind==OPK_REGISTER && insn==OP_SUB_W) {
                SECOND_ASM_OPERAND.kind=OPK_NONE;
                insn+=OP_DEC_B-OP_SUB_B;
                EMIT_INSN_OPTIMIZED(insn);
            } else if(SECOND_ASM_OPERAND.number==-1) {
                SECOND_ASM_OPERAND.kind=OPK_NONE;
                insn+=OP_INC_B-OP_SUB_B;
            }
        }
        break;
    case OP_ARGS_DROPPED: case OP_SWITCH_TABLE+1:
        return;
    }
    EMIT_PENDING_FWAIT(insn);
    EMIT_INSTRUCTION_HOOK(insn);
}


extern signed char FWAIT_PENDING;

/* EMIT_PENDING_FWAIT: if an FWAIT is pending, decides before instruction 'insn' whether
   it must be emitted now: when 'insn' has a memory operand, is LEAVE, POP, RETF, RET or
   IRET, or has SP as its first operand. The FWAIT itself is left out when 'insn' is an
   8087 instruction (OPF_FPU), which waits by itself; either way the pending mark is then
   cleared. An instruction that works on registers only leaves the FWAIT pending. */
static void near pascal EMIT_PENDING_FWAIT(register unsigned int insn)
{
    unsigned int first_kind,second_kind;
    register unsigned char near *description;
#ifdef TC101
    description=CODE_OP_INFO_TABLE-OP_INFO_FLAGS+insn*OP_INFO_SIZE;
    if(!FWAIT_PENDING) return;
#else
    if(!FWAIT_PENDING) return;
    description=CODE_OP_INFO_TABLE-OP_INFO_FLAGS+insn*OP_INFO_SIZE;
#endif
    if(FIRST_ASM_OPERAND.kind==OPK_MEMORY || SECOND_ASM_OPERAND.kind==OPK_MEMORY || insn==OP_LEAVE || insn==OP_POP ||
       insn==OP_IRET || insn==OP_RET || insn==OP_RETF ||
       (FIRST_ASM_OPERAND.kind==OPK_REGISTER && FIRST_OPERAND_REG==REG_SP)) {
        if((*((unsigned long near *)(description+OP_INFO_FLAGS))&OPF_FPU)==0L) {
            first_kind=FIRST_ASM_OPERAND.kind;
            second_kind=SECOND_ASM_OPERAND.kind;
            FIRST_ASM_OPERAND.kind=OPK_NONE;
            SECOND_ASM_OPERAND.kind=OPK_NONE;
            EMIT_INSTRUCTION_HOOK(OP_FWAIT);
            FIRST_ASM_OPERAND.kind=first_kind;
            SECOND_ASM_OPERAND.kind=second_kind;
        }
        FWAIT_PENDING=0;
    }
}


static void near pascal ASSIGN_NODE_REGISTER(unsigned int cell);
static void near pascal ADD_NODE_TO_OPERAND(register struct Operand near *output,unsigned int node);
static void near pascal SET_SEGMENT_OVERRIDE(unsigned int operand, unsigned char reg);
#define OW(n) (*((unsigned int near *)(output+(n))))
#define OB(n) (*((signed char near *)(output+(n))))

/* OPERAND_FROM_NODE: fills the operand record at 'output' (OW/OB read and write its
   words and bytes) for code op 'node' (the number of the op). An op with an assigned
   register is a register operand. Otherwise by opcode: the register ops; OP_STACK_SLOT a
   stack slot relative to the frame; OP_VAR_ADDRESS and OP_DW_OFFSET the address of a
   variable (its BP-relative frame slot for autos and parameters, which EMITFUNC.C turns
   into LEA, else the symbol's offset); OP_VAR_SEGMENT and OP_DW_SEGMENT the segment of a
   symbol; the OP_VAR_ ops and direct calls a variable with offset, or the register of a
   register variable (VARF_IN_REGISTER), whose number is adjusted by the op's register
   class for byte or 8087 forms; OP_VARARGS the address behind the parameters; the OP_MEM_
   ops an indirect operand built from the address op, with the right operand's register
   as segment override (OP_MEM_W_HIGH reads the word at +2); the OP_CONST_ ops an
   immediate. */
static void near pascal OPERAND_FROM_NODE(char near *output,unsigned int node)
{
    unsigned int child,variable;
    unsigned int cell;
    RTL_MEMSET(output,0,sizeof(struct Operand));
    OB(O_SEG_REG)=-1;
    OB(O_REG)=-1;
    OB(O_INDEX_REG)=-1;
    cell=node*4;
    if (COP_B(cell,COP_REGISTER)!=REG_NONE) {
        OW(O_KIND)=OPK_REGISTER;
        OB(O_REG)=COP_B(cell,COP_REGISTER);
        return;
    }
    switch (COP_B(cell,COP_OPCODE)) {
    case OP_REG_B: case OP_REG_W:
        OW(O_KIND)=OPK_REGISTER;
        OB(O_REG)=OPND_B(cell,OPND_LEFT);
        return;
    case OP_STACK_SLOT:
        OW(O_VALUE)=OPND_W(cell,OPND_LEFT)-FRAME_LOCALS_SIZE-FRAME_PUSHED_REG_BYTES;
        OB(O_REG)=REG_BP;
        break;
    case OP_VAR_ADDRESS: case OP_DW_OFFSET:
        OW(O_KIND)=OPK_OFFSET;
        OW(O_VALUE)=OPND_W(cell,OPND_RIGHT);
        if(VAR_B(OPND_W(cell,OPND_LEFT),VAR_SYMBOL_KIND)==SC_AUTO ||
            VAR_B(OPND_W(cell,OPND_LEFT),VAR_SYMBOL_KIND)==SC_PARAM) {
            OB(O_REG)=REG_BP;
            OW(O_VALUE)=OW(O_VALUE)+VAR_W(OPND_W(cell,OPND_LEFT),VAR_FRAME_OFFSET);
            break;
        } else
            OW(O_SYMBOL)=VAR_W(OPND_W(cell,OPND_LEFT),VAR_SYMBOL);
        return;
    case OP_VAR_SEGMENT: case OP_DW_SEGMENT:
        OW(O_KIND)=OPK_SEGMENT;
        OW(O_SYMBOL)=VAR_W(OPND_W(cell,OPND_LEFT),VAR_SYMBOL);
        return;
    case OP_VAR_B: case OP_VAR_W: case OP_VAR_W_HIGH: case OP_VAR_FLT: case OP_VAR_DBL: case OP_VAR_LDBL: case OP_CALL_NEAR: case OP_CALL_FAR:
        variable=OPND_W(cell,OPND_LEFT);
        if (VAR_B(variable,VAR_SYMBOL_KIND)==SC_AUTO || VAR_B(variable,VAR_SYMBOL_KIND)==SC_PARAM) {
            if (VAR_B(variable,VAR_FLAGS)&VARF_IN_REGISTER) {
                OB(O_REG)=VAR_B(variable,VAR_REGISTER);
                OW(O_KIND)=OPK_REGISTER;
#ifdef TC101
                if (*((unsigned long near *)(CODE_OP_INFO_TABLE+COP_B(cell,COP_OPCODE)*OP_INFO_SIZE))&OPF_FPU)
                    OB(O_REG)=COP_B(cell,COP_REG_CLASS)+OB(O_REG)+0xF0;
#else
                if ((*((unsigned long near *)(CODE_OP_INFO_TABLE+COP_B(cell,COP_OPCODE)*OP_INFO_SIZE))&OPF_FPU) || OB(O_REG)>=16)
                    OB(O_REG)=(COP_B(cell,COP_REG_CLASS)&0x3F)+OB(O_REG)+0xF0;
#endif
                return;
            }
            OW(O_VALUE)=OPND_W(cell,OPND_RIGHT)+VAR_W(variable,VAR_FRAME_OFFSET);
            OB(O_REG)=REG_BP;
        } else {
            OW(O_SYMBOL)=VAR_W(OPND_W(cell,OPND_LEFT),VAR_SYMBOL);
            OW(O_VALUE)=OPND_W(cell,OPND_RIGHT);
        }
        break;
    case OP_VARARGS:
        OW(O_VALUE)=CODEGEN_PARAMS_SIZE+PARAM_FRAME_BASE;
        OB(O_REG)=REG_BP;
        break;
    case OP_MEM_B: case OP_MEM_W: case OP_MEM_W_2: case OP_MEM_FLT: case OP_MEM_DBL: case OP_MEM_LDBL: case OP_MEM_W_HIGH:
        ADD_NODE_TO_OPERAND((struct Operand near *)output,OPND_W(cell,OPND_LEFT));
        if (COP_B(cell,COP_OPCODE)==OP_MEM_W_HIGH) OW(O_VALUE)+=2;
        if (OPND_W(cell,OPND_RIGHT)) {
            child=OPND_W(cell,OPND_RIGHT)*4;
            ASSIGN_NODE_REGISTER(child);
            SET_SEGMENT_OVERRIDE((unsigned int)output,COP_B(child,COP_REGISTER));
        }
        /* Drop a segment override that equals the default: DS unless the base is BP, SS
           when the base is BP. */
        if (OB(O_SEG_REG)==REG_DS) {
            if (OB(O_REG)!=REG_BP) OB(O_SEG_REG)=-1;
        } else if (OB(O_SEG_REG)==REG_SS && OB(O_REG)==REG_BP) OB(O_SEG_REG)=-1;
        break;
    case OP_CONST_B: case OP_CONST_W: case OP_CONST_D:
        OW(O_KIND)=OPK_IMMEDIATE;
        OW(O_VALUE)=OPND_W(cell,OPND_LEFT);
        return;
    }
    OW(O_KIND)=OPK_MEMORY;
}
#undef OW
#undef OB


/* ASSIGN_NODE_REGISTER: for the op record at 'cell' (offset, not number) with no register
   yet, copies in the register of a word register op (OP_REG_W) or of a register variable
   read by OP_VAR_W or OP_VAR_W_HIGH (VARF_IN_REGISTER, register at VAR_REGISTER). */
static void near pascal ASSIGN_NODE_REGISTER(register unsigned int cell)
{
    if(*((unsigned char far *)MK_FP(CODE_OP_POOL_SEG, cell + COP_REGISTER)) == REG_NONE) {
        if(*((unsigned char far *)MK_FP(CODE_OP_POOL_SEG, cell)) == OP_REG_W) {
            _AL = *((unsigned char far *)MK_FP(CODE_OPERAND_POOL_SEG, cell));
            *((unsigned char far *)MK_FP(CODE_OP_POOL_SEG, cell + COP_REGISTER)) = _AL;
        } else {
            if((*((unsigned char far *)MK_FP(CODE_OP_POOL_SEG, cell)) == OP_VAR_W || *((unsigned char far *)MK_FP(CODE_OP_POOL_SEG, cell)) == OP_VAR_W_HIGH) && *((unsigned char far *)MK_FP(VARIABLE_TABLE_SEG,
                    *((unsigned int far *)MK_FP(CODE_OPERAND_POOL_SEG, cell)) + VAR_FLAGS)) & VARF_IN_REGISTER) {
                _AL = *((unsigned char far *)MK_FP(VARIABLE_TABLE_SEG,
                        *((unsigned int far *)MK_FP(CODE_OPERAND_POOL_SEG, cell)) + VAR_REGISTER));
                *((unsigned char far *)MK_FP(CODE_OP_POOL_SEG, cell + COP_REGISTER)) = _AL;
            }
        }
    }
}


/* ADD_NODE_TO_OPERAND: adds address op 'node' (an op number) into operand record
   'output': a register op gives the base (BP or BX) or index (SI or DI); a constant
   adds to the displacement; a variable address (OP_VAR_ADDRESS) adds its frame offset
   with BP as base, or sets the symbol; a word addition (OP_ADD_W) adds both sides
   recursively. Other ops add nothing. */
static void near pascal ADD_NODE_TO_OPERAND(register struct Operand near *output,unsigned int node)
{
    register unsigned int cursor;
    cursor=node*4;
    ASSIGN_NODE_REGISTER(cursor);
    if(COP_B(cursor,COP_REGISTER)!=REG_NONE) {
        if(COP_B(cursor,COP_REGISTER)==REG_BP) output->base_reg=COP_B(cursor,COP_REGISTER);
        else if(COP_B(cursor,COP_REGISTER)==REG_BX) output->base_reg=COP_B(cursor,COP_REGISTER);
        else if(COP_B(cursor,COP_REGISTER)==REG_SI) output->index_reg=COP_B(cursor,COP_REGISTER);
        else if(COP_B(cursor,COP_REGISTER)==REG_DI) output->index_reg=COP_B(cursor,COP_REGISTER);
        return;
    }
    switch((int)COP_B(cursor,COP_OPCODE)) {
    case OP_CONST_B: case OP_CONST_W: case OP_CONST_D:
        output->number+=OPND_W(cursor,OPND_LEFT);
        break;
    case OP_VAR_ADDRESS:
        output->number+=OPND_W(cursor,OPND_RIGHT);
        if(VAR_B(OPND_W(cursor,OPND_LEFT),VAR_SYMBOL_KIND)==SC_AUTO || VAR_B(OPND_W(cursor,OPND_LEFT),VAR_SYMBOL_KIND)==SC_PARAM) {
            output->base_reg=REG_BP;
            output->number+=VAR_W(OPND_W(cursor,OPND_LEFT),VAR_FRAME_OFFSET);
        } else
            output->symbol=VAR_W(OPND_W(cursor,OPND_LEFT),VAR_SYMBOL);
        break;
    case OP_ADD_W:
        ADD_NODE_TO_OPERAND(output,*((unsigned int far *)MK_FP(CODE_OPERAND_POOL_SEG,cursor)));
        ADD_NODE_TO_OPERAND(output,*((unsigned int far *)MK_FP(CODE_OPERAND_POOL_SEG,cursor+OPND_RIGHT)));
    }
}


/* SET_SEGMENT_OVERRIDE: makes register 'reg' the segment override of the operand record
   at 'operand' (the near address of the record). */
#ifdef TC101
static void near pascal SET_SEGMENT_OVERRIDE(unsigned int operand, unsigned char reg)
#else
static void near pascal SET_SEGMENT_OVERRIDE(register unsigned int operand, unsigned char reg)
#endif
{
    *((unsigned char near *)(operand + O_SEG_REG)) = reg;
}


unsigned int far pascal INVERT_JUMP_KIND(unsigned int kind);

/* INVERT_JUMP_KIND: returns the jump kind with the opposite condition, from the table
   INVERTED_JUMP_KIND. */
unsigned int far pascal INVERT_JUMP_KIND(unsigned int kind)
{
    return INVERTED_JUMP_KIND[kind];
}


#ifdef TC101
/* IS_WORD_REGISTER: whether 'reg' is one of the registers of 16 bits. Only 1.01 has it;
   nothing calls it. */
static int near pascal IS_WORD_REGISTER(register signed char reg)
{
    if (reg > 7) return 1;
    if (reg == REG_AX || reg == REG_BX || reg == REG_CX || reg == REG_DX) return 1;
    return 0;
}
#endif

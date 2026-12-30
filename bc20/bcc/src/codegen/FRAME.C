/* target: ovr159_C207UNIT */
/* Role: prologue/epilogue and frame offsets. Entry points: EMIT_PROLOGUE, EMIT_EPILOGUE,
   CLEAR_VARIABLE_TABLE, ASSIGN_LOCAL_OFFSETS, COMPUTE_PARAMS_SIZE, ASSIGN_PARAM_OFFSETS.
   Map of all sources: docs/SOURCE-MAP.md. */
/* opts: -mm -G -O -Z -p -Y */
/* Overview: function entry and exit code and the stack frame layout, called from
   GENERATE_FUNCTION_CODE (CGDRIVER.C): ASSIGN_LOCAL_OFFSETS and COMPUTE_PARAMS_SIZE before
   the body, EMIT_PROLOGUE before EMIT_FUNCTION_BODY, EMIT_EPILOGUE after it, and
   CLEAR_VARIABLE_TABLE at the end. The frame is the usual BP frame: parameters above BP
   (from PARAM_FRAME_BASE: return address plus FRAME_HEADER_SIZE), locals below it
   (FRAME_LOCALS_SIZE), then saved SI/DI (FRAME_PUSHED_REG_BYTES). The prologue shape
   depends on the function: interrupt functions (CC_INTERRUPT: push all registers,
   load DS, end with IRET), functions that save all registers (CODEGEN_FUNCTION_FLAGS 0x10,
   probably _saveregs: the return value is written into the saved AX/DX slots so the pops
   restore it), Windows functions (OPTION_WINDOWS_MODE: the exported-function prologue
   with INC BP, 'MOV AX,DS' or 'MOV AX,SS' and a NOP), and ordinary functions. A frame
   is made only when something needs BP (locals, parameters, pushed float arguments, a
   standard-frame option, overlays); CODEGEN_FUNCTION_FLAGS 0x100 records that it was.
   Function flags used: 1 far, 2 load DS with DGROUP (probably _loadds), 0x10 save all
   registers, 0x20 keep AX while loading DS, 0x40 and 1 select the overlay frame marker,
   0x80 used with Windows modes 3 and 5 (probably exported functions). Calling conventions
   2 and 3 pop their parameters with RET n; 2 also lays the parameters out in reverse
   (probably pascal).
   REG_CS in the ENTER and 'RET n' calls is probably only a placeholder: these
   instructions take an immediate value and no register. */
#include <dos.h>
#include "DATA.H"
#include "OMF.H"
#include "OPCODE.H"
#include "SYMCLASS.H"
#include "POOL.H"


extern unsigned char OPTION_MEMORY_MODEL;
extern signed char OPTION_WINDOWS_MODE;
extern unsigned int (far pascal *DECLARE_NAMED_GLOBAL_HOOK)(char near *,unsigned int);
extern unsigned int far pascal NEW_VARIABLE_NODE(unsigned int,unsigned int,unsigned int,unsigned char);
extern void far pascal EMIT_INSN_REG(unsigned int,unsigned char);
extern void far pascal EMIT_INSN_REG_REG(unsigned int,unsigned char,unsigned char);
extern void far pascal EMIT_INSN_REG_IMM(unsigned int,unsigned char,unsigned int);
extern void far pascal EMIT_INSN_NODE(unsigned int,unsigned int);


#ifndef TC101
/* EMIT_FRAME_SETUP: the frame part of a Windows prologue (from EMIT_WINDOWS_PROLOGUE):
   INC BP for a far function, PUSH BP, MOV BP,SP, PUSH DS and MOV DS,AX in the modes that
   load DS from AX, then either the stack check (OPTION_STACK_CHECK: MOV AX,locals and a
   call of the stack check helper: its near or its far name by the memory model, a near
   or a far call by ASMF_DEFAULT_CODE) or SUB SP,locals; then pushes SI and DI when the
   function uses them. Sets or clears flag 0x100 of CODEGEN_FUNCTION_FLAGS: a frame was
   made. */
static void near pascal EMIT_FRAME_SETUP(void)
{
    register unsigned int name, label;
    if ((CODEGEN_FUNCTION_FLAGS&1) ? 1 : (FRAME_LOCALS_SIZE || CODEGEN_PARAMS_SIZE ||
        (ASM_OUTPUT_FLAGS&ASMF_USES_VARARGS) || STACK_BALANCE_NEEDED || OPTION_STANDARD_FRAME)) {
        FRAME_HEADER_SIZE=2;
        if (CODEGEN_FUNCTION_FLAGS&1) EMIT_INSN_REG(OP_INC_W,REG_BP);
        EMIT_INSN_REG(OP_PUSH_W,REG_BP);
        EMIT_INSN_REG_REG(OP_MOV_W,REG_BP,REG_SP);
        if ((CODEGEN_FUNCTION_FLAGS&1) &&
            (OPTION_WINDOWS_MODE==WIN_ALL || OPTION_WINDOWS_MODE==WIN_DLL || OPTION_WINDOWS_MODE==WIN_SMART ||
             (OPTION_WINDOWS_MODE==WIN_EXPLICIT && (CODEGEN_FUNCTION_FLAGS&0x80)) ||
             (OPTION_WINDOWS_MODE==WIN_DLL_EXPLICIT && (CODEGEN_FUNCTION_FLAGS&0x80)))) {
            EMIT_INSN_REG(OP_PUSH_W,REG_DS);
            FRAME_PUSHED_REG_BYTES+=2;
            EMIT_INSN_REG_REG(OP_MOV_W,REG_DS,REG_AX);
        }
        if (OPTION_STACK_CHECK) {
            if (OPTION_MEMORY_MODEL==MM_SMALL || OPTION_MEMORY_MODEL==MM_COMPACT)
                name=DECLARE_NAMED_GLOBAL_HOOK(STR_N_CHKSTK,1);
            else
                name=DECLARE_NAMED_GLOBAL_HOOK(STR_F_CHKSTK,1);
            EMIT_INSN_REG_IMM(OP_MOV_W,REG_AX,FRAME_LOCALS_SIZE);
            if (ASM_OUTPUT_FLAGS&ASMF_DEFAULT_CODE) {
                label=NEW_VARIABLE_NODE(OP_CALL_NEAR,name,0,16);
                COP_B(label<<2,COP_REGISTER)=REG_NONE;
                EMIT_INSN_NODE(OP_CALL_NEAR,label);
            } else {
                label=NEW_VARIABLE_NODE(OP_CALL_FAR,name,0,16);
                COP_B(label<<2,COP_REGISTER)=REG_NONE;
                EMIT_INSN_NODE(OP_CALL_FAR,label);
            }
        } else if (FRAME_LOCALS_SIZE) EMIT_INSN_REG_IMM(OP_SUB_W,REG_SP,FRAME_LOCALS_SIZE);
        CODEGEN_FUNCTION_FLAGS|=0x100;
    } else CODEGEN_FUNCTION_FLAGS&=~0x100;
    if (CODEGEN_USED_REG_MASK&0x100) {
        EMIT_INSN_REG(OP_PUSH_W,REG_SI);
        FRAME_PUSHED_REG_BYTES+=2;
    }
    if (CODEGEN_USED_REG_MASK&0x200) {
        EMIT_INSN_REG(OP_PUSH_W,REG_DI);
        FRAME_PUSHED_REG_BYTES+=2;
    }
}
#endif


#ifdef TC101
static void near pascal ASSIGN_PARAM_OFFSETS(void);
#else
void far pascal ASSIGN_PARAM_OFFSETS(void);
#endif
static void near pascal EMIT_REGISTER_PARAM_MOVES(void);
extern signed char OPTION_SOURCE_DEBUG,COMPILER_MODE;
extern void (far pascal *EMIT_LOAD_DGROUP_HOOK)(unsigned char);
extern void (far pascal *EMIT_LOCALS_DEBUG_HOOK)(void);
extern void (far pascal *FRAME_SYMBOL_MARK_HOOK)(unsigned int);
extern void far pascal EMIT_FPU_SLOT_FILLS(void);
extern void far pascal EMIT_INSN_NO_OPERANDS(unsigned int);

#ifndef TC101
/* EMIT_WINDOWS_PROLOGUE: prologue of a function compiled for Windows (OPTION_WINDOWS_MODE
   set, not an interrupt function): for far functions first 'MOV AX,DS; NOP' (WIN_ALL,
   and WIN_EXPLICIT with flag 0x80), 'MOV AX,SS; NOP' (WIN_SMART) or a DGROUP load
   (WIN_DLL, and WIN_DLL_EXPLICIT with flag 0x80); then a save-all frame or
   EMIT_FRAME_SETUP; then the 8087 slots, parameter offsets, the locals
   debug hook and the loads of register parameters. */
static void near pascal EMIT_WINDOWS_PROLOGUE(void)
{
    if(CODEGEN_FUNCTION_FLAGS&1) {
        switch((int)OPTION_WINDOWS_MODE) {
        case WIN_EXPLICIT:
            if((CODEGEN_FUNCTION_FLAGS&0x80)==0) break;
        case WIN_ALL:
            EMIT_INSN_REG_REG(OP_MOV_W,REG_AX,REG_DS);
            EMIT_INSN_NO_OPERANDS(OP_NOP);
            break;
        case WIN_DLL:
            EMIT_LOAD_DGROUP_HOOK(0);
            _AX=_AX; /* match: keeps this tail apart from that of WIN_DLL_EXPLICIT */
            break;
        case WIN_SMART:
            EMIT_INSN_REG_REG(OP_MOV_W,REG_AX,REG_SS);
            EMIT_INSN_NO_OPERANDS(OP_NOP);
            break;
        case WIN_DLL_EXPLICIT:
            if(CODEGEN_FUNCTION_FLAGS&0x80) EMIT_LOAD_DGROUP_HOOK(0);
            break;
        }
    }
    if(CODEGEN_FUNCTION_FLAGS&0x10) {
        if(CODEGEN_FUNCTION_FLAGS&1) FRAME_HEADER_SIZE=20;
        else FRAME_HEADER_SIZE=18;
        CODEGEN_USED_REG_MASK|=REGS_SI_DI;
        EMIT_INSN_REG(OP_PUSH_W,REG_AX);
        EMIT_INSN_REG(OP_PUSH_W,REG_CX);
        EMIT_INSN_REG(OP_PUSH_W,REG_DX);
        EMIT_INSN_REG(OP_PUSH_W,REG_BX);
        EMIT_INSN_REG(OP_PUSH_W,REG_SP);
        EMIT_INSN_REG(OP_PUSH_W,REG_BP);
        EMIT_INSN_REG(OP_PUSH_W,REG_SI);
        EMIT_INSN_REG(OP_PUSH_W,REG_DI);
        EMIT_INSN_REG(OP_PUSH_W,REG_DS);
        EMIT_INSN_REG(OP_PUSH_W,REG_ES);
        if(CODEGEN_FUNCTION_FLAGS&2) {
            EMIT_LOAD_DGROUP_HOOK(10);
            EMIT_INSN_REG_REG(OP_MOV_W,REG_DS,REG_BP);
        }
        EMIT_INSN_REG_REG(OP_MOV_W,REG_BP,REG_SP);
        if(FRAME_LOCALS_SIZE) EMIT_INSN_REG_IMM(OP_SUB_W,REG_SP,FRAME_LOCALS_SIZE);
        CODEGEN_FUNCTION_FLAGS|=0x100;
    } else EMIT_FRAME_SETUP();
    EMIT_FPU_SLOT_FILLS();
    if(FUNCTION_OUTER_SCOPE_BLOCK) {
        ASSIGN_PARAM_OFFSETS();
        if(OPTION_SOURCE_DEBUG && COMPILER_MODE) EMIT_LOCALS_DEBUG_HOOK();
        EMIT_REGISTER_PARAM_MOVES();
    }
    if(CODEGEN_FUNCTION_FLAGS&0x100) FRAME_SYMBOL_MARK_HOOK(CODEGEN_FUNCTION_SYMBOL);
}
#endif


static void near pascal EMIT_FRAME_TEARDOWN(void);
extern unsigned char (far pascal *GET_TYPE_KIND_HOOK)(unsigned int);
extern unsigned int (far pascal *SIZE_OF_TYPE_CHECKED_HOOK)(unsigned int);
extern void far pascal EMIT_INSN_STACK_REG(unsigned int,unsigned int,unsigned char);
extern void far pascal EMIT_INSN_REG_STACK(unsigned int,unsigned char,int);
extern void far pascal EMIT_FPU_SLOT_DROPS(unsigned int);
#define EXTRA ((CODEGEN_FUNCTION_FLAGS&1) && (OPTION_WINDOWS_MODE==WIN_ALL || OPTION_WINDOWS_MODE==WIN_DLL || OPTION_WINDOWS_MODE==WIN_SMART || (OPTION_WINDOWS_MODE==WIN_EXPLICIT && (CODEGEN_FUNCTION_FLAGS&0x80)) || (OPTION_WINDOWS_MODE==WIN_DLL_EXPLICIT && (CODEGEN_FUNCTION_FLAGS&0x80))))

#ifndef TC101
/* EMIT_WINDOWS_EPILOGUE: the matching epilogue. Save-all functions store the return value
   (AX, and DX for 3- or 4-byte structs, for any struct in a far function, for longs and
   far pointers; nothing for floating values and void) into the
   saved register slots and pop everything (BX twice: the first pop only discards the
   saved SP). Others pop DI/SI, restore SP with 'LEA SP,[BP-2]' and pop DS when DS was
   pushed, drop the 8087 slots, tear the frame down and undo the INC BP. Both end with
   RETF or RET, with the parameter size for conventions 2 and 3. */
static void near pascal EMIT_WINDOWS_EPILOGUE(void)
{
    register unsigned int item,item2;
    if (CODEGEN_FUNCTION_FLAGS&0x10) {
        item=1;
        switch (GET_TYPE_KIND_HOOK(CODEGEN_RETURN_TYPE)) {
        default:
            break;
        case TK_STRUCT: case TK_UNION:
            item2=SIZE_OF_TYPE_CHECKED_HOOK(CODEGEN_RETURN_TYPE);
            if (item2<=4 && item2>2) item|=4;
            else if (CODEGEN_FUNCTION_FLAGS&1) item|=4;
            break;
        case TK_LONG: case TK_ULONG: case TK_FAR_PTR: case TK_HUGE_PTR:
            item|=4;
            break;
        case TK_FLOAT: case TK_DOUBLE: case TK_LDOUBLE: case TK_VOID:
            item=0;
            break;
        }
        if (item) {
            EMIT_INSN_STACK_REG(OP_MOV_W,FRAME_HEADER_SIZE-2,REG_AX);
            if (item&4) EMIT_INSN_STACK_REG(OP_MOV_W,FRAME_HEADER_SIZE-4,REG_DX);
        }
        if (FRAME_LOCALS_SIZE) EMIT_INSN_REG_REG(OP_MOV_W,REG_SP,REG_BP);
        EMIT_INSN_REG(OP_POP,REG_ES);
        EMIT_INSN_REG(OP_POP,REG_DS);
        EMIT_INSN_REG(OP_POP,REG_DI);
        EMIT_INSN_REG(OP_POP,REG_SI);
        EMIT_INSN_REG(OP_POP,REG_BP);
        EMIT_INSN_REG(OP_POP,REG_BX);
        EMIT_INSN_REG(OP_POP,REG_BX);
        EMIT_INSN_REG(OP_POP,REG_DX);
        EMIT_INSN_REG(OP_POP,REG_CX);
        EMIT_INSN_REG(OP_POP,REG_AX);
        item2=(CODEGEN_FUNCTION_FLAGS&1) ? OP_RETF:OP_RET;
        if ((CODEGEN_CALL_CONV==CC_PASCAL || CODEGEN_CALL_CONV==3) && CODEGEN_PARAMS_SIZE)
            EMIT_INSN_REG_IMM(item2,REG_CS,CODEGEN_PARAMS_SIZE);
        else {
            EMIT_INSN_NO_OPERANDS(item2);
            /* match: keeps the tail of this call apart from the other branch's */
            _AX=_AX;
        }
    } else {
        item=(CODEGEN_FUNCTION_FLAGS&1) ? OP_RETF:OP_RET;
        if (CODEGEN_USED_REG_MASK&0x200) EMIT_INSN_REG(OP_POP,REG_DI);
        if (CODEGEN_USED_REG_MASK&0x100) EMIT_INSN_REG(OP_POP,REG_SI);
        if (EXTRA) {
            if (FRAME_LOCALS_SIZE) EMIT_INSN_REG_STACK(OP_LEA,REG_SP,-2);
            EMIT_INSN_REG(OP_POP,REG_DS);
            FRAME_LOCALS_SIZE=0;
        }
        EMIT_FPU_SLOT_DROPS(EXPR_FLAGS[GET_TYPE_KIND_HOOK(CODEGEN_RETURN_TYPE)]&REAL_KIND);
        EMIT_FRAME_TEARDOWN();
        if (CODEGEN_FUNCTION_FLAGS&1) EMIT_INSN_REG(OP_DEC_W,REG_BP);
        if ((CODEGEN_CALL_CONV==CC_PASCAL || CODEGEN_CALL_CONV==3) && CODEGEN_PARAMS_SIZE)
            EMIT_INSN_REG_IMM(item,REG_CS,CODEGEN_PARAMS_SIZE);
        else EMIT_INSN_NO_OPERANDS(item);
    }
}
#endif
#undef EXTRA


extern signed char OPTION_TARGET_CPU,OPTION_SOURCE_DEBUG,OPTION_LINE_NUMBERS,OPTION_OPTIMIZE_SPEED,OPTION_OVERLAY_CODE,COMPILER_MODE;
extern void (far pascal *LINE_NUMBER_HOOK)(unsigned int,unsigned int);
extern void (far pascal *DEFINE_SYMBOL_HERE_HOOK)(unsigned int);
extern void (far pascal *SCOPE_ENTER_DEBUG_HOOK)(void);
#define PUSH(r) EMIT_INSN_REG(OP_PUSH_W,(r))

#ifdef TC101
static void near pascal RESERVE_LOCALS(void);
#else
#define RESERVE_LOCALS() if(FRAME_LOCALS_SIZE) EMIT_INSN_REG_IMM(OP_SUB_W,REG_SP,FRAME_LOCALS_SIZE)
#endif

/* EMIT_PROLOGUE: emits the current function's entry code: the start line, the function's
   label (DEFINE_SYMBOL_HERE_HOOK), the outer scope's debug hook, then the prologue for
   its kind (see the overview). Ordinary functions: ENTER on a 186 or better when
   optimising for size without overlays, else [INC BP for overlays,] PUSH BP, MOV BP,SP,
   SUB SP,locals; then PUSH SI/DI if used (CODEGEN_USED_REG_MASK 0x100/0x200), and PUSH DS
   with a DGROUP load into DS for flag 2 or the huge model. Afterwards: the 8087 slots
   (EMIT_FPU_SLOT_FILLS), parameter offsets, the locals debug hook when writing assembler
   with debug information, and the loads of register parameters; FRAME_SYMBOL_MARK_HOOK
   when a frame was made. */
void far pascal EMIT_PROLOGUE(void)
{
#ifndef TC101
    if(OPTION_SOURCE_DEBUG || OPTION_LINE_NUMBERS || COMPILER_MODE)
#endif
        LINE_NUMBER_HOOK(FUNCTION_SOURCE_FILE,FUNCTION_START_LINE);
    FRAME_PUSHED_REG_BYTES=0;
    DEFINE_SYMBOL_HERE_HOOK(CODEGEN_FUNCTION_SYMBOL);
    if(FUNCTION_OUTER_SCOPE_BLOCK && OPTION_SOURCE_DEBUG) SCOPE_ENTER_DEBUG_HOOK();
    FRAME_HEADER_SIZE=0;
    CODEGEN_USED_REG_MASK|=FUNCTION_CLAIMED_REG_MASK;
#ifndef TC101
    if(OPTION_WINDOWS_MODE!=0 && CODEGEN_CALL_CONV!=CC_INTERRUPT) {
        EMIT_WINDOWS_PROLOGUE();
        return;
    }
#endif
    if(CODEGEN_CALL_CONV==CC_INTERRUPT) {
        CODEGEN_FUNCTION_FLAGS|=1;
        FRAME_HEADER_SIZE=18;
        CODEGEN_USED_REG_MASK|=REGS_SI_DI;
        PUSH(REG_AX); PUSH(REG_BX); PUSH(REG_CX); PUSH(REG_DX); PUSH(REG_ES); PUSH(REG_DS); PUSH(REG_SI); PUSH(REG_DI); PUSH(REG_BP);
        EMIT_LOAD_DGROUP_HOOK(10);
        EMIT_INSN_REG_REG(OP_MOV_W,REG_DS,REG_BP);
        if(FRAME_LOCALS_SIZE || CODEGEN_PARAMS_SIZE || STACK_BALANCE_NEEDED || OPTION_STANDARD_FRAME)
            EMIT_INSN_REG_REG(OP_MOV_W,REG_BP,REG_SP);
        RESERVE_LOCALS();
        CODEGEN_FUNCTION_FLAGS|=0x100;
    } else if(CODEGEN_FUNCTION_FLAGS&0x10) {
        if(CODEGEN_FUNCTION_FLAGS&1) FRAME_HEADER_SIZE=20;
        else FRAME_HEADER_SIZE=18;
        CODEGEN_USED_REG_MASK|=REGS_SI_DI;
        PUSH(REG_AX); PUSH(REG_CX); PUSH(REG_DX); PUSH(REG_BX); PUSH(REG_SP); PUSH(REG_BP); PUSH(REG_SI); PUSH(REG_DI); PUSH(REG_DS); PUSH(REG_ES);
        if(CODEGEN_FUNCTION_FLAGS&2) {
            EMIT_LOAD_DGROUP_HOOK(10);
            EMIT_INSN_REG_REG(OP_MOV_W,REG_DS,REG_BP);
        }
        EMIT_INSN_REG_REG(OP_MOV_W,REG_BP,REG_SP);
        RESERVE_LOCALS();
        CODEGEN_FUNCTION_FLAGS|=0x100;
    } else {
        if(FRAME_LOCALS_SIZE || CODEGEN_PARAMS_SIZE || (ASM_OUTPUT_FLAGS&ASMF_USES_VARARGS) || STACK_BALANCE_NEEDED ||
           (OPTION_OVERLAY_CODE && (CODEGEN_FUNCTION_FLAGS&1)) || OPTION_STANDARD_FRAME) {
            FRAME_HEADER_SIZE=2;
            if(OPTION_TARGET_CPU && !OPTION_OPTIMIZE_SPEED && !OPTION_OVERLAY_CODE && FRAME_LOCALS_SIZE>0)
                EMIT_INSN_REG_IMM(OP_ENTER,REG_CS,FRAME_LOCALS_SIZE);
            else {
                if((OPTION_OVERLAY_CODE==1 && (CODEGEN_FUNCTION_FLAGS&0x40)) ||
                   (OPTION_OVERLAY_CODE==2 && (CODEGEN_FUNCTION_FLAGS&1)))
                    EMIT_INSN_REG(OP_INC_W,REG_BP);
                PUSH(REG_BP);
                EMIT_INSN_REG_REG(OP_MOV_W,REG_BP,REG_SP);
                RESERVE_LOCALS();
            }
            CODEGEN_FUNCTION_FLAGS|=0x100;
        } else CODEGEN_FUNCTION_FLAGS&=~0x100;
        if(CODEGEN_USED_REG_MASK&0x100) {
            PUSH(REG_SI);
            FRAME_PUSHED_REG_BYTES+=2;
        }
        if(CODEGEN_USED_REG_MASK&0x200) {
            PUSH(REG_DI);
            FRAME_PUSHED_REG_BYTES+=2;
        }
#ifdef TC101
        if(OPTION_MEMORY_MODEL==MM_HUGE || (CODEGEN_FUNCTION_FLAGS&2)) {
#else
        if((CODEGEN_FUNCTION_FLAGS&2) || OPTION_MEMORY_MODEL==MM_HUGE) {
#endif
            PUSH(REG_DS);
            FRAME_PUSHED_REG_BYTES+=2;
            if(CODEGEN_FUNCTION_FLAGS&0x20) {
                PUSH(REG_AX);
                EMIT_LOAD_DGROUP_HOOK(0);
                EMIT_INSN_REG_REG(OP_MOV_W,REG_DS,REG_AX);
                EMIT_INSN_REG(OP_POP,REG_AX);
            } else {
                EMIT_LOAD_DGROUP_HOOK(0);
                EMIT_INSN_REG_REG(OP_MOV_W,REG_DS,REG_AX);
            }
        }
    }
    EMIT_FPU_SLOT_FILLS();
    if(FUNCTION_OUTER_SCOPE_BLOCK) {
        ASSIGN_PARAM_OFFSETS();
        if(OPTION_SOURCE_DEBUG && COMPILER_MODE) EMIT_LOCALS_DEBUG_HOOK();
        EMIT_REGISTER_PARAM_MOVES();
    }
    if(CODEGEN_FUNCTION_FLAGS&0x100) FRAME_SYMBOL_MARK_HOOK(CODEGEN_FUNCTION_SYMBOL);
}

#ifdef TC101
/* RESERVE_LOCALS: takes the locals' bytes off SP. */
static void near pascal RESERVE_LOCALS(void)
{
    if(FRAME_LOCALS_SIZE) EMIT_INSN_REG_IMM(OP_SUB_W,REG_SP,FRAME_LOCALS_SIZE);
}
#endif
#undef PUSH


extern void far pascal EMIT_INSN_NO_OPERANDS(unsigned int value);
extern void far pascal EMIT_INSN_REG(unsigned int first, unsigned char second);
extern void far pascal EMIT_INSN_REG_REG(unsigned int first, unsigned char second,
                                    unsigned char third);

/* EMIT_FRAME_TEARDOWN: removes the BP frame: LEAVE on a 186 or better, else MOV SP,BP
   and POP BP when there are locals; only POP BP when there was a frame without locals. */
static void near pascal EMIT_FRAME_TEARDOWN(void)
{
#ifdef TC101
    /* 1.01 takes the mark of an overlay frame off BP here, too */
    if (FRAME_LOCALS_SIZE) {
        if (OPTION_TARGET_CPU)
            EMIT_INSN_NO_OPERANDS(OP_LEAVE);
        else {
            EMIT_INSN_REG_REG(OP_MOV_W, REG_SP, REG_BP);
            EMIT_INSN_REG(OP_POP, REG_BP);
            _AX = _AX; /* match: keeps this POP BP apart from the one below */
        }
    } else if (CODEGEN_FUNCTION_FLAGS & 0x0100)
        EMIT_INSN_REG(OP_POP, REG_BP);
    else
        return;
    if ((OPTION_OVERLAY_CODE==1 && (CODEGEN_FUNCTION_FLAGS&0x40)) ||
        (OPTION_OVERLAY_CODE==2 && (CODEGEN_FUNCTION_FLAGS&1)))
        EMIT_INSN_REG(OP_DEC_W, REG_BP);
#else
    if (FRAME_LOCALS_SIZE) {
        if (OPTION_TARGET_CPU) {
            EMIT_INSN_NO_OPERANDS(OP_LEAVE);
        } else {
            EMIT_INSN_REG_REG(OP_MOV_W, REG_SP, REG_BP);
            EMIT_INSN_REG(OP_POP, REG_BP);
            _AX = _AX; /* match: keeps this POP BP apart from the one below */
        }
        return;
    }
    if (CODEGEN_FUNCTION_FLAGS & 0x0100) {
        EMIT_INSN_REG(OP_POP, REG_BP);
        return;
    }
    return;
#endif
}


extern void (far pascal *SCOPE_EXIT_DEBUG_HOOK)(unsigned int);
extern void (far pascal *EPILOGUE_DONE_HOOK)(void);

/* EMIT_EPILOGUE: emits the current function's exit code; 'file'/'line' are the closing
   source file and line (GENERATE_FUNCTION_CODE passes them as one far-pointer argument).
   Interrupt functions pop all registers and IRET; save-all functions as in
   EMIT_WINDOWS_EPILOGUE; ordinary ones pop DS, DI, SI, drop the 8087 slots, tear the frame
   down, undo the overlay INC BP and return (RETF/RET, with the size of the parameters
   for pascal functions and calling convention 3). Ends
   the outer scope's debug records and calls EPILOGUE_DONE_HOOK. */
void far pascal EMIT_EPILOGUE(unsigned int file,unsigned int line)
{
    register unsigned int item,item2;
#ifdef TC101
    unsigned int size;
    LINE_NUMBER_HOOK(file,line);
#else
    if (OPTION_SOURCE_DEBUG || OPTION_LINE_NUMBERS || COMPILER_MODE) LINE_NUMBER_HOOK(file,line);
    if (OPTION_WINDOWS_MODE && CODEGEN_CALL_CONV!=CC_INTERRUPT) EMIT_WINDOWS_EPILOGUE();
    else
#endif
    if (CODEGEN_CALL_CONV==CC_INTERRUPT) {
        EMIT_FPU_SLOT_DROPS(EXPR_FLAGS[GET_TYPE_KIND_HOOK(CODEGEN_RETURN_TYPE)]&REAL_KIND);
        EMIT_FRAME_TEARDOWN();
        EMIT_INSN_REG(OP_POP,REG_DI);
        EMIT_INSN_REG(OP_POP,REG_SI);
        EMIT_INSN_REG(OP_POP,REG_DS);
        EMIT_INSN_REG(OP_POP,REG_ES);
        EMIT_INSN_REG(OP_POP,REG_DX);
        EMIT_INSN_REG(OP_POP,REG_CX);
        EMIT_INSN_REG(OP_POP,REG_BX);
        EMIT_INSN_REG(OP_POP,REG_AX);
        EMIT_INSN_NO_OPERANDS(OP_IRET);
    } else if (CODEGEN_FUNCTION_FLAGS&0x10) {
        item=1;
        switch (GET_TYPE_KIND_HOOK(CODEGEN_RETURN_TYPE)) {
        default:
            break;
        case TK_STRUCT: case TK_UNION:
#ifdef TC101
            size=SIZE_OF_TYPE_CHECKED_HOOK(CODEGEN_RETURN_TYPE);
            if (size<=4) {
                if (size>2) item|=4;
            }
#else
            item2=SIZE_OF_TYPE_CHECKED_HOOK(CODEGEN_RETURN_TYPE);
            if (item2<=4 && item2>2) item|=4;
#endif
            else if (CODEGEN_FUNCTION_FLAGS&1) item|=4;
            break;
        case TK_LONG: case TK_ULONG: case TK_FAR_PTR: case TK_HUGE_PTR:
            item|=4;
            break;
#ifdef TC101
        case TK_FLOAT: case TK_DOUBLE: case TK_LDOUBLE:       /* void is like int */
#else
        case TK_FLOAT: case TK_DOUBLE: case TK_LDOUBLE: case TK_VOID:
#endif
            item=0;
            break;
        }
        if (item) {
#ifdef TC101
            EMIT_INSN_STACK_REG(OP_MOV_W,FRAME_HEADER_SIZE,REG_AX);
#else
            EMIT_INSN_STACK_REG(OP_MOV_W,FRAME_HEADER_SIZE-2,REG_AX);
#endif
            if (item&4) EMIT_INSN_STACK_REG(OP_MOV_W,FRAME_HEADER_SIZE-4,REG_DX);
        }
        if (FRAME_LOCALS_SIZE) EMIT_INSN_REG_REG(OP_MOV_W,REG_SP,REG_BP);
        EMIT_INSN_REG(OP_POP,REG_ES);
        EMIT_INSN_REG(OP_POP,REG_DS);
        EMIT_INSN_REG(OP_POP,REG_DI);
        EMIT_INSN_REG(OP_POP,REG_SI);
        EMIT_INSN_REG(OP_POP,REG_BP);
        EMIT_INSN_REG(OP_POP,REG_BX);
        EMIT_INSN_REG(OP_POP,REG_BX);
        EMIT_INSN_REG(OP_POP,REG_DX);
        EMIT_INSN_REG(OP_POP,REG_CX);
        EMIT_INSN_REG(OP_POP,REG_AX);
        item2=(CODEGEN_FUNCTION_FLAGS&1) ? OP_RETF:OP_RET;
        if ((CODEGEN_CALL_CONV==CC_PASCAL || CODEGEN_CALL_CONV==3) && CODEGEN_PARAMS_SIZE)
            EMIT_INSN_REG_IMM(item2,REG_CS,CODEGEN_PARAMS_SIZE);
        else {
            EMIT_INSN_NO_OPERANDS(item2);
            /* match: keeps the tail of this call apart from the other branch's */
            _AX=_AX;
        }
    } else {
#ifdef TC101
        if (OPTION_MEMORY_MODEL==MM_HUGE || (CODEGEN_FUNCTION_FLAGS&2)) EMIT_INSN_REG(OP_POP,REG_DS);
#else
        if ((CODEGEN_FUNCTION_FLAGS&2) || OPTION_MEMORY_MODEL==MM_HUGE) EMIT_INSN_REG(OP_POP,REG_DS);
#endif
        if (CODEGEN_USED_REG_MASK&0x200) EMIT_INSN_REG(OP_POP,REG_DI);
        if (CODEGEN_USED_REG_MASK&0x100) EMIT_INSN_REG(OP_POP,REG_SI);
        EMIT_FPU_SLOT_DROPS(EXPR_FLAGS[GET_TYPE_KIND_HOOK(CODEGEN_RETURN_TYPE)]&REAL_KIND);
        EMIT_FRAME_TEARDOWN();
#ifndef TC101
        if ((FRAME_LOCALS_SIZE || (CODEGEN_FUNCTION_FLAGS&0x100)) &&
            ((OPTION_OVERLAY_CODE==1 && (CODEGEN_FUNCTION_FLAGS&0x40)) ||
             (OPTION_OVERLAY_CODE==2 && (CODEGEN_FUNCTION_FLAGS&1)))) EMIT_INSN_REG(OP_DEC_W,REG_BP);
#endif
#ifdef TC101
        item2=(CODEGEN_FUNCTION_FLAGS&1) ? OP_RETF:OP_RET;
        if ((CODEGEN_CALL_CONV==CC_PASCAL || CODEGEN_CALL_CONV==3) && CODEGEN_PARAMS_SIZE)
            EMIT_INSN_REG_IMM(item2,REG_CS,CODEGEN_PARAMS_SIZE);
        else EMIT_INSN_NO_OPERANDS(item2);
#else
        item=(CODEGEN_FUNCTION_FLAGS&1) ? OP_RETF:OP_RET;
        if ((CODEGEN_CALL_CONV==CC_PASCAL || CODEGEN_CALL_CONV==3) && CODEGEN_PARAMS_SIZE)
            EMIT_INSN_REG_IMM(item,REG_CS,CODEGEN_PARAMS_SIZE);
        else EMIT_INSN_NO_OPERANDS(item);
#endif
    }
    if (FUNCTION_OUTER_SCOPE_BLOCK && OPTION_SOURCE_DEBUG) {
        SCOPE_EXIT_DEBUG_HOOK(OUTER_SCOPE_EXIT_VALUE);
        SCOPE_EXIT_DEBUG_HOOK(0xFFFE);
    }
    EPILOGUE_DONE_HOOK();
}


/* CLEAR_VARIABLE_TABLE: empties the variable table and clears STACK_BALANCE_NEEDED (the
   last step of GENERATE_FUNCTION_CODE). */
void far pascal CLEAR_VARIABLE_TABLE(void)
{
    VARIABLE_TABLE_FREE_LIST = 0;
    VARIABLE_TABLE_END = 2;
    STACK_BALANCE_NEEDED = 0;
}


extern unsigned int FLOW_BLOCK_POOL_SEG; extern unsigned int VARIABLE_TABLE_SEG;
extern unsigned int (far pascal *TYPE_HOOK)(unsigned int);
extern void (far pascal *SET_SYMBOL_OFFSET_HOOK)(unsigned int,unsigned int);

/* ASSIGN_LOCAL_OFFSETS: gives frame offsets (VAR_FRAME_OFFSET, also told to the front end
   through SET_SYMBOL_OFFSET_HOOK) to the used autos of scope 'node' that are not in
   registers, going down from offset 'amount'. 'mode' 0 places only variables of up to
   10 bytes, 1 only bigger ones. Everything but chars is word-aligned. Each nested scope
   starts again where its parent ended, so sibling scopes share stack space. Sets
   FRAME_LOCALS_SIZE to the deepest point (rounded to a word) and returns it. */
unsigned int far pascal ASSIGN_LOCAL_OFFSETS(unsigned int node,unsigned int amount,unsigned int mode)
{
    unsigned int child,maximum;
    register unsigned int cursor,needed;
    for(cursor=2;cursor<VARIABLE_TABLE_END;cursor+=VAR_SIZE) {
        if(VAR_W(cursor,VAR_SCOPE_BLOCK)!=node) continue;
        if(VAR_B(cursor,VAR_SYMBOL_KIND)!=SC_AUTO) continue;
        if (VAR_W(cursor,VAR_USE_COUNT)==0 || VAR_B(cursor,VAR_FLAGS)&VARF_IN_REGISTER)
            continue;
        if(VAR_B(cursor,VAR_TYPE_KIND)==TK_ARRAY) {
            VAR_W(cursor,VAR_TYPE)=TYPE_HOOK(VAR_W(cursor,VAR_SYMBOL));
        }
        if(VAR_W(cursor,VAR_TYPE) && VAR_B(cursor,VAR_TYPE_KIND)>TK_HUGE_PTR)
            needed=SIZE_OF_TYPE_CHECKED_HOOK(VAR_W(cursor,VAR_TYPE));
        else {
            needed=KIND_SIZE_TABLE[VAR_B(cursor,VAR_TYPE_KIND)*4];
        }
        if(needed>10) {
            if(mode==0) continue;
        } else if(mode!=0) continue;
        VAR_W(cursor,VAR_FRAME_OFFSET)=amount-needed;
        if(VAR_B(cursor,VAR_TYPE_KIND)>TK_UCHAR) VAR_W(cursor,VAR_FRAME_OFFSET)&=~1;
        if(VAR_W(cursor,VAR_SYMBOL)) SET_SYMBOL_OFFSET_HOOK(VAR_W(cursor,VAR_SYMBOL),VAR_W(cursor,VAR_FRAME_OFFSET));
        amount=VAR_W(cursor,VAR_FRAME_OFFSET);
    }
    maximum=-amount;
    child=CNODE_W(node,CNODE_SCOPE_CHILD);
    while(child) {
        needed=ASSIGN_LOCAL_OFFSETS(child,amount,mode);
        if(needed>maximum) maximum=needed;
        child=CNODE_W(child,CNODE_SCOPE_SIBLING);
    }
    FRAME_LOCALS_SIZE=(maximum+1)&0xFFFE;
    return maximum;
}


extern unsigned int VARIABLE_TABLE_SEG;

extern unsigned int (far pascal *MODE_HOOK)(unsigned int);

/* COMPUTE_PARAMS_SIZE: CODEGEN_PARAMS_SIZE = total size of the parameters, each rounded to
   a word: small kinds take their promoted size (MODE_HOOK), a float parameter of a
   function without prototype (no CODEGEN_PARAM_LIST) arrives as a double (8 bytes). */
void far pascal COMPUTE_PARAMS_SIZE(void)
{
    register unsigned int variable,total;
    total = 0;
    for (variable = 2; variable < VARIABLE_TABLE_END; variable += VAR_SIZE) {
        if (VAR_B(variable, VAR_SYMBOL_KIND) != SC_PARAM) continue;
        if (VAR_B(variable, VAR_TYPE_KIND) == TK_FLOAT && CODEGEN_PARAM_LIST == 0)
            total += 8;
        else {
#ifndef TC101
            if (VAR_B(variable, VAR_TYPE_KIND) <= TK_ULONG)
                total += SIZE_OF_TYPE_CHECKED_HOOK(MODE_HOOK(VAR_B(variable, VAR_TYPE_KIND)));
            else
#endif
                total += SIZE_OF_TYPE_CHECKED_HOOK(VAR_W(variable, VAR_TYPE));
            if (total & 1)
                total++;
        }
    }
    CODEGEN_PARAMS_SIZE = total;
}


/* ASSIGN_PARAM_OFFSETS: gives each parameter its BP-relative offset: from PARAM_FRAME_BASE
   (0 for interrupt functions, else the return address size plus FRAME_HEADER_SIZE) going
   up in declaration order, or for a pascal function starting at the far end and going
   down. */
#ifdef TC101
static void near pascal ASSIGN_PARAM_OFFSETS(void)
#else
void far pascal ASSIGN_PARAM_OFFSETS(void)
#endif
{
    register unsigned int item;
    unsigned int type,size,position,base;
    if (CODEGEN_CALL_CONV==CC_INTERRUPT) base=0;
    else {
        if (CODEGEN_FUNCTION_FLAGS&1) base=4;
        else base=2;
        base+=FRAME_HEADER_SIZE;
    }
    PARAM_FRAME_BASE=base;
    if (CODEGEN_CALL_CONV==CC_PASCAL) position=CODEGEN_PARAMS_SIZE;
    else position=0;
    for (item=2;item<VARIABLE_TABLE_END;item+=VAR_SIZE) {
        if (VAR_B(item,VAR_SYMBOL_KIND)!=SC_PARAM) continue;
        type=VAR_W(item,VAR_TYPE);
        if (VAR_B(item,VAR_TYPE_KIND)==TK_FLOAT && CODEGEN_PARAM_LIST==0) size=8;
        else {
#ifndef TC101
            if (VAR_B(item,VAR_TYPE_KIND)<=TK_ULONG) type=MODE_HOOK(VAR_B(item,VAR_TYPE_KIND));
#endif
            size=SIZE_OF_TYPE_CHECKED_HOOK(type);
            if (size&1) ++size;
        }
        if (CODEGEN_CALL_CONV==CC_PASCAL) {
            position-=size;
            VAR_W(item,VAR_FRAME_OFFSET)=position+base;
            if (VAR_W(item,VAR_SYMBOL)) SET_SYMBOL_OFFSET_HOOK(VAR_W(item,VAR_SYMBOL),VAR_W(item,VAR_FRAME_OFFSET));
        } else {
            VAR_W(item,VAR_FRAME_OFFSET)=position+base;
            if (VAR_W(item,VAR_SYMBOL)) SET_SYMBOL_OFFSET_HOOK(VAR_W(item,VAR_SYMBOL),VAR_W(item,VAR_FRAME_OFFSET));
            position+=size;
        }
    }
}


extern void far pascal EMIT_INSN_LOCAL(unsigned int,unsigned int);
extern void far pascal EMIT_INSN_REG_NODE(unsigned int,unsigned char,unsigned int);

/* EMIT_REGISTER_PARAM_MOVES: at function entry: an unprototyped float parameter, passed
   as a double and not kept in a register, is narrowed in place (FLD qword, FSTP dword,
   FWAIT); then every parameter given a register is loaded into it from its frame slot
   (MOV word or byte, or FLD and FSTP to an 8087 register for floating ones).
   VARF_IN_REGISTER is cleared meanwhile so the operand is the memory slot, and set again
   afterwards. */
static void near pascal EMIT_REGISTER_PARAM_MOVES(void)
{
    register unsigned int variable,item;
    unsigned int first,index;
    unsigned char selected;
    for (variable=2;variable<VARIABLE_TABLE_END;variable+=VAR_SIZE) {
        if (VAR_B(variable,VAR_SYMBOL_KIND)!=SC_PARAM) continue;
        if (VAR_B(variable,VAR_FLAGS)&VARF_IN_REGISTER) continue;
        if (VAR_B(variable,VAR_TYPE_KIND)==TK_FLOAT && CODEGEN_PARAM_LIST==0) {
            first=NEW_VARIABLE_NODE(OP_VAR_DBL,VAR_W(variable,VAR_SYMBOL),0,0);
            _BX=first;
            _BX<<=2;
            COP_B(_BX,COP_REGISTER)=REG_NONE;
            item=NEW_VARIABLE_NODE(OP_VAR_FLT,*((unsigned int far *)MK_FP(VARIABLE_TABLE_SEG,variable)),0,0);
            _BX=item;
            _BX<<=2;
            COP_B(_BX,COP_REGISTER)=REG_NONE;
            EMIT_INSN_NODE(OP_FLD_DBL,first);
            EMIT_INSN_NODE(OP_FSTP_FLT,item);
            EMIT_INSN_NO_OPERANDS(OP_FWAIT);
        }
    }
    for (variable=2;variable<VARIABLE_TABLE_END;variable+=VAR_SIZE) {
        if (VAR_B(variable,VAR_SYMBOL_KIND)!=SC_PARAM) continue;
        if ((VAR_B(variable,VAR_FLAGS)&VARF_IN_REGISTER)==0) continue;
        selected=VAR_B(variable,VAR_REGISTER);
        VAR_B(variable,VAR_FLAGS)&=~VARF_IN_REGISTER;
        if (EXPR_FLAGS[VAR_B(variable,VAR_TYPE_KIND)]&REAL_KIND) {
            EMIT_INSN_LOCAL(VAR_B(variable,VAR_TYPE_KIND)+(OP_FLD_FLT-TK_FLOAT),variable);
            EMIT_INSN_REG(OP_FSTP_FLT,selected+0xF1);
        } else {
            if (VAR_B(variable,VAR_TYPE_KIND)>2) {
                item=NEW_VARIABLE_NODE(OP_VAR_W,VAR_W(variable,VAR_SYMBOL),0,0);
#ifdef TC101
                COP_B(item<<2,COP_REGISTER)=REG_NONE;
#else
                index=item<<2;
                OPND_W(index,OPND_VARIABLE)=variable;
                COP_B(index,COP_REGISTER)=REG_NONE;
#endif
                EMIT_INSN_REG_NODE(OP_MOV_W,selected,item);
            } else {
                item=NEW_VARIABLE_NODE(OP_VAR_B,*((unsigned int far *)MK_FP(VARIABLE_TABLE_SEG,variable)),0,0);
                _BX=item;
                _BX<<=2;
                COP_B(_BX,COP_REGISTER)=REG_NONE;
                EMIT_INSN_REG_NODE(OP_MOV_B,selected,item);
            }
        }
        VAR_B(variable,VAR_FLAGS)|=VARF_IN_REGISTER;
    }
}

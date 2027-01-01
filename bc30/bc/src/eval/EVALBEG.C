/* in the IDE: 164 at 13F8 */
/* opts: -K */
/* EVALBEG.C: the start of an expression of the debugger */
#include "TREES.H"
#include "CPP.H"
#include "TOKEN.H"
#include "INPUT.H"
#include "MEMORY.H"
#include "OPTIONS.H"
#include "KIND.H"
#include "DECL.H"
#include "COMPILER.H"
#include "DEBUGEXP.H"
#include "DEBUGTAB.H"

#define MK_FP(segment, offset)  ((void _seg *) (segment) + (void near *) (offset))
extern byte EXTENDER_MODE;              /* which DOS extender runs the program */

/* an expression of the debugger */
extern byte EVALUATION_DEPTH;
extern int EVALUATION_STATE;            /* 2 during BEGIN_EVALUATION; what it is for is not known */
extern int CALLER_JOB;
extern int EVALUATION_JMPBUF[];
extern void far *CLASSES_MADE;          /* a list of the classes that the evaluator has made */
extern TYPE FAR_FUNCTION_TYPE, NEAR_FUNCTION_TYPE;
void far pascal BEGIN_EVALUATION_MEMORY(void);          /* (probably) */
extern int FILE_JOB;
byte far pascal YOMNEWJOB(void);
void far pascal YOMFORGETJOB(int job);
byte far pascal GETCURJOB(void);
void far pascal SETCURJOB(byte job);
int far pascal SET_JUMP(int far *buffer);
void far SET_MODEL_POINTER_SIZES(void);
void far pascal BEGIN_FILE(void);
void far pascal INIT_TYPES(void);
void far pascal INIT_EXPR_POOL(void);
void far pascal INIT_WORDS(void);

/* gets the compiler ready for one expression of the debugger, at the place where the program stands. The calls may be nested; only
   the first one does the work. Returns 1 after a fatal error. END_EVALUATION is the opposite. */
int far pascal BEGIN_EVALUATION(void)
{
    struct DebugSymbol function;
    unsigned far *segment;

    EVALUATION_DEPTH++;
    if (EVALUATION_DEPTH > 1)
        return 0;
    COMPILER_USE = USE_EXPRESSION;
    EVALUATION_STATE = 2;
    CPLUSPLUS = DEBUG_LANGUAGE;
    CALLER_JOB = GETCURJOB();
    FILE_JOB = YOMNEWJOB();
    SETCURJOB(FILE_JOB);
    FORGET_TRACKED_BLOCKS();
    if (SET_JUMP(EVALUATION_JMPBUF)) {
        COMPILER_USE = USE_NONE;
        EVALUATION_STATE = 0;
        FREE_ALL_MEMORY();
        YOMFORGETJOB(FILE_JOB);
        return 1;
    }
    *(struct ExprHooks *) &SIMPLIFY_HOOK = CPP_HOOKS;
    BEGIN_EVALUATION_MEMORY();
    INIT_EXPR_POOL();
    INIT_TYPES();
    INIT_WORDS();
    SET_MODEL_POINTER_SIZES();
    BEGIN_FILE();
    CLASSES_MADE = 0;
    SAVED_REGISTERS = *PROGRAM_REGISTERS;
    FAR_FUNCTION_TYPE = MAKE_FUNCTION_TYPE(BASIC_TYPES[TK_INT], 0, 0, FF_FAR);
    NEAR_FUNCTION_TYPE = MAKE_FUNCTION_TYPE(BASIC_TYPES[TK_INT], 0, 0, FF_NEAR);
    if (EXTENDER_MODE)
        STORE_IN_PROGRAM(REGISTERS_FOR_PROGRAM, &SAVED_REGISTERS, sizeof(SAVED_REGISTERS));
    FIRST_FRAME();
    NEXT_FRAME();
    DEBUG_PLACE.function = WHICH_FUNCTION(MK_FP(SAVED_REGISTERS.cs, SAVED_REGISTERS.ip), 1, &function);
    segment = FIND_DEBUG_SEGMENT(MK_FP(SAVED_REGISTERS.cs, SAVED_REGISTERS.ip));
    if (segment) {
        DEBUG_PLACE.has_module = 1;
        DEBUG_PLACE.in_frame = 1;
        DEBUG_PLACE.module = (unsigned) ((struct DebugModule near *) 0 + *segment - 1);         /* they count from 1 */
        DEBUG_PLACE.scope = BLOCK_WITH_OFFSET(segment, SAVED_REGISTERS.ip, 0);
    } else {
        DEBUG_PLACE.has_module = 0;
        DEBUG_PLACE.scope = 0;
    }
    /* at the first instruction of a function BP is still the caller's; what it will be follows from SP */
    if (DEBUG_PLACE.function && function.offset == SAVED_REGISTERS.ip && function.segment == SAVED_REGISTERS.cs &&
        function.has_return) {
        SAVED_REGISTERS.bp = SAVED_REGISTERS.sp - function.return_words * 2;
        /* bug: this copies PROGRAM_REGISTERS once more, not SAVED_REGISTERS with the new BP (only read in the code) */
        if (EXTENDER_MODE)
            STORE_IN_PROGRAM(REGISTERS_FOR_PROGRAM, PROGRAM_REGISTERS, sizeof(SAVED_REGISTERS));
    }
    SETCURJOB(CALLER_JOB);
    COMPILER_USE = USE_NONE;
    EVALUATION_STATE = 0;
    return 0;
}

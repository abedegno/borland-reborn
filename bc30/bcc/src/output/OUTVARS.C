/* in the IDE: 76 at B452 */
/* in BCC: 8 at 82EA */
/* OUTVARS.C: the variables of the output: the functions that write it, as code or as text (OBJSEGS.C and ASMDATA.C set them), the tables
   with what is to be written, and the state of it. The compiler puts the last one first. It goes by the
   first declaration, so this list stands before the headers, and the tables follow once more behind them. */
#include "TREES.H"

void (far pascal *EMIT_VIRTUAL_BASE_THUNK)();
void (far pascal *EMIT_VIRTUAL_CALL_THUNK)();
void (far pascal *EMIT_THIS_ADJUST_THUNK)();
void (far pascal *EMIT_RETURN_ADDRESS)(void);
void (far pascal *EMIT_SWITCH_TABLE)(unsigned value);
void (far pascal *EMIT_SWITCH_JUMP)(unsigned value);
void (far pascal *EMIT_SWITCH_TABLE_JUMP)(unsigned table);
void (far pascal *DEFINE_NODE_LABEL_HOOK)(unsigned block);
void (far pascal *EMIT_LABEL_WORD_HOOK)(unsigned block);
void (far pascal *EMIT_JUMP)(unsigned jump, unsigned target, int is_fixed);
void (far pascal *BEGIN_BLOCK)(unsigned block);
void (far pascal *END_FUNCTION)(void);
void (far pascal *EMIT_LOAD_DGROUP)(byte reg);
void (far pascal *LEAVE_DEBUG_SCOPE)(unsigned long position);
void (far pascal *ENTER_DEBUG_SCOPE)(void);
void (far pascal *EMIT_INSTRUCTION)(int insn);
void (far pascal *EMIT_LINE_NUMBER)(int file, int line);
void (far pascal *FINISH_OUTPUT_HOOK)(void);
void (far pascal *EMIT_FAR_ADDRESS)(SYMBOL symbol, int offset);
void (far pascal *EMIT_NEAR_ADDRESS)(SYMBOL symbol, int offset, int segment_only);
void (far pascal *EMIT_BYTE)(byte value);
void (far pascal *RESERVE_BYTES)(unsigned size);
int (far pascal *SELECT_SEGMENT)(int segment);
void (far pascal *ALIGN_SEGMENT)(int alignment);
void (far pascal *PLACE_SYMBOL)(SYMBOL symbol);
void (far pascal *EMIT_DEPENDENCY)(char far *name);

/* for the optimizations */
extern struct Table EXPRESSIONS, GLOBAL_EXPRESSIONS, DOMINATORS, LOOP_SET, NUMBERED_BLOCKS, KNOWN_AFTER, COMPUTED_SETS, LOOP_BLOCKS, FLOW_EDGES;

extern struct Table DATA_BLOCKS, RELOCATIONS, RELOCATION_SYMBOLS, SEGMENTS;
static char unused_8[8];
/* INIT_CODEGEN_POOLS clears 20h bytes from FIRST_SEGMENT on */
int SP_OFFSET, PUSHED_REGISTERS_SIZE;
byte STACK_BALANCE_NEEDED;
static char unused_3[3];
char ES_LOAD_DEFERRED, FWAIT_PENDING;
int PARAMS_OFFSET;
unsigned CODEGEN_FLAGS;
unsigned GROUP_COUNT, LAST_GROUP, FIRST_GROUP;
unsigned SELECTED_SEGMENT_COPY, SELECTED_SEGMENT, LAST_SEGMENT, FIRST_SEGMENT;
extern struct Table CODE_BYTES, FRAGMENTS, FIXUPS, CODE_OFFSETS;
static char unused_80[128];

#include "CODE.H"
#include "OPERAND.H"
#include "OPTIMIZE.H"
#include "OUTPUT.H"

struct Table EXPRESSIONS, GLOBAL_EXPRESSIONS, DOMINATORS, LOOP_SET, NUMBERED_BLOCKS, KNOWN_AFTER, COMPUTED_SETS, LOOP_BLOCKS, FLOW_EDGES;
struct Table DATA_BLOCKS, RELOCATIONS, RELOCATION_SYMBOLS, SEGMENTS;
struct Table CODE_BYTES, FRAGMENTS, FIXUPS, CODE_OFFSETS;

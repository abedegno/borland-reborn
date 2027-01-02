/* in the IDE: 76 at B1FA */
/* in BCC: 8 at 8092 */
/* CODEVARS.C: the variables of the code generator: the tables of a function, and what is known of it. The compiler puts the last one
   first. What the tables hold is in CODE.H.
   It goes by the first declaration, so this list stands before the headers, and the structures follow once more behind them. */
#include "TREES.H"

int BSS_SEGMENT, CODE_SEGMENT, DEFAULT_CODE_SEGMENT, DATA_SEGMENT;
static char unused_10[16];
extern struct Table BLOCKS, BLOCK_DATA, BLOCK_INFOS;
extern struct Table UNUSED_TABLE;
extern struct Table OP_FLAG_WORDS;
unsigned long OPTIMIZATIONS_DONE;
int SET_SIZE, CANDIDATE_COUNT;
unsigned CURRENT_SCOPE_BLOCK;
struct LiveValue near *LIVE_VALUE_END, near *LIVE_VALUE_SPILL_END;
static int unused_2;
unsigned CLAIMED_FPU_REGISTERS, CLAIMED_REGISTERS, USED_REGISTERS;
unsigned NEXT_OPERATION, CURRENT_BLOCK, FUNCTION_NUMBER;
extern struct CodeFunction CODE_FUNCTION;
unsigned CODE_OUTPUT_FLAGS;
int SEGMENT_COUNT, SELECTED_SEGMENT_NUMBER;
unsigned FIRST_DEBUG_TYPE;              /* only set; see OUTINIT.C */
int LAST_FILE_NUMBER;
extern struct Table STRING_POOL, LIVE_VALUES, REGISTER_HISTORY, VARIABLES, SOURCE_FILES, LINE_NUMBERS, TARGET_VARIABLES;
extern struct Table LIVENESS, LOOP_DATA, REGISTER_DATA;
extern struct Table LEFT_OPERANDS, OP_REGISTERS, RIGHT_OPERANDS, OPCODES;

#include "CODE.H"

struct Table BLOCKS, BLOCK_DATA, BLOCK_INFOS, UNUSED_TABLE, OP_FLAG_WORDS;
struct CodeFunction CODE_FUNCTION;
struct Table STRING_POOL, LIVE_VALUES, REGISTER_HISTORY, VARIABLES, SOURCE_FILES, LINE_NUMBERS, TARGET_VARIABLES;
struct Table LIVENESS, LOOP_DATA, REGISTER_DATA;
struct Table LEFT_OPERANDS, OP_REGISTERS, RIGHT_OPERANDS, OPCODES;

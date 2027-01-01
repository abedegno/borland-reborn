/* in BCC: 53 at 190E */
/* in the IDE: 133 at 1B91 */
/* opts in the IDE: -K -b- */
/* OUTINIT.C: makes the output ready: the tables that it needs, and the file, of code or of text */
#include "CODE.H"
#include "OUTPUT.H"
#include "OPTIONS.H"

extern unsigned FIRST_DEBUG_TYPE;       /* only set here; 2.0 numbered the types for the debugger from 24 with it */
extern struct Table FIXUPS;             /* 8372: the addresses in the code of the function in work; see ADD_FIXUP */
/* for the optimizations: see OPTIMIZE.H */
extern struct Table EXPRESSIONS, GLOBAL_EXPRESSIONS, DOMINATORS, LOOP_SET, NUMBERED_BLOCKS, KNOWN_AFTER,
    COMPUTED_SETS, LOOP_BLOCKS, FLOW_EDGES;

#define INIT_TABLE(table, first) \
    (table).used = (table).size = (first); \
    (table).free = 0; \
    NEWBLOCK(&(table), first)

/* source_name: of the program */
void far pascal INIT_CODEGEN_POOLS(char far *source_name)
{
    INIT_TABLE(CODE_BYTES, 0);
    INIT_TABLE(FRAGMENTS, 2);
    INIT_TABLE(FIXUPS, 2);
    INIT_TABLE(DATA_BLOCKS, 2);
    INIT_TABLE(RELOCATIONS, 2);
    INIT_TABLE(RELOCATION_SYMBOLS, 2);
    INIT_TABLE(EXPRESSIONS, 2);
    INIT_TABLE(GLOBAL_EXPRESSIONS, 2);
    INIT_TABLE(DOMINATORS, 0);
    INIT_TABLE(LOOP_SET, 0);
    INIT_TABLE(NUMBERED_BLOCKS, 0);
    INIT_TABLE(KNOWN_AFTER, 0);
    INIT_TABLE(COMPUTED_SETS, 0);
    INIT_TABLE(LOOP_BLOCKS, 0);
    INIT_TABLE(FLOW_EDGES, 0);
    INIT_TABLE(SEGMENTS, 2);
    INIT_TABLE(CODE_OFFSETS, 0);
    FIRST_DEBUG_TYPE = 0x18;
    RTL_MEMSET(&FIRST_SEGMENT, 0, 0x20);        /* and what follows it, up to 83A9 (in 2.0 all of it was one structure) */
    if (OPTION_OUTPUT_NAME && (ASSEMBLY_OUTPUT == 0 || COMPILE_VIA_ASSEMBLY == 0))
        CODE_OUTPUT_FLAGS |= CODEF_PATH_GIVEN;
    if (ASSEMBLY_OUTPUT)
        ASM_OPEN_OUTPUT(source_name);
    else
        OBJ_OPEN_OUTPUT(source_name);
}

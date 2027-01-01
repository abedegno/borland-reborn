/* in BCC: 53 at 190E */
/* OUTINIT.C: makes the output ready: the tables that it needs, and the file, of code or of text */
#include "CODE.H"
#include "OUTPUT.H"
#include "OPTIONS.H"

extern unsigned w8104;                  /* only set here; 2.0 numbered the types for the debugger from 24 with it */
extern struct Table FIXUPS;             /* 8372: the addresses in the code of the function in work; see ADD_FIXUP */
/* nothing else uses these; 2.0 had them too */
extern struct Table UNUSED_TABLE_1, UNUSED_TABLE_2, UNUSED_TABLE_3, UNUSED_TABLE_4, UNUSED_TABLE_5, UNUSED_TABLE_6,
    UNUSED_TABLE_7, UNUSED_TABLE_8, UNUSED_TABLE_9;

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
    INIT_TABLE(UNUSED_TABLE_1, 2);
    INIT_TABLE(UNUSED_TABLE_2, 2);
    INIT_TABLE(UNUSED_TABLE_3, 0);
    INIT_TABLE(UNUSED_TABLE_4, 0);
    INIT_TABLE(UNUSED_TABLE_5, 0);
    INIT_TABLE(UNUSED_TABLE_6, 0);
    INIT_TABLE(UNUSED_TABLE_7, 0);
    INIT_TABLE(UNUSED_TABLE_8, 0);
    INIT_TABLE(UNUSED_TABLE_9, 0);
    INIT_TABLE(SEGMENTS, 2);
    INIT_TABLE(CODE_OFFSETS, 0);
    w8104 = 0x18;
    RTL_MEMSET(&FIRST_SEGMENT, 0, 0x20);        /* and what follows it, up to 83A9 (in 2.0 all of it was one structure) */
    if (OPTION_OUTPUT_NAME && (ASSEMBLY_OUTPUT == 0 || COMPILE_VIA_ASSEMBLY == 0))
        CODE_OUTPUT_FLAGS |= CODEF_PATH_GIVEN;
    if (ASSEMBLY_OUTPUT)
        ASM_OPEN_OUTPUT(source_name);
    else
        OBJ_OPEN_OUTPUT(source_name);
}

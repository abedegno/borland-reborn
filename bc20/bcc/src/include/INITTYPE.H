/* INITTYPE.H: the declarations and record layouts of driver/INITTYPE.C. */
#ifndef INITTYPE_H
#define INITTYPE_H
#include "RTL.H"
#include "DATA.H"
#include "OVL.H"

/* A pool of heap/POOLS.C: its segment, capacity, bytes in use and list of freed items. */
struct PoolBank {
    unsigned int segment,capacity,used,free_list;
};

extern unsigned int far pascal POOL_INIT(unsigned int far *,unsigned int);

extern unsigned int SCOPE_POOL_SEG;
extern unsigned char OPTION_BLOCK;
extern unsigned char OPTION_MEMORY_MODEL;
extern unsigned char NEAR_HELPER_CALLS;
extern unsigned char LANGUAGE_MODE;
extern unsigned char UNSIGNED_CHAR;
extern unsigned char OPTION_CALLING_CONVENTION;
extern unsigned char OPTION_UNDERSCORES;
extern unsigned char OPTION_FLAGS;
extern unsigned char OPTION_ENUMS_AS_INT;
extern unsigned int DEFAULT_CALL_CONVENTION;
extern unsigned int FUNCTION_BODY_DEPTH;
extern unsigned int BCC_TREE_SPECIAL;
extern unsigned int LOOP_CONTEXT;
extern unsigned int DIAG_NAME_BUFFER;
extern unsigned int TOKEN_RECORD_STREAM;
extern unsigned int TOKEN_STREAM_POS;
extern unsigned int REPLAY_STREAM_1;
extern unsigned int FUNCTION_NAME_TEXT;
extern unsigned char MODEL_FAR_CODE;
extern unsigned int NAME_POOL_SEG;

extern unsigned int near SCALAR_TYPE_GRID[2][2][13];
extern unsigned int far *BCC_TYPE_PTR;
struct PseudoRegister {
    char near *name;
    unsigned int number;        /* the register's number for the back end */
    signed char type;
    unsigned char debug_code[2];    /* the register's codes for the debugger (see SEGNAMES.H) */
};
extern struct PseudoRegister PSEUDO_REGISTER_TABLE[];
struct Intrinsic {
    char near *name;
    signed char result;
    unsigned char reserved3;
    signed char count;
    unsigned char reserved5;
    signed char parameters[4];
};
extern struct Intrinsic INTRINSIC_TABLE[];
struct NameToken { unsigned int name,token; };
extern struct NameToken RESERVED_NAME_TOKENS[];
extern struct NameToken far *RESERVED_NAME_TOKENS_END;
extern void (far pascal *SET_SYMBOL_SEGMENT_HOOK)(unsigned int,unsigned int);
extern void (far pascal *SET_SYMBOL_OFFSET_HOOK)(unsigned int,unsigned int);
extern void (far pascal *BEGIN_BACKEND_OUTPUT_HOOK)(void);

#endif

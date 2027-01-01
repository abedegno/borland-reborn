/* OUTPUT.H: what the files that write the output share: segments, groups, fixups, source files and lines. The records lie in
   tables; 0 is none. */
#ifndef OUTPUT_H
#define OUTPUT_H
#include "CODE.H"

/* a segment of the program that is compiled */
struct Segment {
    unsigned next;
    unsigned group;                     /* 2h: its record, in the same table */
    int number;                         /* 4h: from 1 on, as in the object file */
    unsigned first_block, last_block;   /* 6h: of its data; none when it has only a size */
    char far *class_name;               /* Ah */
    long size;                          /* Eh: so far */
    char alignment;                     /* 12h: 1, 2 or 16 */
    char far *name;                     /* 13h */
    unsigned far *data;                 /* 17h: a handle; the bytes are in the segment it points to */
    unsigned data_start;                /* 1Bh: the offset of the first byte there */
    unsigned parent;                    /* 1Dh: of a segment that several files can have (COMDEF) */
};
struct Group {
    unsigned next;
    unsigned number;
    char far *name;
};
extern struct Table SEGMENTS;           /* 83AE */
#define SEGMENT(record, field)  FIELD(SEGMENTS, Segment, record, field)
#define GROUP(record, field)    FIELD(SEGMENTS, Group, record, field)

/* a piece of a segment's data, at most 1 KB: one LEDATA record */
struct DataBlock {
    unsigned start, length;
    unsigned relocations;               /* 4h: the last one; they follow by Relocation.next */
    unsigned w6;
    unsigned next;                      /* 8h */
};
struct Relocation {
    unsigned next;
    unsigned offset;                    /* in the block */
    int kind;                           /* 4h: FIX_... */
};
extern struct Table DATA_BLOCKS;        /* 83C6 */
extern struct Table RELOCATIONS;        /* 83BE */
extern struct Table RELOCATION_SYMBOLS; /* 83B6: the symbol of each, at the same offset */
#define DATA_BLOCK(record, field)       FIELD(DATA_BLOCKS, DataBlock, record, field)
#define RELOCATION(record, field)       FIELD(RELOCATIONS, Relocation, record, field)
#define RELOCATION_SYMBOL(record)       (*(SYMBOL far *) MK_FP(RELOCATION_SYMBOLS.segment, record))

extern unsigned FIRST_SEGMENT, LAST_SEGMENT;    /* 838A */
extern unsigned SELECTED_SEGMENT, SELECTED_SEGMENT_COPY;        /* 838E: data goes to it */
extern unsigned FIRST_GROUP, LAST_GROUP;        /* 8392 */
extern unsigned GROUP_COUNT;                    /* 8396 */
extern int SELECTED_SEGMENT_NUMBER;             /* 8106 */
extern int SEGMENT_COUNT;                       /* 8108 */

struct Line {                           /* a line that has code, and where */
    unsigned line, offset;
};
/* a source file, once for each code segment that it has lines in */
struct SourceFile {
    char far *name;
    int line_count;                     /* 4h */
    unsigned serial;                    /* 6h: what the lexer knows it by */
    unsigned debug_number;              /* 8h: in the object file */
    unsigned segment;                   /* Ah */
    unsigned first_record;              /* Ch: an earlier record of the same file */
    struct Line near *first_line;       /* Eh: in LINE_NUMBERS */
    byte used;                          /* 10h: it has to be named, lines or not (probably) */
    char named;                         /* 11h: its name is in the object file */
};
extern struct Table SOURCE_FILES;       /* 80DA; the first record is at 2 */
extern struct Table LINE_NUMBERS;              /* 80D2 */
#define FIRST_SOURCE_FILE ((struct SourceFile near *) 2)
/* match: loops over the records go with a near pointer; with a number the compiler keeps values in registers that Borland's reads again */
#define SOURCE_FILE(record, field)      FIELD(SOURCE_FILES, SourceFile, record, field)
#define LINE(record, field)             FIELD(LINE_NUMBERS, Line, record, field)
extern unsigned LAST_FILE_NUMBER;            /* 8102 */
unsigned far pascal FIND_SOURCE_FILE(unsigned serial);          /* 52:1C45 */
void far pascal GIVE_DEBUG_NUMBER(unsigned record);             /* 52:1B96 */

/* a piece of the code of the function in work, between two jumps or labels; see BLKLAYOT.C */
struct Fragment {
    unsigned next;
    unsigned w2, w4, w6, w8;
    unsigned start;                     /* Ah */
    unsigned wC, wE, w10, w12;
    unsigned first_line, line_count;    /* 14h */
};
extern struct Table FRAGMENTS;          /* 837A */
extern unsigned CURRENT_CODE_FRAGMENT;       /* 86E6 */
#define FRAGMENT(record, field) FIELD(FRAGMENTS, Fragment, record, field)
void far pascal ADD_JUMP(int jump, unsigned target, int fixed); /* 59:0DF9 */
void far pascal START_NEXT_FRAGMENT(void);                      /* 59:0CE2 */

extern struct Table CODE_OFFSETS;       /* 836A: words for COM_CODE_OFFSETS */
extern struct Table STRING_POOL;       /* 80FA: the strings of the program */
extern unsigned long OPTIMIZATIONS_DONE;        /* 814D: a bit for each optimization that changed something */
extern unsigned CODE_OUTPUT_FLAGS;           /* 810A */
#define CODEF_PATH_GIVEN 1               /* the output file was named on the command line */
#define CODEF_FLOAT_USED 2
#define CODEF_IN_CODE    4               /* bytes go to the code of the function in work */
#define CODEF_ASM_OUTPUT     8               /* an asm statement is being translated */

/* symbols and types as the output sees them: segment 40 */
void far pascal FREE_EXPRESSIONS(void);                 /* 40:0000: the memory of the expressions is used from its start again */
int far pascal TYPE_ATTRIBUTES(TYPE type);                   /* 40:001F */
int far pascal ELEMENT_KIND(SYMBOL symbol);              /* 40:00FD: TK_... of its type, of an array that of the elements */
void far pascal SET_SYMBOL_OFFSET(SYMBOL symbol, int offset);   /* 40:0146 */
int far pascal SYMBOL_OFFSET(SYMBOL symbol);            /* 40:016E: of an external one its number in the object file */
void far pascal SET_SYMBOL_SEGMENT(SYMBOL symbol, int segment); /* 40:0193 */
int far pascal SYMBOL_SEGMENT(SYMBOL symbol);           /* 40:01BB */
int far pascal SYMBOL_CLASS(SYMBOL symbol);             /* 40:023E: SC_... */
TYPE far pascal SYMBOL_TYPE(SYMBOL symbol);             /* 40:026E */
SYMBOL far pascal GET_STRING_SYMBOL(void);             /* 40:02AE */
void far pascal WRITE_DEBUG_BYTES(int count);           /* 40:0A49: a record as ?debug C, for TASM */
void far pascal WRITE_OBJ_SYMBOLS(unsigned first_string);       /* 40:108B */

/* OMFWRITE.C: a record is put together in the buffer that the lexer uses for names and numbers */
extern char NUMBER_TEXT[];
#define RECORD_BUFFER NUMBER_TEXT
#ifndef OMFWRITE_C
extern char near *RECORD_END;           /* 8764 */
#endif
void far pascal OBJ_RESET_RECORD(void);
void far pascal OBJ_PUT_BYTE(byte value);
void far pascal OBJ_PUT_INDEX(unsigned value);
int far pascal OBJ_RECORD_LENGTH(void);
void far pascal OBJ_PUT_NAME(char far *text);
void far pascal OBJ_PUT_WORD(unsigned value);
void far pascal OBJ_WRITE_RECORD(char type);
void far pascal OBJ_QUEUE_WORD(unsigned word);
void far pascal OBJ_FLUSH_QUEUED_WORDS(void);
void far pascal OBJ_WRITE_FILE_ENTRY(unsigned record);
void far pascal OBJ_WRITE_MODULE_HEADER(char far *name);
void far pascal OBJ_WRITE_DEPENDENCY(char far *name);
void far pascal OBJ_FINISH_OUTPUT(void);
void far pascal OBJ_END_PROC(void);
char near *far pascal OBJ_RECORD_BUFFER(void);

/* OBJSEGS.C; see also COMPILER.H */
int far pascal OBJ_SELECT_SEGMENT(int number);
unsigned long far pascal CURRENT_SEGMENT_SIZE(void);
unsigned far pascal FIND_SEGMENT(int number);
void far pascal OBJ_ADD_LINE_NUMBER(unsigned file, unsigned line);
void far pascal ADD_RELOCATION(int kind, SYMBOL symbol);
void far pascal OBJ_RESERVE_BYTES(unsigned count);
void far pascal OBJ_ALIGN_SEGMENT(int alignment);
void far pascal OBJ_PUT_DATA_BYTE(char value);
void far pascal OBJ_DEFINE_SYMBOL(SYMBOL symbol);
void far pascal OBJ_JUMP_TO_BLOCK(unsigned block);
void far pascal OBJ_PUT_NEAR_ADDRESS(SYMBOL symbol, int offset, int segment_only);
void far pascal OBJ_PUT_FAR_ADDRESS(SYMBOL symbol, int offset);
int far pascal ANY_SEGMENT_HAS_DATA(void);

/* the functions of one kind of output. HOOKS are those in use, from EMIT_DEPENDENCY (8416) on; each has a name of its own, too. */
struct OutputHooks {
    void (far pascal *emit_dependency)(char far *name);
    void (far pascal *place_symbol)(SYMBOL symbol);
    void (far pascal *align_segment)(int alignment);
    int (far pascal *select_segment)(int number);
    void (far pascal *reserve_bytes)(unsigned count);           /* 10h */
    void (far pascal *emit_byte)(char value);
    void (far pascal *emit_near_address)(SYMBOL symbol, int offset, int segment_only);
    void (far pascal *emit_far_address)(SYMBOL symbol, int offset);
    void (far pascal *finish_output)(void);                     /* 20h */
    void (far pascal *add_line_number)(unsigned file, unsigned line);
    void (far pascal *emit_instruction)(int insn);
    void (far pascal *enter_scope)(void);
    void (far pascal *leave_scope)(unsigned block, unsigned fragment);      /* 30h */
    void (far pascal *load_data_segment)(byte reg);
    void (far pascal *end_proc)(void);
    void (far pascal *define_label)(unsigned label);
    void (far pascal *add_jump)(int jump, unsigned target, int fixed);      /* 40h */
    void (far pascal *jump_to_block)(unsigned block);
    void (far pascal *define_local_label)(unsigned label);
    void (far pascal *switch_jump)(unsigned label);
    void (far pascal *jump_cs_bx)(int displacement);            /* 50h */
    void (far pascal *load_switch_table)(unsigned label);
    void (far pascal *push_return_address)(void);
    void (far pascal *this_adjust_thunk)(SYMBOL thunk, SYMBOL function, int adjustment, int is_far, int this_offset);
    void (far pascal *virtual_call_thunk)(unsigned vtable_offset, unsigned slot, unsigned this_offset, int far_this, int far_vtable, int is_far);  /* 60h */
    void (far pascal *virtual_base_thunk)(SYMBOL thunk, SYMBOL function, int adjustment, int is_far, int this_offset, int far_this);
};
#define HOOKS (*(struct OutputHooks near *) &EMIT_DEPENDENCY)

/* BLKLAYOT.C: text or bytes for the output; those of the function in work wait until its jumps are known */
void far pascal PUT_CODE_CHAR(int c);                           /* 59:15D2 */
void far pascal PUT_CODE_STRING(char far *text);                /* 59:1963 */
void far pascal DEFINE_LABEL(unsigned label);                   /* 59:0EA7 */
void far pascal OBJ_LEAVE_SCOPE(unsigned block, unsigned fragment);     /* 59:0DA9 */

/* ASMTEXT.C, ASMDATA.C: the output as text for TASM, with -S and -B */
void far pascal PUT_SYMBOL_NAME(SYMBOL symbol);                 /* 40:0374 */
void far pascal WRITE_ASM_EXTERNALS(void);                      /* 40:059A */
extern unsigned CODEGEN_FLAGS;          /* 8398 */
#define CGF_HEADER_WRITTEN 1            /* of the text */
#define CGF_DGROUP_NEEDED  2            /* DGROUP@ has to be declared in the text */
extern int TEXT_SEGMENT;                /* 5994: the number of the open one, -1 while it changes; nothing reads it */
extern char far *ASM_TYPE_NAMES[];      /* 5996: from TK_CHAR on */
extern unsigned LAST_LINE_FILE;         /* 87B8: the source file of the last line number in the text */
extern char far *OUTPUT_NAME;           /* 64F0: of the file */
char far *far pascal REGISTER_NAME(char number, char type);     /* SEGNAMES.C */
void far pascal EMIT_HEX_BYTE(int value);
void far pascal ASM_ENTER_SCOPE(void);
void far pascal ASM_LEAVE_SCOPE(unsigned block, unsigned fragment);
void far pascal ASM_DEFINE_LABEL(unsigned label);
void far pascal ASM_ADD_JUMP(int jump, unsigned target, int fixed);
void far pascal ASM_THIS_ADJUST_THUNK(SYMBOL thunk, SYMBOL function, int adjustment, int is_far, int this_offset);
void far pascal ASM_VIRTUAL_BASE_THUNK(SYMBOL thunk, SYMBOL function, int adjustment, int is_far, int this_offset, int far_this);
void far pascal ASM_OPEN_OUTPUT(char far *source_name);
void far pascal EMIT_ASM_HEADER(void);
void far pascal ASM_FINISH_OUTPUT(void);
void far pascal ASM_SWITCH_JUMP(unsigned label);
void far pascal ASM_LOAD_SWITCH_TABLE(unsigned label);
void far pascal ASM_LOAD_DATA_SEGMENT(byte reg);
void far pascal ASM_JUMP_CS_BX(int displacement);
void far pascal ASM_PUSH_RETURN_ADDRESS(void);
void far pascal ASM_WRITE_DEPENDENCY(char far *name);
void far pascal ASM_PUT_INSTRUCTION(int insn);
void far pascal ASM_VIRTUAL_CALL_THUNK(unsigned vtable_offset, unsigned slot, unsigned this_offset, int far_this, int far_vtable, int is_far);
void far pascal EMIT_GROUP_PREFIX(SYMBOL symbol);
void far pascal ASM_PUT_CODE_BYTE(byte value);
void far pascal EMIT_COMM_DECLARATION(SYMBOL symbol, int is_far, int size, unsigned long count);
int far pascal ASM_SELECT_SEGMENT(int number);
void far pascal ASM_RESERVE_BYTES(unsigned count);
void far pascal ASM_ALIGN_SEGMENT(int alignment);
void far pascal ASM_PUT_DATA_BYTE(char value);
void far pascal ASM_DEFINE_SYMBOL(SYMBOL symbol);
void far pascal ASM_END_PROC(void);
void far pascal ASM_PUT_NEAR_ADDRESS(SYMBOL symbol, int offset, int segment_only);
void far pascal ASM_PUT_FAR_ADDRESS(SYMBOL symbol, int offset);
void far pascal ASM_DEFINE_LOCAL_LABEL(unsigned label);
void far pascal ASM_JUMP_TO_BLOCK(unsigned block);
void far pascal ASM_ADD_LINE_NUMBER(unsigned file, unsigned line);
void far pascal EMIT_SIGNED_DECIMAL(int value);
void far pascal EMIT_DECIMAL(unsigned value);

/* ASMCODE.C: the output as code */
void far pascal ADD_FIXUP(int kind, SYMBOL symbol);             /* 59:0D30: FIX_... at the place where the code ends now */
void far pascal OBJ_ENTER_SCOPE(void);                          /* 59:0D82 */
extern struct Table CODE_BYTES;         /* 8382: of the function in work; its 'free' is not used */
void far pascal OBJ_PUT_CODE_BYTE(char value);
void far pascal OBJ_PUT_CODE_WORD(unsigned value);
void far pascal OBJ_VIRTUAL_CALL_THUNK(unsigned vtable_offset, unsigned slot, unsigned this_offset, int far_this, int far_vtable, int is_far);
void far pascal OBJ_DEFINE_LABEL(unsigned label);
void far pascal OBJ_ADD_JUMP(int jump, unsigned target, int fixed);
void far pascal OBJ_THIS_ADJUST_THUNK(SYMBOL thunk, SYMBOL function, int adjustment, int is_far, int this_offset);
void far pascal OBJ_VIRTUAL_BASE_THUNK(SYMBOL thunk, SYMBOL function, int adjustment, int is_far, int this_offset, int far_this);
void far pascal OBJ_OPEN_OUTPUT(char far *source_name);
void far pascal OBJ_SWITCH_JUMP(unsigned label);
void far pascal OBJ_LOAD_SWITCH_TABLE(unsigned label);
void far pascal OBJ_LOAD_DATA_SEGMENT(byte reg);
void far pascal OBJ_PUSH_RETURN_ADDRESS(void);
void far pascal OBJ_JUMP_CS_BX(int displacement);
void far pascal ADD_NAMED_FIXUP(char near *name);
void far pascal OBJ_PUT_INSTRUCTION(int insn);
void far pascal OBJ_DEFINE_LOCAL_LABEL(unsigned label);         /* 59:0DEA */

void far pascal OUTPUT_CHAR(byte c);
unsigned far *far pascal NEWHANDLE(unsigned size);
void far pascal SETBLOCKSIZE(unsigned far *handle, unsigned size);     /* 5:0025 */
#endif

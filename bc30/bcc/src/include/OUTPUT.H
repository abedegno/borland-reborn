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
#ifdef IDE
    unsigned last_line;                 /* 1Fh: of the source, for the count of lines; only of the first segment */
#endif
};
struct Group {
    unsigned next;
    unsigned number;
    char far *name;
};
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
    enum FixupKind kind;                /* 4h */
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
#define FIRST_SOURCE_FILE ((struct SourceFile near *) 2)
/* match: loops over the records go with a near pointer; with a number the compiler keeps values in registers that Borland's reads again */
#define SOURCE_FILE(record, field)      FIELD(SOURCE_FILES, SourceFile, record, field)
#define LINE(record, field)             FIELD(LINE_NUMBERS, Line, record, field)
extern int LAST_FILE_NUMBER;            /* 8102 */
void far pascal NUMBER_SOURCE_FILE(struct SourceFile near *file);  /* 52:1B96 */


extern struct Table CODE_OFFSETS;       /* 836A: words for COM_CODE_OFFSETS */

/* symbols and types as the output sees them: segment 40 */
void far pascal FREE_EXPRESSIONS(void);                 /* 40:0000: the memory of the expressions is used from its start again */
void far pascal SET_SYMBOL_OFFSET(SYMBOL symbol, int offset);   /* 40:0146 */
void far pascal SET_SYMBOL_SEGMENT(SYMBOL symbol, int segment); /* 40:0193 */
void far pascal WRITE_DEBUG_BYTES(int count);           /* 40:0A49: a record as ?debug C, for TASM */
void far pascal WRITE_OBJ_SYMBOLS(int first_string);    /* 40:108B */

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
#ifdef OMFWRITE_C
void far pascal OBJ_WRITE_RECORD(char type);
#else
void far pascal OBJ_WRITE_RECORD(byte type);            /* match: segments 40 and 41 pass 88h and not FF88h */
#endif
void far pascal OBJ_QUEUE_WORD(unsigned word);
void far pascal OBJ_FLUSH_QUEUED_WORDS(void);
void far pascal OBJ_WRITE_FILE_ENTRY(unsigned record);
void far pascal OBJ_WRITE_MODULE_HEADER(char far *name);
void far pascal OBJ_WRITE_DEPENDENCY(char far *name);
void far pascal OBJ_FINISH_OUTPUT(void);
void far pascal OBJ_END_PROC(void);
char near *far pascal OBJ_RECORD_BUFFER(void);
#ifdef IDE
void far pascal SET_CODE_SEGMENT_LAST_LINE(unsigned line);      /* OBJSEGS.C */
/* the IDE's project: the names are those of 2.0 */
void far pascal ADD_PROJECT_DEPENDENCY(char far *name, long time);     /* a file that the module needs */
void far pascal SET_PROJECT_SEGMENT(unsigned far *class_segment, unsigned class_offset, int number, long size, unsigned lines);
#endif

/* OBJSEGS.C; see also COMPILER.H */
int far pascal OBJ_SELECT_SEGMENT(int number);
unsigned long far pascal CURRENT_SEGMENT_SIZE(void);
void far pascal OBJ_ADD_LINE_NUMBER(unsigned file, unsigned line);
void far pascal ADD_RELOCATION(enum FixupKind kind, SYMBOL symbol);
void far pascal SEGMENT_AND_GROUP_NUMBER(int number, unsigned far *group, unsigned far *segment_number);       /* 62:1663 */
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
    void (far pascal *leave_scope)(SCOPE scope);   /* 30h */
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

/* ASMTEXT.C, ASMDATA.C: the output as text for TASM, with -S and -B */
void far pascal PUT_SYMBOL_NAME(SYMBOL symbol);                 /* 40:0374 */
void far pascal WRITE_ASM_EXTERNALS(void);                      /* 40:059A */
#define CGF_HEADER_WRITTEN 1            /* of the text */
#define CGF_DGROUP_NEEDED  2            /* DGROUP@ has to be declared in the text */
extern int TEXT_SEGMENT;                /* 5994: the number of the open one, -1 while it changes; nothing reads it */
extern char far *ASM_TYPE_NAMES[];      /* 5996: from TK_CHAR on */
extern unsigned LAST_LINE_FILE;         /* 87B8: the source file of the last line number in the text */
extern char far *OUTPUT_NAME;           /* 64F0: of the file */
char far *far pascal REGISTER_NAME(char number, char type);     /* SEGNAMES.C */
void far pascal EMIT_HEX_BYTE(int value);
void far pascal ASM_ENTER_SCOPE(void);
void far pascal ASM_LEAVE_SCOPE(SCOPE scope);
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

void far pascal OUTPUT_CHAR(byte c);
unsigned far *far pascal NEWHANDLE(unsigned size);
/* the names of symbols in the object file, and the debug information (segments 40 and 41) */
extern byte FRAME_FLAGS[];                                /* 2CA4: by Type.mode of a function: 98h of an interrupt one, 18h of any other */
int far pascal HAS_MANGLED_NAME(SYMBOL symbol);                 /* 40:0AB1 */
void far pascal OBJ_PUT_SYMBOL_NAME(SYMBOL symbol);             /* 40:0B37 */
void far pascal OBJ_PUT_DEFINITION_PLACE(SYMBOL symbol);            /* 41:0028: the source file and line where it is defined */
void far pascal EMIT_MODULE_DEBUG(void);                        /* 41:0BE0 */
void far pascal EMIT_PENDING_MEMBERS(void);                     /* 41:106F */
void far pascal EMIT_GLOBALS_DEBUG(void);                       /* 41:10E9 */
void far pascal EMIT_METHOD_TYPE(SYMBOL symbol);                /* 41:15FE: of a member or inline function; Type.debug_id is its number */
void far pascal EMIT_DEBUG_TYPE(TYPE type);                     /* 41:1A4F: the same for any type */

/* flags of a symbol, in the output */
#define SYMF_IN_REGISTER 0x4000         /* of a local variable: in its register, which Symbol.segment says */
#define SYMF_CONST_MEMBER 0x200         /* a static member whose value is known: its storage is SC_KNOWN_CONST then, and not SC_MEMBER */
#define MEMBER_IS_STATIC 0x08           /* in Symbol.more_flags: of a member */
#define FUNCTION_IS_INLINE 0x10         /* there and in FUNCTION_FLAGS */
#define FUNCTION_IS_NEEDED 0x40         /* the same: NEED_FUNCTION has asked for the code of an inline function */
/* a class */
#define STF_BASE_CLASS  0x800           /* StructType.flags: another class is derived from it */
#define CLASS_DEBUG_NUMBER(type) (*(unsigned far *) ((char far *) (type) + 0x14))
#define CLASS_DEBUG_LATER 0x8000        /* in it: its members were not written, because it was used before its tag was in the scope */

int far pascal IS_BASED_POINTER(TYPE type);                     /* 40:002F */
void far pascal MARK_ASSIGNED(SYMBOL symbol);                   /* 40:0137 */
SYMBOL far pascal THIS_SYMBOL(void);                            /* 40:0312 */

#define FIRST_COMMON_SEGMENT 0x4000     /* numbers from here on are segments that several files can have (DEFINE_COMMON_SEGMENT) */
/* fields of the symbol of a function that is not a member, as in CPPFILE.H */
#define FUNCTION_LINKAGE(symbol) (*((byte far *) (symbol) + 0x22))
#define LINKAGE_CPP     2

#endif

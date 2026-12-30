/* target: ovr153_C114UNIT */
/* Role: block layout, jump shortening, assembly or object byte output. Entry points:
   BEGIN_CODE_STREAM, NEW_CODE_FRAGMENT, CLOSE_CODE_FRAGMENT, START_NEXT_FRAGMENT,
   ADD_FIXUP, OBJ_ENTER_SCOPE, OBJ_LEAVE_SCOPE, OBJ_DEFINE_LOCAL_LABEL (+7
   more). Map of all sources: docs/SOURCE-MAP.md. */
/* opts: -mm -y -G -O -Z -p -Y */
/* Overview: the last stage of a function's code: collecting the emitted bytes into code
   fragments, shortening jumps, and writing object bytes or assembler text. While the
   body is emitted (EMIT_FUNCTION_BODY and the EMIT_INSN_* builders), the output layer
   appends the instruction bytes (or, with COMPILER_MODE, the assembler text, through
   PUT_CODE_CHAR) to the current fragment. A fragment (CODE_FRAGMENT_POOL_SEG, 0x18 bytes,
   FRAG_*) is a run of bytes that ends with at most one jump; every label (DEFINE_LABEL)
   and every jump (ADD_JUMP) ends one, so jumps can change size without moving anything
   inside a fragment. Fixups inside a fragment are 6-byte records allocated right after it
   (ADD_FIXUP). Mark fragments (FRAG_FIXUP_COUNT 0xFFFF) only record a position for the
   output layer.
   Jumps start in their long form (a near JMP is 3 bytes; a conditional jump is 5: the
   inverted short jump over a near JMP), except those that only have a short form or are
   fixed short. SHRINK_JUMPS_AND_EMIT then turns every jump whose target is in reach into
   a 2-byte short jump, repeating while that makes more of them fit, adds the final
   offsets to the line-number records and writes the function (WRITE_OBJECT_CODE or
   WRITE_ASM_LISTING). Jump kinds in a fragment: the block jump kind (JUMP_ of
   OPCODE.H) plus JUMP_SHORT for the 2-byte form (JUMP_SHORT alone: no jump);
   JUMP_SHORT|JUMP_ADDRESS is no jump but a data word holding the offset of the target,
   an entry of a switch table. EMIT_ASM_STATEMENT (inline assembler blocks) and the PUT_*
   text helpers are here too.
   Text records of inline assembler and line marks start with 0xFF, 1, four letters 'a'
   to 'p' giving a 16-bit line number in hex digits, and a '0'/'1' flag (see
   NEW_ASM_STATEMENT_BLOCK, FLOWBLK.C). */
#include <dos.h>
#include "DATA.H"
#include "OMF.H"
#include "OPCODE.H"
#include "SYMCLASS.H"
#include "MSG.H"
#include "POOL.H"

#define FRAG_RECORD_SIZE  0x18      /* bytes of a fragment record */
#define FRAGFIX_RECORD_SIZE 6       /* bytes of a fixup record */
#define FRAG_MARK         0xFFFF    /* FRAG_FIXUP_COUNT of a mark fragment */
#define FRAG_FIRST        2         /* the first fragment of a function */
#define FRAGF_LABELLED    1         /* FRAG_FLAGS: a jump goes to the fragment */
#define JUMP_ADDRESS_WORD (JUMP_SHORT|JUMP_ADDRESS) /* FRAG_JUMP_KIND of a switch table entry */
#define JUMP_SIZE_BITS    (JUMP_SHORT|JUMP_NEAR|JUMP_FAR)
#define LINE_MARK         0xFF      /* begins a line mark in the text of a fragment */
#define ASM_VARIABLE_MARK 0x1A      /* begins the reference to a variable in inline assembler text */


void far pascal NEW_CODE_FRAGMENT(void);
extern void (far pascal *STREAM_HOOK)(unsigned int value);

/* BEGIN_CODE_STREAM: starts collecting a function's code (called by GENERATE_FUNCTION_CODE
   before the passes): empties the fragment and byte pools, switches output to the
   function's code segment (STREAM_HOOK), opens the first fragment (FRAG_FIRST in the
   pool) and sets CODEF_IN_CODE (bytes go into fragments). */
void far pascal BEGIN_CODE_STREAM(void)
{
    LAST_LINE_MARK_ID = 0;
    CODE_FRAGMENT_POOL_FREE_LIST = 0;
    CODE_FRAGMENT_POOL_USED = FRAG_FIRST;
    OUTPUT_BUFFER_POS = 0;
    CODE_BYTE_POOL_FREE_LIST = 0;
    STREAM_HOOK(FUNCTION_CODE_SEGMENT);
    NEW_CODE_FRAGMENT();
    CODE_OUTPUT_FLAGS |= CODEF_IN_CODE;
}


extern unsigned int far pascal POOL_ALLOC(unsigned int far *pool, unsigned int size);

#define RECORD(n) (*(unsigned int far *)MK_FP(CODE_FRAGMENT_POOL_SEG, CURRENT_CODE_FRAGMENT + (n)))

/* NEW_CODE_FRAGMENT: opens a new current fragment starting at the segment's current size
   (SEGDEF_SIZE of the selected segment) and output position, with no jump (JUMP_SHORT),
   no fixups (their records will follow it in the pool) and no line records. */
void far pascal NEW_CODE_FRAGMENT(void)
{
    CURRENT_CODE_FRAGMENT = POOL_ALLOC(&CODE_FRAGMENT_POOL_SEG, FRAG_RECORD_SIZE);
    RECORD(FRAG_START_OFFSET) = *(unsigned int far *)MK_FP(SEGDEF_POOL_SEG, SELECTED_SEGDEF_ENTRY + SEGDEF_SIZE);
    RECORD(FRAG_CODE_START) = OUTPUT_BUFFER_POS;
    RECORD(FRAG_FIXUP_COUNT) = 0;
    RECORD(FRAG_FIXUPS) = CODE_FRAGMENT_POOL_USED;
    RECORD(FRAG_NEXT) = 0;
    RECORD(FRAG_JUMP_KIND) = JUMP_SHORT;
    RECORD(FRAG_LINE_COUNT) = 0;
    RECORD(20) = 0;
    RECORD(FRAG_FLAGS) = 0;
}
#undef RECORD


extern unsigned char COMPILER_MODE;

/* CLOSE_CODE_FRAGMENT: sets the current fragment's size from the segment size (and in
   assembler mode its text length); nothing for a mark fragment. */
void far pascal CLOSE_CODE_FRAGMENT(void)
{
    if (*(unsigned int far *)MK_FP(CODE_FRAGMENT_POOL_SEG, CURRENT_CODE_FRAGMENT + FRAG_FIXUP_COUNT) != FRAG_MARK) {
        *(unsigned int far *)MK_FP(CODE_FRAGMENT_POOL_SEG, CURRENT_CODE_FRAGMENT + FRAG_SIZE) =
            *(unsigned int far *)MK_FP(SEGDEF_POOL_SEG, SELECTED_SEGDEF_ENTRY + SEGDEF_SIZE) -
            *(unsigned int far *)MK_FP(CODE_FRAGMENT_POOL_SEG, CURRENT_CODE_FRAGMENT + FRAG_START_OFFSET);
        if (COMPILER_MODE != 0)
            *(unsigned int far *)MK_FP(CODE_FRAGMENT_POOL_SEG, CURRENT_CODE_FRAGMENT + FRAG_TEXT_LENGTH) =
                OUTPUT_BUFFER_POS - *(unsigned int far *)MK_FP(CODE_FRAGMENT_POOL_SEG, CURRENT_CODE_FRAGMENT + FRAG_CODE_START);
    }
}


/* START_NEXT_FRAGMENT: closes the current fragment and chains a new one after it, unless
   the current one is still empty (and not a mark). */
void far pascal START_NEXT_FRAGMENT(void)
{
    register unsigned int previous;

    if ((unsigned long)*(unsigned int far *)MK_FP(CODE_FRAGMENT_POOL_SEG, CURRENT_CODE_FRAGMENT + FRAG_START_OFFSET) !=
        *(unsigned long far *)MK_FP(SEGDEF_POOL_SEG, SELECTED_SEGDEF_ENTRY + SEGDEF_SIZE) ||
        *(unsigned int far *)MK_FP(CODE_FRAGMENT_POOL_SEG, CURRENT_CODE_FRAGMENT + FRAG_FIXUP_COUNT) == FRAG_MARK) {
        previous = CURRENT_CODE_FRAGMENT;
        CLOSE_CODE_FRAGMENT();
        NEW_CODE_FRAGMENT();
        ((unsigned int far *)MK_FP(CODE_FRAGMENT_POOL_SEG, previous))[FRAG_NEXT/2] = CURRENT_CODE_FRAGMENT;
    }
}


/* ADD_FIXUP: records a fixup of kind 'kind' (FIX_) to 'target' at the current position
   of the current fragment. */
void far pascal ADD_FIXUP(unsigned int kind, unsigned int target)
{
    register unsigned int record;

    record = POOL_ALLOC(&CODE_FRAGMENT_POOL_SEG, FRAGFIX_RECORD_SIZE);
    ((unsigned int far *)MK_FP(CODE_FRAGMENT_POOL_SEG, record))[FRAGFIX_OFFSET/2] =
        *(unsigned int far *)MK_FP(SEGDEF_POOL_SEG, SELECTED_SEGDEF_ENTRY + SEGDEF_SIZE) -
        *(unsigned int far *)MK_FP(CODE_FRAGMENT_POOL_SEG, CURRENT_CODE_FRAGMENT + FRAG_START_OFFSET);
    ((unsigned int far *)MK_FP(CODE_FRAGMENT_POOL_SEG, record))[FRAGFIX_TARGET/2] = target;
    ((unsigned int far *)MK_FP(CODE_FRAGMENT_POOL_SEG, record))[FRAGFIX_KIND/2] = kind;
    ++*(unsigned int far *)MK_FP(CODE_FRAGMENT_POOL_SEG, CURRENT_CODE_FRAGMENT + FRAG_FIXUP_COUNT);
}


/* OBJ_ENTER_SCOPE: the scope of a block begins here: inserts a mark fragment with the
   value 0xFFFF, for which WRITE_OBJECT_CODE gives the code offset of this point to
   OBJ_FRAGMENT_LABEL_HOOK. */
void far pascal OBJ_ENTER_SCOPE(void)
{
    START_NEXT_FRAGMENT();
    *(unsigned int far *)MK_FP(CODE_FRAGMENT_POOL_SEG, CURRENT_CODE_FRAGMENT + FRAG_FIXUP_COUNT) = FRAG_MARK;
    *(unsigned int far *)MK_FP(CODE_FRAGMENT_POOL_SEG, CURRENT_CODE_FRAGMENT + FRAG_MARK_VALUE) = 0xFFFF;
    START_NEXT_FRAGMENT();
}


extern void (far pascal *OBJ_FRAGMENT_NODE_HOOK)(unsigned int node);

/* OBJ_LEAVE_SCOPE: the scope of a block ends here: hands 'scope' to
   OBJ_FRAGMENT_NODE_HOOK at this point of the code: at once in assembler mode, otherwise
   through a mark fragment when the object bytes are written. */
#ifdef TC101
void far pascal OBJ_LEAVE_SCOPE(unsigned int value)
{
#else
void far pascal OBJ_LEAVE_SCOPE(unsigned int scope)
{
    register unsigned int value;

    value = scope;
#endif
    if (COMPILER_MODE != 0) {
        OBJ_FRAGMENT_NODE_HOOK(value);
    } else {
        START_NEXT_FRAGMENT();
        *(unsigned int far *)MK_FP(CODE_FRAGMENT_POOL_SEG, CURRENT_CODE_FRAGMENT + FRAG_FIXUP_COUNT) = FRAG_MARK;
        *(unsigned int far *)MK_FP(CODE_FRAGMENT_POOL_SEG, CURRENT_CODE_FRAGMENT + FRAG_MARK_VALUE) = value;
        START_NEXT_FRAGMENT();
    }
}


void far pascal DEFINE_LABEL(unsigned int node);
/* OBJ_DEFINE_LOCAL_LABEL: the entry of the output table for DEFINE_LABEL: places the
   label of block 'block' here. */
void far pascal OBJ_DEFINE_LOCAL_LABEL(unsigned int block)
{
    DEFINE_LABEL(block);
}


extern unsigned int FLOW_BLOCK_POOL_SEG;

/* ADD_JUMP: ends the current fragment with a jump of 'kind' to block 'node'. The kinds
   that have only a short form (LOOPZ, LOOPNZ, JCXZ, LOOP), the address word
   JUMP_ADDRESS, and any jump with 'fixed_short' set get the short form (JUMP_SHORT, 2
   bytes; JUMP_NEAR is cleared); others are counted long: 3 bytes for an unconditional
   jump, 5 for a conditional one. The segment size grows by that much. If the target
   block already has its fragment (a backward jump) it is the target; otherwise the
   fragment is chained on the block's list of pending jumps, which DEFINE_LABEL resolves. */
void far pascal ADD_JUMP(unsigned int kind, unsigned int node, unsigned int fixed_short)
{
    register int jump;
    register unsigned int block;

    jump = kind;
    block = node;
    _DX = 2;
    if (jump == JUMP_ADDRESS || (jump >= JUMP_LOOPZ && jump <= JUMP_LOOP) || fixed_short != 0) {
        jump |= JUMP_SHORT;
        jump &= ~JUMP_NEAR;
    } else {
        _DX = jump == JUMP_JMP ? 3 : 5;
    }
    _BX = CURRENT_CODE_FRAGMENT;
    ((unsigned int far *)MK_FP(CODE_FRAGMENT_POOL_SEG, _BX))[FRAG_JUMP_KIND/2] = jump;
    _AX = _DX;
    _BX = SELECTED_SEGDEF_ENTRY;
    ((unsigned long far *)MK_FP(SEGDEF_POOL_SEG, _BX))[SEGDEF_SIZE/4] += _AX;
    if (((unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, block))[CNODE_FRAGMENT/2] != 0xFFFF) {
        _AX = ((unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, block))[CNODE_FRAGMENT/2];
        _BX = CURRENT_CODE_FRAGMENT;
        ((unsigned int far *)MK_FP(CODE_FRAGMENT_POOL_SEG, _BX))[FRAG_JUMP_TARGET/2] = _AX;
    } else {
        _AX = ((unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, block))[CNODE_PENDING_JUMPS/2];
        _BX = CURRENT_CODE_FRAGMENT;
        ((unsigned int far *)MK_FP(CODE_FRAGMENT_POOL_SEG, _BX))[FRAG_JUMP_TARGET/2] = _AX;
        ((unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, block))[CNODE_PENDING_JUMPS/2] = CURRENT_CODE_FRAGMENT;
    }
}


/* DEFINE_LABEL: places block 'node''s label here: starts a new fragment, records it as
   the block's CNODE_FRAGMENT and points every pending jump to it. */
void far pascal DEFINE_LABEL(unsigned int node)
{
    register unsigned int cursor;
    unsigned int next;

    START_NEXT_FRAGMENT();
    *(unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, node + CNODE_FRAGMENT) = CURRENT_CODE_FRAGMENT;
    cursor = *(unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, node + CNODE_PENDING_JUMPS);
    while (cursor != 0) {
        next = *(unsigned int far *)MK_FP(CODE_FRAGMENT_POOL_SEG, cursor + FRAG_JUMP_TARGET);
        *(unsigned int far *)MK_FP(CODE_FRAGMENT_POOL_SEG, cursor + FRAG_JUMP_TARGET) = CURRENT_CODE_FRAGMENT;
        cursor = next;
    }
}


void far pascal PUT_CODE_STRING(char far *text);
extern signed char OPTION_SOURCE_DEBUG, OPTION_LINE_NUMBERS, OPTION_COMPILE_VIA_ASM;
extern unsigned int CODE_BYTE_POOL_SEG;
extern void far pascal SEEK_ECHO_FILE(unsigned int,unsigned int,unsigned int,unsigned int);
extern void far pascal DUMP_SOURCE_LINES(unsigned int);
extern void far pascal RESTORE_ECHO_POSITION(void);
extern void far pascal OUTPUT_CHAR(unsigned char);
extern void far pascal BCC_OUTPUT_STRING(char far *);
extern void far pascal EMIT_DECIMAL(unsigned int);
extern unsigned int far pascal INVERT_JUMP_KIND(unsigned int);
#define BYTE(r) (*((unsigned char far *)MK_FP(CODE_BYTE_POOL_SEG,(r))))
#define TEXT(o) ((char near *)(o))

/* WRITE_ASM_LISTING: writes the function's assembler text (-S): for each fragment, a
   '@serial@fragment' label when some jump targets it (FRAGF_LABELLED), its text with line
   marks turned into source-line echoes (DUMP_SOURCE_LINES, for lines of the main file
   and not when compiling via the assembler) and line comments, then its jump: a short or
   unconditional jump as one instruction, a long conditional one as the inverted jump
   around a JMP (with a local label numbered by LOCAL_LABEL_SERIAL). An address word
   (JUMP_ADDRESS_WORD) is a DW of the target's label. */
static void near pascal WRITE_ASM_LISTING(void)
{
#ifdef TC101
    register unsigned int node,kind,remaining,extra,i;
#else
    register unsigned int node,kind,extra,remaining,i;
#endif
    register unsigned int text;
    register unsigned int id;
    SEEK_ECHO_FILE(FUNCTION_START_LINE,FUNCTION_SOURCE_FILE,FUNCTION_SOURCE_POS_HIGH,FUNCTION_SOURCE_POS_LOW);
    for (node=FRAG_FIRST; node; node=FRAG_W(node,FRAG_NEXT)) {
        if (FRAG_W(node,FRAG_FLAGS)&FRAGF_LABELLED) {
            OUTPUT_CHAR('@');
            EMIT_DECIMAL(FUNCTION_SERIAL);
            OUTPUT_CHAR('@');
            EMIT_DECIMAL(node);
            BCC_OUTPUT_STRING(TEXT(STR_COLON_CR_NL));
        }
        kind = FRAG_W(node,FRAG_JUMP_KIND);
        remaining = FRAG_W(node,FRAG_TEXT_LENGTH);
        text = FRAG_W(node,FRAG_CODE_START);
        while (remaining--) {
            if (BYTE(text)==LINE_MARK) {
                ++text;
                --remaining;
                switch (BYTE(text++)) {
                case 1:
                    id = 0;
                    for (i=0; i<4; ++i) {
                        id = (id<<4) + BYTE(text) - 'a';
                        ++text;
                    }
                    if (!OPTION_COMPILE_VIA_ASM) {
#ifdef TC101
                        if (BYTE(text)=='1') DUMP_SOURCE_LINES(id);
#else
                        if (BYTE(text)!='0') DUMP_SOURCE_LINES(id);
#endif
                    }
                    ++text;
                    remaining -= 5;
                    if (id == LAST_LINE_MARK_ID)
                        break;
                    LAST_LINE_MARK_ID = id;
                    if (OPTION_LINE_NUMBERS || OPTION_SOURCE_DEBUG) {
                        BCC_OUTPUT_STRING(TEXT(STR_DEBUG_L));
                        EMIT_DECIMAL(id);
                        BCC_OUTPUT_STRING(TEXT(STR_ASM_STATEMENT_CRLF));
                    }
                    break;
                }
            } else {
                OUTPUT_CHAR(BYTE(text++));
            }
        }
        extra = 0;
        if (kind & JUMP_KIND_MASK) {
            OUTPUT_CHAR('\t');
            if (kind == JUMP_ADDRESS_WORD) BCC_OUTPUT_STRING(TEXT(STR_DW));
            else if ((kind&JUMP_SHORT) || kind==JUMP_JMP || (kind&~(JUMP_NEAR|JUMP_FAR))==JUMP_JMP) {
                BCC_OUTPUT_STRING(JUMP_MNEMONIC_TEXT[kind&JUMP_KIND_MASK]);
                OUTPUT_CHAR('\t');
                if (kind&JUMP_SHORT) BCC_OUTPUT_STRING(TEXT(STR_SHORT));
                else if (kind&JUMP_NEAR) BCC_OUTPUT_STRING(TEXT(STR_NEAR_PTR));
                else if (kind&JUMP_FAR) BCC_OUTPUT_STRING(TEXT(STR_FAR_PTR));
            } else {
                BCC_OUTPUT_STRING(JUMP_MNEMONIC_TEXT[INVERT_JUMP_KIND(kind)]);
                BCC_OUTPUT_STRING(TEXT(STR_TAB_AT_AT));
                EMIT_DECIMAL(LOCAL_LABEL_SERIAL);
                BCC_OUTPUT_STRING(TEXT(STR_ASM_STATEMENT_CRLF));
                PUT_CODE_STRING(TEXT(STR_JMP));
                extra = 1;
            }
            BCC_OUTPUT_STRING(TEXT(STR_TAB_AT_AT+2));
            EMIT_DECIMAL(FUNCTION_SERIAL);
            OUTPUT_CHAR('@');
            EMIT_DECIMAL(FRAG_W(node,FRAG_JUMP_TARGET));
            BCC_OUTPUT_STRING(TEXT(STR_ASM_STATEMENT_CRLF));
            if (extra) {
                BCC_OUTPUT_STRING(TEXT(STR_TAB_AT_AT+1));
                EMIT_DECIMAL(LOCAL_LABEL_SERIAL++);
                BCC_OUTPUT_STRING(TEXT(STR_COLON_CR_NL));
            }
        }
    }
    RESTORE_ECHO_POSITION();
}
#undef BYTE
#undef TEXT


extern signed char OPTION_SOURCE_DEBUG;
extern unsigned int FLOW_BLOCK_POOL_SEG; extern unsigned int CODE_BYTE_POOL_SEG;
extern void (far pascal *OBJ_FRAGMENT_LABEL_HOOK)(unsigned int);
extern void (far pascal *EMIT_LOCALS_DEBUG_HOOK)(void);
extern void far pascal OBJ_QUEUE_WORD(unsigned int);
extern void far pascal OBJ_FLUSH_QUEUED_WORDS(void);
extern void far pascal OBJ_PUT_DATA_BYTE(unsigned char);
extern void far pascal ADD_RELOCATION(unsigned int,unsigned int);

/* WRITE_OBJECT_CODE: writes the function's bytes to the object output (OBJ_PUT_DATA_BYTE),
   starting again at the first fragment's offset. Mark fragments call their hooks (the
   first offset mark also emits the locals debug records). For a code fragment: its start
   offset is queued for debug information, its bytes are written with a relocation at each
   fixup (a FIX_BLOCK_OFFSET fixup aimed at a block gets that block's code offset), then
   its jump: opcode and 8-bit displacement for a short jump, E9 and a 16-bit displacement
   for a near JMP, an inverted short jump over 3 bytes before it for a long conditional
   jump, or a relocated offset word for JUMP_ADDRESS_WORD. */
static void near pascal WRITE_OBJECT_CODE(void)
{
#ifdef TC101
    unsigned int kind,width;
    int displacement;
    unsigned int left,chunk,num,total,text,first_mark;
#else
    unsigned int first_mark,kind,width;
    int displacement;
    unsigned int left,chunk,num,total,text;
#endif
    register unsigned int fix,cur;
    first_mark = 1;
    cur = FRAG_FIRST;
    *((unsigned long far *)MK_FP(SEGDEF_POOL_SEG,SELECTED_SEGDEF_ENTRY+SEGDEF_SIZE)) = FRAG_W(cur,FRAG_START_OFFSET);
    for (;cur;cur = FRAG_W(cur,FRAG_NEXT)) {
        if (FRAG_W(cur,FRAG_FIXUP_COUNT)==FRAG_MARK) {
            if (FRAG_W(cur,FRAG_MARK_VALUE)==0xFFFF) {
                OBJ_FRAGMENT_LABEL_HOOK(FRAG_W(cur,FRAG_START_OFFSET));
                if (first_mark) {
                    if (OPTION_SOURCE_DEBUG) EMIT_LOCALS_DEBUG_HOOK();
                    first_mark = 0;
                }
            } else {
                OBJ_FRAGMENT_NODE_HOOK(FRAG_W(cur,FRAG_MARK_VALUE));
            }
        } else {
#ifndef TC101
            if (OPTION_SOURCE_DEBUG) {
                if (FRAG_W(cur,FRAG_SIZE)) OBJ_QUEUE_WORD(FRAG_W(cur,FRAG_START_OFFSET));
            }
#endif
            kind = FRAG_W(cur,FRAG_JUMP_KIND);
            if (kind==JUMP_SHORT) width=0;
            else if (kind==JUMP_ADDRESS_WORD) width=2;
            else if (kind&JUMP_SHORT) width=2;
            else if (kind==JUMP_JMP) width=3;
            else width=5;
            left = FRAG_W(cur,FRAG_SIZE)-width;
            fix = FRAG_W(cur,FRAG_FIXUPS);
            num = FRAG_W(cur,FRAG_FIXUP_COUNT);
            text = FRAG_W(cur,FRAG_CODE_START);
            total=0;
            while (left) {
                if (num) {
                    chunk = FRAG_W(fix,FRAGFIX_OFFSET)-total;
                } else chunk=left;
                total += chunk;
                left -= chunk;
                while (chunk--)
                    OBJ_PUT_DATA_BYTE(*((unsigned char far *)MK_FP(CODE_BYTE_POOL_SEG,text++)));
                if (num) {
                    if (FRAG_W(fix,FRAGFIX_KIND)==FIX_BLOCK_OFFSET && FRAG_W(fix,FRAGFIX_TARGET)) {
                        unsigned int ref, entry;
                        ref = FRAG_W(fix,FRAGFIX_TARGET);
                        entry = CNODE_W(ref,CNODE_FRAGMENT);
                        FRAG_W(fix,FRAGFIX_TARGET) = FRAG_W(entry,FRAG_START_OFFSET);
                    }
                    ADD_RELOCATION(FRAG_W(fix,FRAGFIX_KIND),FRAG_W(fix,FRAGFIX_TARGET));
                    fix += FRAGFIX_RECORD_SIZE;
                    --num;
                }
            }
            if (kind != JUMP_SHORT) {
                displacement = (int)(FRAG_W(FRAG_W(cur,FRAG_JUMP_TARGET),FRAG_START_OFFSET) - (FRAG_W(cur,FRAG_START_OFFSET)+FRAG_W(cur,FRAG_SIZE)));
                if (kind==JUMP_ADDRESS_WORD) {
                    displacement = FRAG_W(FRAG_W(cur,FRAG_JUMP_TARGET),FRAG_START_OFFSET);
                    ADD_RELOCATION(FIX_BLOCK_OFFSET,0);
                    OBJ_PUT_DATA_BYTE(displacement&0xFF);
                    OBJ_PUT_DATA_BYTE(displacement>>8);
                } else {
                    if (kind&JUMP_SHORT) {
                        OBJ_PUT_DATA_BYTE(JUMP_OPCODE_BYTE[kind&~JUMP_SHORT]);
                        OBJ_PUT_DATA_BYTE(displacement);
                        continue;
                    }
                    if (kind!=JUMP_JMP) {
                        OBJ_PUT_DATA_BYTE(JUMP_OPCODE_BYTE[INVERT_JUMP_KIND(kind)]);
                        OBJ_PUT_DATA_BYTE(3);
                    }
                    OBJ_PUT_DATA_BYTE(0xE9);
                    OBJ_PUT_DATA_BYTE(displacement&0xFF);
                    OBJ_PUT_DATA_BYTE(displacement>>8);
                }
            }
        }
    }
#ifndef TC101
    if (OPTION_SOURCE_DEBUG) OBJ_FLUSH_QUEUED_WORDS();
#endif
}


/* SHRINK_JUMPS_AND_EMIT: closes the last fragment, shortens jumps (first loop), fixes the
   line records (second loop) and writes the function out (see the overview). Called near
   the end of GENERATE_FUNCTION_CODE, after the switch tables. */
void far pascal SHRINK_JUMPS_AND_EMIT(void)
{
#ifdef TC101
    char changed;
    char failed;
    unsigned int adjustment;
    unsigned int current;
    unsigned int target;
    unsigned int delta;
    unsigned int flags;
#else
    unsigned char changed;
    unsigned char failed;
    unsigned int current;
    unsigned int delta;
    unsigned int flags;
    unsigned int adjustment;
#endif
    register unsigned int node;
    register int displacement;

    CLOSE_CODE_FRAGMENT();
    do {
#ifdef TC101
        changed = adjustment = failed = 0;
#else
        adjustment = 0;
        changed = failed = 0;
#endif
        /* First loop, over all fragments: move each start offset down by the bytes saved so far
           ('adjustment'); mark jump targets as labelled; for each long jump, compute the
           displacement it would have as a short jump (a forward target has not been moved yet in
           this pass, so the bytes saved so far are taken off its offset) and shorten it when the
           displacement fits a byte (a conditional jump saves 3 bytes, a JMP 1). When some jumps
           were shortened and others did not fit, start over: the saving may bring them in reach. */
        for (node = FRAG_FIRST; node; node = FRAG_W(node,FRAG_NEXT)) {
#ifndef TC101
            unsigned int target;
#endif
            FRAG_W(node,FRAG_START_OFFSET) -= adjustment;
            if (FRAG_W(node,FRAG_FIXUP_COUNT) == FRAG_MARK)
                continue;
            flags = FRAG_W(node,FRAG_JUMP_KIND);
            if ((flags & JUMP_KIND_MASK) != JUMP_NONE)
                FRAG_W(FRAG_W(node,FRAG_JUMP_TARGET),FRAG_FLAGS) |= FRAGF_LABELLED;
            if ((flags & JUMP_SIZE_BITS) != 0)
                continue;
            current = FRAG_W(node,FRAG_START_OFFSET);
            target = FRAG_W(FRAG_W(node,FRAG_JUMP_TARGET),FRAG_START_OFFSET);
            if (target > current)
                target -= adjustment + 3;
            displacement = target - (current + FRAG_W(node,FRAG_SIZE) - 3);
            if (flags == JUMP_JMP) {
                displacement -= 2;
                if (target > current)
                    displacement += 2;
            }
            if (displacement >= -128 && displacement < 127) {
                changed = 1;
                delta = flags == JUMP_JMP ? 1 : 3;
                FRAG_W(node,FRAG_JUMP_KIND) |= JUMP_SHORT;
                FRAG_W(node,FRAG_SIZE) -= delta;
                adjustment += delta;
            } else
                failed = 1;
        }
    } while (changed != 0 && failed != 0);

    /* Second loop: add each fragment's final offset to the offsets of its line-number records. */
    for (node = FRAG_FIRST; node; node = FRAG_W(node,FRAG_NEXT)) {
        if (FRAG_W(node,FRAG_LINE_COUNT) != 0) {
#ifdef TC101
            unsigned int line, count;
            line = FRAG_W(node,FRAG_FIRST_LINE);
            for (count = FRAG_W(node,FRAG_LINE_COUNT); count; count--) {
                AT_W(LINE_NUMBER_POOL_SEG,line+2) += FRAG_W(node,FRAG_START_OFFSET);
                line += 4;
            }
#else
            unsigned int count;
            displacement = FRAG_W(node,FRAG_FIRST_LINE);
            for (count = FRAG_W(node,FRAG_LINE_COUNT); count; count--) {
                AT_W(LINE_NUMBER_POOL_SEG,displacement+2) += FRAG_W(node,FRAG_START_OFFSET);
                displacement += 4;
            }
#endif
        }
    }
    CODE_OUTPUT_FLAGS &= ~CODEF_IN_CODE;
    if (COMPILER_MODE != 0)
        WRITE_ASM_LISTING();
    else
        WRITE_OBJECT_CODE();
}


extern unsigned int CODE_SEGMENT_ID;

/* PUT_CODE_CHAR: assembler-text output of one character: into the current fragment's text
   (the output buffer, then the code byte pool when the buffer is full) while code is
   being collected for the code segment, otherwise straight to the output (OUTPUT_CHAR). */
void far pascal PUT_CODE_CHAR(int value)
{
    if ((CODE_OUTPUT_FLAGS & CODEF_IN_CODE) != 0) {
        if (*(unsigned int far *)MK_FP(SEGDEF_POOL_SEG, SELECTED_SEGDEF_ENTRY + SEGDEF_INDEX) == CODE_SEGMENT_ID) {
            if (OUTPUT_BUFFER_POS >= OUTPUT_BUFFER_LIMIT) {
                *(char far *)MK_FP(CODE_BYTE_POOL_SEG, POOL_ALLOC(&CODE_BYTE_POOL_SEG, 1)) = value;
            } else {
                *(char far *)MK_FP(CODE_BYTE_POOL_SEG, OUTPUT_BUFFER_POS) = value;
                OUTPUT_BUFFER_POS++;
            }
            return;
        }
    }
    OUTPUT_CHAR(value);
}


extern unsigned int STRING_POOL_SEG; extern unsigned int VARIABLE_TABLE_SEG;
extern signed char  OPTION_SOURCE_DEBUG,OPTION_LINE_NUMBERS,OPTION_TARGET_CPU;
extern char _CTYPE[];
extern void (far pascal *LINE_NUMBER_HOOK)(unsigned int,unsigned int);
extern void (far pascal *NAME_HOOK)(unsigned int);
extern void far pascal STRING_COPY(char far *,char far *);
extern unsigned int far pascal STRING_LENGTH(char far *);
extern int far pascal ASM_ASSEMBLE_STATEMENT(char far * far *,unsigned int,int);
extern void far cdecl REPORT_ERROR(unsigned int);
extern char far * far pascal REGISTER_NAME(unsigned char,unsigned char);
extern void far pascal EMIT_SIGNED_DECIMAL(int);

/* EMIT_ASM_STATEMENT: emits the inline assembler statement whose text record is at
   'text' in STRING_POOL_SEG (from a BLOCK_ASM block, EMIT_FUNCTION_BODY). Blank statements
   are skipped. For object output the line mark is decoded (LINE_NUMBER_HOOK on a new
   line) and the statement is assembled by ASM_ASSEMBLE_STATEMENT (with 186 instructions
   when OPTION_TARGET_CPU is set); its negative results become error messages. For
   assembler output the text is copied, with each reference to a variable
   (ASM_VARIABLE_MARK and four letters giving its variable-table entry) replaced by its
   name (statics), its register (register variables) or '[bp+n]', and the segment size is
   counted up by 6 for each statement, whose real length is not known here. */
void far pascal EMIT_ASM_STATEMENT(register unsigned int text)
{
#ifdef TC101
    unsigned int cursor;
    int code;
    union { char far *p; long value; } data;
#else
    unsigned int cursor;
    int code;
    union { char far *p; long value; } data;
    char buffer[512];
#endif

        for (cursor=text; (_CTYPE[*((signed char far *)MK_FP(STRING_POOL_SEG,cursor))+1]&1) &&
                     *((signed char far *)MK_FP(STRING_POOL_SEG,cursor)); ++cursor) ;
    if (FAR_B(STRING_POOL_SEG,cursor,STRPOOL_CHAR)==0 || FAR_B(STRING_POOL_SEG,cursor,STRPOOL_CHAR)==13)
        return;
#ifndef TC101          /* 1.01 has no assembler of its own */
    if (!(signed char)COMPILER_MODE) {
        register unsigned int i;
        register unsigned int id;
        data.p = buffer;
        STRING_COPY(data.p,(char far *)MK_FP(STRING_POOL_SEG,text));
        if ((unsigned char)*data.p == LINE_MARK && (unsigned char)*++data.p == 1) {
            id = 0;
            for (i=0; i<4; ++i) {
                ++data.p;
                id = (id<<4) + *data.p - 'a';
            }
            ++data.p;
            if (id != LAST_LINE_MARK_ID) {
                LAST_LINE_MARK_ID = id;
                if (OPTION_LINE_NUMBERS || OPTION_SOURCE_DEBUG) LINE_NUMBER_HOOK(FUNCTION_SOURCE_FILE,id);
            }
        }
        ++data.p;
        code = ASM_ASSEMBLE_STATEMENT(&data.p,STRING_LENGTH(data.p),OPTION_TARGET_CPU == 0 ? 0:1);
        if (code!=0) {
            if (code<0) switch(code) {
            case -1:
                REPORT_ERROR(MSG_EXPRESSION_SYNTAX); break;
            case -2:
                REPORT_ERROR(MSG_STACK_OVERFLOW); break;
            case -4:
                REPORT_ERROR(MSG_MEMORY_REFERENCE); break;
            case -5:
                REPORT_ERROR(MSG_CONSTANT_EXPRESSION); break;
            case -6:
                REPORT_ERROR(MSG_TYPE_NAME_EXPECTED); break;
            case -7:
                REPORT_ERROR(MSG_CANNOT_ADD_SUBTRACT); break;
            case -8:
                REPORT_ERROR(MSG_INVALID_REGISTER); break;
            case -10:
                REPORT_ERROR(MSG_CHARACTER_CONSTANT_TOO); break;
            case -9:
            case -11:
                REPORT_ERROR(MSG_INCORRECT_NUMBER); break;
            case -12:
            case -3:
                REPORT_ERROR(MSG_INVALID_COMBINATION); break;
            case -13:
                REPORT_ERROR(MSG_286_287_INSTRUCTIONS); break;
            case -14:
                REPORT_ERROR(MSG_DIVISION_ZERO); break;
            case -15:
                REPORT_ERROR(MSG_FIELD_IDENTIFIER); break;
            }
        }
        return;
    }
#endif
    while ((FAR_B(STRING_POOL_SEG,text,STRPOOL_CHAR))) {
        if (FAR_B(STRING_POOL_SEG,text,STRPOOL_CHAR)==ASM_VARIABLE_MARK) {
            register unsigned int id;
            ++text;
            data.value=0;
            for (code=0;code<4;++code) {
                data.value=(data.value<<4) + *((signed char far *)MK_FP(STRING_POOL_SEG,text)) - 'a';
                ++text;
            }
            id=(unsigned int)data.value;
            if (VAR_B(id,VAR_SYMBOL_KIND)==SC_STATIC || VAR_B(id,VAR_SYMBOL_KIND)==SC_BLOCK_STATIC) {
                NAME_HOOK(VAR_W(id,VAR_SYMBOL));
            } else {
                if (VAR_B(id,VAR_FLAGS)&VARF_IN_REGISTER) {
                    PUT_CODE_STRING(REGISTER_NAME(VAR_B(id,VAR_REGISTER),VAR_B(id,VAR_TYPE_KIND)<=TK_UCHAR ? 2:6));
                } else {
                    code=VAR_W(id,VAR_FRAME_OFFSET);
                    PUT_CODE_STRING(STR_BP);
                    if (code) {
                        if (code>0) PUT_CODE_CHAR('+');
                        EMIT_SIGNED_DECIMAL(code);
                    }
                    PUT_CODE_CHAR(']');
                }
            }
        } else {
            PUT_CODE_CHAR(FAR_SC(STRING_POOL_SEG,text,STRPOOL_CHAR));
            ++text;
        }
    }
    PUT_CODE_STRING(STR_ASM_STATEMENT_CRLF);
    *((long far *)MK_FP(SEGDEF_POOL_SEG,SELECTED_SEGDEF_ENTRY+SEGDEF_SIZE)) += 6;
}


/* PUT_CODE_STRING: PUT_CODE_CHAR for each character of 'text' (to the output directly
   when no code is being collected). */
void far pascal PUT_CODE_STRING(char far *text)
{
    if ((CODE_OUTPUT_FLAGS & CODEF_IN_CODE) != 0) {
        if (*(unsigned int far *)MK_FP(SEGDEF_POOL_SEG, SELECTED_SEGDEF_ENTRY + SEGDEF_INDEX) == CODE_SEGMENT_ID) {
            while (*text != 0) {
                PUT_CODE_CHAR(*text++);
            }
            return;
        }
    }
    BCC_OUTPUT_STRING(text);
}


/* PUT_FAR_STRING: the same for the string at *segment:position. */
void far pascal PUT_FAR_STRING(unsigned int position, unsigned int near *segment)
{
    register unsigned int offset;
    register unsigned int near *segment_ptr;

    offset = position;
    segment_ptr = segment;
    if ((CODE_OUTPUT_FLAGS & CODEF_IN_CODE) != 0) {
        if (*(unsigned int far *)MK_FP(SEGDEF_POOL_SEG, SELECTED_SEGDEF_ENTRY + SEGDEF_INDEX) == CODE_SEGMENT_ID) {
            while (*(char far *)MK_FP(*segment_ptr, offset) != 0) {
                PUT_CODE_CHAR(*(char far *)MK_FP(*segment_ptr, offset));
                offset++;
            }
            return;
        }
    }
    while (*(char far *)MK_FP(*segment_ptr, offset) != 0) {
        OUTPUT_CHAR(*(char far *)MK_FP(*segment_ptr, offset));
        offset++;
    }
}

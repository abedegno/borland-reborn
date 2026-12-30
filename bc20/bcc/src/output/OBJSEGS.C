/* target: ovr145_C108UNIT */
/* Role: object output: segment, group and data-buffer manager. Entry points:
   DEFINE_SEGMENT, DEFINE_SEGMENT_FIXED_ID, OBJ_SELECT_SEGMENT, CURRENT_SEGMENT_SIZE,
   FIND_SEGMENT, OBJ_ADD_LINE_NUMBER, ADD_RELOCATION, OBJ_RESERVE_BYTES (+7 more). Map of all
   sources: docs/SOURCE-MAP.md. */
/* opts: -mm -G -O -Z -p -Y */
/* Overview: the segment and group table of the module being compiled, and the in-memory
   image of each segment's data, kept until OBJ_FINISH_OUTPUT (OMFWRITE.C) writes it out.
   Records live in SEGDEF_POOL_SEG (layout: FIELDS.H SEGDEF_* for segments, SEGGRP_* for
   the 6-byte group records). Segment ids are numbered from 1 (SEGMENT_COUNT) and are the
   OMF segment indexes; group ids likewise (GROUP_COUNT). Segments are listed from
   SEGMENT_LIST_HEAD, groups from GROUP_LIST_HEAD.
   One segment is "selected" (OBJ_SELECT_SEGMENT: SELECTED_SEGMENT_ID and its record
   SELECTED_SEGDEF_ENTRY); data and relocations go to it. Its data is a chain of data
   blocks (SEG_DATA_BLOCK_POOL_SEG, 10 bytes: start offset, length up to 400h,
   relocation list, next), each written later as one LEDATA record; the bytes themselves
   are in one heap buffer per segment (SEGDEF_BUFFER_HANDLE), grown 1 KB at a time. A
   segment without data blocks only counts its size (uninitialized data). Relocations
   (RELOCATION_POOL_SEG, 8 bytes: next, offset in block, symbol or value, kind) become
   FIXUPP entries. While code is being generated (CODEF_IN_CODE) bytes go to the code
   buffer instead (OBJ_PUT_CODE_BYTE).
   OBJ_ADD_LINE_NUMBER records line numbers per source-file record (SRCFILE_POOL_SEG,
   see SRCSEGS.C) for the LINNUM records. Every segment is limited to 64 KB ("Too much
   global data defined in file"). */
#include <dos.h>
#include "DATA.H"
#include "OMF.H"
#include "OPCODE.H"
#include "MSG.H"
#include "POOL.H"
#include "IDE.H"
#ifdef TC101
/* 1.01 keeps this parameter in the frame */
#define PARAM_REGISTER
#else
#define PARAM_REGISTER register
#endif


extern unsigned int STRING_POOL_SEG; extern unsigned int SEGMENT_LIST_HEAD;
extern int far pascal STRING_COMPARE(char far *,char far *);
extern unsigned int far pascal POOL_ALLOC(unsigned int far *,unsigned int);
extern void far * far pascal RTL_MEMSET(void far *,int,unsigned int);

/* DEFINE_SEGMENT: returns the id of the segment named name in group group_name with
   class class_name (all string-pool offsets; group_name 0 = no group), creating the
   group and the segment if they do not exist yet. alignment is the alignment for a new
   segment: 1 byte, 2 word, 16 paragraph. An existing segment is found by name, group
   and class only. */
unsigned int far pascal DEFINE_SEGMENT(unsigned int alignment,unsigned int name,unsigned int group_name,unsigned int class_name)
{
    register unsigned int record,group;
    if(group_name) {
        group=GROUP_LIST_HEAD;
        while(group) {
            _ES=SEGDEF_POOL_SEG;
            if(STRING_COMPARE(MK_FP(STRING_POOL_SEG,ES_W(group,SEGGRP_NAME)),MK_FP(STRING_POOL_SEG,group_name))==0) break;
            group=SEGDEF_W(group,SEGGRP_NEXT);
        }
        if(!group) {
            group=POOL_ALLOC(&SEGDEF_POOL_SEG,6);
            ++GROUP_COUNT;
            SEGDEF_W(group,SEGGRP_INDEX)=GROUP_COUNT;
            SEGDEF_W(group,SEGGRP_NAME)=group_name;
            SEGDEF_W(group,SEGGRP_NEXT)=0;
            if(GROUP_LIST_HEAD==0) GROUP_LIST_HEAD=group;
            else {
                SEGDEF_W(GROUP_LIST_TAIL,SEGGRP_NEXT)=group;
            }
            GROUP_LIST_TAIL=group;
        }
    } else group=0;
    record=SEGMENT_LIST_HEAD;
    while(record) {
        if(STRING_COMPARE(AT_NAME(STRING_POOL_SEG,SEGDEF_W(record,SEGDEF_NAME)),MK_FP(STRING_POOL_SEG,name))==0) {
            if(SEGDEF_W(record,SEGDEF_GROUP)==group && STRING_COMPARE(AT_NAME(STRING_POOL_SEG,SEGDEF_W(record,SEGDEF_CLASS_NAME)),MK_FP(STRING_POOL_SEG,class_name))==0) {
                return SEGDEF_W(record,SEGDEF_INDEX);
            }
        }
        record=SEGDEF_W(record,SEGDEF_NEXT);
    }
    record=POOL_ALLOC(&SEGDEF_POOL_SEG,SEGDEF_RECORD_SIZE);
    RTL_MEMSET(MK_FP(SEGDEF_POOL_SEG,record),0,SEGDEF_RECORD_SIZE);
    SEGDEF_W(record,SEGDEF_NAME)=name;
    SEGDEF_W(record,SEGDEF_CLASS_NAME)=class_name;
    ++SEGMENT_COUNT;
    SEGDEF_W(record,SEGDEF_INDEX)=SEGMENT_COUNT;
    SEGDEF_W(record,SEGDEF_GROUP)=group;
    *((unsigned char far *)MK_FP(SEGDEF_POOL_SEG,record+SEGDEF_ALIGN))=alignment;
    SEGDEF_W(record,SEGDEF_PARENT_ID)=0;
    if(SEGMENT_LIST_HEAD) {
        SEGDEF_W(SEGMENT_LIST_TAIL,SEGDEF_NEXT)=record;
    } else SEGMENT_LIST_HEAD=record;
    SEGMENT_LIST_TAIL=record;
    return SEGMENT_COUNT;
}

#ifdef IDE
unsigned int far pascal FIND_SEGMENT(unsigned int);

/* SET_CODE_SEGMENT_LAST_LINE: keeps the number of the source's last line in the record
   of segment 1, the code segment; OBJ_FINISH_OUTPUT puts it in the object file. */
void far pascal SET_CODE_SEGMENT_LAST_LINE(unsigned int line)
{
    SEGDEF_W(FIND_SEGMENT(1),SEGDEF_LAST_LINE)=line;
}
#endif


/* DEFINE_SEGMENT_FIXED_ID: adds a segment record named name with the given alignment
   (no group, no class name) and gives it the caller's id, segment, and its parent
   (SEGDEF_PARENT_ID), without using up a segment number. Used for virtual segments
   (CPPCTOR.C, CPPFINAL.C pass SEGMENT_VIRTUAL + OBJ_EXTERN_INDEX), which are written as
   COMDEF records inside their parent. Returns segment. */
unsigned int far pascal DEFINE_SEGMENT_FIXED_ID(PARAM_REGISTER unsigned int segment,unsigned int parent,unsigned int alignment,unsigned int name)
{
#ifdef TC101       /* 1.01 also keeps the new number and compares the count, both without use */
    register unsigned int saved;
    unsigned int created;
    saved=SEGMENT_COUNT;
    created=DEFINE_SEGMENT(alignment,name,0,0);
    if(SEGMENT_COUNT==saved) ;
#else
    unsigned int saved;
    saved=SEGMENT_COUNT;
    DEFINE_SEGMENT(alignment,name,0,0);
#endif
    SEGMENT_COUNT=saved;
    *(unsigned int far *)MK_FP(SEGDEF_POOL_SEG,SEGMENT_LIST_TAIL+SEGDEF_INDEX)=segment;
    *(unsigned int far *)MK_FP(SEGDEF_POOL_SEG,SEGMENT_LIST_TAIL+SEGDEF_PARENT_ID)=parent;
    return segment;
}


unsigned int far pascal FIND_SEGMENT(unsigned int value);

/* OBJ_SELECT_SEGMENT: makes segment (an id) the selected one (0 changes nothing) and
   returns the previously selected id. */
unsigned int far pascal OBJ_SELECT_SEGMENT(register unsigned int segment)
{
    register unsigned int old=SELECTED_SEGMENT_ID;
    if (!segment) return old;
    SELECTED_SEGDEF_COPY=SELECTED_SEGDEF_ENTRY=FIND_SEGMENT(segment);
    SELECTED_SEGMENT_ID=segment;
    return old;
}


/* CURRENT_SEGMENT_SIZE: size so far (the location counter) of the selected segment. */
long far pascal CURRENT_SEGMENT_SIZE(void)
{
    return *(unsigned long far *)MK_FP(SEGDEF_POOL_SEG, SELECTED_SEGDEF_ENTRY + SEGDEF_SIZE);
}


extern unsigned int SEGMENT_LIST_HEAD;

/* FIND_SEGMENT: returns the record of the segment with this id, or 0. */
unsigned int far pascal FIND_SEGMENT(unsigned int key)
{
    unsigned int cursor;
    cursor = SEGMENT_LIST_HEAD;
    while (cursor) {
        if (((unsigned int far *)MK_FP(SEGDEF_POOL_SEG, cursor))[SEGDEF_INDEX/2] == key)
            return cursor;
        cursor = ((unsigned int far *)MK_FP(SEGDEF_POOL_SEG, cursor))[0];
    }
    return 0;
}


#define W(s,o,i) (((unsigned int far *)MK_FP((s),(o)))[(i)/2])

/* ALLOCATE_DATA_BLOCK: appends a new empty data block to a segment record, starting at
   the segment's current size, and returns it. */
static unsigned int near pascal ALLOCATE_DATA_BLOCK(register unsigned int segment)
{
#ifdef TC101
    register unsigned int block;
#else
    unsigned int block;
#endif
    block = POOL_ALLOC(&SEG_DATA_BLOCK_POOL_SEG, 10);
    RTL_MEMSET(MK_FP(SEG_DATA_BLOCK_POOL_SEG, block), 0, 10);
    W(SEG_DATA_BLOCK_POOL_SEG, block, SEGBLK_START) = W(SEGDEF_POOL_SEG, segment, SEGDEF_SIZE);
    W(SEG_DATA_BLOCK_POOL_SEG, block, SEGBLK_NEXT) = 0;
    if (W(SEGDEF_POOL_SEG, segment, SEGDEF_FIRST_BLOCK))
        W(SEG_DATA_BLOCK_POOL_SEG, W(SEGDEF_POOL_SEG, segment, SEGDEF_LAST_BLOCK), SEGBLK_NEXT) = block;
    else
        W(SEGDEF_POOL_SEG, segment, SEGDEF_FIRST_BLOCK) = block;
    W(SEGDEF_POOL_SEG, segment, SEGDEF_LAST_BLOCK) = block;
    return block;
}
#undef W


extern unsigned int SRCFILE_POOL_SEG; extern unsigned int CODE_SEGMENT_ID;
extern unsigned int far pascal FIND_NODE_BY_SERIAL(unsigned int);

/* OBJ_ADD_LINE_NUMBER: records that a source line of the file with serial file starts
   at the current offset of the selected segment. A file record's line entries must be
   contiguous in LINE_NUMBER_POOL_SEG, so if a later record already has lines, a new
   record for the same file and the current code segment is made first. A line equal to
   the last one, or a smaller line already recorded, is not added again. The stored
   offset is made relative to the current code fragment (CURRENT_CODE_FRAGMENT), which
   counts its lines, probably because fragments still move when jumps are shortened. */
void far pascal OBJ_ADD_LINE_NUMBER(unsigned int file, unsigned int line)
{
    unsigned int slot;
    unsigned int limit;
    unsigned int saved;
    unsigned int record;
    unsigned int next;

    record = FIND_NODE_BY_SERIAL(file);
    if (!record)
        return;
    next = record + 14;
    while (next < SEGMENT_POOL_USED) {
        if (SRCFILE_W(next, SRCFILE_LINE_COUNT) != 0) {
            next = POOL_ALLOC(&SRCFILE_POOL_SEG, 14);
            SRCFILE_W(next, SRCFILE_NAME) = SRCFILE_W(record, SRCFILE_NAME);
            SRCFILE_W(next, SRCFILE_SEGMENT) = CODE_SEGMENT_ID;
            SRCFILE_W(next, SRCFILE_FIRST_NODE) = SRCFILE_W(record, SRCFILE_FIRST_NODE);
            SRCFILE_W(next, SRCFILE_LINE_COUNT) = 0;
            SRCFILE_W(next, SRCFILE_SERIAL) = SRCFILE_W(record, SRCFILE_SERIAL);
            SRCFILE_W(next, SRCFILE_DEBUG_INDEX) = SRCFILE_W(record, SRCFILE_DEBUG_INDEX);
            record = next;
            break;
        }
        next += 14;
    }
    saved = SEGDEF_W(SELECTED_SEGDEF_ENTRY, SEGDEF_SIZE);
    limit = LINE_NUMBER_POOL_USED;
    if (SRCFILE_W(record, SRCFILE_LINE_COUNT) == 0) {
        SRCFILE_W(record, SRCFILE_FIRST_LINE) = limit;
    } else {
        if (SRCFILE_W(record, SRCFILE_FIRST_LINE) < limit) {
            limit -= 4;
            if (LINENUM_W(limit, LINENUM_LINE) == line)
                return;
            if (LINENUM_W(limit, LINENUM_LINE) > line) {
                slot = SRCFILE_W(record, SRCFILE_FIRST_LINE);
                while (slot <= limit) {
                    if (LINENUM_W(slot, LINENUM_LINE) == line)
                        return;
                    slot += 4;
                }
            }
        }
    }
    slot = POOL_ALLOC(&LINE_NUMBER_POOL_SEG, 4);
    SRCFILE_W(record, SRCFILE_LINE_COUNT)++;
    LINENUM_W(slot, LINENUM_LINE) = line;
    LINENUM_W(slot, LINENUM_OFFSET) = saved;
    if (FRAG_W(CURRENT_CODE_FRAGMENT, FRAG_LINE_COUNT) == 0)
        FRAG_W(CURRENT_CODE_FRAGMENT, FRAG_FIRST_LINE) = slot;
    FRAG_W(CURRENT_CODE_FRAGMENT, FRAG_LINE_COUNT)++;
    LINENUM_W(slot, LINENUM_OFFSET) -= FRAG_W(CURRENT_CODE_FRAGMENT, FRAG_START_OFFSET);
}


/* ADD_RELOCATION: adds a relocation of the given kind (FIX_) for target at the end of
   the selected segment's last data block. A new block is started first if the bytes the
   fixup covers (4 for a far pointer, else 2) would not fit, so a fixup never spans two
   LEDATA records. The caller writes the bytes next. */
void far pascal ADD_RELOCATION(unsigned int kind, unsigned int target)
{
    register unsigned int block,relocation;
    unsigned int segment;
    segment = SELECTED_SEGDEF_ENTRY;
    if (SEGDEF_W(segment, SEGDEF_FIRST_BLOCK) == 0)
        block = ALLOCATE_DATA_BLOCK(segment);
    else {
        block = SEGDEF_W(segment, SEGDEF_LAST_BLOCK);
    }
    if (kind == FIX_FAR_POINTER) {
        if (SEGBLK_W(block, SEGBLK_LENGTH) > 0x3FC) {
            block = ALLOCATE_DATA_BLOCK(segment);
            block = block;
        }
    } else {
        if (SEGBLK_W(block, SEGBLK_LENGTH) > 0x3FE)
            block = ALLOCATE_DATA_BLOCK(segment);
    }
    relocation = POOL_ALLOC(&RELOCATION_POOL_SEG, 8);
    RELOC_W(relocation, RELOC_KIND) = kind;
    RELOC_W(relocation, RELOC_OFFSET) = SEGBLK_W(block, SEGBLK_LENGTH);
    RELOC_W(relocation, RELOC_SYMBOL) = target;
    RELOC_W(relocation, RELOC_NEXT) = SEGBLK_W(block, SEGBLK_RELOCS);
    SEGBLK_W(block, SEGBLK_RELOCS) = relocation;
}


void far pascal OBJ_PUT_DATA_BYTE(unsigned char value);
extern void far cdecl REPORT_FATAL(unsigned int kind, unsigned int message);

/* OBJ_RESERVE_BYTES: adds count bytes of zeros: only the size grows while the segment
   has no data blocks (uninitialized data); otherwise real zero bytes are written. */
void far pascal OBJ_RESERVE_BYTES(register unsigned int count)
{
    register unsigned int node = SELECTED_SEGDEF_ENTRY;
    long size;

    if (*((unsigned int far *)MK_FP(SEGDEF_POOL_SEG, node + SEGDEF_FIRST_BLOCK)) == 0) {
        size = *((long far *)MK_FP(SEGDEF_POOL_SEG, node + SEGDEF_SIZE)) + count;
        if (size > 0x10000L)
            REPORT_FATAL(MSG_TOO_MUCH_GLOBAL_DATA, *((unsigned int far *)MK_FP(SEGDEF_POOL_SEG, node + SEGDEF_NAME)));
        *((long far *)MK_FP(SEGDEF_POOL_SEG, node + SEGDEF_SIZE)) = size;
    } else {
        while (count) {
            count--;
            OBJ_PUT_DATA_BYTE(0);
        }
    }
}


extern void far pascal OBJ_PUT_CODE_BYTE(unsigned char value);

/* OBJ_ALIGN_SEGMENT: for an alignment of 2 or more, makes the selected segment's size
   even: a 0 code byte, a size round-up (no data yet), or a 0 data byte. */
void far pascal OBJ_ALIGN_SEGMENT(int alignment)
{
    register unsigned int node;

    if (alignment < 2)
        return;
    node = SELECTED_SEGDEF_ENTRY;
    if (CODE_OUTPUT_FLAGS & CODEF_IN_CODE) {
        if ((*((unsigned long far *)MK_FP(SEGDEF_POOL_SEG, node + SEGDEF_SIZE)) & 1UL) != 0L)
            OBJ_PUT_CODE_BYTE(0);
    } else if (*((unsigned int far *)MK_FP(SEGDEF_POOL_SEG, node + SEGDEF_FIRST_BLOCK)) == 0) {
        *((unsigned long far *)MK_FP(SEGDEF_POOL_SEG, node + SEGDEF_SIZE)) += 1;
        *((unsigned long far *)MK_FP(SEGDEF_POOL_SEG, node + SEGDEF_SIZE)) &= 0xFFFFFFFEUL;
    } else {
        if ((*((unsigned long far *)MK_FP(SEGDEF_POOL_SEG, node + SEGDEF_SIZE)) & 1UL) != 0L)
            OBJ_PUT_DATA_BYTE(0);
    }
}


extern void far pascal OBJ_PUT_CODE_BYTE(unsigned char);
extern unsigned int far * far pascal HEAP_ALLOC_HANDLE(unsigned int);
extern void far pascal RESIZE_POOL_BLOCK(unsigned int far *,unsigned int);
extern void far cdecl REPORT_FATAL(unsigned int,unsigned int);
#define HANDLE(r) (*((unsigned int far * far *)MK_FP(SEGDEF_POOL_SEG,(r)+SEGDEF_BUFFER_HANDLE)))

/* OBJ_PUT_DATA_BYTE: appends one byte to the selected segment: to the code buffer while
   code is being generated, else to the last data block (a new one every 400h bytes) and
   the segment's heap buffer, which is created on first use and grown by 1 KB whenever
   the offset from SEGDEF_BUFFER_BASE reaches a multiple of 400h (a full 64 KB request
   becomes FFFFh). */
void far pascal OBJ_PUT_DATA_BYTE(unsigned char value)
{
#ifdef TC101
    unsigned int delta,position;
#else
    unsigned int delta,position,size;
#endif
    register unsigned int node;
    register unsigned int block;
    node=SELECTED_SEGDEF_ENTRY;
    if (CODE_OUTPUT_FLAGS&CODEF_IN_CODE) {
        OBJ_PUT_CODE_BYTE(value);
        return;
    }
    block=SEGDEF_W(node,SEGDEF_LAST_BLOCK);
    if (!block || SEGBLK_W(block,SEGBLK_LENGTH)>=0x400)
        block=ALLOCATE_DATA_BLOCK(node);
    if (HANDLE(node)==0) {
        HANDLE(node)=HEAP_ALLOC_HANDLE(0x400);
        SEGDEF_W(node,SEGDEF_BUFFER_BASE)=SEGBLK_W(block,SEGBLK_START)+SEGBLK_W(block,SEGBLK_LENGTH);
    }
    position=SEGBLK_W(block,SEGBLK_START)+SEGBLK_W(block,SEGBLK_LENGTH);
    delta=position-SEGDEF_W(node,SEGDEF_BUFFER_BASE);
    if ((delta&0x3FF)==0) {
#ifdef TC101
        RESIZE_POOL_BLOCK(HANDLE(node),delta+0x400);
#else
        size=delta+0x400;
        if (size==0) size=0xFFFF;
        RESIZE_POOL_BLOCK(HANDLE(node),size);
#endif
    }
    *((unsigned char far *)MK_FP(*HANDLE(node),delta))=value;
    ++SEGBLK_W(block,SEGBLK_LENGTH);
    if (*((long far *)MK_FP(SEGDEF_POOL_SEG,node+SEGDEF_SIZE))>=0x10000L)
        REPORT_FATAL(MSG_TOO_MUCH_GLOBAL_DATA,SEGDEF_W(node,SEGDEF_NAME));
    ++*((long far *)MK_FP(SEGDEF_POOL_SEG,node+SEGDEF_SIZE));
}
#undef HANDLE


extern void (far pascal *SET_SYMBOL_SEGMENT_HOOK)(unsigned int, unsigned int);
extern void (far pascal *SET_SYMBOL_OFFSET_HOOK)(unsigned int, unsigned int);

/* OBJ_DEFINE_SYMBOL: places symbol at the current position: segment = the selected
   segment's id, offset = its current size. */
void far pascal OBJ_DEFINE_SYMBOL(unsigned int symbol)
{
    register unsigned int segment;
    segment = SELECTED_SEGDEF_ENTRY;
    SET_SYMBOL_SEGMENT_HOOK(symbol, ((unsigned int far *)MK_FP(SEGDEF_POOL_SEG, segment))[SEGDEF_INDEX/2]);
    SET_SYMBOL_OFFSET_HOOK(symbol, ((unsigned int far *)MK_FP(SEGDEF_POOL_SEG, segment))[SEGDEF_SIZE/2]);
}


extern unsigned int FLOW_BLOCK_POOL_SEG;
extern void far pascal ADD_JUMP(unsigned int first, unsigned int second,
                               unsigned int third);
extern void far pascal START_NEXT_FRAGMENT(void);

/* OBJ_JUMP_TO_BLOCK: same as ASM_JUMP_TO_BLOCK in ASMDATA.C, for the object-file hook
   table: a jump of kind JUMP_ADDRESS to a flow block, then a new code fragment. */
void far pascal OBJ_JUMP_TO_BLOCK(unsigned int block)
{
    register unsigned int node = block;

    ADD_JUMP(JUMP_ADDRESS, node,
            ((unsigned int far *)MK_FP(FLOW_BLOCK_POOL_SEG, node))[CNODE_FLAGS/2] & BLOCKF_JUMP_FIXED);
    START_NEXT_FRAGMENT();
}


/* OBJ_PUT_NEAR_ADDRESS: writes a 16-bit address of target plus offset. */
void far pascal OBJ_PUT_NEAR_ADDRESS(unsigned int target, unsigned int offset)
{
    ADD_RELOCATION(FIX_OFFSET, target);
    OBJ_PUT_DATA_BYTE((unsigned char)offset);
    OBJ_PUT_DATA_BYTE((unsigned char)(offset >> 8));
}


/* OBJ_PUT_FAR_ADDRESS: writes a 32-bit far address of target with offset; the segment
   word is left 0 for the linker. */
void far pascal OBJ_PUT_FAR_ADDRESS(unsigned int target, unsigned int offset)
{
    ADD_RELOCATION(FIX_FAR_POINTER, target);
    OBJ_PUT_DATA_BYTE((unsigned char)offset);
    OBJ_PUT_DATA_BYTE((unsigned char)(offset >> 8));
    OBJ_PUT_DATA_BYTE(0);
    OBJ_PUT_DATA_BYTE(0);
}


#ifndef TC101
/* ANY_SEGMENT_HAS_DATA: returns 1 if any segment has a nonzero size, else 0. */
unsigned int far pascal ANY_SEGMENT_HAS_DATA(void)
{
    register unsigned int cursor;
    cursor = SEGMENT_LIST_HEAD;
    while (cursor) {
        if (*((unsigned long far *)MK_FP(SEGDEF_POOL_SEG, cursor + SEGDEF_SIZE)))
            return 1;
        cursor = ((unsigned int far *)MK_FP(SEGDEF_POOL_SEG, cursor))[0];
    }
    return 0;
}
#endif

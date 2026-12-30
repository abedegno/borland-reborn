/* target: ovr144_C117UNIT */
/* Role: OMF object-file writer (OBJ_*). Entry points: OBJ_RESET_RECORD, OBJ_PUT_BYTE,
   OBJ_PUT_INDEX, OBJ_RECORD_LENGTH, OBJ_PUT_NAME, OBJ_PUT_WORD, OBJ_WRITE_RECORD,
   OBJ_QUEUE_WORD (+7 more). Map of all sources: docs/SOURCE-MAP.md. */
/* opts: -mm -y -G -O -Z -p -Y -B */
/* Overview: the OMF (Intel/Microsoft object module format) writer that produces the .obj
   file when BCC compiles straight to an object (COMPILER_MODE 0).
   Building records: a record body is collected in a near buffer that reuses TOKEN_TEXT_BUFFER
   (OBJ_RECORD_BUFFER returns it); OBJ_RESET_RECORD empties it, OBJ_PUT_BYTE / WORD /
   INDEX / NAME append, and OBJ_WRITE_RECORD(type) writes "type, length, body, checksum"
   through the buffered output file (OUTPUT_CHAR). When assembly text is written instead
   (COMPILER_MODE set) OBJ_WRITE_RECORD hands the body to OBJ_RECORD_HOOK, which writes it
   as a "?debug C" line (C_WRITE_DEBUG_BYTES), so debug records reach TASM unchanged.
   OBJ_BEGIN_RECORD / OBJ_OUT_BYTE / OBJ_END_RECORD write a record directly to the file,
   keeping the checksum, for records too big for the buffer (LEDATA, file stamps).
   Record types used: 80h THEADR, 88h COMENT, 8Ah MODEND, 94h LINNUM, 96h LNAMES,
   98h SEGDEF, 9Ah GRPDEF, 9Ch FIXUPP, A0h LEDATA, B0h COMDEF. COMENT classes (the second
   byte; the first, attribute, is 0): 00h translator name, E8h source file, E9h
   dependency (file time and name), EAh Turbo Debugger version and memory model, EEh a
   list of code offsets, A1h written for overlay code.
   OBJ_FINISH_OUTPUT writes the whole module at the end: the string literals into the
   data segment, LNAMES, SEGDEF, GRPDEF, the external and public records
   (OBJ_WRITE_MODULE_HOOK, probably CPP_WRITE_OBJ_SYMBOLS of OBJPUBS.C or its C twin),
   the data of every segment with its fixups, the line numbers, and MODEND. The segment
   records are FIELDS.H SEGDEF_*; NAME(n,o) reads a string-pool name whose offset is at
   offset o of segment record n (SEGDEF_NAME, SEGDEF_CLASS_NAME; a group has its name in
   SEGDEF_INDEX). */
#include "VERSION.H"
#include <dos.h>
#include "RTL.H"
#include "KIND.H"
#include "SYMCLASS.H"
#include "DATA.H"
#include "OMF.H"
#include "MSG.H"
#include "POOL.H"
#include "IDE.H"


/* OBJ_RESET_RECORD: starts a new record body at the start of the buffer. */
void far pascal OBJ_RESET_RECORD(void)
{
    OBJ_RECORD_CURSOR=(unsigned char near *)TOKEN_TEXT_BUFFER;
}


/* OBJ_PUT_BYTE: appends a byte to the object record body. */
void far pascal OBJ_PUT_BYTE(unsigned char value)
{
    *OBJ_RECORD_CURSOR=value;
    ++OBJ_RECORD_CURSOR;
}


/* OBJ_PUT_INDEX: appends an OMF index: one byte below 128, else two bytes with bit 7
   set in the first (high byte first). */
void far pascal OBJ_PUT_INDEX(unsigned int value)
{
    if(value>127) {
        OBJ_PUT_BYTE(0x80|(value>>8));
        value&=0xFF;
    }
    OBJ_PUT_BYTE((unsigned char)value);
}


/* OBJ_RECORD_LENGTH: number of bytes in the record body so far. */
int far pascal OBJ_RECORD_LENGTH(void)
{
    return OBJ_RECORD_CURSOR-(unsigned char near *)TOKEN_TEXT_BUFFER;
}


/* OBJ_PUT_NAME: appends a length-prefixed name. */
void far pascal OBJ_PUT_NAME(char far *text)
{
    OBJ_PUT_BYTE(STRING_LENGTH(text));
    while(*text) OBJ_PUT_BYTE(*text++);
}


/* OBJ_PUT_WORD: appends a word, low byte first, to the object record body. */
void far pascal OBJ_PUT_WORD(unsigned int value)
{
    OBJ_PUT_BYTE((unsigned char)value);
    OBJ_PUT_BYTE(value>>8);
}


static void near pascal OBJ_BEGIN_RECORD(unsigned char type,unsigned int length);
static void near pascal OBJ_OUT_BYTE(unsigned char value);
static void near pascal OBJ_END_RECORD(void);
extern unsigned char COMPILER_MODE;
extern void (far pascal *OBJ_RECORD_HOOK)(unsigned int);
/* OBJ_WRITE_RECORD: writes the collected body as a record of this type (nothing if the
   body is empty). The length field counts the body plus the checksum byte. In assembly
   mode the body goes to OBJ_RECORD_HOOK with its length instead. Does not reset the
   buffer. */
void far pascal OBJ_WRITE_RECORD(unsigned char type)
{
    unsigned char far *p;
    register int length=OBJ_RECORD_CURSOR-TOKEN_TEXT_BUFFER;
    if(length>0) {
        if(COMPILER_MODE) OBJ_RECORD_HOOK(length);
        else {
            OBJ_BEGIN_RECORD(type,length+1);
            p=TOKEN_TEXT_BUFFER;
            while(OBJ_RECORD_CURSOR>(unsigned char near *)p) {
                OBJ_OUT_BYTE(*p);
                ++p;
            }
            OBJ_END_RECORD();
        }
    }
}


extern unsigned int far pascal POOL_ALLOC(unsigned int far *,unsigned int);
#ifndef TC101       /* 1.01 does not record code offsets for the debugger */
/* OBJ_QUEUE_WORD: queues one word (a code offset, from BLKLAYOT.C under -v) for OBJ_FLUSH_QUEUED_WORDS. */
void far pascal OBJ_QUEUE_WORD(unsigned int word)
{
    register unsigned int node=POOL_ALLOC(&QUEUED_WORD_POOL_SEG,2);
    *(unsigned int far *)MK_FP(QUEUED_WORD_POOL_SEG,node)=word;
}


/* OBJ_FLUSH_QUEUED_WORDS: writes the queued words as COMENT class EEh records: segment
   index of the selected segment, then up to 1024 words per record. Empties the queue. */
void far pascal OBJ_FLUSH_QUEUED_WORDS(void)
{
    register unsigned int offset;
    register int count;
    if(QUEUED_WORD_POOL_USED) {
        OBJ_RECORD_CURSOR=TOKEN_TEXT_BUFFER;
        *(unsigned int near *)OBJ_RECORD_CURSOR=COM_CODE_OFFSETS;
        OBJ_RECORD_CURSOR+=2;
        OBJ_PUT_INDEX(SEGDEF_W(SELECTED_SEGDEF_ENTRY,SEGDEF_INDEX));
        count=0;
        offset=0;
        while(offset<QUEUED_WORD_POOL_USED) {
            if(count>1023) {
                OBJ_WRITE_RECORD(OMF_COMENT);
                OBJ_RECORD_CURSOR=TOKEN_TEXT_BUFFER;
                *(unsigned int near *)OBJ_RECORD_CURSOR=COM_CODE_OFFSETS;
                OBJ_RECORD_CURSOR+=2;
                OBJ_PUT_INDEX(SEGDEF_W(SELECTED_SEGDEF_ENTRY,SEGDEF_INDEX));
                count=0;
            }
            *(unsigned int near *)OBJ_RECORD_CURSOR=QWORD_W(offset,QWORD_VALUE);
            OBJ_RECORD_CURSOR+=2;
            ++count;
            offset+=2;
        }
        OBJ_WRITE_RECORD(OMF_COMENT);
        QUEUED_WORD_POOL_FREE=0;
        QUEUED_WORD_POOL_USED=0;
    }
}
#endif


extern unsigned int STRING_POOL_SEG; extern unsigned int SRCFILE_POOL_SEG;
extern long far pascal FILE_TIME(char far *);
/* OBJ_WRITE_FILE_ENTRY: writes a COMENT class E8h naming source file record node (a
   SRCFILE_POOL_SEG record; the first record of the same file is used). The first time:
   byte 0, the name and the file's time stamp, and the file gets the next free debug
   index (largest so far + 1); later times: just that index. */
void far pascal OBJ_WRITE_FILE_ENTRY(register unsigned int node)
{
    union { long value; unsigned char bytes[4]; } stamp;
    unsigned int maximum=0;
    char path[80];
    register unsigned int other;
    OBJ_RECORD_CURSOR=(unsigned char near *)TOKEN_TEXT_BUFFER;
    *(unsigned int near *)OBJ_RECORD_CURSOR=COM_SOURCE_FILE;
    OBJ_RECORD_CURSOR+=2;
    if(SRCFILE_W(node,SRCFILE_FIRST_NODE)) node=SRCFILE_W(node,SRCFILE_FIRST_NODE);
    if(!SRCFILE_W(node,SRCFILE_DEBUG_INDEX)) {
        *OBJ_RECORD_CURSOR++=0;
        OBJ_PUT_NAME(AT_NAME(STRING_POOL_SEG,SRCFILE_W(node,SRCFILE_NAME)));
        STRING_COPY(path,AT_NAME(STRING_POOL_SEG,SRCFILE_W(node,SRCFILE_NAME)));
        stamp.value=FILE_TIME(path);
        *OBJ_RECORD_CURSOR++=stamp.bytes[0];
        *OBJ_RECORD_CURSOR++=stamp.bytes[1];
        *OBJ_RECORD_CURSOR++=stamp.bytes[2];
        *OBJ_RECORD_CURSOR++=stamp.bytes[3];
        for(other=2;other<SEGMENT_POOL_USED;other+=14)
            if(SRCFILE_W(other,SRCFILE_DEBUG_INDEX)>maximum) maximum=SRCFILE_W(other,SRCFILE_DEBUG_INDEX);
        SRCFILE_W(node,SRCFILE_DEBUG_INDEX)=maximum+1;
    } else OBJ_PUT_INDEX(SRCFILE_W(node,SRCFILE_DEBUG_INDEX));
    OBJ_WRITE_RECORD(OMF_COMENT);
}


extern unsigned int SRCFILE_POOL_SEG; extern unsigned int NODE_SERIAL_COUNTER;
extern unsigned int far pascal FIND_SEGMENT(unsigned int);
/* OBJ_WRITE_LINE_NUMBERS: writes the LINNUM records: code segments in ascending order;
   for each source file record with lines in that segment, a file entry and then (line,
   offset) pairs, at most 1000 per record, preceded by group and segment index. Clears
   each record's line count as it goes. With no lines at all only the main file's entry
   (record 2) is written. NODE_SERIAL_COUNTER is reset to 0 here. */
static void near pascal OBJ_WRITE_LINE_NUMBERS(void)
{
    int count,remaining;
    unsigned int section,position,record,minimum;
    unsigned int node,index;
    count=0;
    NODE_SERIAL_COUNTER=0;
    for(node=2;node<SEGMENT_POOL_USED;node+=14) {
        if(SRCFILE_W(node,SRCFILE_LINE_COUNT)) { count=1; break; }
        SRCFILE_W(node,SRCFILE_SERIAL)=0;
    }
    if(!count && SEGMENT_POOL_USED>2) OBJ_WRITE_FILE_ENTRY(2);
    else for(;;) {
        minimum=0xFFFF;
        node=0;
        for(index=2;index<SEGMENT_POOL_USED;index+=14) {
            if(SRCFILE_W(index,SRCFILE_LINE_COUNT) && SRCFILE_W(index,SRCFILE_SEGMENT)<minimum) {
                node=index;
                minimum=SRCFILE_W(index,SRCFILE_SEGMENT);
            }
        }
        if(!node) break;
        for(;node<SEGMENT_POOL_USED;node+=14) {
            if(!SRCFILE_W(node,SRCFILE_LINE_COUNT) || SRCFILE_W(node,SRCFILE_SEGMENT)!=minimum)
                continue;
            remaining=SRCFILE_W(node,SRCFILE_LINE_COUNT);
            SRCFILE_W(node,SRCFILE_LINE_COUNT)=0;
            OBJ_WRITE_FILE_ENTRY(node);
            count=0;
            record=FIND_SEGMENT(SRCFILE_W(node,SRCFILE_SEGMENT));
            if(record && SEGDEF_W(record,SEGDEF_GROUP))
                section=SEGDEF_W(SEGDEF_W(record,SEGDEF_GROUP),SEGDEF_GROUP);
            else section=0;
            OBJ_RECORD_CURSOR=TOKEN_TEXT_BUFFER;
            OBJ_PUT_INDEX(section);
            OBJ_PUT_INDEX(SRCFILE_W(node,SRCFILE_SEGMENT));
            position=SRCFILE_W(node,SRCFILE_FIRST_LINE);
            while(--remaining>=0) {
                if(count>=1000) {
                    OBJ_WRITE_RECORD(OMF_LINNUM);
                    OBJ_RECORD_CURSOR=TOKEN_TEXT_BUFFER;
                    OBJ_PUT_INDEX(section);
                    OBJ_PUT_INDEX(SRCFILE_W(node,SRCFILE_SEGMENT));
                    count=0;
                }
                *(unsigned int near *)OBJ_RECORD_CURSOR=LINENUM_W(position,LINENUM_LINE);
                OBJ_RECORD_CURSOR+=2;
                *(unsigned int near *)OBJ_RECORD_CURSOR=LINENUM_W(position,LINENUM_OFFSET);
                OBJ_RECORD_CURSOR+=2;
                position+=4;
                ++count;
            }
            OBJ_WRITE_RECORD(OMF_LINNUM);
        }
    }
}


extern unsigned char OPTION_OVERLAY_CODE;
/* OBJ_WRITE_MODULE_HEADER: starts the object file: THEADR with the module name text, a
   translator COMENT "TC86 Borland Turbo C++ 2.0", and for overlay code a COMENT class
   A1h with the bytes 01h, 'T', 'D'. Called from ASMCODE.C when the object file is
   created. */
void far pascal OBJ_WRITE_MODULE_HEADER(char far *text)
{
    OBJ_RECORD_CURSOR=TOKEN_TEXT_BUFFER;
    OBJ_PUT_NAME(text);
    OBJ_WRITE_RECORD(OMF_THEADR);
    OBJ_RECORD_CURSOR=TOKEN_TEXT_BUFFER;
    *(unsigned int near *)OBJ_RECORD_CURSOR=0;
    OBJ_RECORD_CURSOR+=2;
    OBJ_PUT_NAME((char near *)(STR_TC86_BORLAND_TURBO_C_2_0));
    OBJ_WRITE_RECORD(OMF_COMENT);
    if(OPTION_OVERLAY_CODE) {
        OBJ_RECORD_CURSOR=TOKEN_TEXT_BUFFER;
        *(unsigned int near *)OBJ_RECORD_CURSOR=COM_OVERLAY;
        OBJ_RECORD_CURSOR+=2;
        *OBJ_RECORD_CURSOR=1;
        ++OBJ_RECORD_CURSOR;
        *(unsigned int near *)OBJ_RECORD_CURSOR=0x4454;
        OBJ_RECORD_CURSOR+=2;
        OBJ_WRITE_RECORD(OMF_COMENT);
    }
}


/* OBJ_WRITE_DEPENDENCY: writes a dependency COMENT (class E9h: file time, name length,
   name) for source file text, unless auto-dependencies are off (OPTION_NO_AUTODEPEND). */
void far pascal OBJ_WRITE_DEPENDENCY(char far *text)
{
    unsigned int length;
    char far *p;
    union { long value; unsigned char bytes[4]; } timestamp;
#ifdef IDE
    timestamp.value=FILE_TIME(text);
    ADD_PROJECT_DEPENDENCY(text,timestamp.value);
#endif
    if(OPTION_NO_AUTODEPEND!=0)
        return;
    length=STRING_LENGTH(text);
    OBJ_BEGIN_RECORD(OMF_COMENT,length+8);
    OBJ_OUT_BYTE(0);
    OBJ_OUT_BYTE(0xE9);
#ifndef IDE
    timestamp.value=FILE_TIME(text);
#endif
    OBJ_OUT_BYTE(timestamp.bytes[0]);
    OBJ_OUT_BYTE(timestamp.bytes[1]);
    OBJ_OUT_BYTE(timestamp.bytes[2]);
    OBJ_OUT_BYTE(timestamp.bytes[3]);
    OBJ_OUT_BYTE((unsigned char)length);
    p=text;
    while(*p) {
        OBJ_OUT_BYTE(*p);
        ++p;
    }
    OBJ_END_RECORD();
}


static void near pascal OBJ_WRITE_SEGMENT_DATA(unsigned int node);
extern unsigned int STRING_POOL_SEG; extern unsigned int DATA_BYTE_POOL_SEG; extern unsigned int SEGMENT_LIST_HEAD;
extern unsigned char OPTION_MEMORY_MODEL,OPTION_UNDERSCORES,OPTION_FLAGS;
extern unsigned int (far pascal *STRING_LITERAL_SYMBOL_HOOK)(void);
extern void (far pascal *OBJ_WRITE_MODULE_HOOK)(unsigned int);
extern void far pascal OBJ_PUT_DATA_BYTE(unsigned char);
extern void far pascal OBJ_DEFINE_SYMBOL(unsigned int);
extern void far pascal OBJ_SELECT_SEGMENT(unsigned int);
#define NAME(n,o) AT_NAME(STRING_POOL_SEG,SEGDEF_W(n,o))
/* OBJ_FINISH_OUTPUT: writes everything after the code (see the overview). Details: the
   literal pool (DATA_BYTE_POOL_SEG) is appended to the data segment and the
   string-literal symbol placed at its start; saved, the data segment size before that,
   is passed to the extern/public writer. An empty E9h COMENT ends the dependency list
   (unless OPTION_NO_AUTODEPEND). LNAMES holds "", then name and class of every real
   segment, then the group names, so segment k's names are indexes 2k and 2k+1 and the
   groups follow. SEGDEF attribute byte: alignment in bits 5-7 (paragraph alignment 16
   is stored as 3), 2 = exactly 64 KB, 8 = public combine. A virtual segment
   (SEGDEF_PARENT_ID set) is written as a B0h record naming its parent segment. A group
   over 64 KB is fatal ("Group overflowed maximum size"). */
void far pascal OBJ_FINISH_OUTPUT(void)
{
    long total;
    unsigned int index,count,position,saved;
#ifdef IDE
    unsigned int number;
#endif
    char path[64];
    unsigned int node;
    unsigned int group;
    OBJ_SELECT_SEGMENT(DATA_SEGMENT_ID);
    OBJ_DEFINE_SYMBOL(STRING_LITERAL_SYMBOL_HOOK());
    saved=SEGDEF_W(SELECTED_SEGDEF_ENTRY,SEGDEF_SIZE);
    position=0;
    count=0;
    while(count<DATA_BYTE_POOL_LENGTH) {
        OBJ_PUT_DATA_BYTE(*(unsigned char far *)MK_FP(DATA_BYTE_POOL_SEG,position));
        ++position;
        ++count;
    }
    if(!((int)(signed char)OPTION_NO_AUTODEPEND)) {
        OBJ_RECORD_CURSOR=TOKEN_TEXT_BUFFER;
        *(unsigned int near *)OBJ_RECORD_CURSOR=COM_DEPENDENCY;
        OBJ_RECORD_CURSOR+=2;
        OBJ_WRITE_RECORD(OMF_COMENT);
    }
    OBJ_RECORD_CURSOR=TOKEN_TEXT_BUFFER;
    *(unsigned int near *)OBJ_RECORD_CURSOR=COM_COMPILER;
    OBJ_RECORD_CURSOR+=2;
    *OBJ_RECORD_CURSOR++=OPTION_FLAGS?5:1;
    *OBJ_RECORD_CURSOR++=OPTION_MEMORY_MODEL|(OPTION_UNDERSCORES<<3);
    OBJ_WRITE_RECORD(OMF_COMENT);
    OBJ_RECORD_CURSOR=TOKEN_TEXT_BUFFER;
    *OBJ_RECORD_CURSOR++=0;
    for(node=SEGMENT_LIST_HEAD;node;node=SEGDEF_W(node,SEGDEF_NEXT)) {
        if(SEGDEF_W(node,SEGDEF_PARENT_ID)) continue;
        OBJ_PUT_NAME(NAME(node,SEGDEF_NAME));
        OBJ_PUT_NAME(NAME(node,SEGDEF_CLASS_NAME));
    }
    for(group=GROUP_LIST_HEAD;group;group=SEGDEF_W(group,SEGDEF_NEXT)) OBJ_PUT_NAME(NAME(group,SEGDEF_INDEX));
    OBJ_WRITE_RECORD(OMF_LNAMES);
    index=2;
    for(node=SEGMENT_LIST_HEAD;node;node=SEGDEF_W(node,SEGDEF_NEXT)) {
        if(SEGDEF_W(node,SEGDEF_PARENT_ID)) continue;
        OBJ_RECORD_CURSOR=TOKEN_TEXT_BUFFER;
        if(SEGDEF_B(node,SEGDEF_ALIGN)==16) SEGDEF_B(node,SEGDEF_ALIGN)=3;
        *OBJ_RECORD_CURSOR++=(SEGDEF_B(node,SEGDEF_ALIGN)<<5)+(SEGDEF_L(node,SEGDEF_SIZE)==0x10000L?2:0)+8;
        *(unsigned int near *)OBJ_RECORD_CURSOR=SEGDEF_W(node,SEGDEF_SIZE);
        OBJ_RECORD_CURSOR+=2;
#ifdef IDE
        number=(int)index/2-1;
        SET_PROJECT_SEGMENT(&STRING_POOL_SEG,SEGDEF_W(node,SEGDEF_CLASS_NAME),number,SEGDEF_L(node,SEGDEF_SIZE),SEGDEF_W(node,SEGDEF_LAST_LINE));
#endif
        OBJ_PUT_INDEX(index);
        OBJ_PUT_INDEX(index+1);
        *OBJ_RECORD_CURSOR++=1;
        OBJ_WRITE_RECORD(OMF_SEGDEF);
        index+=2;
    }
    for(node=SEGMENT_LIST_HEAD;node;node=SEGDEF_W(node,SEGDEF_NEXT)) {
        if(!SEGDEF_W(node,SEGDEF_PARENT_ID)) continue;
        OBJ_RECORD_CURSOR=TOKEN_TEXT_BUFFER;
        OBJ_PUT_NAME(NAME(node,SEGDEF_NAME));
        *OBJ_RECORD_CURSOR++=0;
        OBJ_PUT_INDEX(SEGDEF_W(node,SEGDEF_PARENT_ID)&0x7FFF);
        if(SEGDEF_L(node,SEGDEF_SIZE)<=128L) *OBJ_RECORD_CURSOR++=(unsigned char)SEGDEF_L(node,SEGDEF_SIZE);
        else {
            *OBJ_RECORD_CURSOR++=COMDEF_WORD;
            *(unsigned int near *)OBJ_RECORD_CURSOR=SEGDEF_W(node,SEGDEF_SIZE);
            OBJ_RECORD_CURSOR+=2;
        }
        OBJ_WRITE_RECORD(OMF_COMDEF);
    }
    for(group=GROUP_LIST_HEAD;group;group=SEGDEF_W(group,SEGDEF_NEXT),++index) {
        OBJ_RECORD_CURSOR=TOKEN_TEXT_BUFFER;
        OBJ_PUT_INDEX(index);
        total=0L;
        for(node=SEGMENT_LIST_HEAD;node;node=SEGDEF_W(node,SEGDEF_NEXT)) if(SEGDEF_W(node,SEGDEF_GROUP)==group) {
            total+=SEGDEF_L(node,SEGDEF_SIZE);
            *OBJ_RECORD_CURSOR++=0xFF;
            OBJ_PUT_INDEX(SEGDEF_W(node,SEGDEF_INDEX));
        }
        if(total>0x10000L) {
            STRING_COPY(path,NAME(group,SEGDEF_INDEX));
            REPORT_FATAL(MSG_GROUP_OVERFLOWED,(char far *)path);
        }
        OBJ_WRITE_RECORD(OMF_GRPDEF);
    }
    OBJ_WRITE_MODULE_HOOK(saved);
    for(node=SEGMENT_LIST_HEAD;node;node=SEGDEF_W(node,SEGDEF_NEXT)) OBJ_WRITE_SEGMENT_DATA(node);
    OBJ_WRITE_LINE_NUMBERS();
    OBJ_RECORD_CURSOR=TOKEN_TEXT_BUFFER;
    *OBJ_RECORD_CURSOR++=0;
    OBJ_WRITE_RECORD(OMF_MODEND);
}
#undef NAME


/* OBJ_END_PROC: empty hook entry. */
void far pascal OBJ_END_PROC(void)
{
}


static void near pascal OBJ_WRITE_FIXUP(unsigned int record,unsigned int block,unsigned int link);
/* OBJ_WRITE_SEGMENT_DATA: writes the data of segment record node, one LEDATA per data
   block (at most 1 KB): first the block's fixups are built in the record buffer
   (OBJ_WRITE_FIXUP, which may also patch the data bytes), then the LEDATA is written
   directly from the segment's in-memory buffer (segment index, start offset, bytes),
   then the FIXUPP from the record buffer. */
static void near pascal OBJ_WRITE_SEGMENT_DATA(unsigned int node)
{
    unsigned int record=node;
#ifdef TC101
    REGISTER_TC unsigned int block;
    unsigned int link,amount,total,saved,start,relative;
#else
    unsigned int block,link,amount,saved,start,relative,total;
#endif
    total=0;
    for(block=SEGDEF_W(record,SEGDEF_FIRST_BLOCK);block;block=SEGBLK_W(block,SEGBLK_NEXT)) {
        saved=amount=SEGBLK_W(block,SEGBLK_LENGTH);
        OBJ_RECORD_CURSOR=TOKEN_TEXT_BUFFER;
        for(link=SEGBLK_W(block,SEGBLK_RELOCS);link;link=RELOC_W(link,RELOC_NEXT))
            OBJ_WRITE_FIXUP(record,block,link);
        if((int)SEGDEF_W(record,SEGDEF_INDEX)>127) {
            OBJ_BEGIN_RECORD(OMF_LEDATA,amount+5);
            OBJ_OUT_BYTE(((int)SEGDEF_W(record,SEGDEF_INDEX)>>8)|0x80);
        }
        else OBJ_BEGIN_RECORD(OMF_LEDATA,amount+4);
        OBJ_OUT_BYTE((unsigned char)SEGDEF_W(record,SEGDEF_INDEX));
        start=SEGBLK_W(block,SEGBLK_START);
        OBJ_OUT_BYTE(start&0xFF);
        OBJ_OUT_BYTE(start>>8);
        relative=start-SEGDEF_W(record,SEGDEF_BUFFER_BASE);
        while(amount>0) {
            --amount;
            OBJ_OUT_BYTE(*(unsigned char far *)MK_FP(**(unsigned int far * far *)MK_FP(SEGDEF_POOL_SEG,record+SEGDEF_BUFFER_HANDLE),relative));
            ++relative;
        }
        OBJ_END_RECORD();
        OBJ_WRITE_RECORD(OMF_FIXUPP);
        total+=saved;
    }
}


/* OBJ_PATCH_FIXUP_WORD: adds amount to the data word at offset of data block block in
   segment node (the bytes live in a heap buffer reached through SEGDEF_BUFFER_HANDLE,
   starting at segment offset SEGDEF_BUFFER_BASE). Used to put the known part of a
   fixup's value into the data. */
#ifdef TC101
static void near pascal OBJ_PATCH_FIXUP_WORD(unsigned int record,unsigned int block,unsigned int position,unsigned int amount)
{
    register unsigned int relative;
#else
static void near pascal OBJ_PATCH_FIXUP_WORD(unsigned int node,unsigned int block,unsigned int offset,unsigned int amount)
{
    unsigned int relative;
    register unsigned int record=node;
    register unsigned int position=offset;
#endif
    position+=*(unsigned int far *)MK_FP(SEG_DATA_BLOCK_POOL_SEG,block);
    relative=position-*(unsigned int far *)MK_FP(SEGDEF_POOL_SEG,record+SEGDEF_BUFFER_BASE);
    *(unsigned int far *)MK_FP(**(unsigned int far * far *)MK_FP(SEGDEF_POOL_SEG,record+SEGDEF_BUFFER_HANDLE),relative)+=amount;
}


extern unsigned char OPTION_OVERLAY_CODE,OPTION_WINDOWS_MODE;
extern unsigned int (far pascal *GET_SYMBOL_KIND_HOOK)(unsigned int);
extern int (far pascal *SYMBOL_INDEX_HOOK)(unsigned int);
extern unsigned int (far pascal *GET_SYMBOL_SEGMENT_HOOK)(unsigned int);
extern unsigned char (far pascal *SYMBOL_ELEMENT_KIND_HOOK)(unsigned int);
extern unsigned int (far pascal *TYPE_HOOK)(unsigned int);
extern unsigned int (far pascal *FLAG_HOOK)(unsigned int);
#define EMIT(v) { *OBJ_RECORD_CURSOR=(unsigned char)(v); ++OBJ_RECORD_CURSOR; }
/* OBJ_WRITE_FIXUP: adds one FIXUPP entry for relocation link of data block block in
   segment record. By RELOC_KIND: FIX_RELATIVE (a near call or jump): a target in the
   same segment is resolved here and needs no fixup; FIX_OFFSET and FIX_FAR_POINTER add
   a non-external target's offset to the data; FIX_HERE adds the location's own offset;
   FIX_BLOCK_OFFSET adds a constant (then has no symbol). The locat byte comes from
   FIXUP_CODE_TABLE[kind], with the high bits of the offset; for overlay or Windows code
   a far pointer to a far function uses D4h instead, probably so the linker can route it
   through an overlay or entry thunk. The fix data byte then picks frame and target: the
   FIXDAT_ numbers; FIX_DATA_SEGMENT has the data segment (DS) as target. */
static void near pascal OBJ_WRITE_FIXUP(unsigned int record,unsigned int block,unsigned int link)
{
    unsigned int kind;
    int code;
    unsigned int offset,other,distance;
    REGISTER_20 unsigned int segment=record;
    register unsigned int symbol;
    symbol=RELOC_W(link,RELOC_SYMBOL);
    offset=RELOC_W(link,RELOC_OFFSET);
    kind=RELOC_W(link,RELOC_KIND);
    if(kind==FIX_RELATIVE) {
        if(GET_SYMBOL_KIND_HOOK(symbol)!=SC_EXTERN) {
            distance=SYMBOL_INDEX_HOOK(symbol);
            if(GET_SYMBOL_SEGMENT_HOOK(symbol)==SEGDEF_W(segment,SEGDEF_INDEX))
                distance-=SEGBLK_W(block,SEGBLK_START)+offset+2;
            OBJ_PATCH_FIXUP_WORD(segment,block,offset,distance);
            if(GET_SYMBOL_SEGMENT_HOOK(symbol)==SEGDEF_W(segment,SEGDEF_INDEX)) return;
        }
    } else if(kind==FIX_OFFSET || kind==FIX_FAR_POINTER) {
        if(GET_SYMBOL_KIND_HOOK(symbol)!=SC_EXTERN)
            OBJ_PATCH_FIXUP_WORD(segment,block,offset,SYMBOL_INDEX_HOOK(symbol));
    } else if(kind==FIX_HERE) {
        OBJ_PATCH_FIXUP_WORD(segment,block,offset,SEGBLK_W(block,SEGBLK_START)+offset);
    } else if(kind==FIX_BLOCK_OFFSET && symbol) {
        OBJ_PATCH_FIXUP_WORD(segment,block,offset,symbol);
        symbol=0;
    }
    code=FIXUP_CODE_TABLE[kind];
#ifdef TC101
    if(OPTION_OVERLAY_CODE && kind==FIX_OFFSET && SYMBOL_ELEMENT_KIND_HOOK(symbol)==TK_FUNCTION && (FLAG_HOOK(TYPE_HOOK(symbol))&1))
#else
    if((OPTION_OVERLAY_CODE || OPTION_WINDOWS_MODE) && kind==FIX_OFFSET && SYMBOL_ELEMENT_KIND_HOOK(symbol)==TK_FUNCTION && (FLAG_HOOK(TYPE_HOOK(symbol))&1))
#endif
        code=0xD4;
    EMIT((unsigned char)code|(offset>>8));
    EMIT(offset&0xFF);
    if(kind==0) {
        OBJ_PATCH_FIXUP_WORD(segment,block,offset,CSYM_W(symbol,CSYM_NEXT));
        if(SEGDEF_W(segment,SEGDEF_GROUP)) {
            EMIT(FIXDAT_GROUP_SEGMENT);
            OBJ_PUT_INDEX(SEGDEF_W(SEGDEF_W(segment,SEGDEF_GROUP),SEGDEF_GROUP));
        } else { EMIT(FIXDAT_SEGMENT); }
        EMIT(SEGDEF_W(segment,SEGDEF_INDEX));
        return;
    } else if(kind==FIX_BLOCK_OFFSET || kind==FIX_HERE) {
        if(SEGDEF_W(segment,SEGDEF_GROUP)) {
            EMIT(FIXDAT_GROUP_SEGMENT);
            OBJ_PUT_INDEX(SEGDEF_W(SEGDEF_W(segment,SEGDEF_GROUP),SEGDEF_GROUP));
        } else { EMIT(FIXDAT_SEGMENT); }
        OBJ_PUT_INDEX(SEGDEF_W(segment,SEGDEF_INDEX));
        return;
    } else if(RELOC_W(link,RELOC_KIND)==FIX_DATA_SEGMENT) {
        other=FIND_SEGMENT(DATA_SEGMENT_ID);
        if(SEGDEF_W(other,SEGDEF_GROUP)) {
            EMIT(FIXDAT_GROUP_SEGMENT);
            OBJ_PUT_INDEX(SEGDEF_W(SEGDEF_W(other,SEGDEF_GROUP),SEGDEF_GROUP));
        } else { EMIT(FIXDAT_SEGMENT); }
        OBJ_PUT_INDEX(SEGDEF_W(other,SEGDEF_INDEX));
        return;
    } else if(RELOC_W(link,RELOC_KIND)==FIX_EMULATOR) {
        EMIT(FIXDAT_HERE_EXTERN);
        OBJ_PUT_INDEX(SYMBOL_INDEX_HOOK(symbol));
        return;
    }
    switch(GET_SYMBOL_KIND_HOOK(symbol)) {
    case SC_EXTERN:
        other=FIND_SEGMENT(GET_SYMBOL_SEGMENT_HOOK(symbol));
        if(GET_SYMBOL_SEGMENT_HOOK(symbol)==SEGMENT_NONE || !SEGDEF_W(other,SEGDEF_GROUP)) {
            EMIT(FIXDAT_EXTERN);
        } else {
            EMIT(FIXDAT_GROUP_EXTERN);
            OBJ_PUT_INDEX(SEGDEF_W(SEGDEF_W(other,SEGDEF_GROUP),SEGDEF_GROUP));
        }
        OBJ_PUT_INDEX(SYMBOL_INDEX_HOOK(symbol));
        break;
    case SC_GLOBAL: case SC_STATIC: case SC_BLOCK_STATIC:
        other=FIND_SEGMENT(GET_SYMBOL_SEGMENT_HOOK(symbol));
        if(SEGDEF_W(other,SEGDEF_GROUP)) {
            EMIT(FIXDAT_GROUP_SEGMENT);
            OBJ_PUT_INDEX(SEGDEF_W(SEGDEF_W(other,SEGDEF_GROUP),SEGDEF_GROUP));
        } else { EMIT(FIXDAT_SEGMENT); }
        OBJ_PUT_INDEX(SEGDEF_W(other,SEGDEF_INDEX));
    }
}
#undef EMIT


/* OBJ_BEGIN_RECORD: starts writing a record directly to the file: type and length (body + checksum). */
static void near pascal OBJ_BEGIN_RECORD(unsigned char type,unsigned int length)
{
    OBJ_RECORD_CHECKSUM=0;
    OBJ_OUT_BYTE(type);
    OBJ_OUT_BYTE(length&0xFF);
    OBJ_OUT_BYTE(length>>8);
}


/* OBJ_OUT_BYTE: writes one byte of a directly written record and adds it to the checksum. */
static void near pascal OBJ_OUT_BYTE(unsigned char value)
{
    OBJ_RECORD_CHECKSUM+=value;
    OUTPUT_CHAR(value);
}


/* OBJ_END_RECORD: writes the checksum byte that makes the record's bytes sum to 0. */
static void near pascal OBJ_END_RECORD(void)
{
    unsigned int checksum;
    checksum=(-OBJ_RECORD_CHECKSUM)&0xFF;
    OBJ_OUT_BYTE((unsigned char)checksum);
}


#ifdef TC101
/* OBJ_WRITE_SHORT_RECORD: writes a complete record that was built at record: its type, the length of
   its data as a byte, the data; fills in the checksum. Only 1.01 has it, and does not call it. */
static void near pascal OBJ_WRITE_SHORT_RECORD(unsigned char far *record)
{
    unsigned char far *p;
    int checksum;
    register int count;
    checksum=0;
    for(p=record,count=record[1]+2;count>0;--count,++p)
        checksum+=*p;
    *p=-(unsigned char)checksum;
    count=record[1]+3;
    for(p=record;record+count>p;++p)
        OUTPUT_CHAR(*p);
}


#endif
/* OBJ_RECORD_BUFFER: returns the record buffer. */
char near * far pascal OBJ_RECORD_BUFFER(void)
{
    return TOKEN_TEXT_BUFFER;
}

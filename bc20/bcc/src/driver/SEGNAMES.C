/* target: ovr110_C52UNIT */
/* opts: -mm -G- -O -Z -p -Y -B -TjNOSMART -Tm2 */
/* Role: options and initialisation: per-module setup of segment, group and class names from
   memory model and -z options, predefined macros, far data segments, #pragma startup/exit
   records. Entry points: REGISTER_NAME, DEBUG_REGISTER_CODE, INIT_SEGMENT_NAMES,
   BCC_INTERN_STRING, DEFINE_FAR_SEGMENT, PTR_SCALE_TYPE, EMIT_STARTUP_EXIT_RECORD,
   ADD_STARTUP_ENTRY (+1 more). Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: names and set-up that depend on the memory model and the -z options, done
   once per module when the back end starts (INIT_SEGMENT_NAMES, called from
   CPP_BEGIN_OUTPUT in INITPOOL.C), plus a few small services used later.
   INIT_SEGMENT_NAMES fills the code, data and BSS segment, group and class names
   (CODE_SEGMENT_NAME ... BSS_CLASS_NAME, all offsets of strings in STRING_POOL_SEG):
   _TEXT/CODE, _DATA/DGROUP/DATA, _BSS/DGROUP/BSS by default; medium, large and huge
   models use "<module>_TEXT", and huge also "<module>_DATA" in class FAR_DATA with no
   group and no separate BSS. A -z option whose text is not "*" overrides a name. The
   function also defines the predefined macros (__SMALL__ and the like, __MSDOS__,
   __TURBOC__ 0x0297, __BORLANDC__ 0x0200, __TCPLUSPLUS__ for C++, __OVERLAY__,
   __CDECL__ ...) and the output file name ASM_OUTPUT_PATH.
   DEFINE_FAR_SEGMENT makes a new far data segment ("<module><n>_FAR", n counting from
   5) for far variables. EMIT_STARTUP_EXIT_RECORD writes one #pragma startup/exit entry
   into the _INIT_ or _EXIT_ segment. REGISTER_NAME and DEBUG_REGISTER_CODE read PSEUDO_REGISTER_TABLE,
   the table of pseudo-register variables (_AX, _DX, ... with
   register number, type kind and a debugger register code). The *_HOOK pointers called
   here are back-end entry points reached through the hook table. */
#include "SEGNAMES.H"
#include "SYMCLASS.H"
#include "MSG.H"
#include "IDE.H"
#include "FIELDS.H"

/* REGISTER_NAME: returns the lower-case assembler name ("ax", "dl" ...) of register
   number number for an operand of type kind type (the pseudo-register entry that has
   both), built in TOKEN_TEXT from the entry's name without its leading '_'. Returns 0
   when there is no such entry. Used by ASMTEXT.C to print registers. */
char far * far pascal REGISTER_NAME(char number,char type)
{
    struct PseudoRegister far *entry=PSEUDO_REGISTER_TABLE;
    while(entry->name) {
        if(entry->number==number && entry->type==type) {
            TOKEN_TEXT[2]=0;
            TOKEN_TEXT[0]=TOLOWER(entry->name[1]);
            TOKEN_TEXT[1]=TOLOWER(entry->name[2]);
            return TOKEN_TEXT;
        }
        ++entry;
    }
    return 0;
}

/* DEBUG_REGISTER_CODE: returns the debugger register code of the first pseudo-register entry
   for register number number, or 0 (nothing to do with tokens or flags). Used for
   register variables in Turbo Debugger records (DEBUGREC.C, OBJSYMS.C). */
int far pascal DEBUG_REGISTER_CODE(signed char number)
{
    struct PseudoRegister far *entry=PSEUDO_REGISTER_TABLE;
    while(entry->name) {
        if(entry->number==number) return (signed char)entry->debug_code[0];
        ++entry;
    }
    return 0;
}

#ifdef IDE_GATHERED     /* only in the IDE */
extern unsigned int NAME_POOL_SEG;
extern int far pascal STRING_COMPARE(char far *,char far *);
#define NAME_RECORD_W(name,field) (*(unsigned int far *)MK_FP(NAME_POOL_SEG,(name)+(field)))
#define NAME_RECORD_TEXT(name) ((char far *)MK_FP(*(unsigned int near *)NAME_RECORD_W(name,NAME_TEXT_BANK),NAME_RECORD_W(name,NAME_TEXT_OFFSET)))
/* FIND_PSEUDO_REGISTER: the register that a name of the debugged expression stands for (_AX, _DL ...).
   name is an offset in NAME_POOL_SEG. Returns the debugger's register code and stores the type of the register,
   or returns -1. */
int far pascal FIND_PSEUDO_REGISTER(unsigned int name,int far *type)
{
    struct PseudoRegister near *entry;
    char far *text=NAME_RECORD_TEXT(name);

    for(entry=PSEUDO_REGISTER_TABLE;entry<PSEUDO_REGISTER_TABLE+22;entry++)
        if(entry->name && STRING_COMPARE(entry->name,text)==0) {
            *type=MODE_HOOK(entry->type);
            return (signed char)entry->debug_code[1];
        }
    return -1;
}

/* SET_MODEL_POINTER_SIZES: the default pointer sizes of the memory model, which BCC.EXE sets in INIT_SEGMENT_NAMES. */
void far SET_MODEL_POINTER_SIZES(void)
{
    MODEL_FAR_DATA=MODEL_INFO[OPTION_MEMORY_MODEL].far_data;
    MODEL_FAR_CODE=MODEL_INFO[OPTION_MEMORY_MODEL].far_code;
}
#endif

/* INIT_SEGMENT_NAMES: filename: the module's source name; its base name becomes
   MODULE_BASE_NAME. Also resets the far-segment counter and the startup/exit segment
   names. See the overview. */
void far pascal INIT_SEGMENT_NAMES(char far *filename)
{
    char far *calling_macro;
    unsigned int saved_line;
    FNSPLIT(filename,0,0,MODULE_BASE_NAME,0);
    FAR_SEGMENT_SERIAL=5;
    INIT_SEGMENT_NAME=EXIT_SEGMENT_NAME=0;
    CODE_SEGMENT_NAME=BCC_INTERN_STRING(STR__TEXT);
    CODE_CLASS_NAME=BCC_INTERN_STRING(STR_CODE);
    CODE_GROUP_NAME=0;
    DATA_SEGMENT_NAME=BCC_INTERN_STRING(STR__);
    DATA_GROUP_NAME=BCC_INTERN_STRING(STR_DGROUP);
    DATA_CLASS_NAME=BCC_INTERN_STRING(STR_DATA);
    BSS_GROUP_NAME=BCC_INTERN_STRING(STR_DGROUP);
    BSS_SEGMENT_NAME=BCC_INTERN_STRING(STR_X5F_2);
    BSS_CLASS_NAME=BCC_INTERN_STRING(STR_BSS);
    BSS_SEGMENT_SEPARATE=1;
    /* OPTION_MEMORY_MODEL: 0 tiny, 1 small, 2 medium, 3 compact, 4 large, 5 huge. */
    switch(OPTION_MEMORY_MODEL) {
    case MM_HUGE:
        DATA_SEGMENT_NAME=POOL_ALLOC(&STRING_POOL_SEG.segment,STRING_LENGTH(MODULE_BASE_NAME)+6);
        STRING_COPY((char far *)MK_FP(STRING_POOL_SEG.segment,DATA_SEGMENT_NAME),MODULE_BASE_NAME);
        STRING_APPEND((char far *)MK_FP(STRING_POOL_SEG.segment,DATA_SEGMENT_NAME),STR__);
        BSS_SEGMENT_SEPARATE=0;
        BSS_GROUP_NAME=0;
        BSS_CLASS_NAME=BCC_INTERN_STRING(STR_EMPTY_3);
        DATA_GROUP_NAME=0;
#ifndef TC101
        DATA_CLASS_NAME=BCC_INTERN_STRING(STR_FAR_DATA);
#endif
        /* Falls through: the huge model names its code segment as medium and large do. */
    case MM_MEDIUM: case MM_LARGE:
        CODE_SEGMENT_NAME=POOL_ALLOC(&STRING_POOL_SEG.segment,STRING_LENGTH(MODULE_BASE_NAME)+6);
        STRING_COPY((char far *)MK_FP(STRING_POOL_SEG.segment,CODE_SEGMENT_NAME),MODULE_BASE_NAME);
        STRING_APPEND((char far *)MK_FP(STRING_POOL_SEG.segment,CODE_SEGMENT_NAME),STR_TEXT_2);
        break;
    case MM_TINY: case MM_SMALL: case MM_COMPACT:
        if(OPTION_OVERLAY_CODE!=0) {
            saved_line=LOGICAL_LINE;
            LOGICAL_LINE=0;
            REPORT_ERROR(MSG_OVERLAYS_ONLY);
            LOGICAL_LINE=saved_line;
        }
    }
#ifndef TC101
    if(OPTION_WINDOWS_MODE!=0 && (OPTION_MEMORY_MODEL==MM_TINY || OPTION_MEMORY_MODEL==MM_HUGE)) REPORT_ERROR(MSG_CANNOT_USE_TINY_HUGE);
#endif
    /* Model macro, and the model's default pointer sizes: MODEL_FAR_DATA set means data
       pointers are far by default, MODEL_FAR_CODE that functions are far. */
    MACRO_DEFINE(MODEL_INFO[OPTION_MEMORY_MODEL].name,STR_1,-1,0);
#ifdef IDE  /* the IDE has a function for the pointer sizes, and no OS/2 options */
    SET_MODEL_POINTER_SIZES();
    MACRO_DEFINE(STR___MSDOS__,STR_1,-1,0);
#else
    MODEL_FAR_DATA=MODEL_INFO[OPTION_MEMORY_MODEL].far_data;
    MODEL_FAR_CODE=MODEL_INFO[OPTION_MEMORY_MODEL].far_code;
    if(OS2_OPTION!=0) {
        if(MULTITHREAD_OPTION!=0) MACRO_DEFINE(STR___MULTI_THREAD__,STR_XFB,-1,0);
        else MACRO_DEFINE(STR___SINGLE_THREAD__,STR_XFB,-1,0);
        if(DLL_OPTION!=0) MACRO_DEFINE(STR___DLL__,STR_XFB,-1,0);
        MACRO_DEFINE(STR___OS2__,STR_1,-1,0);
    } else MACRO_DEFINE(STR___MSDOS__,STR_1,-1,0);
#endif
#ifdef TC101
    MACRO_DEFINE(STR___TURBOC__,STR_0X0296,-1,0);
    if(OPTION_FLAGS!=0) MACRO_DEFINE(STR___TCPLUSPLUS__,STR_0X0100,-1,0);
#else
    if(OPTION_WINDOWS_MODE!=0) {
        MACRO_DEFINE(STR__WINDOWS,STR_XFB,-1,0);
        if(OPTION_WINDOWS_MODE==WIN_DLL || OPTION_WINDOWS_MODE==WIN_DLL_EXPLICIT) MACRO_DEFINE(STR___DLL__,STR_1,-1,0);
    }
    MACRO_DEFINE(STR___TURBOC__,STR_0X0297,-1,0);
    MACRO_DEFINE(STR___BORLANDC__,STR_0X0200,-1,0);
    if(OPTION_FLAGS!=0) {
        MACRO_DEFINE(STR___TCPLUSPLUS__,STR_0X0200,-1,0);
        MACRO_DEFINE(STR___BCPLUSPLUS__,STR_0X0200,-1,0);
    }
#endif
    if(OPTION_OVERLAY_CODE!=0) MACRO_DEFINE(STR___OVERLAY__,STR_1,-1,0);
    if(OPTION_CALLING_CONVENTION==1) calling_macro=STR___PASCAL__;
    else if(OPTION_CALLING_CONVENTION==2) calling_macro=STR___FASTCALL__;
    else calling_macro=STR___CDECL__;
    MACRO_DEFINE(calling_macro,STR_1,-1,0);
    /* Segment-name options (-z...): the text "*" means not given; an empty group
       name means no group. */
    if(*CODE_NAME_OPTION!='*') CODE_SEGMENT_NAME=BCC_INTERN_STRING(CODE_NAME_OPTION);
    if(*CODE_GROUP_OPTION!='*') {
        if(*CODE_GROUP_OPTION==0) CODE_GROUP_NAME=0;
        else CODE_GROUP_NAME=BCC_INTERN_STRING(CODE_GROUP_OPTION);
    }
    if(*CODE_CLASS_OPTION!='*') CODE_CLASS_NAME=BCC_INTERN_STRING(CODE_CLASS_OPTION);
    if(*BSS_NAME_OPTION!='*') BSS_SEGMENT_NAME=BCC_INTERN_STRING(BSS_NAME_OPTION);
    if(*BSS_GROUP_OPTION!='*') {
        if(*BSS_GROUP_OPTION==0) BSS_GROUP_NAME=0;
        else BSS_GROUP_NAME=BCC_INTERN_STRING(BSS_GROUP_OPTION);
    }
    if(*BSS_CLASS_OPTION!='*') BSS_CLASS_NAME=BCC_INTERN_STRING(BSS_CLASS_OPTION);
    if(*DATA_NAME_OPTION!='*') DATA_SEGMENT_NAME=BCC_INTERN_STRING(DATA_NAME_OPTION);
    if(*DATA_GROUP_OPTION!='*') {
        if(*DATA_GROUP_OPTION==0) DATA_GROUP_NAME=0;
        else DATA_GROUP_NAME=BCC_INTERN_STRING(DATA_GROUP_OPTION);
    }
    if(*DATA_CLASS_OPTION!='*') DATA_CLASS_NAME=BCC_INTERN_STRING(DATA_CLASS_OPTION);
    /* A BSS class name means BSS data gets its own segment; DATA_BSS_GROUPS_DIFFER
       notes that data and BSS are not in one group. */
    if(*(char far *)MK_FP(STRING_POOL_SEG.segment,BSS_CLASS_NAME)!=0) {
        BSS_SEGMENT_SEPARATE=1;
        DATA_BSS_GROUPS_DIFFER=DATA_GROUP_NAME==0 || BSS_GROUP_NAME==0 ||
            STRING_COMPARE_NOCASE((char far *)MK_FP(STRING_POOL_SEG.segment,DATA_GROUP_NAME),
                           (char far *)MK_FP(STRING_POOL_SEG.segment,BSS_GROUP_NAME))!=0;
    } else DATA_BSS_GROUPS_DIFFER=0;
    /* Output name (without extension): -o's name, unless BCC writes a temporary .asm
       for -B; else output directory + module name. */
#if defined(IDE) && !defined(TC101)     /* there is no -B */
    if(OPTION_OBJECT_NAME!=0)
#else
    if(OPTION_OBJECT_NAME!=0 && (COMPILER_MODE==0 || OPTION_COMPILE_VIA_ASM==0))
#endif
        ASM_OUTPUT_PATH=BCC_INTERN_STRING(OPTION_OBJECT_NAME);
    else {
        ASM_OUTPUT_PATH=POOL_ALLOC(&STRING_POOL_SEG.segment,STRING_LENGTH(OPTION_OUTPUT_DIR)+STRING_LENGTH(MODULE_BASE_NAME)+6);
        STRING_COPY((char far *)MK_FP(STRING_POOL_SEG.segment,ASM_OUTPUT_PATH),OPTION_OUTPUT_DIR);
        ADD_TRAILING_BACKSLASH((char far *)MK_FP(STRING_POOL_SEG.segment,ASM_OUTPUT_PATH));
        STRING_APPEND((char far *)MK_FP(STRING_POOL_SEG.segment,ASM_OUTPUT_PATH),MODULE_BASE_NAME);
    }
    RTL_STRUPR((char far *)MK_FP(STRING_POOL_SEG.segment,CODE_SEGMENT_NAME));
    RTL_STRUPR((char far *)MK_FP(STRING_POOL_SEG.segment,CODE_CLASS_NAME));
    RTL_STRUPR((char far *)MK_FP(STRING_POOL_SEG.segment,CODE_GROUP_NAME));
    RTL_STRUPR((char far *)MK_FP(STRING_POOL_SEG.segment,DATA_SEGMENT_NAME));
    RTL_STRUPR((char far *)MK_FP(STRING_POOL_SEG.segment,DATA_CLASS_NAME));
    RTL_STRUPR((char far *)MK_FP(STRING_POOL_SEG.segment,DATA_GROUP_NAME));
    RTL_STRUPR((char far *)MK_FP(STRING_POOL_SEG.segment,BSS_SEGMENT_NAME));
    RTL_STRUPR((char far *)MK_FP(STRING_POOL_SEG.segment,BSS_CLASS_NAME));
    RTL_STRUPR((char far *)MK_FP(STRING_POOL_SEG.segment,BSS_GROUP_NAME));
}

/* BCC_INTERN_STRING: copies text into the string pool and returns its offset there. */
unsigned int far pascal BCC_INTERN_STRING(char far *text)
{
    register unsigned int offset;
    offset=POOL_ALLOC(&STRING_POOL_SEG.segment,STRING_LENGTH(text)+1);
    STRING_COPY((char far *)MK_FP(STRING_POOL_SEG.segment,offset),text);
    return offset;
}

/* DEFINE_FAR_SEGMENT: defines a new paragraph-aligned far data segment (DEFINE_SEGMENT
   alignment 16) and returns its id. Name:
   -zF... text if given, else "<module><n>_FAR" with n = FAR_SEGMENT_SERIAL counting up;
   class FAR_DATA unless overridden; group only if one was given. */
unsigned int far pascal DEFINE_FAR_SEGMENT(void)
{
#ifdef TC101
    unsigned int segment_class;
    char number[8];
    register unsigned int segment;
    register unsigned int group;
#else
    unsigned int group;
    char number[8];
    register unsigned int segment;
    register unsigned int segment_class;
#endif
    segment_class=BCC_INTERN_STRING(STR_FAR_DATA);
    if(*FAR_CLASS_OPTION!='*') {
        segment_class=BCC_INTERN_STRING(FAR_CLASS_OPTION);
        RTL_STRUPR((char far *)MK_FP(STRING_POOL_SEG.segment,segment_class));
    }
    if(*FAR_NAME_OPTION=='*') {
        RTL_ITOA10(FAR_SEGMENT_SERIAL,number);
        ++FAR_SEGMENT_SERIAL;
        segment=POOL_ALLOC(&STRING_POOL_SEG.segment,STRING_LENGTH(MODULE_BASE_NAME)+STRING_LENGTH(number)+5);
        STRING_COPY((char far *)MK_FP(STRING_POOL_SEG.segment,segment),MODULE_BASE_NAME);
        STRING_APPEND((char far *)MK_FP(STRING_POOL_SEG.segment,segment),number);
        STRING_APPEND((char far *)MK_FP(STRING_POOL_SEG.segment,segment),STR__FAR);
    } else segment=BCC_INTERN_STRING(FAR_NAME_OPTION);
    RTL_STRUPR((char far *)MK_FP(STRING_POOL_SEG.segment,segment));
    if(*FAR_GROUP_OPTION=='*') group=0;
    else {
        group=BCC_INTERN_STRING(FAR_GROUP_OPTION);
        RTL_STRUPR((char far *)MK_FP(STRING_POOL_SEG.segment,group));
    }
    return ((unsigned int (far pascal *)(unsigned int,unsigned int,unsigned int,unsigned int))DEFINE_SEGMENT)(16,segment,group,segment_class);
}

/* PTR_SCALE_TYPE: returns the integer type used for a size or scale constant built for
   expression node: long when the node's value kind (EXPR_KIND) is TK_HUGE_PTR, int
   otherwise (MODE_HOOK maps a type kind to its basic type). Used by EXPRPARS.C for
   sizeof. */
#ifdef TC101
unsigned int far pascal PTR_SCALE_TYPE(unsigned int node)
#else
unsigned int far pascal PTR_SCALE_TYPE(register unsigned int node)
#endif
{
    return MODE_HOOK(*(unsigned int far *)MK_FP(EXPR_POOL_SEG.segment,node+2)==TK_HUGE_PTR ? TK_LONG : TK_INT);
}

/* EMIT_STARTUP_EXIT_RECORD: writes one #pragma startup/exit table entry: switches the
   data stream to the word-aligned segment segment_name with class class_name
   (_INIT_/INITDATA or _EXIT_/EXITDATA), writes a byte 1 if the function node is far
   else 0, the priority byte, then the function's address (tiny model: a near offset
   padded with two zero bytes; else a far pointer), and switches the stream back. */
#ifdef TC101
void far pascal EMIT_STARTUP_EXIT_RECORD(unsigned int node,unsigned char priority,unsigned int segment_name,unsigned int class_name)
#else
void far pascal EMIT_STARTUP_EXIT_RECORD(register unsigned int node,unsigned char priority,unsigned int segment_name,unsigned int class_name)
#endif
{
#ifdef TC101
    register unsigned int stream;
#else
    unsigned int stream;
#endif
    stream=STREAM_HOOK(((unsigned int (far pascal *)(unsigned int,unsigned int,unsigned int,unsigned int))DEFINE_SEGMENT)(2,segment_name,0,class_name));
    if(FLAG_HOOK(TYPE_HOOK(node))&1)
        BYTE_HOOK(1);
    else
        BYTE_HOOK(0);
    BYTE_HOOK(priority);
    if(OPTION_MEMORY_MODEL==MM_TINY) {
        WORD_HOOK(node,0);
        BYTE_HOOK(0);
        BYTE_HOOK(0);
    } else ALT_HOOK(node,0);
    STREAM_HOOK(stream);
}

/* ADD_STARTUP_ENTRY: #pragma startup: function and its priority. Interns the segment
   and class names _INIT_ and INITDATA on first use. */
void far pascal ADD_STARTUP_ENTRY(unsigned int function,unsigned int priority)
{
    if(INIT_SEGMENT_NAME==0) {
        INIT_SEGMENT_NAME=BCC_INTERN_STRING(INIT_SEGMENT_TEXT);
        INIT_CLASS_NAME=BCC_INTERN_STRING(INIT_CLASS_TEXT);
    }
    ((void (far pascal *)(unsigned int,unsigned int,unsigned int,unsigned int))EMIT_STARTUP_EXIT_RECORD)(function,priority,INIT_SEGMENT_NAME,INIT_CLASS_NAME);
}

/* ADD_EXIT_ENTRY: #pragma exit: as ADD_STARTUP_ENTRY with _EXIT_ and EXITDATA. */
void far pascal ADD_EXIT_ENTRY(unsigned int function,unsigned int priority)
{
    if(EXIT_SEGMENT_NAME==0) {
        EXIT_SEGMENT_NAME=BCC_INTERN_STRING(EXIT_SEGMENT_TEXT);
        EXIT_CLASS_NAME=BCC_INTERN_STRING(EXIT_CLASS_TEXT);
    }
    ((void (far pascal *)(unsigned int,unsigned int,unsigned int,unsigned int))EMIT_STARTUP_EXIT_RECORD)(function,priority,EXIT_SEGMENT_NAME,EXIT_CLASS_NAME);
}

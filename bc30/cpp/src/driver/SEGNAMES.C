/* segment: 16 at 0000 */
/* in BCC: 48 at 14DE */
/* in the IDE: 176 at 0693 */
/* opts: -d */
/* SEGNAMES.C: what is set up for a file: the predefined macros, the sizes of pointers, and the name and the creation of the output
   file. In the compiler the names of the registers and of the segments are here, too. */
#include "TREES.H"
#include "CPP.H"
#include "DIAG.H"
#include "KIND.H"
#include "MEMORY.H"
#include "OPTIONS.H"
#include "RTL.H"
#ifdef BCC
#define SEGNAMES_C
#include "TOKEN.H"
#include "COMPILER.H"
#endif

extern char far *OUTPUT_NAME;
char far *CODE_SEGMENT_NAME, far *CODE_CLASS_NAME, far *CODE_GROUP_NAME;
char far *DATA_SEGMENT_NAME, far *DATA_GROUP_NAME, far *DATA_CLASS_NAME;
char far *BSS_GROUP_NAME, far *BSS_SEGMENT_NAME, far *BSS_CLASS_NAME;
int BSS_IS_SEPARATE;                    /* the variables without a value have a segment of their own */
int DATA_IS_FAR;                        /* data and BSS are not in one group: see SIMPLIFY.C */
#ifdef BCC
SYMBOL BP_SYMBOL, SP_SYMBOL;        /* the names _BP and _SP; only written */
int FAR_SEGMENT;                        /* the far data segment that is being filled */
static char unused_6[6];
static char far *INIT_SEGMENT_NAME;     /* for #pragma startup */
static char far *INIT_CLASS_NAME;
static char far *EXIT_SEGMENT_NAME;     /* for #pragma exit */
static char far *EXIT_CLASS_NAME;
static char MODULE_NAME[10];
static int FAR_SEGMENT_NUMBER;
static char REGISTER_TEXT[3];
#else
char MODULE_NAME[24];                   /* only the first 9 are needed */
#endif

void far pascal ADD_TRAILING_BACKSLASH(char far *path);
void far pascal RTL_STRUPR(char far *text);
void far pascal DEFINE_MACRO(char far *name, char far *value);
int far pascal CREATE_OUTPUT(char far *name);
char far *far pascal COPY_TEXT(char far *text);
#ifdef IDE
void far SET_MODEL_POINTER_SIZES(void);     /* MODEL_FAR_DATA and MODEL_FAR_CODE, from the memory model */
void far pascal RTL_ITOA(int number, char far *text, int base);
#endif

#ifdef BCC
/* whether the value becomes data: a number, or the address of a name, which the linker knows */
int far pascal IS_LINK_TIME_CONSTANT(EXPR value)
{
    while (value->op == EOP_CAST)
        value = value->left.expr;
    switch (value->op) {
    case EOP_ADDR:
        if (value->left.expr->op != EOP_SYMBOL)
            return 0;
    case EOP_CONST:
    case EOP_REAL_CONST:
        return 1;
    default:
        return 0;
    }
}
#endif

#ifdef IDE
struct Model MODELS[] = {               /* struct Model is in OPTIONS.H */
#else
static struct Model MODELS[] = {
#endif
    { "__TINY__", 0, 0 }, { "__SMALL__", 0, 0 }, { "__MEDIUM__", 0, 1 },
    { "__COMPACT__", 1, 0 }, { "__LARGE__", 1, 1 }, { "__HUGE__", 1, 1 }
};

#ifdef BCC
/* the registers that a program can name */
struct PseudoRegister PSEUDO_REGISTERS[] = {
    { "_AX", 0, TK_UINT, 0x00, 0x00 },
    { "_DX", 2, TK_UINT, 0x02, 0x06 },
    { "_BX", 4, TK_UINT, 0x03, 0x02 },
    { "_CX", 6, TK_UINT, 0x01, 0x04 },
    { "_SI", 8, TK_UINT, 0x06, 0x0A },
    { "_DI", 9, TK_UINT, 0x07, 0x0C },
    { "_BP", 10, TK_UINT, 0x05, 0x08 },
    { "_SP", 11, TK_UINT, 0x04, 0x18 },
    { "_ES", 12, TK_UINT, 0x10, 0x10 },
    { "_DS", 13, TK_UINT, 0x13, 0x0E },
    { "_CS", 14, TK_UINT, 0x11, 0x14 },
    { "_SS", 15, TK_UINT, 0x12, 0x1A },
    { "_AL", 0, TK_UCHAR, 0x08, 0x00 },
    { "_BL", 4, TK_UCHAR, 0x0B, 0x02 },
    { "_CL", 6, TK_UCHAR, 0x09, 0x04 },
    { "_DL", 2, TK_UCHAR, 0x0A, 0x06 },
    { "_AH", 1, TK_UCHAR, 0x0C, 0x01 },
    { "_BH", 5, TK_UCHAR, 0x0F, 0x03 },
    { "_CH", 7, TK_UCHAR, 0x0D, 0x05 },
    { "_DH", 3, TK_UCHAR, 0x0E, 0x07 },
    { "_FLAGS", -1, TK_UINT, 0x00, 0x16 },
    { 0 }
};

/* the name of a register as the assembler writes it */
char far *far pascal REGISTER_NAME(char number, char type)
{
    struct PseudoRegister far *entry;

    for (entry = PSEUDO_REGISTERS; entry->name; entry++)
        if (entry->number == number && entry->type == type) {
            REGISTER_TEXT[2] = 0;
            REGISTER_TEXT[0] = TOLOWER((byte) entry->name[1]);
            REGISTER_TEXT[1] = TOLOWER((byte) entry->name[2]);
            return REGISTER_TEXT;
        }
    return 0;
}

/* what the debugger calls a register */
int far pascal DEBUG_REGISTER_CODE(char number)
{
    struct PseudoRegister far *entry;

    for (entry = PSEUDO_REGISTERS; entry->name; entry++)
        if (entry->number == number)
            return entry->debug_codes[0];
    return 0;
}
#endif

/* the value of a macro ends with the mark for the end of a token, CHAR_SEPARATOR */
#define EMPTY           "\xFB"
#define ONE             "1\xFB"

void far pascal DEFINE_STANDARD_MACROS(char far *file)
{
    char far *convention;
#ifdef BCC
    int line;
#endif

    FNSPLIT(file, 0, 0, MODULE_NAME, 0);
#ifdef BCC
    FAR_SEGMENT_NUMBER = 5;
    FAR_SEGMENT = 0;
    INIT_SEGMENT_NAME = EXIT_SEGMENT_NAME = 0;
    CODE_SEGMENT_NAME = COPY_TEXT("_TEXT");
    CODE_CLASS_NAME = COPY_TEXT("CODE");
    CODE_GROUP_NAME = 0;
    DATA_SEGMENT_NAME = COPY_TEXT("_data");
    DATA_GROUP_NAME = COPY_TEXT("dgroup");
    DATA_CLASS_NAME = COPY_TEXT("data");
    BSS_GROUP_NAME = COPY_TEXT("dgroup");
    BSS_SEGMENT_NAME = COPY_TEXT("_bss");
    BSS_CLASS_NAME = COPY_TEXT("bss");
    BSS_IS_SEPARATE = 1;
    switch (MEMORY_MODEL) {
    case MODEL_HUGE:
        DATA_SEGMENT_NAME = HEAP_ALLOC(STRING_LENGTH(MODULE_NAME) + 6);
        STRING_COPY(DATA_SEGMENT_NAME, MODULE_NAME);
        STRING_APPEND(DATA_SEGMENT_NAME, "_data");
        DATA_CLASS_NAME = COPY_TEXT("far_data");
        BSS_IS_SEPARATE = 0;
        BSS_GROUP_NAME = 0;
        BSS_CLASS_NAME = COPY_TEXT("");
        DATA_GROUP_NAME = 0;
        /* the code segment is named as in the medium and the large model */
    case MODEL_MEDIUM:
    case MODEL_LARGE:
        CODE_SEGMENT_NAME = HEAP_ALLOC(STRING_LENGTH(MODULE_NAME) + 6);
        STRING_COPY(CODE_SEGMENT_NAME, MODULE_NAME);
        STRING_APPEND(CODE_SEGMENT_NAME, "_text");
        break;
    case MODEL_TINY:
    case MODEL_SMALL:
    case MODEL_COMPACT:
        if (OPTION_OVERLAY_CODE) {
            line = MESSAGE_LINE;
            MESSAGE_LINE = 0;
            REPORT_ERROR(MSG_OVERLAYS_NEED_FAR_CODE);
            MESSAGE_LINE = line;
        }
    }
    if (WINDOWS_MODE && (MEMORY_MODEL == MODEL_TINY || MEMORY_MODEL == MODEL_HUGE))
        REPORT_ERROR(MSG_MODEL_NOT_FOR_WINDOWS);
#endif
    DEFINE_MACRO(MODELS[MEMORY_MODEL].name, ONE);
#ifdef IDE                              /* it has no options for OS/2 */
    SET_MODEL_POINTER_SIZES();
    DEFINE_MACRO("__MSDOS__", ONE);
#else
    MODEL_FAR_DATA = MODELS[MEMORY_MODEL].far_data;
    MODEL_FAR_CODE = MODELS[MEMORY_MODEL].far_code;
    if (OS2_OPTION) {
        if (MULTITHREAD_OPTION)
            DEFINE_MACRO("__MULTI_THREAD__", EMPTY);
        else
            DEFINE_MACRO("__SINGLE_THREAD__", EMPTY);
        if (DLL_OPTION)
            DEFINE_MACRO("__DLL__", EMPTY);
        DEFINE_MACRO("__OS2__", ONE);
    } else
        DEFINE_MACRO("__MSDOS__", ONE);
#endif
    if (WINDOWS_MODE) {
        DEFINE_MACRO("_Windows", EMPTY);
        if (WINDOWS_MODE == WIN_DLL || WINDOWS_MODE == WIN_DLL_EXPLICIT) {
            DEFINE_MACRO("__DLL__", ONE);
            if (SMART_DLL_OPTION)
                DEFINE_MACRO("__DLLSMALL__", ONE);
        }
    }
    DEFINE_MACRO("__TURBOC__", "0x0400\xFB");
    DEFINE_MACRO("__BORLANDC__", "0x0400\xFB");
    DEFINE_MACRO("__BCOPT__", ONE);
    if (CPP_OPTION & 1) {
        DEFINE_MACRO("__TCPLUSPLUS__", "0x0300\xFB");
        DEFINE_MACRO("__BCPLUSPLUS__", "0x0300\xFB");
        DEFINE_MACRO("__TEMPLATES__", EMPTY);
    }
    if (OPTION_OVERLAY_CODE)
        DEFINE_MACRO("__OVERLAY__", ONE);
    if (CALLING_CONVENTION == CALL_PASCAL)
        convention = "__PASCAL__";
    else if (CALLING_CONVENTION == CALL_FASTCALL)
        convention = "__FASTCALL__";
    else
        convention = "__CDECL__";
    DEFINE_MACRO(convention, ONE);
#ifdef BCC
    /* the options -z: "*" stands for the name that was made above, and an empty group for none */
    if (*CODE_SEGMENT_OPTION != '*')
        CODE_SEGMENT_NAME = COPY_TEXT(CODE_SEGMENT_OPTION);
    if (*CODE_GROUP_OPTION != '*') {
        if (*CODE_GROUP_OPTION == 0)
            CODE_GROUP_NAME = 0;
        else
            CODE_GROUP_NAME = COPY_TEXT(CODE_GROUP_OPTION);
    }
    if (*CODE_CLASS_OPTION != '*')
        CODE_CLASS_NAME = COPY_TEXT(CODE_CLASS_OPTION);
    if (*BSS_SEGMENT_OPTION != '*')
        BSS_SEGMENT_NAME = COPY_TEXT(BSS_SEGMENT_OPTION);
    if (*BSS_GROUP_OPTION != '*') {
        if (*BSS_GROUP_OPTION == 0)
            BSS_GROUP_NAME = 0;
        else
            BSS_GROUP_NAME = COPY_TEXT(BSS_GROUP_OPTION);
    }
    if (*BSS_CLASS_OPTION != '*')
        BSS_CLASS_NAME = COPY_TEXT(BSS_CLASS_OPTION);
    if (*DATA_SEGMENT_OPTION != '*')
        DATA_SEGMENT_NAME = COPY_TEXT(DATA_SEGMENT_OPTION);
    if (*DATA_GROUP_OPTION != '*') {
        if (*DATA_GROUP_OPTION == 0)
            DATA_GROUP_NAME = 0;
        else
            DATA_GROUP_NAME = COPY_TEXT(DATA_GROUP_OPTION);
    }
    if (*DATA_CLASS_OPTION != '*')
        DATA_CLASS_NAME = COPY_TEXT(DATA_CLASS_OPTION);
    DATA_IS_FAR = 0;
    if (*BSS_CLASS_NAME) {
        BSS_IS_SEPARATE = 1;
        if (DATA_GROUP_NAME == 0 || BSS_GROUP_NAME == 0 || STRING_COMPARE_NOCASE(DATA_GROUP_NAME, BSS_GROUP_NAME) != 0)
            DATA_IS_FAR = 1;
    }
#endif
    /* in the compiler -o is the name of the .OBJ file, so that it does not fit when -B writes another file first */
    if (OPTION_OUTPUT_NAME && (ASSEMBLY_OUTPUT == 0 || COMPILE_VIA_ASSEMBLY == 0))
        OUTPUT_NAME = COPY_TEXT(OPTION_OUTPUT_NAME);
    else {
        OUTPUT_NAME = HEAP_ALLOC(STRING_LENGTH(OPTION_OUTPUT_DIR) + STRING_LENGTH(MODULE_NAME) + 6);
        STRING_COPY(OUTPUT_NAME, OPTION_OUTPUT_DIR);
        ADD_TRAILING_BACKSLASH(OUTPUT_NAME);
        STRING_APPEND(OUTPUT_NAME, MODULE_NAME);
#ifndef BCC
        STRING_APPEND(OUTPUT_NAME, ".i");
#endif
    }
    /* CPP.EXE never sets these */
    RTL_STRUPR(CODE_SEGMENT_NAME);
    RTL_STRUPR(CODE_CLASS_NAME);
    RTL_STRUPR(CODE_GROUP_NAME);
    RTL_STRUPR(DATA_SEGMENT_NAME);
    RTL_STRUPR(DATA_CLASS_NAME);
    RTL_STRUPR(DATA_GROUP_NAME);
    RTL_STRUPR(BSS_SEGMENT_NAME);
    RTL_STRUPR(BSS_CLASS_NAME);
    RTL_STRUPR(BSS_GROUP_NAME);
#ifndef BCC
    if (CREATE_OUTPUT(OUTPUT_NAME) < 0)
        REPORT_FATAL(MSG_CANNOT_CREATE, OUTPUT_NAME);
#endif
}

char far *far pascal COPY_TEXT(char far *text)
{
    char far *copy;

    copy = HEAP_ALLOC(STRING_LENGTH(text) + 1);
    STRING_COPY(copy, text);
    return copy;
}

#ifdef BCC
/* the segment for far data of this size; 0 begins a new one. -zE, -zF and -zH name it. */
int far pascal DEFINE_FAR_SEGMENT(unsigned size)
{
    char far *class_name;
    char far *name;
    char far *group;
    char number[8];

    if (size && FAR_SEGMENT) {
        unsigned used = SEGMENT_SIZE(FAR_SEGMENT);

        if ((unsigned long) used + size <= 0x10000)
            return FAR_SEGMENT;
    }
    if (*FAR_CLASS_OPTION == '*')
        class_name = COPY_TEXT("FAR_DATA");
    else {
        class_name = COPY_TEXT(FAR_CLASS_OPTION);
        RTL_STRUPR(class_name);
    }
    if (*FAR_SEGMENT_OPTION == '*') {
#ifdef IDE
        RTL_ITOA(FAR_SEGMENT_NUMBER, number, 10);
#else
        RTL_ITOA10(FAR_SEGMENT_NUMBER, number);
#endif
        FAR_SEGMENT_NUMBER++;
        name = HEAP_ALLOC(STRING_LENGTH(MODULE_NAME) + STRING_LENGTH(number) + 6);
        STRING_COPY(name, MODULE_NAME);
        STRING_APPEND(name, number);
        STRING_APPEND(name, "_DATA");
    } else
        name = COPY_TEXT(FAR_SEGMENT_OPTION);
    RTL_STRUPR(name);
    if (*FAR_GROUP_OPTION == '*')
        group = 0;
    else {
        group = COPY_TEXT(FAR_GROUP_OPTION);
        RTL_STRUPR(group);
    }
    return FAR_SEGMENT = DEFINE_SEGMENT(16, name, group, class_name);
}

/* what #pragma startup and #pragma exit leave for the start of the program: whether the function is far, its priority, and its address */
void far pascal ADD_TO_FUNCTION_TABLE(SYMBOL function, int priority, char far *segment_name, char far *class_name)
{
    int segment;

    segment = SELECT_SEGMENT(DEFINE_SEGMENT(2, segment_name, 0, class_name));
    if (function->type->attributes & FF_FAR)
        EMIT_BYTE(1);
    else
        EMIT_BYTE(0);
    EMIT_BYTE(priority);
    if (MEMORY_MODEL == MODEL_TINY) {
        EMIT_NEAR_ADDRESS(function, 0, 0);
        EMIT_BYTE(0);
        EMIT_BYTE(0);
    } else
        EMIT_FAR_ADDRESS(function, 0);
    SELECT_SEGMENT(segment);
}

void far pascal ADD_STARTUP_FUNCTION(SYMBOL function, int priority)
{
    if (INIT_SEGMENT_NAME == 0) {
        INIT_SEGMENT_NAME = COPY_TEXT("_INIT_");
        INIT_CLASS_NAME = COPY_TEXT("INITDATA");
    }
    ADD_TO_FUNCTION_TABLE(function, priority, INIT_SEGMENT_NAME, INIT_CLASS_NAME);
}

void far pascal ADD_EXIT_FUNCTION(SYMBOL function, int priority)
{
    if (EXIT_SEGMENT_NAME == 0) {
        EXIT_SEGMENT_NAME = COPY_TEXT("_EXIT_");
        EXIT_CLASS_NAME = COPY_TEXT("EXITDATA");
    }
    ADD_TO_FUNCTION_TABLE(function, priority, EXIT_SEGMENT_NAME, EXIT_CLASS_NAME);
}
#endif

/* the type of the difference of two pointers, and of what is added to one */
TYPE far pascal DIFFERENCE_TYPE(EXPR pointer)
{
    return BASIC_TYPES[pointer->kind == TK_HUGE_PTR ? TK_LONG : TK_INT];
}

#ifdef IDE
/* the register that a name in an expression of the debugger stands for (_AX, _DL and so on): the debugger's number for it, and its
   type, or -1 */
int far pascal FIND_PSEUDO_REGISTER(NAME name, TYPE far *type)
{
    struct PseudoRegister near *entry;
    char far *text = name->text;

    for (entry = PSEUDO_REGISTERS; entry < PSEUDO_REGISTERS + 22; entry++)
        if (entry->name && STRING_COMPARE(entry->name, text) == 0) {
            *type = BASIC_TYPES[entry->type];
            return entry->debug_codes[1];
        }
    return -1;
}
#endif

/* segment: 16 at 0000 */
/* in BCC: 48 at 15DB */
/* opts: -d */
/* SEGNAMES.C: what is set up for a file: the predefined macros, the sizes of pointers, and the name and the creation of the output
   file. In the compiler the names of the segments are made here, too. */
#include "TREES.H"
#include "CPP.H"
#include "DIAG.H"
#include "KIND.H"
#include "MEMORY.H"
#include "OPTIONS.H"
#include "RTL.H"

extern char far *OUTPUT_NAME;
char far *CODE_SEGMENT_NAME, far *CODE_CLASS_NAME, far *CODE_GROUP_NAME;
char far *DATA_SEGMENT_NAME, far *DATA_GROUP_NAME, far *DATA_CLASS_NAME;
char far *BSS_GROUP_NAME, far *BSS_SEGMENT_NAME, far *BSS_CLASS_NAME;
static int unused_2;
int DATA_IS_FAR;                        /* see SIMPLIFY.C */
char MODULE_NAME[24];                   /* only the first 9 are needed */

void far pascal ADD_TRAILING_BACKSLASH(char far *path);
void far pascal RTL_STRUPR(char far *text);
void far pascal DEFINE_MACRO(char far *name, char far *value);
int far pascal CREATE_OUTPUT(char far *name);
char far *far pascal COPY_TEXT(char far *text);

struct Model { char far *name; byte far_data, far_code; };
static struct Model MODELS[] = {
    { "__TINY__", 0, 0 }, { "__SMALL__", 0, 0 }, { "__MEDIUM__", 0, 1 },
    { "__COMPACT__", 1, 0 }, { "__LARGE__", 1, 1 }, { "__HUGE__", 1, 1 }
};

/* the value of a macro ends with the mark for the end of a token, CHAR_SEPARATOR */
#define EMPTY           "\xFB"
#define ONE             "1\xFB"

void far pascal DEFINE_STANDARD_MACROS(char far *file)
{
    char far *convention;

    FNSPLIT(file, 0, 0, MODULE_NAME, 0);
    DEFINE_MACRO(MODELS[MEMORY_MODEL].name, ONE);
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
    /* in the compiler -o is the name of the .OBJ file, so that it does not fit when -B writes another file first */
    if (OPTION_OUTPUT_NAME && (ASSEMBLY_OUTPUT == 0 || COMPILE_VIA_ASSEMBLY == 0))
        OUTPUT_NAME = COPY_TEXT(OPTION_OUTPUT_NAME);
    else {
        OUTPUT_NAME = HEAP_ALLOC(STRING_LENGTH(OPTION_OUTPUT_DIR) + STRING_LENGTH(MODULE_NAME) + 6);
        STRING_COPY(OUTPUT_NAME, OPTION_OUTPUT_DIR);
        ADD_TRAILING_BACKSLASH(OUTPUT_NAME);
        STRING_APPEND(OUTPUT_NAME, MODULE_NAME);
        STRING_APPEND(OUTPUT_NAME, ".i");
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
    if (CREATE_OUTPUT(OUTPUT_NAME) < 0)
        REPORT_FATAL(MSG_CANNOT_CREATE, OUTPUT_NAME);
}

char far *far pascal COPY_TEXT(char far *text)
{
    char far *copy;

    copy = HEAP_ALLOC(STRING_LENGTH(text) + 1);
    STRING_COPY(copy, text);
    return copy;
}

/* the type of the difference of two pointers, and of what is added to one */
TYPE far pascal DIFFERENCE_TYPE(EXPR pointer)
{
    return BASIC_TYPES[pointer->kind == TK_HUGE_PTR ? TK_LONG : TK_INT];
}

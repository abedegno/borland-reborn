/* in the IDE: 147 at 198E */
/* opts: -d -K */
/* TASMARGS.C: the arguments for TASM when it has to assemble what the compiler has written. BCC.EXE does this in RUN_ASSEMBLER of
   DRIVER.C; here the IDE runs TASM itself, after the compiler has returned. */
#include "TREES.H"
#include "CPP.H"
#include "OPTIONS.H"
#include "RTL.H"
#include "TOKEN.H"
#include "COMPILER.H"

struct TasmOption far *TASM_OPTIONS = 0;
struct TasmOption far *LAST_TASM_OPTION = 0;

void far pascal BUILD_TASM_ARGUMENTS(char near *arguments)
{
    struct TasmOption far *option;
    char near *model;

    *arguments = 0;
    if (OPTION_OVERLAY_CODE || WINDOWS_MODE)
        STRING_APPEND(arguments, "/o");
    switch (MEMORY_MODEL) {
    case MODEL_TINY:
        model = "/D__TINY__ ";
        break;
    case MODEL_SMALL:
        model = "/D__SMALL__ ";
        break;
    case MODEL_MEDIUM:
        model = "/D__MEDIUM__ ";
        break;
    case MODEL_COMPACT:
        model = "/D__COMPACT__ ";
        break;
    case MODEL_LARGE:
        model = "/D__LARGE__ ";
        break;
    case MODEL_HUGE:
        model = "/D__HUGE__ ";
        break;
    }
    STRING_APPEND(arguments, model);
    if (CALLING_CONVENTION == CALL_PASCAL)
        STRING_APPEND(arguments, "/D__PASCAL__ ");
    else if (CALLING_CONVENTION == CALL_FASTCALL)
        STRING_APPEND(arguments, "/D__FASTCALL__ ");
    else
        STRING_APPEND(arguments, "/D__CDECL__ ");
    STRING_APPEND(arguments, FLOAT_MODE == FLOAT_EMULATOR ? (char near *) "/e" : (char near *) "/r");
    STRING_APPEND(arguments, "/ml");
    for (option = TASM_OPTIONS; option; option = option->next) {
        STRING_APPEND(arguments, " /");
        STRING_APPEND(arguments, option->text);
    }
}

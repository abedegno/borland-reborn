/* target: ovr109_C51UNIT */
/* opts: -mm -G- -O -Z -p -Y -B -TjNOSMART -Tm2 */
/* opts101: -a -mm -G- -O -Z -p -Y -y */
/* Role: driver: handles each command-line file (compile .C/.CPP, assemble .ASM through
   TASM), builds the TASM command and TLINK response file, expands @response files. Entry
   points: ADD_DEFAULT_EXTENSION, PROCESS_FILE_ARGUMENT, RUN_ASSEMBLER,
   ADD_LINK_OBJECTS, RUN_LINKER, FATAL_EXIT, CHECK_CTRL_BREAK, EXPAND_RESPONSE_FILES. Map
   of all sources: docs/SOURCE-MAP.md. */
/* Overview: the resident-side driver that turns BCC's command line into work, used by
   RMAIN13C after all options are read.
   - EXPAND_RESPONSE_FILES (start-up) replaces each @file argument by the words in that
     file (blank-separated; a word that begins with ';' starts a comment to the end of
     the line). The file is
     read whole into one MALLOC block, words are cut out in place (READ_RESPONSE_FILE counts
     them) and a new argv vector is built.
   - PROCESS_FILE_ARGUMENT is called for each file argument. It adds the default source extension when the name has none
     (DEFAULT_SOURCE_EXT, the extension set by -P, ".cpp" in the image), expands wildcards
     (EXPAND_WILDCARDS) and calls COMPILE_FILE_ARGUMENT for every matching file. COMPILE_FILE_ARGUMENT prints
     "name:" and compiles the file (.c/.cpp, COMPILE_ONE_FILE in OPTIONS.C) or assembles
     it (.asm, RUN_ASSEMBLER); .obj files are only noted. The first file also gives the
     name of the .exe (LINK_OUTPUT_NAME) unless one is already set (probably by -e).
   - RUN_ASSEMBLER builds a TASM command line from the memory model, calling convention,
     float and debug options and every -T argument (ARGUMENT_LIST), and runs TASM through
     RUN_PROGRAM (RDRV388.C). It serves both .asm files given by the user and the .asm
     file BCC itself writes under -B (then the .asm is deleted afterwards).
   - RUN_LINKER writes the TLINK response file TURBOC.$LN through the buffered output
     file (OUTPUT_CHAR): start-up object, object files with /o and /v switches where
     -Yo or -v change between files, the .exe name, the linker switches collected from
     -l options, then the libraries, and runs "tlink @turboc.$ln".
   Helpers: SLASH_FIX turns '/' into '\', FIND_FILE looks for a file in the current
   directory and the -L directories (SEARCH_LIST) and leaves the result in TOKEN_TEXT_BUFFER.
   HAS_LIB_EXTENSION tests whether a name ends in ".lib" (STR_LIB_EXT),
   and STRIP_EXTENSION cuts the extension off a name in place. Errors here set
   COMPILE_FAILED, which makes RUN_LINKER skip the link and BCC exit with status 1. */
#include "DRVLINK.H"
#include "SYMCLASS.H"
#include "MSG.H"

/* COMPILE_FILE_ARGUMENT: callback for PROCESS_FILE_ARGUMENT, called once per file that
   matches a file argument. .obj: only strips the extension and, if no .exe name is
   known yet, uses this name (directory included) as LINK_OUTPUT_NAME. Other files:
   prints "path:" on stdout, assembles a .asm file with TASM or compiles anything else,
   then takes the bare file name (no directory) as the .exe name if none is set. A .cpp
   file is compiled with C++ forced (OPTION_FLAGS bit 0); afterwards OPTION_FLAGS gets
   back its old value plus bit 1 (value 2), probably remembering that a C++ file was
   compiled. Always returns 1, so the wildcard walk goes on. */
static int near pascal COMPILE_FILE_ARGUMENT(char far *path)
{
    char extension[6],base[10];
    unsigned char saved;
    FNSPLIT(path,0,0,base,extension);
    if(!STRING_COMPARE_NOCASE(extension,STR_OBJ_2)) {
        STRIP_EXTENSION(path);
        if(!LINK_OUTPUT_NAME) {
            LINK_OUTPUT_NAME=MALLOC(STRING_LENGTH(path)+1);
            STRING_COPY(LINK_OUTPUT_NAME,path);
        }
    } else {
        WRITE_STDOUT_STRING(path);
        WRITE_STDOUT_STRING(STR_COLON_CRLF);
        if(!STRING_COMPARE_NOCASE(extension,STR_ASM_EXT)) RUN_ASSEMBLER(path,0,1);
        else {
            saved=OPTION_FLAGS;
            if(!STRING_COMPARE_NOCASE(extension,STR_CPP_EXT)) {
                OPTION_FLAGS|=1;
                saved|=2;
            }
            COMPILE_FILE_REPORT_ERRORS(path);
            OPTION_FLAGS=saved;
        }
        STRIP_EXTENSION(path);
        if(!LINK_OUTPUT_NAME) {
            LINK_OUTPUT_NAME=MALLOC(STRING_LENGTH(base)+1);
            STRING_COPY(LINK_OUTPUT_NAME,base);
        }
    }
    return 1;
}

#define HAS_EXTENSION 2     /* FNSPLIT's result: the name has an extension (EXTENSION of <dir.h>) */
/* ADD_DEFAULT_EXTENSION: returns path unchanged when the file name already has an
   extension, else a new MALLOC block holding path followed by extension (such as
   ".obj"). */
char far * far pascal ADD_DEFAULT_EXTENSION(char far *path,char far *extension)
{
    char far *buffer;
    if(!(FNSPLIT(path,0,0,0,0)&HAS_EXTENSION)) {
        buffer=MALLOC(STRING_LENGTH(path)+STRING_LENGTH(extension)+1);
        STRING_COPY(buffer,path);
        STRING_APPEND(buffer,extension);
        path=buffer;
    }
    return path;
}

#ifndef TC101
/* REPLACE_EXTENSION: replaces the extension of path by extension: strips it, then
   adds the new one. path itself is changed (STRIP_EXTENSION cuts it in place); the
   result is a new MALLOC block. */
static char far * near pascal REPLACE_EXTENSION(char far *path,char far *extension)
{
    STRIP_EXTENSION(path);
    return ADD_DEFAULT_EXTENSION(path,extension);
}
#endif

/* PROCESS_FILE_ARGUMENT: handles one file argument from the command line (see the
   overview). .lib files are left for RUN_LINKER. If no file matches, reports "Could not
   find file" with the -g/-j limits set to 0 for the moment, so the message always
   appears, and sets COMPILE_FAILED. */
void far pascal PROCESS_FILE_ARGUMENT(char far *path)
{
    unsigned int error_limit,warning_limit;
    if(!HAS_LIB_EXTENSION(path)) {
#ifdef TC101    /* 1.01 picks the extension by the C++ flag */
    path=ADD_DEFAULT_EXTENSION(path,OPTION_FLAGS&1 ? STR_CPP_EXT : STR_C_EXT);
#else
        path=ADD_DEFAULT_EXTENSION(path,DEFAULT_SOURCE_EXT);
#endif
        if(EXPAND_WILDCARDS(path,COMPILE_FILE_ARGUMENT)<0) {
            error_limit=OPTION_ERROR_LIMIT;
            warning_limit=OPTION_WARNING_LIMIT;
            OPTION_WARNING_LIMIT=OPTION_ERROR_LIMIT=0;
            REPORT_ERROR(MSG_COULD_NOT_FIND_FILE,path);
            COMPILE_FAILED=1;
            OPTION_ERROR_LIMIT=error_limit;
            OPTION_WARNING_LIMIT=warning_limit;
        }
    }
}

#ifdef IDE_GATHERED     /* only in the IDE, in a segment of its own */
/* ASSEMBLER_OPTIONS: puts the options for TASM into command. It is the middle of RUN_ASSEMBLER below, made
   a function, without the /zi. */
void far pascal ASSEMBLER_OPTIONS(register char *command)
{
    struct Argument far *argument;
    register char *model;

    *command=0;
#ifdef TC101
    if(OPTION_OVERLAY_CODE) STRING_APPEND(command,STR_O);
#else
    if(OPTION_OVERLAY_CODE || OPTION_WINDOWS_MODE) STRING_APPEND(command,STR_O);
#endif
    switch(OPTION_MEMORY_MODEL) {
    case MM_TINY:model=STR_D_TINY;break;
    case MM_SMALL:model=STR_D_SMALL;break;
    case MM_MEDIUM:model=STR_D_MEDIUM;break;
    case MM_COMPACT:model=STR_D_COMPACT;break;
    case MM_LARGE:model=STR_D_LARGE;break;
    case MM_HUGE:model=STR_D_HUGE;break;
    }
    STRING_APPEND(command,model);
    if(OPTION_CALLING_CONVENTION==1) STRING_APPEND(command,STR_D_PASCAL);
    else if(OPTION_CALLING_CONVENTION==2) STRING_APPEND(command,STR_D_FASTCALL);
    else STRING_APPEND(command,STR_D_CDECL);
    STRING_APPEND(command,OPTION_FLOAT_MODE==1 ? STR_E : STR_R);
    STRING_APPEND(command,STR_ML);
    for(argument=ARGUMENT_LIST;argument;argument=argument->next) {
        STRING_APPEND(command,STR_SPACE_SLASH);
        STRING_APPEND(command,argument->text);
    }
}
#endif

/* RUN_ASSEMBLER: assembles path with TASM. The command tail is built in arguments+1
   (RUN_PROGRAM puts the length in arguments[0]):
     path [/o] /D__model__ /D__conv__ /e|/r [/zi] /ml [ /arg ...] ,object  ;
   where each /arg is one -T option's text (ARGUMENT_LIST).
   /o is added for overlay or Windows code, /e (emulator) or /r (real 8087) follows the
   float option, /zi only for a user .asm file with -v.
   mode 0 = the .asm BCC wrote under -B: the object goes to -o's name if given.
   mode 1 = a user .asm file: the object goes to the output directory (-n) under the
   file's own name. remove_original nonzero deletes path after a good assembly.
   TASM's exit code 11 stops BCC at once (probably TASM's fatal abort code); any other
   nonzero code marks the compile failed. */
void far pascal RUN_ASSEMBLER(char far *path,unsigned int remove_original,unsigned int mode)
{
    char *end;
    struct Argument far *argument;
    char name[10];
    int status;
    char arguments[130],original[82];
    register char *command=arguments+1;
    register char *model;
    /* No source position: messages printed from here carry no file and line. */
    CURRENT_FILE_NAME=LOGICAL_LINE=0;
    SLASH_FIX(path);
    RTL_STRNCPY(original,path,80);
    FNSPLIT(path,0,0,name,0);
    STRIP_EXTENSION(path);
    STRING_COPY(command,path);
#ifdef TC101
    if(OPTION_OVERLAY_CODE) STRING_APPEND(command,STR_O);
#else
    if(OPTION_OVERLAY_CODE || OPTION_WINDOWS_MODE) STRING_APPEND(command,STR_O);
#endif
    switch(OPTION_MEMORY_MODEL) {
    case MM_TINY:model=STR_D_TINY;break;
    case MM_SMALL:model=STR_D_SMALL;break;
    case MM_MEDIUM:model=STR_D_MEDIUM;break;
    case MM_COMPACT:model=STR_D_COMPACT;break;
    case MM_LARGE:model=STR_D_LARGE;break;
    case MM_HUGE:model=STR_D_HUGE;break;
    }
    STRING_APPEND(command,model);
    if(OPTION_CALLING_CONVENTION==1) STRING_APPEND(command,STR_D_PASCAL);
    else if(OPTION_CALLING_CONVENTION==2) STRING_APPEND(command,STR_D_FASTCALL);
    else STRING_APPEND(command,STR_D_CDECL);
    STRING_APPEND(command,OPTION_FLOAT_MODE==1 ? STR_E : STR_R);
    if(OPTION_SOURCE_DEBUG && mode) STRING_APPEND(command,STR_ZI);
    STRING_APPEND(command,STR_ML);
    for(argument=ARGUMENT_LIST;argument;argument=argument->next) {
        STRING_APPEND(command,STR_SPACE_SLASH);
        STRING_APPEND(command,argument->text);
    }
    STRING_APPEND(command,STR_SPACE_COMMA);
    if(!mode && OPTION_OBJECT_NAME) {
        SLASH_FIX(OPTION_OBJECT_NAME);
        STRING_APPEND(command,OPTION_OBJECT_NAME);
    } else {
        end=command+STRING_LENGTH(command);
        SLASH_FIX(OPTION_OUTPUT_DIR);
        STRING_APPEND(command,OPTION_OUTPUT_DIR);
        ADD_TRAILING_BACKSLASH(end);
        STRING_APPEND(command,name);
    }
    STRING_APPEND(command,STR_SPACE_SPACE_SEMI);
    status=RUN_PROGRAM(TASM_PROGRAM_NAME,arguments);
    if(status==11) {
        SHUTDOWN_HEAP_BANKS();
        EXIT(1);
    }
    if(status) COMPILE_FAILED=1;
    else if(remove_original) DELETE_FILE(original);
}

/* COMPILE_FILE_REPORT_ERRORS: compiles one C or C++ file and prints "*** n errors in Compile ***" when it failed. */
static void near pascal COMPILE_FILE_REPORT_ERRORS(char far *path)
{
    int result;
    result=COMPILE_ONE_FILE(path);
    if(result || ERROR_COUNT) {
        RTL_DPRINTF(STR_ERRORS_IN_COMPILE,ERROR_COUNT);
        COMPILE_FAILED=1;
    }
}

/* PUT_STRING: writes text to the open output file (here the TLINK response file). */
static void near pascal PUT_STRING(char far *text)
{
    while (*text != 0)
        OUTPUT_CHAR(*text++);
}
/* SLASH_FIX: turns every '/' in path into a backslash, in place. */
static void near pascal SLASH_FIX(char far *path)
{
    while (*path != 0) {
        if (*path == '/')
            *path = '\\';
        path++;
    }
}

/* PUT_PATH: writes a file name with '/' turned into '\'. */
static void near pascal PUT_PATH(char far *path)
{
    SLASH_FIX(path);
    PUT_STRING(path);
}

/* FILE_APPEND_CALLBACK: callback used by ADD_LINK_OBJECTS for each matching file:
   writes "+", a line break and the object name. A .obj argument is written as given
   (without extension); a source file is written as output directory + base name, the
   object BCC made from it. */
static int near pascal FILE_APPEND_CALLBACK(char far *path)
{
    char extension[MAXEXT];
    char name[MAXFILE];
    FNSPLIT(path,0,0,name,extension);
    if(STRING_COMPARE_NOCASE(extension,STR_OBJ_2)==0) {
        STRIP_EXTENSION(path);
        PUT_STRING(STR_PLUS_CRLF);
        PUT_PATH(path);
    } else {
        PUT_STRING(STR_PLUS_CRLF);
        STRING_COPY(TOKEN_TEXT_BUFFER,OPTION_OUTPUT_DIR);
        ADD_TRAILING_BACKSLASH(TOKEN_TEXT_BUFFER);
        PUT_PATH(TOKEN_TEXT_BUFFER);
        PUT_PATH(name);
    }
    return 1;
}

/* ADD_LINK_OBJECTS: adds one file argument to the object list of the response
   file. A .lib argument only sets LINK_LIBRARY_ARG_SEEN; libraries are written later. */
void far pascal ADD_LINK_OBJECTS(char far *path)
{
    if(HAS_LIB_EXTENSION(path)) LINK_LIBRARY_ARG_SEEN=1;
    else {
#ifdef TC101
        path=ADD_DEFAULT_EXTENSION(path,OPTION_FLAGS&1 ? STR_CPP_EXT : STR_C_EXT);
#else
        path=ADD_DEFAULT_EXTENSION(path,DEFAULT_SOURCE_EXT);
#endif
        EXPAND_WILDCARDS(path,FILE_APPEND_CALLBACK);
    }
}

/* EMIT_LIBRARY_NAME: callback for the user library list: writes the library name and "+", line break. */
static int near pascal EMIT_LIBRARY_NAME(char far *path)
{
    PUT_PATH(path);
    PUT_STRING(STR_PLUS_CRLF);
    return 1;
}

/* RUN_LINKER: builds TURBOC.$LN and runs TLINK. count/arguments are the file arguments
   and the options among them (RMAIN13C has already skipped the leading options).
   Skipped when a fatal error longjmps here (ERROR_JUMP_BUFFER), when -c or -S asked for
   no link (SKIP_LINK), or when an earlier step failed. Lines of the response file, in
   order: objects (start-up object first), .exe name, switches, libraries, and for
   Windows the .def file if one exists. TLINK reads a line break in a response file as
   the next field and a trailing "+" as "continued". */
#ifdef TC101
/* 1.01 can still link for OS/2 (OS2_OPTION): it has start-up objects and libraries of its
   own there, emulator libraries, DOSCALLS.LIB and a module definition file. It knows nothing
   of Windows, and switches only /o per file: the options among the arguments are all -Yo. */
extern struct ModelLibraries near OS2_LIBRARIES[];
extern unsigned char OS2_DLL_EMULATOR;      /* link EMU2DLL.LIB, not EMU2.LIB */
extern char far *MODULE_DEFINITION_FILE;
extern char near STR_PLUS_O[],STR_PLUS_O_MINUS[];   /* "+", line break, "/O" and "/O-" */
extern char near STR_SLASH_2[],STR_O_PLUS[];        /* "/2"; "/O+" and a line break */
extern char near STR_EMU2DLL_LIB[],STR_EMU2_LIB[],STR_EMU2STUB_LIB[],STR_DOSCALLS_LIB[];

void far pascal RUN_LINKER(int count,char far * far *arguments)
{
    int result,saved_count;
    char far * far *saved_arguments;
    int overlay_requested;
    register struct ModelLibraries near *libraries;
    register int overlay_emitted;

    if(SET_JUMP(ERROR_JUMP_BUFFER)!=0 || SKIP_LINK!=0 || (int)COMPILE_FAILED>0)
        return;
    result=CREATE_OUTPUT_FILE(STR_TURBOC_LN);
    if(result<0) FATAL_EXIT(MSG_UNABLE_CREATE_TURBOC);
    /* The OS/2 names end in 2s for one thread and in 2m for several; the start-up object of
       a DLL ends in 2d. */
    if(OS2_OPTION!=0) {
        char threads;

        libraries=OS2_LIBRARIES+OPTION_MEMORY_MODEL;
        if(MULTITHREAD_OPTION!=0) threads='m';
        else threads='s';
        if(DLL_OPTION!=0) libraries->startup[4]='d';
        else libraries->startup[4]=threads;
        libraries->runtime[3]=threads;
    } else libraries=DOS_LIBRARIES+OPTION_MEMORY_MODEL;
    FIND_FILE(libraries->startup,0);
    PUT_PATH(TOKEN_TEXT_BUFFER);
    saved_count=count;
    saved_arguments=arguments;
    /* The object files, with /O or /O- where the -Yo state changes. */
    overlay_emitted=0;
    overlay_requested=(signed char)OPTION_LINK_OVERLAY;
    while(count>0) {
        if((*arguments)[0]=='-') overlay_requested=!(*arguments)[3];
        else {
            if(overlay_requested!=overlay_emitted) {
                overlay_emitted=overlay_requested;
                PUT_STRING(overlay_emitted!=0 ? STR_PLUS_O : STR_PLUS_O_MINUS);
            }
            ADD_LINK_OBJECTS(*arguments);
        }
        ++arguments;
        --count;
    }
    /* STR_COLON_CRLF is ":\r\n"; +1 writes just the line break that ends a field. */
    PUT_STRING(STR_COLON_CRLF+1);
    STRING_COPY(TOKEN_TEXT_BUFFER,OPTION_OUTPUT_DIR);
    ADD_TRAILING_BACKSLASH(TOKEN_TEXT_BUFFER);
    PUT_PATH(TOKEN_TEXT_BUFFER);
    PUT_PATH(LINK_OUTPUT_NAME);
    PUT_STRING(STR_COLON_CRLF+1);
    /* Linker switches: the letters and digits of -l, then the /y switches. */
    if(OS2_OPTION!=0) PUT_STRING(STR_SLASH_2);
    for(result=0;result<26;++result) {
        if(LINKER_SWITCH_FLAGS[result]!=0) { OUTPUT_CHAR('/');OUTPUT_CHAR(result+'a'); }
    }
    for(;result<36;++result) {
        if(LINKER_SWITCH_FLAGS[result]!=0) { OUTPUT_CHAR('/');OUTPUT_CHAR(result-26+'0'); }
    }
    for(result=0;result<26;++result) {
        if(LINK_Y_FLAGS[result]!=0) { PUT_STRING(STR_Y);OUTPUT_CHAR(result+'a'); }
    }
    PUT_STRING(STR_COLON_CRLF+1);
    /* The user's libraries, again with the /O switches. */
    if(LINK_LIBRARY_ARG_SEEN!=0) {
        overlay_emitted=overlay_requested=0;
        while(saved_count>0) {
            if((*saved_arguments)[0]=='-') overlay_requested=!(*saved_arguments)[3];
            else if(HAS_LIB_EXTENSION(*saved_arguments)) {
                if(overlay_requested!=overlay_emitted) {
                    overlay_emitted=overlay_requested;
                    PUT_STRING(overlay_emitted!=0 ? STR_O_PLUS : STR_O_3);
                }
                FIND_FILE(*saved_arguments,1);
                EXPAND_WILDCARDS(TOKEN_TEXT_BUFFER,EMIT_LIBRARY_NAME);
            }
            ++saved_arguments;
            --saved_count;
        }
        if(overlay_emitted!=0) PUT_STRING(STR_O_3);
    }
    /* Then the standard libraries. */
    if(OPTION_OVERLAY_CODE!=0) {
        FIND_FILE(STR_OVERLAY_LIB,0);
        PUT_PATH(TOKEN_TEXT_BUFFER);
        PUT_STRING(STR_PLUS_CRLF);
    }
    if(OPTION_FLOAT_MODE!=0) {
        if(OS2_OPTION!=0) {
            if(OS2_DLL_EMULATOR!=0) FIND_FILE(STR_EMU2DLL_LIB,0);
            else FIND_FILE(STR_EMU2_LIB,0);
        }
        else if(OPTION_FLOAT_MODE==1) FIND_FILE(STR_EMU_LIB,0);
        else FIND_FILE(STR_FP87_LIB,0);
        PUT_PATH(TOKEN_TEXT_BUFFER);
        PUT_STRING(STR_PLUS_CRLF);
        FIND_FILE(libraries->math,0);
        PUT_PATH(TOKEN_TEXT_BUFFER);
        PUT_STRING(STR_PLUS_CRLF);
    } else if(OS2_OPTION!=0) {
        FIND_FILE(STR_EMU2STUB_LIB,0);
        PUT_PATH(TOKEN_TEXT_BUFFER);
        PUT_STRING(STR_PLUS_CRLF);
    }
    FIND_FILE(libraries->runtime,0);
    PUT_PATH(TOKEN_TEXT_BUFFER);
    if(OS2_OPTION!=0) {
        PUT_STRING(STR_PLUS_CRLF);
        FIND_FILE(STR_DOSCALLS_LIB,0);
        PUT_PATH(TOKEN_TEXT_BUFFER);
        /* The module definition file: the one given, or <exe>.def for a DLL. */
        if(MODULE_DEFINITION_FILE!=0) {
            PUT_STRING(STR_COLON_CRLF+1);
            PUT_PATH(MODULE_DEFINITION_FILE);
        } else if(DLL_OPTION!=0) {
            PUT_STRING(STR_COLON_CRLF+1);
            PUT_PATH(ADD_DEFAULT_EXTENSION(LINK_OUTPUT_NAME,STR_DEF));
        }
    }
    CLOSE_OUTPUT_FILE();
    result=RUN_PROGRAM(STR_TLINK_EXE,STR_TURBOC_LN_2);
    DELETE_FILE(STR_TURBOC_LN);
    if(result>=1) COMPILE_FAILED=1;
}
#else
void far pascal RUN_LINKER(int count,char far * far *arguments)
{
    int result,saved_count;
    char far * far *saved_arguments;
    struct ModelLibraries near *libraries;
    int overlay_emitted,overlay_requested,changed;
    signed char windows_model;
    unsigned char dll_mode;
    register int debug_requested;
    register int debug_emitted;
    if(SET_JUMP(ERROR_JUMP_BUFFER)!=0 || SKIP_LINK!=0 || (int)COMPILE_FAILED>0)
        return;
    result=CREATE_OUTPUT_FILE(STR_TURBOC_LN);
    if(result<0) FATAL_EXIT(MSG_UNABLE_CREATE_TURBOC);
    /* Pick the start-up object and library names for the memory model. For Windows the
       third letter of the start-up name becomes 'd' (DLL) or 'w' (application). */
    if(OPTION_WINDOWS_MODE!=0) {
        dll_mode=OPTION_WINDOWS_MODE==WIN_DLL || OPTION_WINDOWS_MODE==WIN_DLL_EXPLICIT;
        libraries=WINDOWS_LIBRARIES+OPTION_MEMORY_MODEL;
        libraries->startup[2]=dll_mode ? 'd' : 'w';
    } else libraries=DOS_LIBRARIES+OPTION_MEMORY_MODEL;
    /* With the SS==DS option the start-up object comes from STARTUP_SS_DS_NAMES, which
       holds the c0f?.obj names (c0ft.obj ... ). */
    if(OPTION_SS_EQUALS_DS!=0 && !(signed char)OPTION_WINDOWS_MODE)
        FIND_FILE(STARTUP_SS_DS_NAMES[OPTION_MEMORY_MODEL],0);
    else FIND_FILE(libraries->startup,0);
    PUT_PATH(TOKEN_TEXT_BUFFER);
    if(OPTION_WINDOWS_MODE!=0) {
        windows_model=OPTION_MEMORY_MODEL;
        if(dll_mode!=0) {
            windows_model=DLL_LIBRARY_MODEL[windows_model];
            libraries=WINDOWS_LIBRARIES+windows_model;
        }
    }
    saved_count=count;
    saved_arguments=arguments;
    changed=0;
    debug_emitted=(signed char)OPTION_SOURCE_DEBUG;
    debug_requested=0;
    /* First pass: find whether any -v / -v- among the files differs from the leading -v
       state. If so ("changed"), debug info is switched per file with /v+ and /v- instead
       of one global /v. (-vi, inline control, is not a debug switch.) */
    while(count>0) {
        if((*arguments)[0]=='-' && (*arguments)[1]=='v' && (*arguments)[2]!='i') {
            debug_requested=!(*arguments)[2];
            changed|=(debug_requested!=0 && debug_emitted==0) ||
                     (debug_requested==0 && debug_emitted!=0);
        }
        ++arguments;
        --count;
    }
    count=saved_count;
    arguments=saved_arguments;
    /* Second pass: write the object files. Before a file whose -Yo or -v state differs
       from what was last written, emit "+", line break and /o, /o-, /v+ or /v-.
       The first pass checks for 'v' and this one does not, but it makes no difference: of 18 options
       tried after a file name BCC accepts only -v, -v- and -Yo. */
    debug_requested=(signed char)OPTION_SOURCE_DEBUG;
    debug_emitted=OPTION_SOURCE_DEBUG!=0 && changed==0;
    overlay_emitted=0;
    overlay_requested=(signed char)OPTION_LINK_OVERLAY;
    while(count>0) {
        if((*arguments)[0]=='-') {
            if((*arguments)[1]=='Y') overlay_requested=!(*arguments)[3];
            else if((*arguments)[2]!='i') debug_requested=!(*arguments)[2];
        } else if(!HAS_LIB_EXTENSION(*arguments)) {
            if((overlay_requested!=0 && overlay_emitted==0) ||
               (overlay_requested==0 && overlay_emitted!=0) ||
               (debug_requested!=0 && debug_emitted==0) ||
               (debug_requested==0 && debug_emitted!=0)) {
                PUT_STRING(STR_PLUS_CRLF);
                if((overlay_emitted!=0 && overlay_requested==0) ||
                   (overlay_emitted==0 && overlay_requested!=0)) {
                    overlay_emitted=overlay_requested;
                    PUT_STRING(overlay_emitted!=0 ? STR_O : STR_O_2);
                }
                if((debug_emitted!=0 && debug_requested==0) ||
                   (debug_emitted==0 && debug_requested!=0)) {
                    debug_emitted=debug_requested;
                    PUT_STRING(debug_emitted!=0 ? STR_V : STR_V_2);
                }
            }
            ADD_LINK_OBJECTS(*arguments);
        } else LINK_LIBRARY_ARG_SEEN=1;
        ++arguments;
        --count;
    }
    /* STR_COLON_CRLF is ":\r\n"; +1 writes just the line break that ends a field. */
    PUT_STRING(STR_COLON_CRLF+1);
    STRING_COPY(TOKEN_TEXT_BUFFER,OPTION_OUTPUT_DIR);
    ADD_TRAILING_BACKSLASH(TOKEN_TEXT_BUFFER);
    PUT_PATH(TOKEN_TEXT_BUFFER);
    PUT_PATH(LINK_OUTPUT_NAME);
    if(OPTION_WINDOWS_MODE!=0 && dll_mode!=0 && !(FNSPLIT(LINK_OUTPUT_NAME,0,0,0,0)&HAS_EXTENSION))
        PUT_STRING(STR_DLL);
    PUT_STRING(STR_COLON_CRLF+1);
    /* Linker switches: /a../z, /A../Z, /0../9 from LINKER_SWITCH_FLAGS, LINK_UPPER_FLAGS
       and LINK_DIGIT_FLAGS (all filled by the -l option, SET_LINKER_SWITCHES_OPTION in
       OPTIONS.C), then the /y? and /T? switches. A DLL gets /Twd. When -v changes
       between the files the /v+ and /v- above take the place of /v. */
    if(changed!=0) LINKER_SWITCH_FLAGS['v'-'a']=0;
    for(result=0;result<26;++result) {
        if(LINKER_SWITCH_FLAGS[result]!=0) { OUTPUT_CHAR('/');OUTPUT_CHAR(result+'a'); }
    }
    for(result=0;result<26;++result) {
        if(LINK_UPPER_FLAGS[result]!=0) { OUTPUT_CHAR('/');OUTPUT_CHAR(result+'A'); }
    }
    for(result=0;result<10;++result) {
        if(LINK_DIGIT_FLAGS[result]!=0) { OUTPUT_CHAR('/');OUTPUT_CHAR(result+'0'); }
    }
    for(result=0;result<26;++result) {
        if(LINK_Y_FLAGS[result]!=0) { PUT_STRING(STR_Y);OUTPUT_CHAR(result+'a'); }
    }
    if(OPTION_WINDOWS_MODE!=0 && dll_mode!=0) {
        LINK_T_FLAGS['w'-'a']=0;
        PUT_STRING(STR_TWD);
    }
    for(result=0;result<26;++result) {
        if(LINK_T_FLAGS[result]!=0) { PUT_STRING(STR_T);OUTPUT_CHAR(result+'a'); }
    }
    PUT_STRING(STR_COLON_CRLF+1);
    /* User libraries (.lib arguments), each looked up in the current directory first and
       then in the -L directories, again with /o and /v switches where -Yo/-v change. */
    if(LINK_LIBRARY_ARG_SEEN!=0) {
        overlay_emitted=overlay_requested=0;
        debug_requested=(signed char)OPTION_SOURCE_DEBUG;
        while(saved_count>0) {
            if((*saved_arguments)[0]=='-') {
                if((*saved_arguments)[1]=='Y') overlay_requested=!(*saved_arguments)[3];
                else if((*saved_arguments)[2]!='i') debug_requested=!(*saved_arguments)[2];
            } else if(HAS_LIB_EXTENSION(*saved_arguments)) {
                if((overlay_requested!=0 && overlay_emitted==0) ||
                   (overlay_requested==0 && overlay_emitted!=0) ||
                   (debug_requested!=0 && debug_emitted==0) ||
                   (debug_requested==0 && debug_emitted!=0)) {
                    if((overlay_requested!=0 && overlay_emitted==0) ||
                       (overlay_requested==0 && overlay_emitted!=0)) {
                        overlay_emitted=overlay_requested;
                        PUT_STRING(overlay_emitted!=0 ? STR_O : STR_O_2);
                    }
                    if((debug_requested!=0 && debug_emitted==0) ||
                       (debug_requested==0 && debug_emitted!=0)) {
                        debug_emitted=debug_requested;
                        PUT_STRING(debug_emitted!=0 ? STR_V : STR_V_2);
                    }
                    PUT_STRING(STR_PLUS_CRLF);
                }
                FIND_FILE(*saved_arguments,1);
                EXPAND_WILDCARDS(TOKEN_TEXT_BUFFER,EMIT_LIBRARY_NAME);
            }
            ++saved_arguments;
            --saved_count;
        }
        if(overlay_emitted!=0) PUT_STRING(STR_O_3);
    }
    /* Then the standard libraries: OVERLAY.LIB for -Y; IMPORT.LIB and the Windows
       run-time for Windows; EMU.LIB or FP87.LIB and the model's math library when floating
       point is on; last the model's C run-time library. */
    if(OPTION_OVERLAY_CODE!=0) {
        FIND_FILE(STR_OVERLAY_LIB,0);
        PUT_PATH(TOKEN_TEXT_BUFFER);
        PUT_STRING(STR_PLUS_CRLF);
    }
    if(OPTION_WINDOWS_MODE!=0) {
        FIND_FILE(STR_IMPORT_LIB,0);
        PUT_PATH(TOKEN_TEXT_BUFFER);
        PUT_STRING(STR_PLUS_CRLF);
        FIND_FILE(WINDOWS_RUNTIME[windows_model],0);
        PUT_PATH(TOKEN_TEXT_BUFFER);
        PUT_STRING(STR_PLUS_CRLF);
        if(OPTION_FLOAT_MODE!=0) {
            FIND_FILE(libraries->math,0);
            PUT_PATH(TOKEN_TEXT_BUFFER);
            PUT_STRING(STR_PLUS_CRLF);
        }
    } else if(OPTION_FLOAT_MODE!=0) {
        if(OPTION_FLOAT_MODE==1) FIND_FILE(STR_EMU_LIB,0);
        else FIND_FILE(STR_FP87_LIB,0);
        PUT_PATH(TOKEN_TEXT_BUFFER);
        PUT_STRING(STR_PLUS_CRLF);
        FIND_FILE(libraries->math,0);
        PUT_PATH(TOKEN_TEXT_BUFFER);
        PUT_STRING(STR_PLUS_CRLF);
    }
    FIND_FILE(libraries->runtime,0);
    PUT_PATH(TOKEN_TEXT_BUFFER);
    /* Windows: name the module definition file <exe>.def if it exists (FILE_TIME is 0
       when it does not). */
    if(OPTION_WINDOWS_MODE!=0) {
        STRING_COPY(TOKEN_TEXT_BUFFER,REPLACE_EXTENSION(LINK_OUTPUT_NAME,STR_DEF));
        SLASH_FIX(TOKEN_TEXT_BUFFER);
        if(FILE_TIME(TOKEN_TEXT_BUFFER)!=0L) {
            PUT_STRING(STR_COLON_CRLF+1);
            PUT_STRING(TOKEN_TEXT_BUFFER);
        }
    }
    CLOSE_OUTPUT_FILE();
    result=RUN_PROGRAM(STR_TLINK_EXE,STR_TURBOC_LN_2);
    DELETE_FILE(STR_TURBOC_LN);
    if(result>=1) COMPILE_FAILED=1;
}
#endif

/* HAS_LIB_EXTENSION: returns 1 when path has the extension ".lib" (STR_LIB_EXT), else 0. */
static int near pascal HAS_LIB_EXTENSION(char far *path)
{
    char extension[6];
    int result;

    result = FNSPLIT(path, 0, 0, 0, extension);
    if ((result & HAS_EXTENSION) && STRING_COMPARE_NOCASE(extension, STR_LIB_EXT) == 0)
        return 1;
    return 0;
}

/* EXPAND_WILDCARDS: expands a file name that may hold wildcards: for every match
   (findfirst/findnext) builds drive + directory + found name in lower case and calls
   callback with it. Returns -1 when nothing matches, 0 when the callback asked to stop
   (returned 0), 1 otherwise. */
static int near pascal EXPAND_WILDCARDS(char far *path,int (near pascal *callback)(char far *))
{
    char drive[4];
    char far *cursor;
    struct ffblk search;
    char combined[82];
    char directory[68];
    if(FINDFIRST(path,&search,0)<0) return -1;
    FNSPLIT(path,drive,directory,0,0);
    do {
        FNMERGE(combined,drive,directory,search.ff_name,0);
        cursor=combined;
        while(*cursor) {*cursor=TOLOWER(*cursor);++cursor;}
        if(!callback(combined)) return 0;
    } while(FINDNEXT(&search)>=0);
    return 1;
}

/* STRIP_EXTENSION: removes the extension of path in place by writing 0 over the last
   '.' (STRING_FIND_LAST_CHAR searches from the end), if the name has an extension. */
static void near pascal STRIP_EXTENSION(char far *path)
{
    if (FNSPLIT(path, 0, 0, 0, 0) & HAS_EXTENSION)
        *STRING_FIND_LAST_CHAR(path, '.') = 0;
}

/* FATAL_EXIT: reports message number error (limits set to 0 so it always shows) and exits with 1. */
void far pascal FATAL_EXIT(int error)
{
    OPTION_WARNING_LIMIT = OPTION_ERROR_LIMIT = 0;
    REPORT_ERROR(error);
    EXIT(1);
}

/* CHECK_CTRL_BREAK: counts calls; every 201st call makes a DOS "check input status" call
   (int 21h, AH=0Bh). DOS tests for Ctrl-C/Ctrl-Break during such calls, so this lets
   the user break into long work. Nothing here has to do with nesting: BREAK_POLL_COUNTER
   only counts the calls. */
#define BREAK_POLL_CALLS 200
#define DOS_INPUT_STATUS 0x0B
void far pascal CHECK_CTRL_BREAK(void)
{
    BREAK_POLL_COUNTER++;
    if (BREAK_POLL_COUNTER > BREAK_POLL_CALLS) {
        DOS_CALL_AH(DOS_INPUT_STATUS, 0, 0);
        BREAK_POLL_COUNTER = 0;
    }
}

/* FIND_FILE: locates a file for the link and leaves its name in TOKEN_TEXT_BUFFER. A
   name with a drive or a leading slash is used as is. Otherwise, if check_current is
   set and the file exists in the current directory, that is used; else each -L
   directory (SEARCH_LIST) is tried in turn. If nothing is found, TOKEN_TEXT_BUFFER
   holds the bare name (TLINK then reports it). */
static void near pascal FIND_FILE(char far *path, int check_current)
{
    struct ffblk info;
    struct search_entry far *entry;

    if (path[1] == ':' || path[0] == '\\' || path[0] == '/') {
        STRING_COPY(TOKEN_TEXT_BUFFER, path);
    } else {
        if (check_current != 0 && FINDFIRST(path, &info, 0) >= 0) {
            STRING_COPY(TOKEN_TEXT_BUFFER, path);
        } else {
            for (entry = SEARCH_LIST; entry != 0; entry = entry->next) {
                STRING_COPY(TOKEN_TEXT_BUFFER, entry->directory);
                STRING_APPEND(TOKEN_TEXT_BUFFER, path);
                if (FINDFIRST(TOKEN_TEXT_BUFFER, &info, 0) >= 0)
                    return;
            }
            STRING_COPY(TOKEN_TEXT_BUFFER, path);
        }
    }
}

#define END_MARK 26         /* ^Z, put after the text of a response file */
#define SEEK_FROM_START 0
#define SEEK_FROM_END 2
/* READ_RESPONSE_FILE: reads a whole response file into one MALLOC block ended by END_MARK,
   stores it in a new LineBuffer node (*out) and returns the number of words in it.
   Words are cut in place: the blank after each word is overwritten with 0. A word that
   begins with ';' starts a comment to the end of the line. _CTYPE[ch+1]&1 is the
   run-time library's isspace test.
   bug (read, not run): the loop over a comment stops at a line feed or a 0 only, not at
   END_MARK. A response file whose last line is a comment without a line end ("a.c",
   line end, ";x") is read on past the end of the block, and what lies there is counted
   as words until a byte 26 comes. EXPAND_RESPONSE_FILES walks the text the same way. */
static unsigned int near pascal READ_RESPONSE_FILE(unsigned int handle, struct LineBuffer far * far *out)
{
    register int ch;
    register unsigned int count;
    struct LineBuffer far *node;
    char far *text;

    *out = node = (struct LineBuffer far *)MALLOC(sizeof(struct LineBuffer));
    count = RTL_LSEEK(handle, 0L, SEEK_FROM_END);
    RTL_LSEEK(handle, 0L, SEEK_FROM_START);
    text = MALLOC(count + 1);
    RTL_READ(handle, text, count);
    text[count] = END_MARK;
    node->text = text;
    count = 0;
    for (;;) {
        do {
            ch = *text++;
        } while ((_CTYPE[ch + 1] & 1) || ch == '\r' || ch == 0);
        if (ch == END_MARK)
            break;
        if (ch == ';') {
            while (ch && ch != '\n')
                ch = *text++;
        } else {
            ++count;
            do {
                ch = *text++;
            } while (!(_CTYPE[ch + 1] & 1) && ch != '\r' && ch != END_MARK);
            if (ch == END_MARK)
                break;
            text[-1] = 0;
        }
    }
    return count;
}

/* EXPAND_RESPONSE_FILES: replaces every "@file" argument by the words of that file (see
   READ_RESPONSE_FILE) and updates *count and *arguments to the new vector. Does nothing when
   no argument starts with '@'. A missing response file is fatal. The first loop reads
   all files and counts the words; the second builds the new vector, taking pointers
   into the file texts. */
void far pascal EXPAND_RESPONSE_FILES(int far *count,char far * far * far *arguments)
{
    int total,original_count,handle;
    char far * far *original;
    char far * far *output;
    char far *text;
    struct LineBuffer far *first;
    struct LineBuffer far *last;
    struct LineBuffer far *node;
    register int value;
    register int index;
    original_count=*count;
    index=0;
    original=*arguments;
    while(index<original_count) {
        if((*original)[0]=='@') break;
        ++index;
        ++original;
    }
    if(index==original_count) return;
    first=last=0;
    total=original_count;
    while(index<original_count) {
        if((*original)[0]=='@') {
            --total;
            handle=RTL_OPEN(*original+1,0);
            if(handle<0) {
                OPTION_WARNING_LIMIT=OPTION_ERROR_LIMIT=0;
                REPORT_ERROR(MSG_COULD_NOT_FIND_FILE,*original+1);
                SHUTDOWN_HEAP_BANKS();
                EXIT(1);
            }
            total+=READ_RESPONSE_FILE(handle,&node);
            RTL_CLOSE(handle);
            if(last!=0) last->next=node;
            else first=node;
            last=node;
        }
        ++index;
        ++original;
    }
    original=*arguments;
    *count=total;
    *arguments=output=(char far * far *)MALLOC(total*sizeof(char far *));
    index=0;
    while(index<original_count) {
        if((*original)[0]=='@') {
            text=first->text;
            for(;;) {
                do { value=*text++; }
                while((_CTYPE[value+1]&1)!=0 || value=='\r' || value==0);
                if(value==END_MARK) break;
                if(value==';') {
                    while(value!=0 && value!='\n') value=*text++;
                } else {
                    *output++=text-1;
                    do { value=*text++; } while(value!=0 && value!=END_MARK);
                    if(value==END_MARK) { text[-1]=0;break; }
                }
            }
            first=first->next;
        } else *output++=*original;
        ++index;
        ++original;
    }
}

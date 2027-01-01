/* segment: 20 at 01BE */
/* in BCC: 48 at 0000 */
/* opts: -d -K -zALATE_CODE */
/* DRIVER.C: the files of the command line. An argument can have wildcards, and @file stands for the words in that file. */
#include "TREES.H"
#include "CPP.H"
#include "DIAG.H"
#include "FILES.H"
#include "INPUT.H"
#include "MEMORY.H"
#include "OPTIONS.H"
#include "RTL.H"
#ifdef BCC
#include "TOKEN.H"
#include "COMPILER.H"
void far pascal OUTPUT_CHAR(byte c);
#endif

#define TEXT_ERRORS_IN_COMPILE  0x1A
#define CHAR_COMMENT            ';'
#define TASM_STOPPED            11              /* the result of TASM when it gives up, perhaps after Ctrl-C */

/* the text of a response file. The words are cut out in place. */
struct ResponseFile {
    struct ResponseFile far *next;
    char far *text;
};

/* data of the compiler, for TLINK and TASM. CPP.EXE only sets some of it. */
#ifdef BCC
struct TasmOption far *TASM_OPTIONS = 0;
struct TasmOption far *LAST_TASM_OPTION = 0;

/* what a memory model is linked with */
struct ModelFiles { char near *startup, near *runtime, near *math; };
static struct ModelFiles DOS_FILES[] = {
    { "c0t.obj", "cs.lib", "maths.lib" },
    { "c0s.obj", "cs.lib", "maths.lib" },
    { "c0m.obj", "cm.lib", "mathm.lib" },
    { "c0c.obj", "cc.lib", "mathc.lib" },
    { "c0l.obj", "cl.lib", "mathl.lib" },
    { "c0h.obj", "ch.lib", "mathh.lib" },
};
static char near *STARTUP_SS_IS_DS[] = { "c0ft.obj", "c0fs.obj", "c0fm.obj", "c0fc.obj", "c0fl.obj", "c0fh.obj" };        /* -Fs */
static struct ModelFiles WINDOWS_FILES[] = {          /* the @ becomes w, or d for a DLL */
    { "c0@t.obj", "cs.lib", "mathws.lib" },
    { "c0@s.obj", "cs.lib", "mathws.lib" },
    { "c0@m.obj", "cm.lib", "mathwm.lib" },
    { "c0@c.obj", "cc.lib", "mathwc.lib" },
    { "c0@l.obj", "cl.lib", "mathwl.lib" },
    { "c0@h.obj", "ch.lib", "mathwh.lib" },
};
static char near *WINDOWS_RUNTIME[] = { "cws.lib", "cws.lib", "cwm.lib", "cwc.lib", "cwl.lib", "cwh.lib" };
#else
void far *TASM_OPTIONS = 0;
void far *LAST_TASM_OPTION = 0;
#endif
char far *ASSEMBLER_NAME = "tasm.exe";
char far *CONFIG_FILE_NAME = "turboc.cfg";
byte LINKER_SWITCHES[62] = {         /* a to z, A to Z and 0 to 9; /c and /x are on */
    0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1
};
char TOOL_VERSION[] = "``````TC3.00";
#ifdef BCC
static int LIBRARIES_GIVEN = 0;         /* there are names with .lib on the command line */
static byte DLL_MODEL[] = { MODEL_COMPACT, MODEL_COMPACT, MODEL_LARGE, MODEL_COMPACT, MODEL_LARGE, MODEL_HUGE };       /* a DLL has far data */

byte LINK_Y_SWITCHES[26];
byte LINK_T_SWITCHES[26];
#endif

long CURRENT_DATE;
long CURRENT_TIME;
unsigned COMPILE_FAILED;
unsigned BREAK_COUNTER;
struct FoundFile FOUND_FILE;
#ifdef BCC
extern int COMPILE_JMPBUF[];
extern struct Directory far *LIBRARY_DIRECTORIES;
int far pascal SET_JUMP(int far *buffer);
#endif

static int near pascal HANDLE_ONE_FILE(char far *path);
static void near pascal COMPILE_AND_REPORT(char far *path);
static int near pascal EXPAND_WILDCARDS(char far *path, int (near pascal *action)(char far *path));
static void near pascal STRIP_EXTENSION(char far *path);
#ifdef BCC
static void near pascal SLASHES_TO_BACKSLASHES(char far *path);
static int near pascal HAS_LIB_EXTENSION(char far *path);
static void near pascal FIND_FILE(char far *name, int here_first);
#endif

/* returns 1: go on with the next file */
static int near pascal HANDLE_ONE_FILE(char far *path)
{
    char extension[6];
    char name[10];
    byte saved;

    FNSPLIT(path, 0, 0, name, extension);
#ifdef BCC
    if (!STRING_COMPARE_NOCASE(extension, ".obj")) {
        STRIP_EXTENSION(path);
        if (!EXE_NAME) {
            EXE_NAME = MALLOC(STRING_LENGTH(path) + 1);
            STRING_COPY(EXE_NAME, path);
        }
    } else
#endif
    {
        WRITE_STDOUT_STRING(path);
        WRITE_STDOUT_STRING(":\r\n");
#ifdef BCC
        if (!STRING_COMPARE_NOCASE(extension, ".asm"))
            RUN_ASSEMBLER(path, 0, 1);
        else
#endif
        {
            saved = CPP_OPTION;
            if (!STRING_COMPARE_NOCASE(extension, ".cpp")) {
                CPP_OPTION |= 1;
                saved |= 2;
            }
            COMPILE_AND_REPORT(path);
            CPP_OPTION = saved;
        }
        STRIP_EXTENSION(path);
        if (!EXE_NAME) {
            EXE_NAME = MALLOC(STRING_LENGTH(name) + 1);
            STRING_COPY(EXE_NAME, name);
        }
    }
    return 1;
}

/* the path with another extension. Nothing in CPP.EXE calls it. */
char far *far pascal REPLACE_EXTENSION(char far *path, char far *extension)
{
    char far *copy;
    char drive[4];
    char name[10];
    char merged[82];
    char directory[68];

    FNSPLIT(path, drive, directory, name, 0);
    FNMERGE(merged, drive, directory, name, extension);
    copy = MALLOC(STRING_LENGTH(merged) + 1);
    STRING_COPY(copy, merged);
    return copy;
}

/* the name as it is when it has an extension, otherwise a copy with this one */
char far *far pascal ADD_DEFAULT_EXTENSION(char far *name, char far *extension)
{
    char far *copy;

    if (!(FNSPLIT(name, 0, 0, 0, 0) & HAS_EXTENSION)) {
        copy = MALLOC(STRING_LENGTH(name) + STRING_LENGTH(extension) + 1);
        STRING_COPY(copy, name);
        STRING_APPEND(copy, extension);
        name = copy;
    }
    return name;
}

void far pascal PROCESS_FILE_ARGUMENT(char far *path)
{
    int max_errors, max_warnings;

#ifdef BCC
    if (HAS_LIB_EXTENSION(path))
        return;
#endif
    path = ADD_DEFAULT_EXTENSION(path, DEFAULT_EXTENSION);
    if (EXPAND_WILDCARDS(path, HANDLE_ONE_FILE) < 0) {
        max_errors = MAX_ERRORS;
        max_warnings = MAX_WARNINGS;
        MAX_WARNINGS = MAX_ERRORS = 0;  /* so that this message does not end the program */
        REPORT_ERROR(MSG_FILE_NOT_FOUND, path);
        COMPILE_FAILED = 1;
        MAX_ERRORS = max_errors;
        MAX_WARNINGS = max_warnings;
    }
}

#ifdef BCC
/* runs TASM: with is_source for a file of the command line, otherwise for what the compiler has written, which is deleted after it */
void far pascal RUN_ASSEMBLER(char far *path, int delete_it, int is_source)
{
    char near *end;
    struct TasmOption far *option;
    char name[10];
    char arguments[130];
    char original[82];
    register char near *command = (char near *) arguments + 1;        /* the length goes before it */
    register char near *model;
    register int status;

    MESSAGE_FILE = 0;
    MESSAGE_LINE = 0;
    SLASHES_TO_BACKSLASHES(path);
    RTL_STRNCPY(original, path, 80);
    FNSPLIT(path, 0, 0, name, 0);
    STRIP_EXTENSION(path);
    STRING_COPY(command, path);
    if (OPTION_OVERLAY_CODE || WINDOWS_MODE)
        STRING_APPEND(command, "/o");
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
    STRING_APPEND(command, model);
    if (CALLING_CONVENTION == CALL_PASCAL)
        STRING_APPEND(command, "/D__PASCAL__ ");
    else if (CALLING_CONVENTION == CALL_FASTCALL)
        STRING_APPEND(command, "/D__FASTCALL__ ");
    else
        STRING_APPEND(command, "/D__CDECL__ ");
    STRING_APPEND(command, FLOAT_MODE == FLOAT_EMULATOR ? (char near *) "/e" : (char near *) "/r");
    if (OPTION_DEBUG && is_source)
        STRING_APPEND(command, "/zi");
    STRING_APPEND(command, "/ml");
    for (option = TASM_OPTIONS; option; option = option->next) {
        STRING_APPEND(command, " /");
        STRING_APPEND(command, option->text);
    }
    STRING_APPEND(command, " ,");
    if (!is_source && OPTION_OUTPUT_NAME) {
        SLASHES_TO_BACKSLASHES(OPTION_OUTPUT_NAME);
        STRING_APPEND(command, OPTION_OUTPUT_NAME);
    } else {
        end = command + STRING_LENGTH(command);
        SLASHES_TO_BACKSLASHES(OPTION_OUTPUT_DIR);
        STRING_APPEND(command, OPTION_OUTPUT_DIR);
        ADD_TRAILING_BACKSLASH(end);
        STRING_APPEND(command, name);
    }
    STRING_APPEND(command, "  ;");
    status = RUN(ASSEMBLER_NAME, arguments);
    if (status == TASM_STOPPED) {
        SHUTDOWN_MEMORY();
        EXIT(1);
    }
    if (status) {
        COMPILE_FAILED = 1;
        return;
    }
    if (delete_it)
        DELETE_FILE(original);
}
#endif

static void near pascal COMPILE_AND_REPORT(char far *path)
{
    int result;

    result = COMPILE_ONE_FILE(path);
    if (result || ERROR_COUNT) {
        RTL_DPRINTF(GET_TEXT(TEXT_ERRORS_IN_COMPILE), ERROR_COUNT);
        COMPILE_FAILED = 1;
    }
}

#ifdef BCC
static void near pascal PUT_TEXT(char far *text)
{
    while (*text)
        OUTPUT_CHAR(*text++);
}

static void near pascal SLASHES_TO_BACKSLASHES(char far *path)
{
    while (*path) {
        if (*path == '/')
            *path = '\\';
        path++;
    }
}

static void near pascal PUT_PATH(char far *path)
{
    if (path) {
        SLASHES_TO_BACKSLASHES(path);
        PUT_TEXT(path);
    }
}

/* the name of the object file of one file of the command line. Returns 1: go on with the next file */
static int near pascal PUT_OBJECT_NAME(char far *path)
{
    char extension[6];
    char name[10];

    FNSPLIT(path, 0, 0, name, extension);
    if (!STRING_COMPARE_NOCASE(extension, ".obj")) {
        STRIP_EXTENSION(path);
        PUT_TEXT("+\r\n");
        PUT_PATH(path);
    } else {
        PUT_TEXT("+\r\n");
        STRING_COPY(NUMBER_TEXT, OPTION_OUTPUT_DIR);
        ADD_TRAILING_BACKSLASH(NUMBER_TEXT);
        PUT_PATH(NUMBER_TEXT);
        PUT_PATH(name);
    }
    return 1;
}

void far pascal PUT_OBJECT_NAMES(char far *path)
{
    if (HAS_LIB_EXTENSION(path)) {
        LIBRARIES_GIVEN = 1;
        return;
    }
    path = ADD_DEFAULT_EXTENSION(path, DEFAULT_EXTENSION);
    EXPAND_WILDCARDS(path, PUT_OBJECT_NAME);
}

static int near pascal PUT_LIBRARY_NAME(char far *path)
{
    PUT_PATH(path);
    PUT_TEXT("+\r\n");
    return 1;
}

#define IS_OPTION(argument)     (*(argument) == '-' || *(argument) == '/')
/* -v, -Y and the like: whether there is no - after it */
#define TURNED_ON(argument, at) (!(argument)[at])

/* writes the answers for TLINK to turboc.$ln: the object files, the name of the program, the switches, the libraries, and for
   Windows the module definition file. A line that ends with + goes on in the next one. Returns 0 when there is nothing to link. */
int far pascal WRITE_LINKER_FILE(int argc, char far *far *argv)
{
    int first_argc;
    char far *far *first_argv;
    struct ModelFiles near *files;
    int written_overlay, written_debug;
    int changed;                        /* -v is not the same for all files */
    int windows_model;
    int is_dll;
    register int i;
    register int overlay;
    register int debug;

    if (SKIP_LINK || COMPILE_FAILED > 0)
        return 0;
    if (SET_JUMP(COMPILE_JMPBUF))
        return 0;
    i = CREATE_OUTPUT("turboc.$ln");
    if (i < 0)
        FATAL_EXIT(MSG_CANNOT_CREATE_LN);
    if (WINDOWS_MODE) {
        is_dll = WINDOWS_MODE == WIN_DLL || WINDOWS_MODE == WIN_DLL_EXPLICIT;
        files = WINDOWS_FILES + MEMORY_MODEL;
        files->startup[2] = is_dll ? 'd' : 'w';
    } else
        files = DOS_FILES + MEMORY_MODEL;
    if (SS_EQUALS_DS && !WINDOWS_MODE)
        FIND_FILE(STARTUP_SS_IS_DS[MEMORY_MODEL], 0);
    else
        FIND_FILE(files->startup, 0);
    PUT_PATH(NUMBER_TEXT);
    if (WINDOWS_MODE) {
        windows_model = MEMORY_MODEL;
        if (is_dll) {
            windows_model = DLL_MODEL[windows_model];
            files = WINDOWS_FILES + windows_model;
        }
    }
    first_argc = argc;
    first_argv = argv;
    changed = 0;
    written_debug = OPTION_DEBUG;
    while (argc > 0) {
        if (IS_OPTION(*argv) && (*argv)[1] == 'v' && (*argv)[2] != 'i') {
            debug = TURNED_ON(*argv, 2);
            changed |= debug != written_debug;
        }
        argv++;
        argc--;
    }
    argc = first_argc;
    argv = first_argv;
    debug = OPTION_DEBUG;
    written_debug = OPTION_DEBUG && !changed;
    written_overlay = 0;
    overlay = OVERLAID_PROGRAM;
    while (argc > 0) {
        if (IS_OPTION(*argv)) {
            if ((*argv)[1] == 'Y')
                overlay = TURNED_ON(*argv, 3);
            else if ((*argv)[2] != 'i')
                debug = TURNED_ON(*argv, 2);
        } else if (!HAS_LIB_EXTENSION(*argv)) {
            if (overlay != written_overlay || debug != written_debug) {
                PUT_TEXT("+\r\n");
                if (written_overlay != overlay) {
                    written_overlay = overlay;
                    PUT_TEXT(overlay ? "/o" : "/o-");
                }
                if (written_debug != debug) {
                    written_debug = debug;
                    PUT_TEXT(debug ? "/v+" : "/v-");
                }
            }
            PUT_OBJECT_NAMES(*argv);
        } else
            LIBRARIES_GIVEN = 1;
        argv++;
        argc--;
    }
    PUT_TEXT("\r\n");
    STRING_COPY(NUMBER_TEXT, OPTION_OUTPUT_DIR);
    ADD_TRAILING_BACKSLASH(NUMBER_TEXT);
    PUT_PATH(NUMBER_TEXT);
    PUT_PATH(EXE_NAME);
    PUT_TEXT("\r\n");
    if (changed)
        LINKER_SWITCHES['v' - 'a'] = 0;
    for (i = 0; i < 26; i++)
        if (LINKER_SWITCHES[i]) {
            OUTPUT_CHAR('/');
            OUTPUT_CHAR(i + 'a');
        }
    for (i = 0; i < 26; i++)
        if (LINKER_SWITCHES[i + 26]) {
            OUTPUT_CHAR('/');
            OUTPUT_CHAR(i + 'A');
        }
    for (i = 0; i < 10; i++)
        if (LINKER_SWITCHES[i + 52]) {
            OUTPUT_CHAR('/');
            OUTPUT_CHAR(i + '0');
        }
    for (i = 0; i < 26; i++)
        if (LINK_Y_SWITCHES[i]) {
            PUT_TEXT("/y");
            OUTPUT_CHAR(i + 'a');
        }
    if (WINDOWS_MODE && is_dll) {
        LINK_T_SWITCHES['w' - 'a'] = 0;
        PUT_TEXT("/Twd");
    }
    for (i = 0; i < 26; i++)
        if (LINK_T_SWITCHES[i]) {
            PUT_TEXT("/T");
            OUTPUT_CHAR(i + 'a');
        }
    PUT_TEXT("\r\n");
    if (LIBRARIES_GIVEN) {
        written_overlay = overlay = 0;
        debug = OPTION_DEBUG;
        while (first_argc > 0) {
            if (IS_OPTION(*first_argv)) {
                if ((*first_argv)[1] == 'Y')
                    overlay = TURNED_ON(*first_argv, 3);
                else if ((*first_argv)[2] != 'i')
                    debug = TURNED_ON(*first_argv, 2);
            } else if (HAS_LIB_EXTENSION(*first_argv)) {
                if (overlay != written_overlay || debug != written_debug) {
                    if (overlay != written_overlay) {
                        written_overlay = overlay;
                        PUT_TEXT(overlay ? "/o" : "/o-");
                    }
                    if (debug != written_debug) {
                        written_debug = debug;
                        PUT_TEXT(debug ? "/v+" : "/v-");
                    }
                    PUT_TEXT("+\r\n");
                }
                FIND_FILE(*first_argv, 1);
                if (EXPAND_WILDCARDS(NUMBER_TEXT, PUT_LIBRARY_NAME) < 0)
                    PUT_LIBRARY_NAME(NUMBER_TEXT);
            }
            first_argv++;
            first_argc--;
        }
        if (written_overlay)
            PUT_TEXT("/o-+\r\n");
    }
    if (OPTION_OVERLAY_CODE) {
        FIND_FILE("OVERLAY.LIB", 0);
        PUT_PATH(NUMBER_TEXT);
        PUT_TEXT("+\r\n");
    }
    if (WINDOWS_MODE) {
        FIND_FILE("IMPORT.LIB", 0);
        PUT_PATH(NUMBER_TEXT);
        PUT_TEXT("+\r\n");
        if (FLOAT_MODE) {
            FIND_FILE(files->math, 0);
            PUT_PATH(NUMBER_TEXT);
            PUT_TEXT("+\r\n");
        }
        FIND_FILE(WINDOWS_RUNTIME[windows_model], 0);
        PUT_PATH(NUMBER_TEXT);
    } else if (FLOAT_MODE) {
        if (FLOAT_MODE == FLOAT_EMULATOR)
            FIND_FILE("EMU.LIB", 0);
        else
            FIND_FILE("FP87.LIB", 0);
        PUT_PATH(NUMBER_TEXT);
        PUT_TEXT("+\r\n");
        FIND_FILE(files->math, 0);
        PUT_PATH(NUMBER_TEXT);
        PUT_TEXT("+\r\n");
    }
    if (!WINDOWS_MODE) {
        FIND_FILE(files->runtime, 0);
        PUT_PATH(NUMBER_TEXT);
    }
    if (WINDOWS_MODE) {
        PUT_TEXT("\r\n");
        if (MODULE_DEFINITION_FILE)
            PUT_PATH(MODULE_DEFINITION_FILE);
        else if (EXE_NAME) {
            STRING_COPY(NUMBER_TEXT, REPLACE_EXTENSION(EXE_NAME, ".def"));
            SLASHES_TO_BACKSLASHES(NUMBER_TEXT);
            if (FILE_TIME(NUMBER_TEXT)) {
                PUT_TEXT(NUMBER_TEXT);
                PUT_TEXT("\r\n");
            }
        }
    }
    CLOSE_OUTPUT();
    return 1;
}

static int near pascal HAS_LIB_EXTENSION(char far *path)
{
    char extension[6];
    int parts;

    parts = FNSPLIT(path, 0, 0, 0, extension);
    return (parts & HAS_EXTENSION) && !STRING_COMPARE_NOCASE(extension, ".lib") ? 1 : 0;
}
#endif

/* calls action for every file, with the path in small letters. Returns -1 when there is none, 0 when action returned 0, else 1 */
static int near pascal EXPAND_WILDCARDS(char far *path, int (near pascal *action)(char far *path))
{
    char drive[4];
    char far *letter;
    char merged[82];
    char directory[68];

    if (FINDFIRST(path, &FOUND_FILE, 0) < 0)
        return -1;
    FNSPLIT(path, drive, directory, 0, 0);
    do {
        FNMERGE(merged, drive, directory, FOUND_FILE.name, 0);
        letter = merged;
        while (*letter) {
            *letter = TOLOWER(*letter);
            letter++;
        }
        if (!action(merged))
            return 0;
    } while (FINDNEXT(&FOUND_FILE) >= 0);
    return 1;
}

static void near pascal STRIP_EXTENSION(char far *path)
{
    if (FNSPLIT(path, 0, 0, 0, 0) & HAS_EXTENSION)
        *STRING_FIND_LAST_CHAR(path, '.') = 0;
}

void far pascal FATAL_EXIT(int message)
{
    MAX_WARNINGS = MAX_ERRORS = 0;
    REPORT_ERROR(message);
    EXIT(1);
}

/* DOS looks for Ctrl-Break when it is called; this calls it now and then */
void far pascal CHECK_CTRL_BREAK(void)
{
    BREAK_COUNTER++;
    if (BREAK_COUNTER > 200) {
        DOS_CALL_AH(DOS_INPUT_STATUS, 0, 0);
        BREAK_COUNTER = 0;
    }
}

#ifdef BCC
/* leaves the path of a file for the linker in NUMBER_TEXT: in the directories of -L, or the bare name when it is not there */
static void near pascal FIND_FILE(char far *name, int here_first)
{
    struct Directory far *directory;

    if (name[1] == ':' || name[0] == '\\' || name[0] == '/') {
        STRING_COPY(NUMBER_TEXT, name);
        return;
    }
    if (here_first && FILE_EXISTS(name)) {
        STRING_COPY(NUMBER_TEXT, name);
        return;
    }
    for (directory = LIBRARY_DIRECTORIES; directory; directory = directory->next) {
        STRING_COPY(NUMBER_TEXT, directory->path);
        STRING_APPEND(NUMBER_TEXT, name);
        if (FILE_EXISTS(NUMBER_TEXT))
            return;
    }
    STRING_COPY(NUMBER_TEXT, name);
}
#endif

/* reads the file, cuts it into words and returns their number. A word that begins with ; begins a comment. */
static unsigned near pascal READ_RESPONSE_FILE(int handle, struct ResponseFile far *far *result)
{
    register int c;
    register unsigned count;
    struct ResponseFile far *file;
    char far *text;

    *result = file = MALLOC(sizeof(struct ResponseFile));
    count = RTL_LSEEK(handle, 0L, 2);
    RTL_LSEEK(handle, 0L, 0);
    text = MALLOC(count + 1);
    RTL_READ(handle, text, count);
    text[count] = CHAR_EOF;
    file->text = text;
    count = 0;
    for (;;) {
        do
            c = *text++;
        while ((CHAR_TYPES[c] & CT_SPACE) || c == '\r' || c == 0);
        if (c == CHAR_EOF)
            break;
        if (c == CHAR_COMMENT) {
            while (c && c != '\n')
                c = *text++;
        } else {
            count++;
            do
                c = *text++;
            while (!(CHAR_TYPES[c] & CT_SPACE) && c != '\r' && c != CHAR_EOF);
            if (c == CHAR_EOF)
                break;
            text[-1] = 0;
        }
    }
    return count;
}

/* puts the words of the response files into the place of the arguments with @ */
void far pascal EXPAND_RESPONSE_FILES(int far *count, char far *far *far *arguments)
{
    int old_count, handle;
    char far *far *old;
    char far *far *new;
    char far *text;
    struct ResponseFile far *first;
    struct ResponseFile far *last;
    struct ResponseFile far *file;
    register int total;
    register int i;
    register int c;

    old_count = *count;
    i = 0;
    old = *arguments;
    while (i < old_count) {
        if ((*old)[0] == '@')
            break;
        i++;
        old++;
    }
    if (i == old_count)
        return;
    first = last = 0;
    total = old_count;
    while (i < old_count) {
        if ((*old)[0] == '@') {
            total--;
            handle = RTL_OPEN(*old + 1, 0);
            if (handle < 0) {
                MAX_WARNINGS = MAX_ERRORS = 0;
                REPORT_ERROR(MSG_FILE_NOT_FOUND, *old + 1);
                SHUTDOWN_MEMORY();
                EXIT(1);
            }
            total += READ_RESPONSE_FILE(handle, &file);
            RTL_CLOSE(handle);
            if (last)
                last->next = file;
            else
                first = file;
            last = file;
        }
        i++;
        old++;
    }
    old = *arguments;
    *count = total;
    *arguments = new = MALLOC(total * sizeof(char far *));
    i = 0;
    while (i < old_count) {
        if ((*old)[0] == '@') {
            text = first->text;
            for (;;) {
                do
                    c = *text++;
                while ((CHAR_TYPES[c] & CT_SPACE) || c == '\r' || c == 0);
                if (c == CHAR_EOF)
                    break;
                if (c == CHAR_COMMENT) {
                    while (c && c != '\n')
                        c = *text++;
                } else {
                    *new++ = text - 1;
                    do
                        c = *text++;
                    while (c && c != CHAR_EOF);
                    if (c == CHAR_EOF) {
                        text[-1] = 0;
                        break;
                    }
                }
            }
            first = first->next;
        } else
            *new++ = *old;
        i++;
        old++;
    }
}

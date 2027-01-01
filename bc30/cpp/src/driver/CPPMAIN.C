/* segment: 1 at 0377 */
/* in BCC: 2 at 0000 */
/* opts: -B -d */
/* CPPMAIN.C: main, the ways out of the program, and a few helpers. In the compiler also the start of TASM and TLINK. */
#include "TREES.H"
#include "CPP.H"
#include "DIAG.H"
#include "MEMORY.H"
#include "FILES.H"
#include "OPTIONS.H"
#ifdef BCC
#include "RTL.H"
#include "COMPILER.H"
#endif

#define FP_OFF(pointer)         ((unsigned) (pointer))

void cdecl __int__(int number);

typedef char far *far *ArgVector;

/* set by the start-up code */
extern byte EXTENDER_MODE;              /* which DOS extender runs the program */
#define MODE_OS286      8               /* probably the one of A.I. Architects: its DOS calls are made directly */
void far C0_INT_DISPATCH_HANDLER(void);
void far cdecl EXIT_TO_DOS(int status);

#define VECTOR_DISPATCH 0x18
#define VECTOR_CTRL_C   0x23

#ifdef BCC
static long unused_1;
#else
static char unused_8[8];                /* variables of the compiler */
#endif
void far *SAVED_INT18_VECTOR;
#ifdef BCC
static long unused_2;
#endif
extern long CURRENT_DATE, CURRENT_TIME;
extern int COMPILE_FAILED;
#ifdef BCC
extern int ENVIRONMENT_SEGMENT;
#endif

/* numbers for GET_TEXT */
#define TEXT_BANNER     0x16
#define TEXT_COPYRIGHT  0x17
#define TEXT_MEMORY     0x18
#define TEXT_GP_FAULT   0x19
#define TEXT_USAGE      0x21

void far *far pascal RTL_GETVECT(int number);
void far pascal RTL_SETVECT(int number, void far *handler);
void far pascal RTL_GETDATE(long far *date);
void far pascal RTL_GETTIME(long far *time);
int far pascal RTL_WRITE(int handle, char far *text, unsigned length);
int far pascal RTL_TOUPPER(int c);
unsigned far pascal STRING_LENGTH(char far *text);
void far pascal YOMINITEMSHEAP(long unused, int pages);

void far cdecl hook_ctrl_c(int, int);
void far cdecl restore_ctrl_c(int, int);
void far cdecl hook_critical_error(int, int);
void far cdecl restore_critical_error(int, int);
void far cdecl hook_fault(void);
void far cdecl restore_fault(void);


void far pascal EXIT(int status);
void far pascal WRITE_STDOUT_STRING(char far *text);
static void far pascal PRINT_USAGE_AND_EXIT(void);

static void near pascal SET_VECTOR(int number, void far *handler)
{
    if (EXTENDER_MODE != MODE_OS286) {
        RTL_SETVECT(number, handler);
        return;
    }
    asm push ax
    asm push dx
    _AX = _DS;
    asm push ds
    _DX = FP_OFF(handler);
    _DS = FP_SEG(handler);
    _AL = number;
    _AH = 0x25;
    __int__(0x21);
    asm pop ax
    _DS = _AX;
    asm pop dx
    asm pop ax
}

static void far *near pascal GET_VECTOR(int number)
{
    if (EXTENDER_MODE != MODE_OS286)
        return RTL_GETVECT(number);
    _AL = number;
    _AH = 0x35;
    __int__(0x21);
    return (void _es *) _BX;
}

/* the carry flag tells DOS to stop the program */
static void far pascal _loadds CTRL_C_HANDLER(void)
{
    SET_VECTOR(VECTOR_DISPATCH, SAVED_INT18_VECTOR);
#ifdef BCC
    DISCARD_OUTPUT();
#endif
    asm stc
}

void far pascal EXIT(int status)
{
    restore_ctrl_c(0, 0);
    restore_critical_error(0, 0);
    restore_fault();
    if (HEAP_STARTED)
        SHUTDOWN_MEMORY();
    SET_VECTOR(VECTOR_DISPATCH, SAVED_INT18_VECTOR);
    EXIT_TO_DOS(status);
}

void far cdecl gpfault(void)
{
    WRITE_STDOUT_STRING(GET_TEXT(TEXT_GP_FAULT));
    CTRL_C_HANDLER();
    EXIT(0x100);
}

void far pascal EXIT_INTERRUPTED(void)
{
    CTRL_C_HANDLER();
    EXIT(0x100);
}

void far cdecl main(int argc, ArgVector argv)
{
#ifdef BCC
    int first_argc;
    ArgVector first_argv;
#endif
    byte debug_info;
    unsigned long available;

    WRITE_STDOUT_STRING(GET_TEXT(TEXT_BANNER));
    WRITE_STDOUT_STRING("3.00");
    WRITE_STDOUT_STRING(GET_TEXT(TEXT_COPYRIGHT));
    if (argc == 1)
        PRINT_USAGE_AND_EXIT();
    SAVED_INT18_VECTOR = GET_VECTOR(VECTOR_DISPATCH);
    SET_VECTOR(VECTOR_DISPATCH, C0_INT_DISPATCH_HANDLER);
    RTL_GETDATE(&CURRENT_DATE);
    RTL_GETTIME(&CURRENT_TIME);
    hook_ctrl_c(0, 0);
    hook_critical_error(0, 0);
    hook_fault();
    INIT_MEMORY_MANAGER(argc, argv);
    EXPAND_RESPONSE_FILES(&argc, &argv);
    READ_CONFIG_AND_ARGS(argc, argv);
    if (OPTION_EMS_PAGES >= 0)
        YOMINITEMSHEAP(0, OPTION_EMS_PAGES);
#ifdef BCC
    if (OPTION_OUTPUT_NAME) {
        char near *extension = !COMPILE_VIA_ASSEMBLY && ASSEMBLY_OUTPUT ? ".asm" : ".obj";

        OPTION_OUTPUT_NAME = ADD_DEFAULT_EXTENSION(OPTION_OUTPUT_NAME, extension);
    }
#else
    if (OPTION_OUTPUT_NAME)
        OPTION_OUTPUT_NAME = ADD_DEFAULT_EXTENSION(OPTION_OUTPUT_NAME, ".i");
#endif
    if (OVERLAID_PROGRAM && !OPTION_OVERLAY_CODE)
        OPTION_OVERLAY_CODE = 1;
    REVERSE_DIRECTORY_LISTS();
    for (argc--, argv++; argc > 0 && (**argv == '-' || **argv == '/' || **argv == '+'); argv++, argc--)
        ;                               /* the options before the files were read above */
    if (argc == 0)
        FATAL_EXIT(MSG_NO_FILE_NAMES);
#ifdef BCC
    first_argc = argc;
    first_argv = argv;
#endif
    debug_info = OPTION_DEBUG;
    while (argc > 0) {
        if (**argv != '-' && **argv != '/')
            PROCESS_FILE_ARGUMENT(*argv);
        else if ((*argv)[1] == 'v')
            APPLY_OPTION(*argv + 1, PASS_OTHERS);
        argv++;
        argc--;
    }
    OPTION_DEBUG = debug_info;
    available = FREE_MEMORY();
    if (MIN_FREE_MEMORY > available)
        MIN_FREE_MEMORY = available;
#ifdef BCC
    if (WRITE_LINKER_FILE(first_argc, first_argv)) {
        int status;

        SHUTDOWN_MEMORY();
        status = RUN("tlink.exe", " @turboc.$ln");
        DELETE_FILE("turboc.$ln");
        if (status >= 1)
            COMPILE_FAILED = 1;
    } else
        SHUTDOWN_MEMORY();
#else
    SHUTDOWN_MEMORY();
#endif
    RTL_DPRINTF(GET_TEXT(TEXT_MEMORY), MIN_FREE_MEMORY);
    EXIT(COMPILE_FAILED != 0);
}

#ifdef BCC
/* what DOS wants to start a program */
struct ExecBlock {
    unsigned environment;
    char far *command_tail;
    void far *first_fcb;
    void far *second_fcb;
};

int far pascal RTL_EXEC(char far *path, int function, struct ExecBlock far *block);

/* the high byte of a program's result says how it ended */
#define ENDED_BY        0xFF00
#define ENDED_BY_CTRL_C 0x100
#define ENDED_BY_ERROR  0x200           /* a device error */

/* runs a program from the current directory or PATH and returns its result. The arguments begin with a byte for their length. */
int far pascal RUN(char far *program, char far *arguments)
{
    char far *path;
    struct ExecBlock block;
    register int status;

    *arguments = STRING_LENGTH(arguments + 1);
    RTL_MEMSET(&block, 0, sizeof(block));
    block.environment = ENVIRONMENT_SEGMENT;
    block.command_tail = arguments;
    block.first_fcb = 0;
    block.second_fcb = 0;
    path = RTL_SEARCHPATH(program);
    if (!path) {
        MAX_WARNINGS = MAX_ERRORS = 0;
        REPORT_ERROR(MSG_CANNOT_EXECUTE, program);
        EXIT(1);
    }
    LEND_MEMORY();
    SET_VECTOR(VECTOR_DISPATCH, SAVED_INT18_VECTOR);
    status = RTL_EXEC(path, 0, &block);
    SET_VECTOR(VECTOR_DISPATCH, C0_INT_DISPATCH_HANDLER);
    TAKE_MEMORY_BACK();
    if ((status & ENDED_BY) == ENDED_BY_CTRL_C || (status & ENDED_BY) == ENDED_BY_ERROR) {
        SHUTDOWN_MEMORY();
        EXIT(1);
    }
    if (status < 0) {
        MAX_WARNINGS = MAX_ERRORS = 0;
        REPORT_ERROR(MSG_CANNOT_EXECUTE, program);
        SHUTDOWN_MEMORY();
        EXIT(1);
    }
    return status;
}
#endif

void far pascal WRITE_STDOUT_STRING(char far *text)
{
    RTL_WRITE(1, text, STRING_LENGTH(text));
}

static void far pascal PRINT_USAGE_AND_EXIT(void)
{
    WRITE_STDOUT_STRING(GET_TEXT(TEXT_USAGE));
    EXIT_TO_DOS(0);
}

void far pascal RTL_STRUPR(char far *text)
{
    if (!text)
        return;
    while (*text) {
        *text = RTL_TOUPPER((byte) *text);
        text++;
    }
}

int far pascal FILE_EXISTS(char far *name)
{
    struct FoundFile found;

    if (FINDFIRST(name, &found, 0) == 0)
        return 1;
    return 0;
}

/* segment: 1 at 0377 */
/* in BCC: 2 at 0000 */
/* opts: -B */
/* CPPMAIN.C: main, the ways out of the program, and a few helpers */
#include "TREES.H"
#include "CPP.H"
#include "DIAG.H"
#include "MEMORY.H"
#include "FILES.H"
#include "OPTIONS.H"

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

static char unused_8[8];                /* variables of the compiler */
void far *SAVED_INT18_VECTOR;
extern long CURRENT_DATE, CURRENT_TIME;
extern int COMPILE_FAILED;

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
    if (OPTION_OUTPUT_NAME)
        OPTION_OUTPUT_NAME = ADD_DEFAULT_EXTENSION(OPTION_OUTPUT_NAME, ".i");
    if (OVERLAID_PROGRAM && !OPTION_OVERLAY_CODE)
        OPTION_OVERLAY_CODE = 1;
    REVERSE_DIRECTORY_LISTS();
    for (argc--, argv++; argc > 0 && (**argv == '-' || **argv == '/' || **argv == '+'); argv++, argc--)
        ;                               /* the options before the files were read above */
    if (argc == 0)
        FATAL_EXIT(MSG_NO_FILE_NAMES);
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
    SHUTDOWN_MEMORY();
    RTL_DPRINTF(GET_TEXT(TEXT_MEMORY), MIN_FREE_MEMORY);
    EXIT(COMPILE_FAILED != 0);
}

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

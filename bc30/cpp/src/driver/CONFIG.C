/* segment: 8 at 1595 */
/* in BCC: 34 at 0000 */
/* opts: -d -K */
/* CONFIG.C: the configuration file and the options of the command line.
   -I and -L of the command line are read first, so that their directories are searched first; then the configuration file, from the
   current directory or the one that the program is in; then the other options of the command line. */
#include "TREES.H"
#include "CPP.H"
#include "DIAG.H"
#include "INPUT.H"
#include "MEMORY.H"
#include "OPTIONS.H"
#include "RTL.H"
#ifdef BCC
#include "COMPILER.H"
#endif

/* numbers for GET_TEXT */
#define TEXT_COMMAND_LINE       2
#define TEXT_CONFIG_FILE        3

extern char far *CONFIG_FILE_NAME;
char far *CONFIG_TEXT;
char far *CONFIG_POINTER;               /* the next character of it */
extern int ENVIRONMENT_SEGMENT;

#define MAX_WORD        128

#ifdef BCC
static char DEFAULT_HEADER_FILE[] = "BCDEF.SYM";
#endif

static int near pascal READ_CONFIG_WORD(char far *to, int limit);
static void near pascal BAD_OPTION(char far *where, char far *option);

void far pascal READ_CONFIG_AND_ARGS(register int argc, char far *far *argv)
{
    char far *far *argument;
    char drive[4];
    unsigned size;
    int name_given;
    char far *environment;
    char far *option;
    char word[130];
    char directory[68];
    char path[82];
    int left;
    int handle;
    int result;

    RESET_WARNINGS_TO_DEFAULT();
    environment = 0;
    left = DOS_CALL_AH(DOS_GET_VERSION, 0, 0) & 0xFF;
    if (left >= 3) {
        /* from DOS 3 on the program's own path stands behind the environment, after another 0 and a word */
        environment = (char far *) ((long) ENVIRONMENT_SEGMENT << 16);
        while (*environment) {
            while (*++environment)
                ;
            ++environment;
        }
        environment += 3;
        FNSPLIT(environment, drive, directory, 0, 0);
    }
#ifdef BCC
    /* the precompiled headers go into the current directory or, when they are already there, into the program's own */
    HEADER_FILE_NAME = DEFAULT_HEADER_FILE;
    /* match: this is HEADER_FILE_NAME, but Borland's code takes only the segment from there, and the offset of the text again */
    if (!FILE_EXISTS((char _seg *) HEADER_FILE_NAME + (char near *) DEFAULT_HEADER_FILE) && environment) {
        FNMERGE(NUMBER_TEXT, drive, directory, DEFAULT_HEADER_FILE, 0);
        HEADER_FILE_NAME = MALLOC(STRING_LENGTH(NUMBER_TEXT) + 1);
        STRING_COPY(HEADER_FILE_NAME, NUMBER_TEXT);
    }
#endif
    ON_COMMAND_LINE = 0;
    name_given = 0;
    argument = argv + 1;
    for (left = argc - 1; left > 0 && (**argument == '-' || **argument == '/' || **argument == '+'); left--) {
        if (**argument == '+') {
            CONFIG_FILE_NAME = MALLOC(STRING_LENGTH(*argument));
            STRING_COPY(CONFIG_FILE_NAME, *argument + 1);
            name_given = 1;
        } else if (!APPLY_OPTION(*argument + 1, PASS_DIRECTORIES))
            BAD_OPTION(GET_TEXT(TEXT_COMMAND_LINE), *argument);
        argument++;
    }
    handle = RTL_OPEN(CONFIG_FILE_NAME, 0);
    if (handle < 0) {
        if (name_given) {
            MAX_ERRORS = 0;
            REPORT_ERROR(MSG_FILE_NOT_FOUND, CONFIG_FILE_NAME);
            SHUTDOWN_MEMORY();
            EXIT(1);
        } else if (environment) {
            FNMERGE(path, drive, directory, CONFIG_FILE_NAME, 0);
            handle = RTL_OPEN(path, 0);
        }
    }
    if (handle >= 0) {
        size = RTL_LSEEK(handle, 0L, 2);
        RTL_LSEEK(handle, 0L, 0);
        CONFIG_POINTER = CONFIG_TEXT = HEAP_ALLOC(size + 1);
        RTL_READ(handle, CONFIG_TEXT, size);
        RTL_CLOSE(handle);
        CONFIG_TEXT[size] = CHAR_EOF;
        while ((result = READ_CONFIG_WORD(word, MAX_WORD)) != -1) {
            if (result == 0 || (word[0] != '-' && word[0] != '/') || !APPLY_OPTION(word + 1, PASS_ALL)) {
                HEAP_FREE(CONFIG_TEXT);
                BAD_OPTION(GET_TEXT(TEXT_CONFIG_FILE), word);
            }
        }
        HEAP_FREE(CONFIG_TEXT);
    }
    ON_COMMAND_LINE = 1;
    argc--;
    argv++;
    while (argc > 0) {
        if (**argv == '-' || **argv == '/') {
            if (!APPLY_OPTION(*argv + 1, PASS_OTHERS))
                BAD_OPTION(GET_TEXT(TEXT_COMMAND_LINE), *argv);
        } else if (**argv != '+')
            break;
        argv++;
        argc--;
    }
    /* between the names of files only these options are allowed */
    while (argc > 0) {
        if (**argv == '-' || **argv == '/') {
            option = *argv + 1;
            if (option[0] == 'Y' && option[1] == 'o' && (option[2] == 0 || (option[2] == '-' && option[3] == 0)))
                OPTION_OVERLAY_CODE = 1;
            else if (STRING_COMPARE(option, "v") && STRING_COMPARE(option, "v-") && STRING_COMPARE(option, "vi") &&
                     STRING_COMPARE(option, "vi-"))
                BAD_OPTION(GET_TEXT(TEXT_COMMAND_LINE), *argv);
        }
        argv++;
        argc--;
    }
    SKIP_LINK |= ASSEMBLY_OUTPUT;
    ASSEMBLY_OUTPUT |= COMPILE_VIA_ASSEMBLY;
    SAVE_WARNINGS_AS_DEFAULT();
}

/* returns -1 at the end of the text, 0 when the word is too long, else 1. A word that begins with ; begins a comment */
static int near pascal READ_CONFIG_WORD(char far *to, int limit)
{
    register int c;

    for (;;) {
        do
            c = *CONFIG_POINTER++;
        while ((CHAR_TYPES[c] & CT_SPACE) || c == '\r');
        if (c == 0 || c == CHAR_EOF)
            return -1;
        if (c == ';') {
            while (c && c != '\n' && c != CHAR_EOF)
                c = *CONFIG_POINTER++;
            if (c == CHAR_EOF)
                CONFIG_POINTER--;
        } else
            break;
    }
    do {
        if (--limit == 0) {
            *to = 0;
            return 0;
        }
        *to++ = c;
        c = *CONFIG_POINTER++;
    } while (!(CHAR_TYPES[c] & CT_SPACE) && c && c != '\r' && c != CHAR_EOF);
    if (c == CHAR_EOF)
        CONFIG_POINTER--;
    *to = 0;
    return 1;
}

static void near pascal BAD_OPTION(char far *where, char far *option)
{
    MAX_ERRORS = 0;
    REPORT_ERROR(MSG_BAD_OPTION, where, option);
    SHUTDOWN_MEMORY();
    EXIT(1);
}

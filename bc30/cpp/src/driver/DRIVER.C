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

#define TEXT_ERRORS_IN_COMPILE  0x1A
#define CHAR_COMMENT            ';'

/* the text of a response file. The words are cut out in place. */
struct ResponseFile {
    struct ResponseFile far *next;
    char far *text;
};

/* data of the compiler, for TLINK and TASM. CPP.EXE only sets some of it. */
void far *LINK_FILES = 0;
void far *LAST_LINK_FILE = 0;
char far *ASSEMBLER_NAME = "tasm.exe";
char far *CONFIG_FILE_NAME = "turboc.cfg";
byte LINKER_SWITCHES[62] = {         /* a to z, A to Z and 0 to 9; /c and /x are on */
    0, 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1
};
char TOOL_VERSION[] = "``````TC3.00";

long CURRENT_DATE;
long CURRENT_TIME;
int COMPILE_FAILED;
unsigned BREAK_COUNTER;
struct FoundFile FOUND_FILE;

static int near pascal PREPROCESS_ONE_FILE(char far *path);
static void near pascal COMPILE_AND_REPORT(char far *path);
static int near pascal EXPAND_WILDCARDS(char far *path, int (near pascal *action)(char far *path));
static void near pascal STRIP_EXTENSION(char far *path);

/* returns 1: go on with the next file */
static int near pascal PREPROCESS_ONE_FILE(char far *path)
{
    char extension[6];
    char name[10];
    byte saved;

    FNSPLIT(path, 0, 0, name, extension);
    WRITE_STDOUT_STRING(path);
    WRITE_STDOUT_STRING(":\r\n");
    saved = CPP_OPTION;
    if (!STRING_COMPARE_NOCASE(extension, ".cpp")) {
        CPP_OPTION |= 1;
        saved |= 2;
    }
    COMPILE_AND_REPORT(path);
    CPP_OPTION = saved;
    STRIP_EXTENSION(path);
    if (!EXE_NAME) {
        EXE_NAME = MALLOC(STRING_LENGTH(name) + 1);
        STRING_COPY(EXE_NAME, name);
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

    path = ADD_DEFAULT_EXTENSION(path, DEFAULT_EXTENSION);
    if (EXPAND_WILDCARDS(path, PREPROCESS_ONE_FILE) < 0) {
        max_errors = MAX_ERRORS;
        max_warnings = MAX_WARNINGS;
        MAX_WARNINGS = MAX_ERRORS = 0;  /* so that this message does not end the program */
        REPORT_ERROR(MSG_FILE_NOT_FOUND, path);
        COMPILE_FAILED = 1;
        MAX_ERRORS = max_errors;
        MAX_WARNINGS = max_warnings;
    }
}

static void near pascal COMPILE_AND_REPORT(char far *path)
{
    int result;

    result = COMPILE_ONE_FILE(path);
    if (result || ERROR_COUNT) {
        RTL_DPRINTF(GET_TEXT(TEXT_ERRORS_IN_COMPILE), ERROR_COUNT);
        COMPILE_FAILED = 1;
    }
}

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

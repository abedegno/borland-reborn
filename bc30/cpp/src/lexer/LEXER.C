/* segment: 4 at 0000 */
/* in BCC: 20 at 0000 */
/* in the IDE: 149 at 0000 */
/* opts: -d -b- */
/* LEXER.C: the files and texts that are read, numbers, strings and characters, some of the directives, and lines of the source
   in the output. The scanner itself is written in assembler. */
#define LEXER_C
#include "TREES.H"
#include "CPP.H"
#include "RTL.H"
#include "MEMORY.H"
#include "OPTIONS.H"
#include "DIAG.H"
#include "INPUT.H"
#include "EXPRPARS.H"
#ifdef BCC
#include "COMPILER.H"
#endif
#ifdef IDE
#include "DECL.H"
void far pascal RTL_STRUPR(char far *text);
void far pascal INIT_PEEK(void);
#include "DEBUGEXP.H"
#endif

#define TEXT_END        (NUMBER_TEXT + TEXT_SIZE)

byte far *MARK_POINTER;                 /* these without a remark belong to SCANNER.ASM or are in the headers */
struct Input far *MARK_INPUT;
int (far pascal *NEXT_TOKEN)(void);
unsigned NAME_LIMIT_WORD;
unsigned BODY_LENGTH;
static char unused_4[4];                /* static char unused_...: variables of the compiler that CPP.EXE does not use */
#ifndef IDE
static char unused_10[10];
#endif
NAME FOUND_NAME;
unsigned long LINE_POSITION;            /* in the source file, where the line begins */
NAME BLANK_NAME, TEMPORARY_NAME, MAIN_NAME, TEMPLATE_NAME, THUNK_NAME;
unsigned NAME_SUM;
unsigned NAME_LENGTH;
char near *TEXT_POINTER;
#ifdef BCC
int BODY_STREAM, TEMPLATE_STREAM;         /* tokens that were put aside */
#endif
struct Input far *FILE_INPUT;
struct Condition far *CONDITIONS;
struct Token TOKEN;
struct Token NEXT_ONE;                  /* a token that was read too early */
byte far *INPUT_POINTER;
unsigned INPUT_LIMIT;
#ifndef IDE
int ASSEMBLY_OUTPUT_TOO;
#endif
int DIRECTIVE;
char far *LITERAL_SOURCE;               /* the string comes from here, not from the file: the text of a macro argument */
int WIDE_CONSTANT;                      /* L before the apostrophe */
struct Input far *FREE_MACRO_INPUTS;    /* for use again */
#ifdef IDE
int LINES_COMPILED;                     /* for the window that shows how far the compiler is */
#endif
struct Input far *INPUT;
#ifndef BCC
int AT_OUTPUT_START;                    /* no line has been written yet */
#endif
int LITERAL_IN_LINE;                    /* the line that READ_LINE_TEXT read has L"" or L'' */
unsigned ECHO_LINE;
int ECHO_HANDLE;
long ECHO_POSITION;                     /* where the file has to be put back */
int ECHO_CHAR_KEPT, ECHO_CHAR;
extern char NAME_BUFFER[];
extern struct date CURRENT_DATE;        /* when the program was started */
extern struct time CURRENT_TIME;

/* the source in the output, as comments: BCC needs it for -S */

static byte INFINITY[10] = { 0, 0, 0, 0, 0, 0, 0, 0x80, 0xFF, 0x7F };
#ifndef BCC
static int PREVIOUS_LITERAL_CHAR = 0;
#endif

int far pascal FILE_NUMBER(char far *name);
void far pascal OUTPUT_TEXT(char far *text);
void far pascal OUTPUT_CHAR(char c);

void far pascal INIT_INPUT(void)
{
    INIT_SCANNER();
    INPUT = 0;
    FILE_INPUT = 0;
    FREE_MACRO_INPUTS = 0;
    CONDITIONS = 0;
    LITERAL_SOURCE = 0;
    TOKEN.kind = NEXT_ONE.kind = TOK_NONE;
#ifdef BCC
    INIT_TOKEN_STREAMS();
    BODY_STREAM = NEW_TOKEN_STREAM(1);
    TEMPLATE_STREAM = NEW_TOKEN_STREAM(1);
#else
    AT_OUTPUT_START = 1;
#endif
}

/* adds a character to the text; one that could be a mark in a macro gets a mark before it */
void far pascal EMIT_CHAR(int c)
{
    if (TEXT_POINTER < TEXT_END - 2) {
        if ((c & 0x80) && (byte) c != CHAR_SEPARATOR)
            *TEXT_POINTER++ = CHAR_LITERAL;
        *TEXT_POINTER++ = c;
    }
    *TEXT_POINTER = 0;
}

/* goes on with the text around this one */
static void near pascal LEAVE_INPUT(void)
{
    struct Input far *outer = INPUT->outer;

    INPUT = outer;
    INPUT_POINTER = outer->buffer + outer->position;
    INPUT_LIMIT = (unsigned) outer->buffer + outer->length;
}

/* at the end of a file or text: returns 0 when it was the last one. quiet: an open #if is no error */
int far pascal POP_INPUT(int quiet)
{
    struct Condition far *condition;
    struct Input far *input, far *outer;

    if (INPUT == 0)
        return 0;
    switch (INPUT->kind) {
    case INPUT_TEXT:
    case INPUT_MACRO:
        LEAVE_INPUT();
        return 1;
    }
    input = INPUT;
    if (CONDITIONS) {
        if (!quiet)
            REPORT_ERROR(MSG_EOF_IN_CONDITIONAL, CONDITIONS->line);
        while (CONDITIONS) {
            condition = CONDITIONS;
            CONDITIONS = CONDITIONS->outer;
            HEAP_FREE(condition);
        }
    }
    RTL_CLOSE(INPUT->kind);
    CONDITIONS = input->outer_conditions;
    outer = INPUT->outer;
    if (outer == 0)
        return 0;
#ifdef BCC
    CURRENT_LINE = input->outer_line;
    if (!quiet && (OPTION_LINE_NUMBERS || ASSEMBLY_OUTPUT || OPTION_DEBUG))
        CURRENT_FILE = REUSE_FILE_NUMBER(input->outer_file);
    else
        CURRENT_FILE = input->outer_file;
    TOKEN.file = CURRENT_FILE;
    MESSAGE_LINE = CURRENT_LINE;
#else
    MESSAGE_LINE = CURRENT_LINE = input->outer_line;
#endif
    MESSAGE_FILE = input->outer_name;
    outer = INPUT;
    LEAVE_INPUT();
    HEAP_FREE(outer);
    for (FILE_INPUT = INPUT; FILE_INPUT && FILE_INPUT->kind == INPUT_TEXT; FILE_INPUT = FILE_INPUT->outer)
        ;
    SHOW_NEW_FILE();
#ifdef BCC
    if (INPUT->outer == 0 && !quiet)
        REPLAY_HEADER();
#endif
    return 1;
}

static void near pascal ENTER_INPUT(struct Input far *input)
{
    SI_DI_CHANGE();
    asm les di, input
    PUSH_INPUT();
}

/* reads a text before going on with the present one */
void far pascal READ_TEXT(char far *text)
{
    struct Input far *input = HEAP_ALLOC(TEXT_INPUT_SIZE);

    input->kind = INPUT_TEXT;
    input->position = 0;
    input->buffer = text;
    input->length = STRING_LENGTH(text);
    ENTER_INPUT(input);
}

/* closes the outermost file that is open, to have a handle for another one; REOPEN_INPUT opens it again */
int far pascal CLOSE_OUTER_FILE(void)
{
    struct Input far *input = INPUT;
    struct Input far *file = 0;

    while (input) {
        int kind = input->kind;

        if (kind >= 0 && kind < INPUT_TEXT)
            file = input;
        input = input->outer;
    }
    if (file) {
        RTL_CLOSE(file->kind);
        file->kind = -1;
        return 1;
    }
    return 0;
}

static int near pascal OPEN_SOURCE(char far *name);

void far pascal REOPEN_INPUT(void)
{
    long position;

    INPUT->kind = OPEN_SOURCE(MESSAGE_FILE);
    position = INPUT->length + INPUT->file_position;
    RTL_LSEEK(INPUT->kind, position, 0);
}

static int near pascal OPEN_SOURCE(char far *name)
{
    int handle;
#ifdef IDE
    unsigned segment = FP_SEG(name);
#endif

    do
#ifdef IDE
        handle = IDE_OPEN(&segment, (unsigned) name, 0);
#else
        handle = RTL_OPEN(name, 0);
#endif
    while (handle == -1 && RTL_ERRNO == ERR_TOO_MANY_FILES && CLOSE_OUTER_FILE());
    return handle;
}

int far pascal OPEN_INPUT_FILE(char far *name)
{
    struct Input far *input;
    int handle;

    handle = OPEN_SOURCE(name);
    if (handle == -1)
        return 0;
    input = HEAP_ALLOC(sizeof(struct Input));
    input->kind = handle;
    input->length = 0;
    input->buffer = input->data;
    input->position = 0;
    ENTER_INPUT(input);
    FILE_INPUT = input;
    input->outer_name = MESSAGE_FILE;
    input->outer_line = CURRENT_LINE;
    input->outer_conditions = CONDITIONS;
    CONDITIONS = 0;
    input->file_position = 0;
    MESSAGE_FILE = KEEP_ALLOC(STRING_LENGTH(name) + 1, KEEP_FILE_NAME);
    STRING_COPY(MESSAGE_FILE, name);
    CURRENT_LINE = 0;
    READ_TEXT("\n");                    /* so that a # on the first line stands after the end of a line */
    SHOW_NEW_FILE();
    input->outer_file = CURRENT_FILE;   /* bug: POP_INPUT does not put it back */
    CURRENT_FILE = FILE_NUMBER(MESSAGE_FILE);
    return 1;
}

/* the next character of a string or character constant, or -1 at its end. In a string \ stays as it is. */
int far pascal READ_LITERAL_CHAR(int quote)
{
    int c, value, count, too_large;

    SI_DI_CHANGE();
    for (;;) {
        too_large = 0;
        c = GET_CHAR();
#ifdef BCC
        if (c == CHAR_EOF || c == '\n' || c == '\r') {
            REPORT_ERROR(MSG_UNTERMINATED_STRING);
            UNGET_CHAR();
            return -1;
        }
#endif
        if (c == quote)
            return -1;
#ifdef BCC
        if (c == '\\') {
#else
        if (c == '\\' && quote == '\'') {
#endif
            c = GET_CHAR();
            switch (c) {
            case CHAR_EOF:
                REPORT_ERROR(MSG_UNTERMINATED_STRING);
                return -1;
            case 'a':
                return 7;
            case 't':
                return 9;
            case 'n':
                return 10;
            case 'b':
                return 8;
            case 'r':
                return 13;
            case 'f':
                return 12;
            case 'v':
                return 11;
            case 'x':
                c = GET_CHAR();
                if (!(CHAR_TYPES[c] & CT_HEX_DIGIT)) {
                    UNGET_CHAR();
                    return 'x';
                }
                value = 0;
                for (count = 1;; count++) {
                    value <<= 4;
                    if (CHAR_TYPES[c] & CT_DIGIT)
                        value += c - '0';
                    else
                        value += TOLOWER(c) - ('a' - 10);
                    if (!too_large && value > KIND_RANGE(TK_UCHAR).maximum) {
                        MESSAGE_LINE = TOKEN.line;
                        SET_MESSAGE_COLUMN();
                        REPORT_ERROR(MSG_CONSTANT_TOO_LARGE);
                        too_large = 1;
                        value = 0;
                    }
                    c = GET_CHAR();
                    if (!(CHAR_TYPES[c] & CT_HEX_DIGIT)) {
                        UNGET_CHAR();
                        if (count > 3)
                            REPORT_WARNING(MSG_HEX_TOO_LONG);
                        return value;
                    }
                }
            case '\n':
            case '\r':
                END_LINE(c);
                break;
            case '0':
            case '1':
            case '2':
            case '3':
            case '4':
            case '5':
            case '6':
            case '7':
                value = 0;
                for (count = 0; count < 3; count++) {
                    value = value * 8 + c - '0';
                    if (!too_large && value > KIND_RANGE(TK_UCHAR).maximum) {
                        MESSAGE_LINE = TOKEN.line;
                        SET_MESSAGE_COLUMN();
                        REPORT_ERROR(MSG_CONSTANT_TOO_LARGE);
                        too_large = 1;
                        value = 0;
                    }
                    c = GET_CHAR();
                    if (c < '0' || c > '7')
                        break;
                }
                if (quote == '\'' && c != '\'') {       /* bug: says that '\1a' has too many characters */
                    MESSAGE_LINE = TOKEN.line;
                    SET_MESSAGE_COLUMN();
                    REPORT_ERROR(MSG_CHAR_CONSTANT_LENGTH);
                }
                UNGET_CHAR();
                return value;
            default:
                return c;
            }
        } else
            return c;
    }
}

int far pascal IS_INFINITE(void far *real)
{
    byte far *infinity;
    byte far *p = real;

    for (infinity = INFINITY; infinity < INFINITY + 10; infinity++, p++)
        if (*infinity != *p)
            break;
    if (infinity >= INFINITY + 10)
        return 1;
    return 0;
}

/* the value of the number in the text; base is 0 for a floating one. TOKEN.type was set from its last letters. */
int far pascal CONVERT_NUMBER(int base)
{
    char near *text;
    unsigned digit;
    int type;

    TEXT_POINTER = NUMBER_TEXT;
    if (base == 0) {
        RTL_SCAN_LDOUBLE(NUMBER_TEXT, TOKEN.value.real);
        if (TOKEN.type == TK_FLOAT)
            RTL_LDOUBLE_ROUND_TO_FLOAT(TOKEN.value.real);
        else if (TOKEN.type == TK_DOUBLE)
            RTL_LDOUBLE_ROUND_TO_DOUBLE(TOKEN.value.real);
        if (LANGUAGE == LANG_ANSI && IS_INFINITE(TOKEN.value.real)) {
            REPORT_ERROR(MSG_CONSTANT_TOO_LARGE);
            RTL_MEMSET(TOKEN.value.real, 0, 10);
        }
        return TOK_FLOAT_CONST;
    }
    TOKEN.value.number = 0;
    if (base == 16)
        text = NUMBER_TEXT + 2;
    else
        text = NUMBER_TEXT;
    for (; *text; text++) {
        digit = TOLOWER((byte) *text);
        if (digit == 'l' || digit == 'u')
            break;
        if (CHAR_CLASSES[digit] == CHC_LETTER)
            digit += 10 - 'a';
        else
            digit -= '0';
        TOKEN.value.number = TOKEN.value.number * base + digit;
    }
    type = TOKEN.type;
    switch (type) {
    case TK_INT:
        if (base == 10) {
            if (TOKEN.value.number > KIND_RANGE(TK_LONG).maximum)
                TOKEN.type = TK_ULONG;
            else if (TOKEN.value.number > KIND_RANGE(TK_INT).maximum)
                TOKEN.type = TK_LONG;
        } else {
            if (TOKEN.value.number > KIND_RANGE(TK_LONG).maximum)
                TOKEN.type = TK_ULONG;
            else if (TOKEN.value.number > KIND_RANGE(TK_UINT).maximum)
                TOKEN.type = TK_LONG;
            else if (TOKEN.value.number > KIND_RANGE(TK_INT).maximum)
                TOKEN.type = TK_UINT;
        }
        break;
    case TK_UINT:
        if (TOKEN.value.number > KIND_RANGE(TK_UINT).maximum)
            TOKEN.type = TK_ULONG;
        break;
    case TK_LONG:
        if (TOKEN.value.number > KIND_RANGE(TK_LONG).maximum)
            TOKEN.type = TK_ULONG;
    }
    if (TOKEN.type >= TK_LONG && type < TK_LONG)
        REPORT_WARNING(MSG_CONSTANT_IS_LONG);
    return TOK_INT_CONST;
}

#ifdef BCC
#include "STRINGS.INC"
#endif

/* gives the characters of a string, with its quotes, to emit. Returns 0 when it has no end. */
int far pascal COPY_LITERAL(int quote, void (far pascal *emit)(int), int diagnose)
{
    int c;

    emit(quote);
    if (LITERAL_SOURCE) {
        int inside;
        char far *source;
        int c;

        inside = 0;
        for (source = LITERAL_SOURCE; *source; source++) {
            c = (byte) *source;
            if (c == CHAR_EOF)
                break;
            if (c == CHAR_NO_EXPAND || c == CHAR_SEPARATOR)
                continue;
            if (c == '"') {
                inside = 1 - inside;
                emit('\\');
            } else if (c == '\\' && inside)
                emit('\\');
            else if (c == CHAR_LITERAL)
                c = (byte) *++source;
            emit(c);
        }
        emit(quote);
        LITERAL_SOURCE = 0;
        return 1;
    }
    for (;;) {
        c = GET_CHAR();
        if (c == quote) {
            emit(c);
            return 1;
        }
        switch (c) {
        case '\\':
            c = GET_CHAR();
            if (c != '\r' && c != '\n') {
                emit('\\');
                emit(c);
            } else
                END_LINE(c);
            break;
        case CHAR_EOF:
        case '\n':
        case '\r':
            if (diagnose) {
                REPORT_ERROR(MSG_UNTERMINATED_STRING);
                emit(quote);
            }
            UNGET_CHAR();
            return 0;
        default:
            emit(c);
        }
    }
}

/* the next character of the string that is being read, or -1 */
int far pascal READ_STRING_CHAR(void)
{
    int c;

    if (LITERAL_SOURCE) {
        int inside = 0;

        while ((byte) *LITERAL_SOURCE == CHAR_NO_EXPAND || (byte) *LITERAL_SOURCE == CHAR_SEPARATOR)
            LITERAL_SOURCE++;
        c = (byte) *LITERAL_SOURCE;
        if (c == CHAR_LITERAL) {
            LITERAL_SOURCE++;
            c = (byte) *LITERAL_SOURCE;
#ifdef BCC
        } else if (c == '\\') {
            if (!inside)
                c = (byte) UNESCAPE(&LITERAL_SOURCE);
            else if ((byte) LITERAL_SOURCE[1] == inside)
                inside = 0;
#endif
        } else if (c == CHAR_EOF || c == 0) {
            LITERAL_SOURCE = 0;
            return -1;
        } else if (c == '"' || c == '\'') {
            if (!inside)
                inside = c;
            else if (inside == c)
                inside = 0;
        }
        LITERAL_SOURCE++;
    } else
        c = READ_LITERAL_CHAR('"');
    return c;
}

/* a character constant, after the apostrophe. CPP reads it twice: into the text first, and from there for its value. */
int far pascal READ_CHAR_CONSTANT(void)
{
    int c;
    union { char bytes[4]; int word; long number; } value;
    int count;

#ifndef BCC
    TEXT_POINTER = NUMBER_TEXT;
    EMIT_CHAR('\'');
    for (;;) {
        c = GET_CHAR();
        EMIT_CHAR(c);
        if (c == CHAR_EOF || c == '\r' || c == '\n') {
            REPORT_ERROR(MSG_UNTERMINATED_STRING);
            TOKEN.value.number = 0;
            return TOK_INT_CONST;
        }
        if (c == '\\')
            EMIT_CHAR(GET_CHAR());
        else if (c == '\'')
            break;
    }
    TEXT_POINTER = NUMBER_TEXT;
    READ_TEXT(NUMBER_TEXT + 1);
#endif
    value.word = 0;
    for (count = 0; (c = READ_LITERAL_CHAR('\'')) != -1; count++)
        if (count < 2)
            value.bytes[count] = c;
    if (count > 2 || count == 0)
        REPORT_ERROR(MSG_CHAR_CONSTANT_LENGTH);
    if (count == 1) {
        TOKEN.kind = TOK_CHAR_CONST;
        if (UNSIGNED_CHAR)
            value.number = (byte) value.bytes[0];
        else
            value.number = value.bytes[0];
    }
    TOKEN.value.number = TRUNCATE_CONSTANT(value.word, TK_INT);
    if ((CPLUSPLUS || WIDE_CONSTANT) && count == 1)
        TOKEN.type = CHAR_TYPE->kind;
    else
        TOKEN.type = TK_INT;
    return count == 1 ? TOK_CHAR_CONST : TOK_INT_CONST;
}

/* the string after the * of a pointer that is based on it */
char far *far pascal READ_BASE_NAME(void)
{
    char far *name;
    char near *start = TEXT_POINTER;
    register int length = 0;            /* nobody reads it */
    register int c;

    while ((c = READ_LITERAL_CHAR('"')) != -1) {
        length++;
        EMIT_CHAR(c);
    }
    EMIT_CHAR(';');
    name = KEEP_ALLOC(STRING_LENGTH(start) + 1, KEEP_BASE_NAME);
    STRING_COPY(name, start);
    TEXT_POINTER = start;
    return name;
}

void far pascal PUSH_CONDITION(int state)
{
    struct Condition far *condition = HEAP_ALLOC(sizeof(struct Condition));

    condition->outer = CONDITIONS;
    CONDITIONS = condition;
    condition->state = state;
    condition->line = CURRENT_LINE;
}

/* goes over the lines of a group that is not used, to its #endif, #else or true #elif; DIRECTIVE says which.
   allowed: there can be an #else or #elif. skip: but the lines after it are not used either. */
void far pascal SKIP_GROUP(int allowed, int skip)
{
    int c, depth, line;
    long value;

    SI_DI_CHANGE();
    line = CURRENT_LINE;
    depth = 0;
    for (;;) {
        c = SKIP_BLANKS(GET_CHAR());
        if (c == CHAR_EOF) {
            REPORT_ERROR(MSG_EOF_IN_CONDITIONAL, line);
            return;
        }
        if (c == '#') {
            READ_DIRECTIVE(0);
            if (DIRECTIVE == DIR_IF || DIRECTIVE == DIR_IFDEF || DIRECTIVE == DIR_IFNDEF)
                depth++;
            else if (DIRECTIVE == DIR_ENDIF) {
                if (LANGUAGE == LANG_ANSI)
                    CHECK_LINE_END(' ');
                depth--;
            } else if (DIRECTIVE == DIR_ELSE) {
                if (LANGUAGE == LANG_ANSI)
                    CHECK_LINE_END(' ');
                if (depth == 0) {
                    if (allowed) {
                        if (!skip)
                            depth--;
                        else
                            allowed = 0;
                    } else
                        REPORT_ERROR(MSG_MISPLACED_ELSE);
                }
            } else if (DIRECTIVE == DIR_ELIF) {
                if (depth == 0) {
                    if (!allowed)
                        REPORT_ERROR(MSG_MISPLACED_ELIF);
                    else if (!skip) {
                        if (PARSE_CONSTANT_EXPR(CONST_DIRECTIVE, &value) && value)
                            break;
                        continue;
                    }
                }
            }
            c = GET_CHAR();
        }
        SKIP_LINE(c);
        c = GET_CHAR();
        if (depth < 0)
            break;
        if (c == '\n' || c == '\r')
            END_LINE(c);
    }
    UNGET_CHAR();
}

/* the expression after #if */
int far pascal READ_CONDITION(void)
{
    long value;

    if (PARSE_CONSTANT_EXPR(CONST_DIRECTIVE, &value) && value)
        return 1;
    return 0;
}

/* #include, from the first character of the name on */
void far pascal DIRECTIVE_INCLUDE(int c)
{
    register char near *text;
    char near *end;
    int delimiter, length;
    register char near *name;

    TEXT_POINTER = NUMBER_TEXT;
    if (c == '<' || c == '"') {
        NUMBER_TEXT[0] = 0;
        if (c == '<')
            delimiter = '>';
        else
            delimiter = '"';
        do {
#ifdef BCC
            if (TEXT_POINTER < TEXT_END - 2) {
                *TEXT_POINTER++ = c;
                *TEXT_POINTER = 0;
            }
#else
            EMIT_CHAR(c);
#endif
            c = GET_CHAR();
        } while (c != CHAR_EOF && c != '\n' && c != '\r' && c != delimiter);
        if (c == delimiter) {
            EMIT_CHAR(c);
            c = ' ';
        }
        TEXT_POINTER = NUMBER_TEXT;
        CHECK_LINE_END(c);
    } else {
        UNGET_CHAR();
        _BL = 1;
        READ_LINE_TEXT();
    }
    text = TRIM_TEXT();
    end = text + STRING_LENGTH(text) - 1;
    if (*text != '"' && *text != '<') {
        REPORT_ERROR(MSG_BAD_FILE_NAME, (char far *) "include");
        return;
    }
    if (*text == '"' && *end != '"' || *text == '<' && *end != '>') {
        REPORT_ERROR(MSG_NO_FILE_NAME_END);
        return;
    }
    delimiter = (byte) *text;
    text++;
    *end = 0;
    length = STRING_LENGTH(text);
    if (length > 80) {
        REPORT_ERROR(MSG_FILE_NAME_TOO_LONG);
        return;
    }
    name = NAME_BUFFER - (length + 1);
    STRING_COPY(name, text);
#ifdef IDE
    RTL_STRUPR(name);
#endif
    STRING_COPY(NUMBER_TEXT, name);
    if (delimiter == '"' || name[1] == ':' || *name == '/' || *name == '\\' || *INCLUDE_GIVEN == 0) {
        if (OPEN_INPUT_FILE(name)) {
#ifdef BCC
            RECORD_SOURCE_NAME();
#endif
            return;
        }
    }
    if (!OPEN_INCLUDE_FILE(name))
        REPORT_ERROR(MSG_CANNOT_OPEN_INCLUDE, (char far *) name);
#ifdef BCC
    RECORD_SOURCE_NAME();
#endif
}

/* #line: a number, and perhaps a name in quotes */
void far pascal DIRECTIVE_LINE(void)
{
    byte near *text, near *end;
    unsigned line;

    LITERAL_IN_LINE = 0;
    TEXT_POINTER = NUMBER_TEXT;
    _BL = 1;
    READ_LINE_TEXT();
    TEXT_POINTER = NUMBER_TEXT;
    text = TRIM_TEXT();
    line = 0;
    if (!(CHAR_TYPES[*text] & CT_DIGIT) || LITERAL_IN_LINE) {
        REPORT_ERROR(MSG_BAD_DIRECTIVE, (char far *) "line");
        return;
    }
    while (CHAR_TYPES[*text] & CT_DIGIT) {
        line = line * 10 + *text - '0';
        text++;
    }
    while (*text == ' ')
        text++;
    if (*text) {
        end = text + STRING_LENGTH(text) - 1;
        if (*text != '"' || *end != '"') {
            REPORT_ERROR(MSG_BAD_FILE_NAME, (char far *) "line");
            return;
        }
        text++;
        *end = 0;
        if (STRING_COMPARE_NOCASE(MESSAGE_FILE, text)) {
            MESSAGE_FILE = HEAP_ALLOC(STRING_LENGTH(text) + 1);
            STRING_COPY(MESSAGE_FILE, text);
        }
    }
    MESSAGE_LINE = CURRENT_LINE = line - 1;
    SHOW_NEW_FILE();
}

/* #error: stops with the rest of the line as the message */
void far pascal DIRECTIVE_ERROR(int c)
{
    char far *text;

    TEXT_POINTER = NUMBER_TEXT;
    *TEXT_POINTER = 0;
    while (c != CHAR_EOF && c != '\n' && c != '\r') {
        EMIT_CHAR(c);
        c = GET_CHAR();
        if (c == '\\') {
            c = GET_CHAR();
            if (c == '\n' || c == '\r') {
                END_LINE(c);
                c = GET_CHAR();
            } else
                EMIT_CHAR('\\');
        }
    }
    TEXT_POINTER = NUMBER_TEXT;
    text = HEAP_ALLOC(STRING_LENGTH(TEXT_POINTER) + 1);
    STRING_COPY(text, TEXT_POINTER);
    REPORT_FATAL(MSG_ERROR_DIRECTIVE, text);
}

/* numbers for EXPAND_PREDEFINED */
#define MACRO_STDC      1
#define MACRO_FILE      2
#define MACRO_LINE      3
#define MACRO_DATE      4
#define MACRO_TIME      5
#define MACRO_CPLUSPLUS 6

#ifdef IDE
#define TEXT_MONTHS     0x16
#else
#define TEXT_MONTHS     0x20            /* a list for GET_LISTED_TEXT */
#endif

/* the first character of the text of a macro that the scanner knows; the others are then read like the file, or like a string */
int far pascal EXPAND_PREDEFINED(int macro)
{
    char far *text;
    char far *p;
    char buffer[16];
    char near *start;

    switch (macro) {
    case MACRO_STDC:
        return '1';
    case MACRO_FILE:
        start = TEXT_POINTER;
#ifdef IDE
        if (COMPILER_USE == USE_EXPRESSION)
            *start = 0;
        else
#endif
        for (p = MESSAGE_FILE; *p; p++) {
            if (*p == '\\')
                EMIT_CHAR('\\');
            EMIT_CHAR((byte) *p);
        }
        text = HEAP_ALLOC(STRING_LENGTH(start) + 1);
        STRING_COPY(text, start);
        TEXT_POINTER = start;
        LITERAL_SOURCE = text;
        break;
    case MACRO_LINE:
        RTL_ITOA10(CURRENT_LINE, NAME_BUFFER);
        READ_TEXT(NAME_BUFFER + 1);
        return (byte) NAME_BUFFER[0];
    case MACRO_DATE:
        RTL_MEMMOVE(buffer, GET_LISTED_TEXT(TEXT_MONTHS, CURRENT_DATE.da_mon - 1), 3);
        buffer[3] = ' ';
        buffer[4] = CURRENT_DATE.da_day / 10 + '0';
        buffer[5] = CURRENT_DATE.da_day % 10 + '0';
        buffer[6] = ' ';
        RTL_ITOA10(CURRENT_DATE.da_year, buffer + 7);
        text = HEAP_ALLOC(STRING_LENGTH(buffer) + 1);
        STRING_COPY(text, buffer);
        LITERAL_SOURCE = text;
        break;
    case MACRO_TIME:
        buffer[0] = CURRENT_TIME.ti_hour / 10 + '0';
        buffer[1] = CURRENT_TIME.ti_hour % 10 + '0';
        buffer[2] = ':';
        buffer[3] = CURRENT_TIME.ti_min / 10 + '0';
        buffer[4] = CURRENT_TIME.ti_min % 10 + '0';
        buffer[5] = ':';
        buffer[6] = CURRENT_TIME.ti_sec / 10 + '0';
        buffer[7] = CURRENT_TIME.ti_sec % 10 + '0';
        buffer[8] = 0;
        text = HEAP_ALLOC(STRING_LENGTH(buffer) + 1);
        STRING_COPY(text, buffer);
        LITERAL_SOURCE = text;
        break;
    case MACRO_CPLUSPLUS:
        return CPLUSPLUS + '0';
    }
    return '"';
}

/* a word that begins with c and can have @ and $ in it, as in assembler */
int far pascal READ_ASM_NAME(int c)
{
    int left, next;
    char near *p;

    p = TEXT_POINTER = NUMBER_TEXT;
    left = NAME_LIMIT;
    do {
        *p++ = c;
        c = GET_CHAR();
        left--;
    } while (left != 0 && (CHAR_CLASSES[c] == CHC_LETTER || CHAR_CLASSES[c] == CHC_DIGIT || c == '@' || c == '$'));
    *p = 0;
    while (CHAR_CLASSES[c] == CHC_LETTER || CHAR_CLASSES[c] == CHC_DIGIT || c == '$' || c == '@')
        c = GET_CHAR();
    UNGET_CHAR();
    _SI = (unsigned) TEXT_POINTER;
    FIND_NAME();
    next = EXPAND_NAME();
    if (!next)
        next = GET_CHAR();
    return next;
}

#ifdef BCC
#include "PRAGMA.INC"
#else
/* #pragma goes to the output as it is */
void far pascal DIRECTIVE_PRAGMA(int c)
{
    OUTPUT_TEXT("#pragma ");
    while (c != '\n' && c != '\r' && c != CHAR_EOF) {
        OUTPUT_CHAR(c);
        c = GET_CHAR();
    }
    UNGET_CHAR();
}

void far pascal BEGIN_OUTPUT_LINE(void)
{
    char number[12];

    if (!AT_OUTPUT_START) {
        OUTPUT_CHAR('\r');
        OUTPUT_CHAR('\n');
    }
    AT_OUTPUT_START = 0;
    if (OPTION_LINE_INFO) {
        OUTPUT_TEXT(MESSAGE_FILE);
        OUTPUT_CHAR(' ');
        RTL_ITOA10(CURRENT_LINE, number);
        OUTPUT_TEXT(number);
        OUTPUT_TEXT(": ");
    }
}

/* the same as READ_STRING_CHAR, but the quote of \" is not the end */
int far pascal NEXT_LITERAL_CHAR(void)
{
    int c = READ_STRING_CHAR();

    if (c == -1 && PREVIOUS_LITERAL_CHAR == '\\')
        c = '"';
    PREVIOUS_LITERAL_CHAR = PREVIOUS_LITERAL_CHAR == '\\' ? ' ' : c;
    return c;
}

#endif

#ifdef IDE
/* an expression of the debugger: its text becomes the input, and the first token is read */
void far pascal BEGIN_EXPRESSION_TEXT(char far *text)
{
    struct Input far *input;

    COMPILER_USE = USE_EXPRESSION;
    INIT_INPUT();
    INIT_PEEK();
    input = EXPRESSION_ALLOC(EXPRESSION_INPUT_SIZE);
    input->kind = INPUT_EXPRESSION;
    input->length = STRING_LENGTH(text);
    input->buffer = text;
    input->position = 0;
    input->outer_name = 0;
    input->outer_line = 0;
    input->outer_conditions = 0;
    INPUT = 0;
    ENTER_INPUT(input);
    FILE_INPUT = input;
    MESSAGE_FILE = 0;
    CURRENT_LINE = 0;
    MESSAGE_LINE = 0;
    input->file_position = 0;
    IMPLICIT_FUNCTION_TYPE = MAKE_FUNCTION_TYPE(BASIC_TYPES[TK_INT], 0, 0, FF_NO_PROTOTYPE);
    NEXT_TOKEN();
}

/* more_follows: a comma can come after the expression, and then what the debugger is to do with it */
EXPR far pascal PARSE_EXPRESSION_TEXT(char far *text, int more_follows)
{
    EXPR expr;

    BEGIN_EXPRESSION_TEXT(text);
    expr = PARSE_EXPRESSION(more_follows ? EXPR_NO_COMMA : EXPR_ANY);
    if (TOKEN.kind != TOK_EOF && (!more_follows || TOKEN.kind != TOK_COMMA))
        REPORT_ERROR(MSG_EXPRESSION_SYNTAX);
    return expr;
}
#endif

/* the next line to write out is at this place of the file; only the file that is being read can be used */
void far pascal BEGIN_ECHO(unsigned line, int file, long position)
{
    ECHO_LINE = line - 1;
    if (CURRENT_FILE == file)
        ECHO_HANDLE = FILE_INPUT->kind;
    else
        ECHO_HANDLE = 0;
    ECHO_POSITION = RTL_LSEEK(ECHO_HANDLE, 0L, 1);
    if (RTL_LSEEK(ECHO_HANDLE, position, 0) == -1)
        ECHO_HANDLE = 0;
    ECHO_CHAR_KEPT = 0;
}

static int near pascal READ_ECHO_CHAR(void)
{
    int c;
#ifdef IDE
    unsigned segment = FP_SEG(&c);
#endif

    if (ECHO_CHAR_KEPT) {
        ECHO_CHAR_KEPT = 0;
        return ECHO_CHAR;
    }
#ifdef IDE
    if (IDE_READ(ECHO_HANDLE, &segment, (unsigned) &c, 1) == 1)
#else
    if (RTL_READ(ECHO_HANDLE, &c, 1) == 1)
#endif
        return c & 0xFF;
    return CHAR_EOF;
}

static void near pascal KEEP_ECHO_CHAR(int c)
{
    ECHO_CHAR_KEPT = 1;
    ECHO_CHAR = c;
}

/* writes out the lines up to this one */
void far pascal ECHO_LINES(unsigned limit)
{
    int c, count;

    if (ECHO_HANDLE == 0 || ECHO_LINE >= limit)
        return;
    OUTPUT_TEXT("   ;\t\r\n");
    while (ECHO_LINE < limit) {
        count = 0;
        OUTPUT_TEXT("   ;\t");
        for (;;) {
            c = READ_ECHO_CHAR();
            if (c == '\r') {
                c = READ_ECHO_CHAR();
                if (c != '\n')
                    KEEP_ECHO_CHAR(c);
                break;
            } else if (c == '\n') {
                c = READ_ECHO_CHAR();
                if (c != '\r')
                    KEEP_ECHO_CHAR(c);
                break;
            } else if (c == CHAR_EOF) {
                ECHO_LINE = limit - 1;
                break;
            } else if (count < 128) {
                OUTPUT_CHAR(c);
                count++;
            }
        }
        OUTPUT_TEXT("\r\n");
        ECHO_LINE++;
    }
    OUTPUT_TEXT("   ;\t\r\n");
}

void far pascal END_ECHO(void)
{
    if (ECHO_HANDLE)
        RTL_LSEEK(ECHO_HANDLE, ECHO_POSITION, 0);
}

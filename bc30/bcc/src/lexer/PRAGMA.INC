/* PRAGMA.INC: the part of LEXER.C for #pragma. CPP.EXE only copies the line. Each of these functions gets the first character after
   the name of the pragma, and returns the one where the rest of the line begins. */

#define AT_LINE_END(c)  ((c) == '\n' || (c) == '\r' || (c) == CHAR_EOF)
#define IS_WORD(c)      ((CHAR_TYPES[c] & CT_ALNUM) || (c) == '_')

/* ANSI C says that an unknown pragma is no error */
static void near pascal REPORT_PRAGMA_ERROR(int message, char far *text)
{
    if (LANGUAGE != LANG_ANSI)
        REPORT_ERROR(message, text);
}

/* #pragma warn -xxx, +xxx or .xxx, which puts the warning back to what the command line says */
static int near pascal PRAGMA_WARN(int c)
{
    int sign;
    struct Warning far *warning;
    int i;

    if (c != '-' && c != '+' && c != '.') {
        REPORT_PRAGMA_ERROR(MSG_BAD_DIRECTIVE, "pragma");
        return c;
    }
    sign = c;
    c = SKIP_BLANKS(' ');
    if (!(CHAR_TYPES[c] & CT_LETTER)) {
        REPORT_PRAGMA_ERROR(MSG_BAD_DIRECTIVE, "pragma");
        return c;
    }
    c = READ_WORD_AGAIN();
    for (i = 0, warning = WARNINGS; warning->letters[0]; warning++, i++)
        if (warning->letters[0] == NAME_BUFFER[0] && warning->letters[1] == NAME_BUFFER[1] && warning->letters[2] == NAME_BUFFER[2]) {
            if (sign == '.')
                WARNING_ENABLED[i] = warning->on;
            else if (sign == '+')
                WARNING_ENABLED[i] = 1;
            else
                WARNING_ENABLED[i] = 0;
        }
    if (INPUT->outer)
        SAVE_WARNING_SWITCH(NAME_BUFFER, sign);
    if (!warning)                       /* never: an unknown name is no error */
        REPORT_PRAGMA_ERROR(MSG_BAD_DIRECTIVE, "pragma");
    return c;
}

/* #pragma inline: begins again, and makes assembler source this time */
static int near pascal PRAGMA_INLINE(int c)
{
    if (INPUT->outer)
        HEADER_NEEDS_ASSEMBLER();
    if (!ASSEMBLY_OUTPUT)
        ABANDON_FILE(3);
    return c;
}

#define NO_SYMBOL       ((SYMBOL) -1L)

/* the function with the name in NAME_BUFFER; NO_SYMBOL after an error, and 0 when it is no function, or one with arguments */
static SYMBOL far pascal PRAGMA_FUNCTION(int any)
{
    SYMBOL symbol;

    _SI = (unsigned) NAME_BUFFER;
    symbol = FIND_SYMBOL(FIND_NAME(), 0);
    if (!symbol) {
        REPORT_PRAGMA_ERROR(MSG_UNDEFINED_SYMBOL, NAME_BUFFER);
        return NO_SYMBOL;
    }
    if (symbol->type->kind == TK_FUNCTION && (any || !symbol->type->more.params))
        return symbol;
    return 0;
}

/* name, and a priority */
static int near pascal READ_STARTUP_FUNCTION(int c, int at_exit)
{
    SYMBOL function;
    int priority;

    if (!(CHAR_TYPES[c] & CT_LETTER) && c != '_') {
        REPORT_PRAGMA_ERROR(MSG_BAD_DIRECTIVE, "pragma");
        return c;
    }
    c = READ_WORD_AGAIN();
    function = PRAGMA_FUNCTION(0);
    if (function == NO_SYMBOL)
        return c;
    if (function) {
        function->flags |= SYMF_USED | SYMF_ADDRESSED;
        c = SKIP_BLANKS(c);
        if (CHAR_TYPES[c] & CT_DIGIT) {
            priority = 0;
            while (CHAR_TYPES[c] & CT_DIGIT) {
                priority = priority * 10 + c - '0';
                c = GET_CHAR();
            }
            c = SKIP_BLANKS(c);
        } else
            priority = 100;
        if (c != '\n' && c != '\r' && c != CHAR_EOF) {
            REPORT_PRAGMA_ERROR(MSG_BAD_DIRECTIVE, "pragma");
            return c;
        }
        if (at_exit)
            ADD_EXIT_FUNCTION(function, priority);
        else
            ADD_STARTUP_FUNCTION(function, priority);
        return c;
    }
    REPORT_PRAGMA_ERROR(MSG_TYPE_NOT_ALLOWED, 0);
    return c;
}

static int near pascal PRAGMA_STARTUP(int c)
{
    return READ_STARTUP_FUNCTION(c, 0);
}

static int near pascal PRAGMA_EXIT(int c)
{
    return READ_STARTUP_FUNCTION(c, 1);
}

/* #pragma extref name: the name goes to the object file although nothing uses it */
static int near pascal PRAGMA_EXTREF(int c)
{
    SYMBOL symbol;

    if (!(CHAR_TYPES[c] & CT_LETTER) && c != '_') {
        REPORT_PRAGMA_ERROR(MSG_BAD_DIRECTIVE, "pragma");
        return c;
    }
    c = READ_WORD_AGAIN();
    _SI = (unsigned) NAME_BUFFER;
    symbol = FIND_SYMBOL(FIND_NAME(), 0);
    if (!symbol) {
        REPORT_PRAGMA_ERROR(MSG_UNDEFINED_SYMBOL, NAME_BUFFER);
        return c;
    }
    symbol->flags |= SYMF_USED;
    c = SKIP_BLANKS(c);
    if (c != '\n' && c != '\r' && c != CHAR_EOF)
        REPORT_PRAGMA_ERROR(MSG_BAD_DIRECTIVE, "pragma");
    return c;
}

static int near pascal PRAGMA_SAVEREGS(int c)
{
    SAVEREGS_PENDING = 1;
    return c;
}

static int near pascal PRAGMA_OPTION(int c)
{
    while (c != CHAR_EOF && c != '\n' && c != '\r') {
        TEXT_POINTER = NUMBER_TEXT;
        while (CHAR_CLASSES[c] != CHC_BLANK && c != CHAR_EOF && c != '\n' && c != '\r') {
            EMIT_CHAR(c);
            c = GET_CHAR();
        }
        if (NUMBER_TEXT[0] != '-' && NUMBER_TEXT[0] != '/' || !APPLY_OPTION(NUMBER_TEXT + 1, 1) && LANGUAGE != LANG_ANSI)
            REPORT_ERROR(MSG_BAD_OPTION, (char far *) "pragma directive", (char far *) NUMBER_TEXT);
        if (INPUT->outer)
            SAVE_OPTION(NUMBER_TEXT + 1);
        c = SKIP_BLANKS(c);
    }
    TEXT_POINTER = NUMBER_TEXT;
    return c;
}

static int near pascal PRAGMA_ARGSUSED(int c)
{
    ARGSUSED_PENDING = 1;
    return c;
}

static int near pascal PRAGMA_NORETVAL(int c)
{
    FUNCTION_STATE.returns_no_value = 1;
    return c;
}

/* #pragma codestring "...": puts the text in the code */
static int near pascal PRAGMA_CODESTRING(int c)
{
    int segment;

    BEGIN_OUTPUT();
    segment = SELECT_SEGMENT(CODE_SEGMENT);
    c = SKIP_BLANKS(c);
    while (c == '"') {
        while ((c = READ_LITERAL_CHAR('"')) != -1)
            EMIT_BYTE(c);
        c = SKIP_BLANKS(' ');
    }
    if (c != '\n' && c != '\r' && c != CHAR_EOF)
        REPORT_WARNING(MSG_ILL_FORMED_PRAGMA);
    SELECT_SEGMENT(segment);
    return c;
}

/* #pragma samecodeseg name, ...: these functions are in the code segment of this file, and can be called with near calls */
static int near pascal PRAGMA_SAMECODESEG(int c)
{
    SYMBOL function;

    BEGIN_OUTPUT();
    c = SKIP_BLANKS(c);
    while (IS_WORD(c)) {
        c = READ_WORD_AGAIN();
        function = PRAGMA_FUNCTION(1);
        if (!function)
            REPORT_PRAGMA_ERROR(MSG_TYPE_NOT_ALLOWED, 0);
        else if (function != NO_SYMBOL)
            function->segment = CODE_SEGMENT;
        c = SKIP_BLANKS(c);
        if (c == ',')
            c = SKIP_BLANKS(' ');
    }
    if (c != '\n' && c != '\r' && c != CHAR_EOF)
        REPORT_WARNING(MSG_ILL_FORMED_PRAGMA);
    return c;
}

/* #pragma intrinsic name, -name, ...: whether calls of these functions become code in their place. The name of that code is
   __name__. */
static int near pascal PRAGMA_INTRINSIC(int c)
{
    int on, i;
    SYMBOL symbol;
    char name[38];
    struct Intrinsic near *intrinsic;

    BEGIN_OUTPUT();
    c = SKIP_BLANKS(c);
    for (;;) {
        on = 1;
        if (c == '+')
            c = GET_CHAR();
        else if (c == '-') {
            on = 0;
            c = GET_CHAR();
        }
        if (!(CHAR_TYPES[c] & CT_ALNUM) && c != '_')
            break;
        c = READ_WORD_AGAIN();
        name[0] = name[1] = '_';
        STRING_COPY(name + 2, NAME_BUFFER);
        STRING_APPEND(name, "__");
        _SI = (unsigned) name;
        symbol = FIND_IN_SCOPE(FIND_NAME(), 0, GLOBAL_SCOPE);
        if (!symbol)
            goto bad;
        if (symbol->storage != SC_INTRINSIC)
            goto bad;
        if (!symbol->type)
            goto bad;
        if ((unsigned) symbol->value < 7)
            goto bad;
        for (i = 0, intrinsic = INTRINSICS; intrinsic->name; intrinsic++, i++)
            if (STRING_COMPARE(intrinsic->name, name) == 0) {
                SWITCH_INTRINSIC(symbol, on);
                goto next;
            }
    bad:
        REPORT_WARNING(MSG_ILL_FORMED_PRAGMA);
    next:
        c = SKIP_BLANKS(c);
        if (c == ',')
            c = SKIP_BLANKS(' ');
    }
    if (c != '\n' && c != '\r' && c != CHAR_EOF)
        REPORT_WARNING(MSG_ILL_FORMED_PRAGMA);
    return c;
}

#ifdef IDE
#define OPTION_WORD     (NUMBER_TEXT + TEXT_SIZE / 2)

/* the options of one file in a project, as #pragma option takes them */
void far pascal APPLY_OPTION_TEXT(char far *options)
{
    if (options) {
        while (*options) {
            TEXT_POINTER = OPTION_WORD;
            while (*options && CHAR_CLASSES[(byte) *options] != CHC_BLANK) {
                EMIT_CHAR((byte) *options);
                options++;
            }
            TEXT_POINTER = NUMBER_TEXT;
            if (!APPLY_OPTION(OPTION_WORD + 1, 1) && LANGUAGE != LANG_ANSI)
                REPORT_ERROR(MSG_BAD_OPTION, (char far *) "project override", (char far *) OPTION_WORD);
            while (CHAR_CLASSES[(byte) *options] == CHC_BLANK)
                options++;
        }
    }
}
#endif

/* adds the word that begins with c to the text */
static int far pascal EMIT_WORD(int c)
{
    while (IS_WORD(c)) {
        EMIT_CHAR(c);
        c = GET_CHAR();
    }
    return c;
}

/* #pragma codeseg name "class" group: the segment of the functions after it; without a name it is the usual one again */
static int near pascal PRAGMA_CODESEG(int c)
{
    char far *name, far *group, far *class_name;

    BEGIN_OUTPUT();
    group = 0;
    class_name = 0;
    c = SKIP_BLANKS(c);
    if (AT_LINE_END(c))
        CODE_SEGMENT = DEFAULT_CODE_SEGMENT;
    else if (IS_WORD(c)) {
        TEXT_POINTER = NUMBER_TEXT;
        c = EMIT_WORD(c);
        RTL_STRUPR(NUMBER_TEXT);
        name = COPY_TEXT(NUMBER_TEXT);
        for (;;) {
            c = SKIP_BLANKS(c);
            if (IS_WORD(c)) {
                if (group)
                    REPORT_WARNING(MSG_ILL_FORMED_PRAGMA);
                TEXT_POINTER = NUMBER_TEXT;
                c = EMIT_WORD(c);
                RTL_STRUPR(NUMBER_TEXT);
                group = COPY_TEXT(NUMBER_TEXT);
            } else if (c == '"') {
                if (class_name)
                    REPORT_WARNING(MSG_ILL_FORMED_PRAGMA);
                c = GET_CHAR();
                TEXT_POINTER = NUMBER_TEXT;
                c = EMIT_WORD(c);
                RTL_STRUPR(NUMBER_TEXT);
                class_name = COPY_TEXT(NUMBER_TEXT);
                if (c == '"')
                    c = GET_CHAR();
                else {
                    REPORT_WARNING(MSG_ILL_FORMED_PRAGMA);
                    TEXT_POINTER = NUMBER_TEXT;
                    return c;
                }
            } else if (AT_LINE_END(c))
                break;
            else {
                REPORT_WARNING(MSG_ILL_FORMED_PRAGMA);
                TEXT_POINTER = NUMBER_TEXT;
                return c;
            }
        }
        if (!class_name)
            class_name = CODE_CLASS_NAME;
        CODE_SEGMENT = DEFINE_SEGMENT(WINDOWS_MODE ? 2 : 1, name, group, class_name);
    } else {
        REPORT_WARNING(MSG_ILL_FORMED_PRAGMA);
        TEXT_POINTER = NUMBER_TEXT;
        return c;
    }
    COPY_FILE_NUMBER(CURRENT_FILE);
    TEXT_POINTER = NUMBER_TEXT;
    return c;
}

static struct Pragma { int (near pascal *function)(int); char near *name; } PRAGMAS[] = {
    { PRAGMA_WARN, "warn" }, { PRAGMA_INLINE, "inline" }, { PRAGMA_SAVEREGS, "saveregs" }, { PRAGMA_OPTION, "option" },
    { PRAGMA_STARTUP, "startup" }, { PRAGMA_EXIT, "exit" }, { PRAGMA_ARGSUSED, "argsused" }, { PRAGMA_NORETVAL, "noretval" },
    { PRAGMA_CODESTRING, "codestring" }, { PRAGMA_SAMECODESEG, "samecodeseg" }, { PRAGMA_INTRINSIC, "intrinsic" },
    { PRAGMA_CODESEG, "codeseg" }, { PRAGMA_EXTREF, "extref" }, { 0, 0 }
};

/* a pragma that is not known is ignored */
void far pascal DIRECTIVE_PRAGMA(int c)
{
    struct Pragma near *pragma;

    if (CHAR_TYPES[c] & CT_LETTER) {
        c = SKIP_BLANKS(READ_WORD_AGAIN());
        for (pragma = PRAGMAS; pragma->name; pragma++)
            if (STRING_COMPARE(NAME_BUFFER, pragma->name) == 0) {
                c = pragma->function(c);
                break;
            }
    }
    SKIP_LINE(c);
}

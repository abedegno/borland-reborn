/* in BCC: 40 at 0374 */
/* in the IDE: 168 at 0374 */
/* opts: -d */
/* ASMSYMS.C: the names of the program in the text for TASM (-S and -B): how each is written, and at the end of the file the lines
   for names of other files, for names that other files can use and, with -v, for the debugger. OBJPUBS.C does the same for an
   object file. 2.0 had this twice, for C (ASMEXTRN.C) and for C++ (ASMSYMS.C). */
#include "OUTPUT.H"
#include "OPTIONS.H"
#include "KIND.H"
#include "INPUT.H"
#include "RTL.H"

int far pascal RTL_TOUPPER(int c);

/* TASM's names d@, b@ and s@ are the beginnings of the data, the data without values and the strings */
void far pascal PUT_SYMBOL_NAME(SYMBOL symbol)
{
    char far *text;
    register int mangled;

    mangled = HAS_MANGLED_NAME(symbol);
    text = mangled ? LINKER_NAME(symbol) : symbol->name->text;
    if (symbol->flags & SYMF_COMMON)
        PUT_CODE_CHAR('@');
    if (symbol->storage == SC_STATIC) {
        PUT_CODE_STRING(text);
        return;
    }
    if (symbol->storage == SC_BLOCK_STATIC) {
        if (symbol->segment == DATA_SEGMENT)
            PUT_CODE_STRING("d@");
        else
            PUT_CODE_STRING("b@");
        if (symbol->type->kind <= TK_UCHAR)
            PUT_CODE_STRING("+");
        else
            PUT_CODE_STRING("w+");
        EMIT_DECIMAL(symbol->value);
        return;
    }
    if (symbol->flags & SYMF_PASCAL) {
        while (*text) {
            PUT_CODE_CHAR(RTL_TOUPPER((byte) *text));
            text++;
        }
        return;
    }
    if (!mangled && OPTION_UNDERSCORES)
        PUT_CODE_CHAR('_');
    PUT_CODE_STRING(text);
}

/* of a function that is not a member: the template that it was made from (probably), or 0 */
#define TEMPLATE_OF(symbol)     (*(void far *far *) ((char far *) (symbol) + 0x2C))

/* a function that only this file can use: its type, for the debugger, and where it stands. In a member the field of TEMPLATE_OF
   is the next function of the same name; so only the last one of these gets a line (only read in the code). */
static void near pascal WRITE_FUNCTION_DEBUG(SYMBOL symbol)
{
    TYPE type;
    register int flags;

    if (symbol->flags & SYMF_COMMON)
        return;
    if (CPLUSPLUS && TEMPLATE_OF(symbol))
        return;
    type = symbol->type;
    flags = 0;
    if (symbol->flags & SYMF_ASSIGNED)
        flags = FRAME_FLAGS[type->mode];
    PUT_CODE_STRING("\t?debug\tF ");
    PUT_SYMBOL_NAME(symbol);
    PUT_CODE_CHAR(' ');
    EMIT_DECIMAL(type->debug_id);
    PUT_CODE_CHAR(' ');
    EMIT_DECIMAL(flags);
    PUT_CODE_CHAR(' ');
    EMIT_DECIMAL(symbol->defined_file);
    if (symbol->defined_file) {
        PUT_CODE_CHAR(' ');
        EMIT_DECIMAL(symbol->defined_line);
    }
    PUT_CODE_STRING("\r\n");
}

static void near pascal WRITE_PUBLIC(SYMBOL symbol)
{
    if (symbol->flags & SYMF_COMMON)
        return;
    if (symbol->flags & SYMF_EXPORT)
        PUT_CODE_STRING("\tpublicdll\t");
    else
        PUT_CODE_STRING("\tpublic\t");
    PUT_SYMBOL_NAME(symbol);
    PUT_CODE_STRING("\r\n");
}

void far pascal WRITE_ASM_EXTERNALS(void)
{
    TYPE type;
    SYMBOL symbol;

    if (CPLUSPLUS) {
        for (symbol = ALL_SYMBOLS; symbol; symbol = NEXT_IN_FILE(symbol)) {
            if (symbol->storage == SC_TAG || symbol->storage == SC_TYPEDEF) {
                TYPE class = symbol->type;

                if (class->kind == TK_STRUCT && CLASS_DEBUG_NUMBER(class) & CLASS_DEBUG_LATER)
                    EMIT_DEBUG_TYPE(class);
            }
        }
    }
    for (symbol = ALL_SYMBOLS; symbol; symbol = NEXT_IN_FILE(symbol)) {
        if (!(symbol->flags & (SYMF_USED | SYMF_WARNED | SYMF_ASSIGNED | SYMF_SIZE_UNKNOWN)))
            continue;
        type = symbol->type;
        switch (symbol->storage) {
            SYMBOL variable;

        case SC_MEMBER:
            if (symbol->flags & SYMF_ASSIGNED) {
                if (symbol->type->kind == TK_FUNCTION && symbol->more_flags & FUNCTION_IS_INLINE)
                    break;
                WRITE_PUBLIC(symbol);
                break;
            }
            /* a member of another file */
        case SC_EXTERN:
#ifndef IDE
            if (symbol->flags & SYMF_SIZE_UNKNOWN) {
                unsigned long count = 1;

                while (type->kind == TK_ARRAY) {
                    count *= type->more.count;
                    type = type->target;
                }
                EMIT_COMM_DECLARATION(symbol, symbol->segment != BSS_SEGMENT, TYPE_SIZE(type), count);
            } else
#endif
            {
                int kind;

                if (symbol->flags & SYMF_COMMON) {
                    PUT_SYMBOL_NAME(symbol);
                    PUT_CODE_STRING("\tequ\t");
                    symbol->flags &= ~SYMF_COMMON;
                    PUT_SYMBOL_NAME(symbol);
                    PUT_CODE_STRING("\r\n");
                }
                PUT_CODE_STRING("\textrn\t");
                PUT_SYMBOL_NAME(symbol);
                PUT_CODE_CHAR(':');
                kind = type->kind;
                if (kind == TK_FUNCTION && !(symbol->flags & SYMF_FAR))
                    PUT_CODE_STRING("near");
                else {
                    while (kind == TK_ARRAY) {
                        type = type->target;
                        kind = type->kind;
                    }
                    PUT_CODE_STRING(ASM_TYPE_NAMES[kind - TK_CHAR]);
                }
            }
            PUT_CODE_STRING("\r\n");
            break;
        case SC_GLOBAL:
            WRITE_PUBLIC(symbol);
            /* and then it can be a name in the strings as well */
        case SC_STATIC:
            if (symbol->segment != 0)
                break;
            if (type->kind == TK_FUNCTION)
                break;
            PUT_SYMBOL_NAME(symbol);
            PUT_CODE_STRING("\tequ\ts@+");
            EMIT_SIGNED_DECIMAL(symbol->value);
            PUT_CODE_STRING("\r\n");
            break;
        case SC_KNOWN_CONST:
            variable = symbol->next_of_name;
            if (variable->storage == SC_STATIC)
                break;
            if (!(variable->flags & SYMF_ASSIGNED))
                continue;
            WRITE_PUBLIC(symbol);
            break;
        }
        /* a static name is written as it is in the program; the name that C gives it has to be known, too */
        if (symbol->storage == SC_STATIC && symbol->segment != 0) {
            if (symbol->flags & SYMF_PASCAL) {
                char far *text;

                for (text = symbol->name->text; *text; text++)
                    if (CHAR_TYPES[(byte) *text] & CT_LOWER)
                        break;
                if (*text == 0)
                    continue;
            } else if (OPTION_UNDERSCORES == 0 || HAS_MANGLED_NAME(symbol))
                continue;
            symbol->storage = SC_GLOBAL;
            PUT_SYMBOL_NAME(symbol);
            PUT_CODE_STRING("\tequ\t");
            symbol->storage = SC_STATIC;
            PUT_SYMBOL_NAME(symbol);
            PUT_CODE_STRING("\r\n");
        }
    }
    if (OPTION_DEBUG) {
        PUT_CODE_STRING("\t?debug\tC ");
        EMIT_HEX_BYTE(0xEA);
        PUT_CODE_STRING(CPLUSPLUS ? "05" : "01");
        EMIT_HEX_BYTE(MEMORY_MODEL | OPTION_UNDERSCORES << 3);
        PUT_CODE_STRING("\r\n");
        EMIT_GLOBALS_DEBUG();
        for (symbol = ALL_SYMBOLS; symbol; symbol = NEXT_IN_FILE(symbol)) {
            switch (symbol->storage) {
            case SC_STATIC:
                if (symbol->type->kind == TK_FUNCTION)
                    WRITE_FUNCTION_DEBUG(symbol);
                break;
            case SC_TAG:
                if (!CPLUSPLUS)
                    break;
                {
                    TYPE class = symbol->type;

                    if (class->kind == TK_STRUCT && AS_STRUCT(class)->flags & STF_BASE_CLASS) {
                        SYMBOL member;

                        for (member = AS_STRUCT(class)->members; member; member = member->next) {
                            if (member->storage != SC_MEMBER)
                                continue;
                            if (member->type->kind != TK_FUNCTION)
                                continue;
                            if (member->more_flags & FUNCTION_IS_NEEDED)
                                WRITE_FUNCTION_DEBUG(member);
                        }
                    }
                }
                break;
            }
        }
        EMIT_PENDING_MEMBERS();
    }
}

/* a comment record of the object file, which OMFWRITE.C has put together: its bytes after the first one */
void far pascal WRITE_DEBUG_BYTES(int count)
{
    int segment;
    register byte near *byte_;
    register int in_line;

    segment = TEXT_SEGMENT;
    byte_ = (byte near *) OBJ_RECORD_BUFFER() + 1;
    if (*byte_ != 0xE6)
        TEXT_SEGMENT = -1;
    PUT_CODE_STRING("\t?debug\tC ");
    in_line = 0;
    for (;;) {
        EMIT_HEX_BYTE(*byte_);
        in_line++;
        byte_++;
        count--;
        if (count <= 1)
            break;
        if (in_line >= 20) {
            PUT_CODE_STRING("+\r\n\t?debug\tC ");
            in_line = 0;
        }
    }
    PUT_CODE_STRING("\r\n");
    TEXT_SEGMENT = segment;
}

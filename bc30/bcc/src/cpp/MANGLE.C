/* in BCC: 46 at 0D92 */
/* in the IDE: 175 at 0E1E */
/* opts: -b- -d */
/* MANGLE.C: the names that the linker sees: a C++ name has the class and the types of the parameters in it.

     @Class@name$q<parameters>          a function of a class
     @name$q<parameters>                another function
     @Class@$b<operator>$q...           an operator, a constructor (ctr) or a destructor (dtr)
     @Class@$o<type>$q...               a conversion
     @Class@name                        a static data member

   x and w before the q stand for const and volatile. A type is one or two letters (TYPE_CODES), or p r n m for pointers and references,
   a<count>$ for an array, q...$ for a function, M for a pointer to a member, and for a class or an enum its name after the length of it.
   t and a digit stand for the type of an earlier parameter. A class that was made from a template is %name$t<type>$i<type>$<number>...%. */
#include "TREES.H"
#include "CPP.H"
#include "INPUT.H"
#include "TOKEN.H"
#include "RTL.H"
#include "CLASSES.H"
#include "CPPFILE.H"

extern NAME TEMPLATE_NAME, THUNK_NAME;
#ifdef IDE
void far pascal RTL_LTOA(long number, char far *text, int base);
#define RTL_LTOA10(number, text) RTL_LTOA(number, text, 10)
#else
void far pascal RTL_LTOA10(long number, char far *text);
#endif

#define LONGEST         0x200
static char NAME_BUFFER[LONGEST + 2];   /* ADD_LETTER writes the 0 with the letter */
static char near *NAME_END;             /* where the next letter goes; a 0 stands there */

#define LONGEST_NAME    63

static char near *TYPE_CODES[] = {      /* by TK_... */
    "?", "zc", "uc", "s", "us", "i", "ui", "l", "ul", "f", "d", "g", "v", "?", "ur", "?", "up", "?", "?", "?", "??"
};
static byte HEX_DIGITS[] = "0123456789ABCDEF";

static void near pascal MANGLE_TYPE(TYPE type);
static void near pascal MANGLE_PARAMETERS(TYPE function);
static void near pascal MANGLE_EXPANSION(SYMBOL symbol);

static void near pascal ADD_LETTER(int letter)
{
    if (NAME_END < NAME_BUFFER + LONGEST) {
        *(int near *) NAME_END = letter;
        NAME_END++;
    }
}

static void near pascal ADD_TEXT(char far *text)
{
    int letter;
    while ((letter = (byte) *text++) != 0) ADD_LETTER(letter);
}

static void near pascal ADD_HEX(unsigned number)
{
    if (number & 0xFFF0) {
        if (number & 0xFF00) {
            if (number & 0xF000) ADD_LETTER(HEX_DIGITS[number >> 12 & 15]);
            ADD_LETTER(HEX_DIGITS[number >> 8 & 15]);
        }
        ADD_LETTER(HEX_DIGITS[number >> 4 & 15]);
    }
    ADD_LETTER(HEX_DIGITS[number & 15]);
}

static void near pascal ADD_NAME(SYMBOL symbol)
{
    NAME name;
    if (symbol) {
        name = symbol->name;
        if (name == TEMPLATE_NAME) {
            ADD_LETTER('%');
            MANGLE_EXPANSION(symbol);
            ADD_LETTER('%');
        }
        else if (name != BLANK_NAME) ADD_TEXT(name->text);
    }
}

static void near pascal ADD_NUMBER(long number)
{
    RTL_LTOA10(number, NAME_END);
    NAME_END += STRING_LENGTH(NAME_END);
}

/* the length of the name, and the name; 0 when it has none */
static void near pascal ADD_COUNTED_NAME(SYMBOL symbol)
{
    if (symbol) {
        if (symbol->name == BLANK_NAME) ADD_LETTER('0');
        else if (symbol->name == TEMPLATE_NAME) {
            char near *start, near *name;
            unsigned length, digits;
            start = NAME_END;
            ADD_TEXT("XXXXXX");         /* room for the length */
            name = NAME_END;
            if (start + 6 != name) return;
            ADD_LETTER('%');
            MANGLE_EXPANSION(symbol);
            ADD_LETTER('%');
            length = STRING_LENGTH(name);
            RTL_LTOA10(length, start);
            digits = STRING_LENGTH(start);
            STRING_COPY(start + digits, name);
            NAME_END -= 6 - digits;
            *NAME_END = 0;
        }
        else {
            char far *text;
            text = symbol->name->text;
            ADD_NUMBER(STRING_LENGTH(text));
            ADD_TEXT(text);
        }
    }
}

/* the class TAG, after the classes around it */
static void near pascal MANGLE_CLASS(SYMBOL tag)
{
    TYPE type;
    type = tag->type;
#ifdef IDE
    if (COMPILER_USE == USE_EXPRESSION) {       /* see SPELL_NAME */
        TYPE outer;
        outer = (TYPE) AS_CLASS(type)->scope;
        if (outer) MANGLE_CLASS(AS_CLASS(outer)->tag);
    }
    else
#endif
    {
        SCOPE scope;
        scope = AS_CLASS(type)->scope;
        if (scope) {
            scope = scope->outer;
            if (scope && scope->kind == SCOPE_CLASS) MANGLE_CLASS(AS_CLASS(scope->type)->tag);
        }
    }
    ADD_NAME(tag);
    ADD_LETTER('@');
}

static void near pascal MANGLE_OWNER(SYMBOL owner)
{
    ADD_LETTER('@');
    if (owner) {
        MANGLE_CLASS(owner);
        if (AS_CLASS(owner->type)->flags & STF_FAR_OBJECT) ADD_LETTER('0');
    }
}

static void near pascal MANGLE_PLAIN(SYMBOL owner, SYMBOL symbol)
{
    MANGLE_OWNER(owner);
    ADD_NAME(symbol);
}

static void near pascal MANGLE_TYPE(TYPE type)
{
    int kind, attributes;
    for (;;) {
        if (!type) {
            ADD_LETTER('?');
            return;
        }
        kind = type->kind;
        switch (kind) {
        case TK_ENUM:
            if (ENUM_TAG(type)) ADD_COUNTED_NAME(ENUM_TAG(type));
            else ADD_LETTER('0');
            return;
        case TK_NEAR_PTR:
        case TK_FAR_PTR:
            attributes = type->attributes;
            if (kind == TK_NEAR_PTR) ADD_LETTER(attributes & TA_REFERENCE ? 'r' : 'p');
            else ADD_LETTER(attributes & TA_REFERENCE ? 'm' : 'n');
            if (attributes & TA_CONST) ADD_LETTER('x');
            if (attributes & TA_VOLATILE) ADD_LETTER('w');
            type = type->target;
            break;
        case TK_SEG_PTR:
        case TK_HUGE_PTR:
            ADD_TEXT(TYPE_CODES[kind]);
            type = type->target;
            break;
        case TK_ARRAY:
            ADD_LETTER('a');
            ADD_NUMBER(type->more.count);
            ADD_LETTER('$');
            type = type->target;
            break;
        case TK_STRUCT:
            ADD_COUNTED_NAME(AS_STRUCT(type)->tag);
            return;
        case TK_FUNCTION:
            ADD_LETTER('q');
            MANGLE_PARAMETERS(type);
            ADD_LETTER('$');
            type = type->target;
            break;
        case TK_MEMBER_PTR:
            ADD_LETTER('M');
            ADD_COUNTED_NAME(AS_STRUCT(AS_MEMBER_PTR(type)->owner)->tag);
            type = AS_MEMBER_PTR(type)->target;
            break;
        default:
            ADD_TEXT(TYPE_CODES[kind]);
            return;
        }
    }
}

#define MAX_REPEATED    36
static byte near *REPEAT_DIGITS = "0123456789abcdefghijklmnopqrstuvwxyz";

static void near pascal MANGLE_PARAMETERS(TYPE function)
{
    struct Param far *param;
    for (param = function->more.params; param && param->qualifiers & PARAM_HIDDEN; param = param->next) ;
    if (!param) ADD_LETTER('v');
    else {
        unsigned count;
        TYPE earlier[MAX_REPEATED];     /* from the second on */
        count = 0;
        do {
            TYPE type;
            int qualifiers;
            qualifiers = param->qualifiers;
            qualifiers = param->qualifiers;     /* match: twice */
            if (qualifiers & PARAM_HIDDEN)
                do {
                    param = param->next;
                    if (!param) break;
                    qualifiers = param->qualifiers;
                } while (qualifiers & PARAM_HIDDEN);
            type = param->type;
            if (count <= MAX_REPEATED - 1) {
                count++;
                earlier[count] = type;
            }
            if (qualifiers & (TA_CONST | TA_VOLATILE)) {
                if (qualifiers & TA_CONST) ADD_LETTER('x');
                if (qualifiers & TA_VOLATILE) ADD_LETTER('w');
            }
            else if (type->kind <= TK_VOID) {
                MANGLE_TYPE(type);
                goto next;
            }
            {
                unsigned number;
                for (number = 1; number < count; number++)
                    if (TYPES_COMPATIBLE(earlier[number], type, 0)) {
                        ADD_LETTER('t');
                        ADD_LETTER(REPEAT_DIGITS[number]);
                        goto next;
                    }
            }
            MANGLE_TYPE(param->type);
next:
            param = param->next;
        } while (param);
    }
    if (function->attributes & FF_ELLIPSIS) ADD_LETTER('e');
}

/* an operator with two or more parameters; the object counts as one */
static void near pascal MANGLE_BINARY(SYMBOL owner, int token)
{
    char near *text;
    MANGLE_OWNER(owner);
    ADD_LETTER('$');
    ADD_LETTER('b');
    switch (token) {
    case TOK_PLUS: text = "add"; break;
    case TOK_MINUS: text = "sub"; break;
    case TOK_STAR: text = "mul"; break;
    case TOK_DIVIDE: text = "div"; break;
    case TOK_MODULO: text = "mod"; break;
    case TOK_XOR: text = "xor"; break;
    case TOK_AMPERSAND: text = "and"; break;
    case TOK_OR: text = "or"; break;
    case TOK_TILDE: text = "cmp"; break;
    case TOK_ASSIGN: text = "asg"; break;
    case TOK_LT: text = "lss"; break;
    case TOK_GT: text = "gtr"; break;
    case TOK_ADD_ASSIGN: text = "rplu"; break;
    case TOK_SUB_ASSIGN: text = "rmin"; break;
    case TOK_MUL_ASSIGN: text = "rmul"; break;
    case TOK_DIV_ASSIGN: text = "rdiv"; break;
    case TOK_MOD_ASSIGN: text = "rmod"; break;
    case TOK_XOR_ASSIGN: text = "rxor"; break;
    case TOK_AND_ASSIGN: text = "rand"; break;
    case TOK_OR_ASSIGN: text = "ror"; break;
    case TOK_SHL: text = "lsh"; break;
    case TOK_SHR: text = "rsh"; break;
    case TOK_SHL_ASSIGN: text = "rlsh"; break;
    case TOK_SHR_ASSIGN: text = "rrsh"; break;
    case TOK_EQ: text = "eql"; break;
    case TOK_NE: text = "neq"; break;
    case TOK_LE: text = "leq"; break;
    case TOK_GE: text = "geq"; break;
    case TOK_ANDAND: text = "land"; break;
    case TOK_OROR: text = "lor"; break;
    case TOK_LPAREN: text = "call"; break;
    case TOK_LBRACKET: text = "subs"; break;
    case TOK_NEW: text = "new"; break;
    case TOK_DELETE: text = "dele"; break;
    case TOK_ARROW: text = "arow"; break;
    case TOK_COMMA: text = "coma"; break;
    case TOK_ARROW_STAR: text = "arwm"; break;
    case TOK_INC: text = "inc"; break;
    case TOK_DEC: text = "dec"; break;
    default: text = "?"; break;
    }
    ADD_TEXT(text);
}

/* an operator with one parameter, or a constructor or destructor */
static void near pascal MANGLE_UNARY(SYMBOL owner, int token)
{
    char near *text;
    MANGLE_OWNER(owner);
    ADD_LETTER('$');
    ADD_LETTER('b');
    switch (token) {
    case TOK_PLUS: text = "add"; break;
    case TOK_MINUS: text = "sub"; break;
    case TOK_STAR: text = "ind"; break;
    case TOK_AMPERSAND: text = "adr"; break;
    case TOK_TILDE: text = "cmp"; break;
    case TOK_NOT: text = "not"; break;
    case TOK_INC: text = "inc"; break;
    case TOK_DEC: text = "dec"; break;
    case TOK_LPAREN: text = "fnc"; break;
    case TOK_LBRACE: text = "ctr"; break;
    case TOK_RBRACE: text = "dtr"; break;
    case TOK_NEW: text = "new"; break;
    case TOK_DELETE: text = "dele"; break;
    default: text = "?"; break;
    }
    ADD_TEXT(text);
}

static void near pascal MANGLE_CONVERSION(SYMBOL owner, TYPE result)
{
    MANGLE_OWNER(owner);
    ADD_LETTER('$');
    ADD_LETTER('o');
    MANGLE_TYPE(result);
}

/* all of the name of a function but its parameters */
static void near pascal MANGLE_FUNCTION(SYMBOL owner, SYMBOL function, int is_member)
{
    TYPE type;
    enum { ORDINARY, OPERATOR, CONVERSION, CONSTRUCTOR, DESTRUCTOR } kind;      /* FK_... */
    struct Param far *param;
    kind = is_member ? AS_MEMBER(function)->kind : AS_FUNCTION(function)->kind;
    type = function->type;
    switch (kind) {
    case ORDINARY:
        MANGLE_PLAIN(owner, function);
        break;
    case OPERATOR:
        param = type->more.params;
        if (param->next) MANGLE_BINARY(owner, function->name->token);
        else MANGLE_UNARY(owner, function->name->token);
        break;
    case CONVERSION:
        MANGLE_CONVERSION(owner, type->target);
        break;
    case CONSTRUCTOR:
        MANGLE_UNARY(owner, TOK_LBRACE);
        break;
    case DESTRUCTOR:
        MANGLE_UNARY(owner, TOK_RBRACE);
        break;
    }
    ADD_LETTER('$');
    if (function->flags & TA_CONST) ADD_LETTER('x');
    if (function->flags & TA_VOLATILE) ADD_LETTER('w');
    ADD_LETTER('q');
}

/* a class that was made from a template: the name of the template and the arguments */
static void near pascal MANGLE_EXPANSION(SYMBOL symbol)
{
    struct Expansion far *expansion;
    struct TemplateArgument far *argument;
    struct TemplateParam far *param;
    expansion = AS_CLASS(symbol->type)->expansion;
    ADD_TEXT(expansion->template->name->text);
    for (argument = expansion->arguments, param = TEMPLATE_PARAMETERS(expansion->template); argument;
         argument = argument->next, param = param->next) {
        ADD_LETTER('$');
        if (argument->is_value) {
            EXPR value;
            SYMBOL member;
            value = argument->what.value;
            switch (value->op) {
            case EOP_CONST:
                ADD_LETTER('i');
                MANGLE_TYPE(param->type);
                ADD_LETTER('$');
                ADD_NUMBER(value->left.number);
                break;
            case EOP_MEMBER_PTR_CONST:
                ADD_LETTER('m');
                MANGLE_TYPE(param->type);
                ADD_LETTER('$');
                member = value->left.symbol;
                ADD_NAME(AS_STRUCT(AS_MEMBER(member)->owner)->tag);
                ADD_LETTER('$');
                ADD_NAME(member);
                break;
            case EOP_SYMBOL:
                ADD_LETTER('g');
                MANGLE_TYPE(param->type);
                ADD_LETTER('$');
                ADD_NAME(value->left.symbol);
                break;
            default:
                break;
            }
        }
        else {
            ADD_LETTER('t');
            MANGLE_TYPE(argument->what.type);
        }
    }
}

/* a function of THUNKS */

static void near pascal MANGLE_THUNK(SYMBOL symbol)
{
    struct Thunk far *thunk;
    struct Thunk copy;
    for (thunk = THUNKS; thunk; thunk = thunk->next)
        if (thunk->symbol == symbol) break;
    copy = *thunk;
    ADD_TEXT("@$vc1$");
    ADD_LETTER(copy.far_this ? 'F' : 'N');
    ADD_LETTER(copy.far_object ? 'F' : 'N');
    ADD_LETTER(copy.is_far ? 'F' : 'N');
    ADD_HEX(copy.vtable_pointer);
    ADD_LETTER('$');
    ADD_HEX(copy.virtual_index);
    ADD_LETTER('$');
    ADD_HEX(copy.this_offset);
    ADD_LETTER('$');
}

static void near pascal MANGLE_SYMBOL(SYMBOL symbol)
{
    TYPE type;
    SYMBOL owner;
    int is_member;
    if (symbol->name == THUNK_NAME) {
        MANGLE_THUNK(symbol);
        return;
    }
    type = symbol->type;
    owner = 0;
    is_member = 0;
    if (symbol->storage == SC_MEMBER) {
        owner = AS_STRUCT(AS_MEMBER(symbol)->owner)->tag;
        is_member = 1;
    }
    else if (symbol->flags & SYMF_CLASS_MEMBER) {
        is_member = 1;
        if (symbol->storage == SC_ENUM_CONST) owner = AS_STRUCT(MEMBER_OWNER(symbol))->tag;
        else owner = AS_STRUCT(AS_MEMBER(symbol)->owner)->tag;
    }
    if (symbol->type->kind == TK_FUNCTION) {
        MANGLE_FUNCTION(owner, symbol, is_member);
        MANGLE_PARAMETERS(type);
    }
    else MANGLE_PLAIN(owner, symbol);
}

static char SUM_LETTERS[] = "zyxwvutsrqponmlkjihgfedcba0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ_";

/* of a name that is too long the last two letters become a sum of what is cut off */
static void near pascal SHORTEN(unsigned limit, char near *name)
{
    unsigned length, sum, place;
    length = STRING_LENGTH(name);
    if (length > limit - 2) {
        sum = 0;
        for (place = limit - 2; place < length; place++) sum = sum + (byte) name[place];
        name[limit - 2] = SUM_LETTERS[sum / 63 % 63];
        name[limit - 1] = SUM_LETTERS[sum % 63];
        name[limit] = 0;
    }
}

/* the next call writes over it */
char far *far pascal LINKER_NAME(SYMBOL symbol)
{
    NAME_END = NAME_BUFFER;
    MANGLE_SYMBOL(symbol);
    SHORTEN(LONGEST_NAME, NAME_BUFFER);
    return NAME_BUFFER;
}

/* a member without the types of its parameters; nothing calls this */
char far *far pascal LINKER_NAME_OF_MEMBER(SYMBOL member)
{
    NAME_END = NAME_BUFFER;
    MANGLE_PLAIN(AS_STRUCT(AS_MEMBER(member)->owner)->tag, member);
    SHORTEN(LONGEST_NAME, NAME_BUFFER);
    return NAME_BUFFER;
}

/* in BCC: 46 at 0000 */
/* in the IDE: 175 at 0000 */
/* opts: -b- -d */
/* TYPESPEL.C: types, symbols and calls as a program would write them, for messages. The texts stand in the line buffer behind the place
   where the next character is read, one after the other; TEXT_AFTER_MESSAGE is where that place goes back to after the message. */
#include "TREES.H"
#include "CPP.H"
#include "TOKEN.H"
#include "DECL.H"
#include "OPTIONS.H"
#include "INPUT.H"
#include "DIAG.H"
#include "RTL.H"
#include "CLASSES.H"

extern NAME TEMPLATE_NAME;              /* of a class that was made from a template */
#ifdef IDE
void far pascal RTL_LTOA(long number, char far *text, int base);
#else
void far pascal RTL_LTOA10(long number, char far *text);
#endif

static char near *KIND_NAMES[] = {      /* by TK_... */
    "undefined", "signed char", "unsigned char", "short", "unsigned short", "int", "unsigned int", "long", "unsigned long", "float",
    "double", "long double", "void", "near", "_seg", "far", "huge", "array [", "function returning ", "struct ", "enum "
};
static char near *DISTANCE_NAMES[] = { "near", "far" };
static char near *SEGMENT_NAMES[] = { 0, "_es ", "_cs ", "_ss ", "_ds " };      /* by PM_... */

#define TEMPLATE_PARAM(type)    (*(struct TemplateParam far *far *) &(type)->attributes)        /* of TK_TEMPLATE_PARAM */

/* a text begins here; the message that gets it puts TEXT_POINTER back */
#define BEGIN_TEXT(start) \
    if (!TEXT_AFTER_MESSAGE) TEXT_AFTER_MESSAGE = TEXT_POINTER; \
    start = TEXT_POINTER

static void near pascal SPELL_TYPE_INSIDE(TYPE type, int qualifiers);

static void near pascal EMIT_TEXT(char far *text)
{
    while (*text) EMIT_CHAR((byte) *text++);
}

static void near pascal EMIT_NUMBER(long number)
{
#ifdef IDE
    RTL_LTOA(number, TEXT_POINTER, 10);
#else
    RTL_LTOA10(number, TEXT_POINTER);
#endif
    TEXT_POINTER += STRING_LENGTH(TEXT_POINTER);
}

static void near pascal SPELL_EXPANSION(struct Expansion far *expansion);

/* WITH_CLASSES: those around a class come first */
static void near pascal SPELL_NAME(SYMBOL symbol, int with_classes)
{
    NAME name;
    name = symbol->name;
    if (name == TEMPLATE_NAME) {
        SPELL_EXPANSION(AS_CLASS(symbol->type)->expansion);
        return;
    }
    if (with_classes && symbol->storage == SC_TAG && symbol->type->kind == TK_STRUCT) {
        TYPE type;
        type = symbol->type;
#ifdef IDE
        if (COMPILER_USE == USE_EXPRESSION) {   /* a class of the program in the debugger has the class around it there */
            TYPE outer;
            outer = (TYPE) AS_CLASS(type)->scope;
            if (outer) {
                SPELL_NAME(AS_CLASS(outer)->tag, with_classes);
                EMIT_TEXT("::");
            }
        }
        else
#endif
        {
            SCOPE scope;
            scope = AS_CLASS(type)->scope;
            if (scope) {
                scope = scope->outer;
                if (scope && scope->kind == SCOPE_CLASS) {
                    SPELL_NAME(AS_CLASS(scope->type)->tag, with_classes);
                    EMIT_TEXT("::");
                }
            }
        }
    }
    EMIT_TEXT(name->text);
}

/* name<argument,argument> */
static void near pascal SPELL_EXPANSION(struct Expansion far *expansion)
{
    SYMBOL template;
    struct TemplateArgument far *argument;
    struct TemplateParam far *param;
    template = expansion->template;
    SPELL_NAME(template, 0);
    EMIT_CHAR('<');
    for (argument = expansion->arguments, param = TEMPLATE_PARAMETERS(template); argument; argument = argument->next, param = param->next) {
        if (argument->is_value) {
            EXPR value;
            value = argument->what.value;
            switch (value->op) {
            case EOP_CONST:
                EMIT_NUMBER(value->left.number);
                break;
            case EOP_SYMBOL:
            case EOP_MEMBER_PTR_CONST:
                EMIT_CHAR('&');
            case EOP_AUTO:
                SPELL_NAME(value->left.symbol, 0);
                break;
            default:
                break;
            }
        }
        else {
            TYPE type;
            type = argument->what.type;
            if (type->kind == TK_TEMPLATE_PARAM) EMIT_TEXT(TEMPLATE_PARAM(type)->name->text);
            else SPELL_TYPE_INSIDE(type, 0);
        }
        if (argument->next) EMIT_CHAR(',');
    }
    EMIT_CHAR('>');
}

static void near pascal SPELL_QUALIFIERS(int qualifiers, int space_after)
{
    if (qualifiers & TA_CONST) {
        EMIT_TEXT("const");
        if (space_after) EMIT_CHAR(' ');
    }
    if (qualifiers & TA_VOLATILE) {
        EMIT_TEXT("volatile");
        if (space_after) EMIT_CHAR(' ');
    }
}

/* nothing when it is the one of the options */
static void near pascal SPELL_CONVENTION(TYPE function, int space_before)
{
    int convention;
    char near *text;
    convention = -1;
    switch (function->mode) {
    case 1:
        convention = 0;
        text = "cdecl ";
        break;
    case 2:
        convention = 1;
        text = "pascal ";
        break;
    case 3:
        convention = 2;
        text = "_fastcall ";
        break;
    case 4:
        text = "interrupt ";
        break;
    }
    if (CALLING_CONVENTION != convention) {
        if (space_before) EMIT_CHAR(' ');
        EMIT_TEXT(text);
    }
}

static void near pascal SPELL_PARAMETERS(TYPE function);

static void near pascal SPELL_TYPE_INSIDE(TYPE type, int qualifiers)
{
    int kind;
    SYMBOL tag;
    TYPE target;
    int distance;
    if (!type) {
        EMIT_CHAR('?');
        return;
    }
    distance = 0;
    switch (kind = type->kind) {
    case TK_ENUM:
        SPELL_QUALIFIERS(qualifiers, 1);
        tag = ENUM_TAG(type);
        if (tag && tag->storage == SC_TAG) SPELL_NAME(tag, 1);
        else EMIT_TEXT("enum");
        break;
    case TK_MEMBER_PTR:
        if (AS_MEMBER_PTR(type)->flags & TA_CONST) EMIT_TEXT("const ");
        if (AS_MEMBER_PTR(type)->flags & TA_VOLATILE) EMIT_TEXT("volatile ");
        target = AS_MEMBER_PTR(type)->target;
        if (target->kind == TK_FUNCTION) {
            SPELL_TYPE_INSIDE(target->target, 0);
            EMIT_CHAR('(');
            if (target->attributes & FF_FAR) distance++;
            if (MODEL_FAR_CODE != distance) {
                EMIT_TEXT(DISTANCE_NAMES[distance]);
                EMIT_CHAR(' ');
            }
            SPELL_CONVENTION(target, 0);
            SPELL_TYPE_INSIDE(AS_MEMBER_PTR(type)->owner, 0);
            EMIT_TEXT("::*)");
            SPELL_PARAMETERS(target);
        }
        else {
            SPELL_TYPE_INSIDE(target, 0);
            EMIT_CHAR(' ');
            SPELL_TYPE_INSIDE(AS_MEMBER_PTR(type)->owner, 0);
            EMIT_TEXT("::*");
        }
        break;
    case TK_SEG_PTR:
        distance++;
    case TK_FAR_PTR:
    case TK_HUGE_PTR:
        distance++;
    case TK_NEAR_PTR:
        target = type->target;
        if (target->kind == TK_FUNCTION) {
            SPELL_TYPE_INSIDE(target->target, 0);
            EMIT_TEXT(" (");
            SPELL_QUALIFIERS(type->attributes, 1);
            SPELL_CONVENTION(target, 0);
            if (MODEL_FAR_CODE != distance) EMIT_TEXT(KIND_NAMES[kind]);
            EMIT_CHAR(type->attributes & TA_REFERENCE ? '&' : '*');
            SPELL_QUALIFIERS(qualifiers, 0);
            EMIT_CHAR(')');
            SPELL_PARAMETERS(target);
        }
        else {
            int mode;
            SPELL_TYPE_INSIDE(target, type->attributes);
            EMIT_CHAR(' ');
            mode = type->mode;
            if (kind == TK_NEAR_PTR && mode && mode != PM_DATA) EMIT_TEXT(SEGMENT_NAMES[mode]);
            else if (MODEL_FAR_DATA != distance || kind == TK_HUGE_PTR) EMIT_TEXT(KIND_NAMES[kind]);
            EMIT_CHAR(type->attributes & TA_REFERENCE ? '&' : '*');
            if (qualifiers & (TA_CONST | TA_VOLATILE)) {
                EMIT_CHAR(' ');
                SPELL_QUALIFIERS(qualifiers, 0);
            }
        }
        break;
    case TK_ARRAY:
        SPELL_QUALIFIERS(qualifiers, 1);
        SPELL_TYPE_INSIDE(type->target, 0);
        EMIT_CHAR('[');
        if (type->more.count) EMIT_NUMBER(type->more.count);
        EMIT_CHAR(']');
        break;
    case TK_STRUCT:
        SPELL_QUALIFIERS(qualifiers, 1);
        tag = AS_STRUCT(type)->tag;
        if (tag) SPELL_NAME(tag, 1);
        else {
            int flags;
            char near *text;
            flags = AS_STRUCT(type)->flags;
            if (flags & STF_CLASS) text = "class";
            else if (flags & STF_UNION) text = "union";
            else text = "struct";
            EMIT_TEXT(text);
        }
        break;
    case TK_FUNCTION:
        SPELL_TYPE_INSIDE(type->target, 0);
        SPELL_CONVENTION(type, 1);
        SPELL_PARAMETERS(type);
        break;
    case TK_TEMPLATE_PARAM:
        SPELL_QUALIFIERS(qualifiers, 1);
        EMIT_TEXT(TEMPLATE_PARAM(type)->name->text);
        break;
    default:
        SPELL_QUALIFIERS(qualifiers, 1);
        if (CHAR_TYPE->kind == kind) EMIT_TEXT("char");
        else EMIT_TEXT(KIND_NAMES[kind]);
        break;
    }
}

static void near pascal SPELL_PARAMETERS(TYPE function)
{
    struct Param far *param;
    EMIT_CHAR('(');
    if (function->attributes & FF_NO_PROTOTYPE) goto end;
    for (param = function->more.params; param && param->qualifiers & PARAM_HIDDEN; param = param->next) ;
    while (param) {
        SPELL_TYPE_INSIDE(param->type, param->qualifiers);
        param = param->next;
        if (param || function->attributes & FF_ELLIPSIS) EMIT_CHAR(',');
    }
    if (function->attributes & FF_ELLIPSIS) EMIT_TEXT("...");
end:
    EMIT_CHAR(')');
}

/* OWNER: the class that goes before ::, or 0 */
static void near pascal SPELL_FUNCTION_NAME(SYMBOL symbol, TYPE owner)
{
    enum { ORDINARY, OPERATOR, CONVERSION, CONSTRUCTOR, DESTRUCTOR } kind;      /* FK_... */
    if (owner) {
        SPELL_NAME(AS_CLASS(owner)->tag, 1);
        EMIT_TEXT("::");
    }
    if (symbol->type->kind == TK_FUNCTION) {
        kind = symbol->storage == SC_MEMBER ? AS_MEMBER(symbol)->kind : AS_FUNCTION(symbol)->kind;
        if (symbol->name == CONSTRUCTOR_NAME) kind = CONSTRUCTOR;
        else if (symbol->name == DESTRUCTOR_NAME) kind = DESTRUCTOR;
        else if (symbol->name == CONVERSION_NAME) kind = CONVERSION;
        switch (kind) {
        case ORDINARY:
            break;
        case OPERATOR:
            EMIT_TEXT("operator ");
            break;
        case CONVERSION:
            EMIT_TEXT("operator ");
            SPELL_TYPE_INSIDE(symbol->type->target, 0);
            return;
        case CONSTRUCTOR:
            symbol = AS_CLASS(owner)->tag;
            if (AS_CLASS(owner)->expansion) symbol = AS_CLASS(owner)->expansion->template;
            break;
        case DESTRUCTOR:
            EMIT_CHAR('~');
            symbol = AS_CLASS(owner)->tag;
            if (AS_CLASS(owner)->expansion) symbol = AS_CLASS(owner)->expansion->template;
            break;
        }
    }
    SPELL_NAME(symbol, 0);
}

/* a function with its parameters */
char near *far pascal SPELL_SYMBOL(SYMBOL symbol)
{
    char near *start;
    TYPE owner, type;
    BEGIN_TEXT(start);
    owner = 0;
    if (symbol->storage == SC_MEMBER) owner = AS_MEMBER(symbol)->owner;
    else if (symbol->flags & SYMF_CLASS_MEMBER) owner = symbol->storage == SC_ENUM_CONST ? MEMBER_OWNER(symbol) : AS_MEMBER(symbol)->owner;
    type = symbol->type;
    if (type->kind == TK_FUNCTION) SPELL_CONVENTION(type, 0);
    SPELL_FUNCTION_NAME(symbol, owner);
    if (type->kind == TK_FUNCTION) {
        SPELL_PARAMETERS(symbol->type);
        if (symbol->flags & TA_CONST) EMIT_TEXT(" const");
        if (symbol->flags & TA_VOLATILE) EMIT_TEXT(" volatile");
    }
    EMIT_CHAR(0);
    return start;
}

/* only the name, with its class */
char near *far pascal SPELL_SYMBOL_NAME(SYMBOL symbol)
{
    char near *start;
    TYPE owner;
    BEGIN_TEXT(start);
    owner = 0;
    if (symbol->storage == SC_MEMBER) owner = AS_MEMBER(symbol)->owner;
    SPELL_FUNCTION_NAME(symbol, owner);
    EMIT_CHAR(0);
    return start;
}

char near *far pascal SPELL_MEMBER(NAME name, TYPE type)
{
    char near *start;
    BEGIN_TEXT(start);
    SPELL_NAME(AS_CLASS(type)->tag, 1);
    EMIT_TEXT("::");
    EMIT_TEXT(name->text);
    EMIT_CHAR(0);
    return start;
}

char near *far pascal SPELL_TYPE(TYPE type, int qualifiers)
{
    char near *start;
    BEGIN_TEXT(start);
    SPELL_TYPE_INSIDE(type, qualifiers);
    EMIT_CHAR(0);
    return start;
}

char near *far pascal SPELL_EXPR_TYPE(EXPR value)
{
    return SPELL_TYPE(value->type, value->flags);
}

/* operator RESULT() */
char near *far pascal SPELL_CONVERSION(TYPE result)
{
    char near *start;
    BEGIN_TEXT(start);
    EMIT_TEXT("operator ");
    SPELL_TYPE_INSIDE(result, 0);
    EMIT_TEXT("()");
    EMIT_CHAR(0);
    return start;
}

/* the type of an argument; of a function it is a pointer to it */
static void near pascal SPELL_ARGUMENT(EXPR value)
{
    SYMBOL function;
    if (value->op == EOP_OVERLOADED) {
        function = value->left.symbol;
ordinary:
        SPELL_TYPE_INSIDE(MAKE_POINTER_TYPE(function->type, 0, 0, 0), 0);
    }
    else if (value->op == EOP_OVERLOADED_MEMBER) {
        function = *(SYMBOL far *) value->w14;
        if (AS_MEMBER(function)->flags & FNF_STATIC) goto ordinary;
        SPELL_TYPE_INSIDE(NEW_MEMBER_PTR_TYPE(function->type, AS_MEMBER(function)->owner, 1, 0), 0);
    }
    else SPELL_TYPE_INSIDE(value->type, value->flags);
}

/* the name and the types of the arguments */
char near *far pascal SPELL_CALL(SYMBOL function, EXPR arguments)
{
    char near *start;
    TYPE owner;
    BEGIN_TEXT(start);
    owner = 0;
    if (function->storage == SC_MEMBER) owner = AS_MEMBER(function)->owner;
    SPELL_FUNCTION_NAME(function, owner);
    EMIT_CHAR('(');
    while (arguments) {
        if (arguments->op != EOP_LIST) {
            SPELL_ARGUMENT(arguments);
            break;
        }
        SPELL_ARGUMENT(arguments->left.expr);
        arguments = arguments->right.expr;
        EMIT_CHAR(',');
    }
    EMIT_CHAR(')');
    EMIT_CHAR(0);
    return start;
}

/* NAME may be a word of the language, which stands for a function with a special name */
char far *far pascal SPELL_MEMBER_NAME(NAME name, TYPE type, TYPE result)
{
    char near *start;
    int token;
    token = name->token;
    if (!token) return name->text;
    if (token == TOK_OPERATOR_CONVERSION) return SPELL_CONVERSION(result);
    BEGIN_TEXT(start);
    switch (token) {
    case TOK_RBRACE:
        EMIT_CHAR('~');
    case TOK_LBRACE:
        SPELL_NAME(AS_CLASS(type)->tag, 0);
        EMIT_TEXT("()");
        break;
    default:
        EMIT_TEXT("operator ");
        EMIT_TEXT(KEYWORDS[token]->text);
        break;
    }
    EMIT_CHAR(0);
    return start;
}

/* of a member only the name with its class */
char near *far pascal SPELL_QUALIFIED(SYMBOL symbol)
{
    char near *start;
    if (symbol->storage != SC_MEMBER) return SPELL_SYMBOL(symbol);
    BEGIN_TEXT(start);
    SPELL_FUNCTION_NAME(symbol, AS_MEMBER(symbol)->owner);
    EMIT_CHAR(0);
    return start;
}

char near *far pascal SPELL_STRUCT(TYPE type)
{
    char near *start;
    NAME name;
    BEGIN_TEXT(start);
    if (AS_STRUCT(type)->tag) {
        name = AS_STRUCT(type)->tag->name;
        if (name == BLANK_NAME) EMIT_TEXT("struct");
        else SPELL_NAME(AS_STRUCT(type)->tag, 1);
    }
    else EMIT_TEXT("struct");
    EMIT_CHAR(0);
    return start;
}

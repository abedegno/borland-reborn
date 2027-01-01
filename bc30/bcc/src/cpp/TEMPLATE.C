/* in BCC: 3 at 10EF */
/* opts: -b- */
/* TEMPLATE.C: templates.

   A class template is a symbol SC_TEMPLATE that keeps its body only as recorded tokens; nothing in it is checked before a use. A member
   that is defined outside of the class is kept in the same way, in a list at the template. A function template is an ordinary function
   symbol with template_params, its type has TK_TEMPLATE_PARAM where a parameter stands, and its body is kept as of an inline function.

   X<int> looks for an Expansion with the same arguments, or makes one with a new structure type. The tokens of the class are then read
   again by PARSE_CLASS_BODY, in a scope where the names of the parameters are tags and constants for the arguments. A function is made
   when a call or a declaration fits the type of its template: the comparison of the types finds the arguments.

   Code comes later. Each new Expansion goes into the queue KEPT_BODIES, and at the end of the file EXPAND_WAITING_TEMPLATES replays the
   bodies of the functions and members that are needed. By the option -Jg they go into common segments, of which the linker keeps one
   (TEMPLATES_COMMON), are global (TEMPLATES_GLOBAL), or are left to another file (TEMPLATES_EXTERNAL). */
#define TEMPLATE_C
#include "TREES.H"
#include "CPP.H"
#include "DIAG.H"
#include "TOKEN.H"
#include "INPUT.H"
#include "MEMORY.H"
#include "OPTIONS.H"
#include "DECL.H"
#include "TYPES.H"
#include "EXPRPARS.H"
#include "CLASSES.H"
#include "CPPFILE.H"

#define MSG_DEFAULT_REDECLARED  0x75
#define MSG_DEFAULT_REDECLARED_FOR 0x76
#define MSG_DEFAULT_MISMATCH    0x77
#define MSG_DEFAULT_MISMATCH_FOR 0x78
#define MSG_DEFAULT_MISSING     0xCD
#define MSG_DEFAULT_MISSING_AFTER 0xCE
#define MSG_LESS_EXPECTED       0xD7
#define MSG_ARGUMENT_MISMATCH   0x121
#define MSG_ARGUMENT_MISMATCH_NUMBER 0x122
#define MSG_TOO_FEW_ARGUMENTS   0x123
#define MSG_EXTRA_ARGUMENT      0x124
#define MSG_ARGUMENT_NOT_CONSTANT 0x125
#define MSG_BAD_ARGUMENT_LIST   0x126
#define MSG_ARGUMENT_NOT_SCALAR 0x127
#define MSG_ARGUMENT_NOT_USED   0x128
#define MSG_ONLY_TYPE_ARGUMENTS 0x129
#define MSG_NOT_CLASS_OR_FUNCTION 0x12B
#define MSG_BAD_QUALIFIED_NAME  0x12C

#define KEEP_TEMPLATE_ARGUMENT  15      /* for KEEP_ALLOC */
#define KEEP_TEMPLATE_PARAM     16
#define KEEP_TEMPLATE_MEMBER    17
#define KEEP_EXPANSION          18
#define KEEP_WAITING_EXPANSION  19

enum StorageClass { STORAGE_NONE = 0, STORAGE_LAST = SC_INLINE };
enum Space { LOWEST_SPACE, HIGHEST_SPACE = SPACE_LABEL };

/* with -b- an enumeration is a byte */
#define PARAM_OF(type)          (*(struct TemplateParam far *far *) &(type)->attributes)        /* of TK_TEMPLATE_PARAM */
#define PARAM_OF_SYMBOL(symbol) (*(struct TemplateParam far *far *) &(symbol)->value)           /* while the template is read */
#define FNF_MADE_BY_CALL 0x2000         /* FunctionSymbol.flags: only a call wanted it, and the program did not declare it */

int far pascal PEEK_TOKEN(void);
int far pascal PEEK_KIND(void);
void far pascal PUT_SYMBOL_NAME(SYMBOL symbol);
void far pascal PUT_CODE_STRING(char far *text);
extern NAME BLANK_NAME, TEMPLATE_NAME;
extern unsigned long LINE_POSITION;

/* something that is made from a template, in the order of use */
struct WaitingExpansion {
    struct WaitingExpansion far *next;
    struct Expansion far *expansion;
    byte mode;                          /* 8h: TEMPLATE_MODE; nothing reads it */
};

int FLAG_7FBC;
int FLAG_7FBA;
int OUTER_INLINE_BODY;
int FLAG_7FB6;
static SCOPE ARGUMENT_SCOPE;            /* the one that DECLARE_TEMPLATE_NAMES made; nothing reads it */
unsigned TEMPLATE_DEPTH;
SYMBOL EXPANDED_TEMPLATE;
struct Expansion far *CURRENT_EXPANSION;
struct Queue KEPT_BODIES;
static struct TemplateParam far *DECLARED_PARAMETERS;   /* of the function template that is being read; nothing reads it */
static struct TemplateArgument far *PRESENT_ARGUMENTS;  /* that SUBSTITUTE_TYPE puts in; nothing reads it but DECLARE_TEMPLATE_NAMES */
static int MEANINGS_ARE_TYPES;          /* TemplateParam.meaning is a type */

static TYPE near pascal SUBSTITUTE_TYPE(TYPE type, int _ss *changed);
static int near pascal MATCH_TYPE(TYPE pattern, int pattern_qualifiers, TYPE type, int qualifiers, int exactly);
static void near pascal MAKE_TEMPLATE_CLASS(struct Expansion far *expansion);
static TYPE near pascal SUBSTITUTE_CLASS(TYPE type, int _ss *changed);

static struct TemplateParam far *near pascal ADD_PARAMETER(struct TemplateParam far *_ss *first, NAME name, int is_value)
{
    struct TemplateParam far *param;
    struct TemplateParam far *other;
    struct TemplateParam far *next;

    param = KEEP_ALLOC(sizeof(struct TemplateParam), KEEP_TEMPLATE_PARAM);
    param->next = 0;
    param->name = name;
    param->is_value = is_value;
    other = *first;
    if (other) {
        for (;;) {
            if (other->name == name && name)
                REPORT_NAME_ERROR(MSG_MULTIPLE_DECLARATION, name);
            next = other->next;
            if (!next)
                break;
            other = next;
        }
        other->next = param;
    } else
        *first = param;
    return param;
}

static void near pascal FREE_ARGUMENTS(struct TemplateArgument far *argument)
{
    struct TemplateArgument far *freed;

    while (argument) {
        freed = argument;
        argument = argument->next;
        HEAP_FREE(freed);
    }
}

/* copies the arguments from the heap into the memory that stays, and frees them */
static struct TemplateArgument far *near pascal KEEP_ARGUMENTS(struct TemplateArgument far *argument)
{
    struct TemplateArgument far *kept;

    if (!argument)
        return 0;
    kept = KEEP_ALLOC(sizeof(struct TemplateArgument), KEEP_TEMPLATE_ARGUMENT);
    kept->next = KEEP_ARGUMENTS(argument->next);
    kept->is_value = argument->is_value;
    if (kept->is_value)
        kept->what.value = PACK_SIMPLE_EXPR(argument->what.value);
    else
        kept->what.type = argument->what.type;
    HEAP_FREE(argument);
    return kept;
}

/* a class template is declared again: its parameters have to be the same, and default values may be added from the end on */
static void near pascal CHECK_PARAMETERS(SYMBOL template, struct TemplateParam far *param)
{
    struct TemplateParam far *old;
    NAME name;
    register int had_default, has_default;

    had_default = has_default = 0;
    for (old = AS_TEMPLATE(template)->parameters; old && param; old = old->next, param = param->next) {
        if (old->is_value) {
            if (!TYPES_COMPATIBLE(old->type, param->type, COMPARE_EXACTLY)) {
                REPORT_SYMBOL_ERROR(MSG_REDECLARED_TYPE, template);
                return;
            }
            if (old->default_value)
                had_default = 1;
            if (param->default_value) {
                name = param->name;
                if (had_default) {
                    REPORT_NAME_ERROR(name ? MSG_DEFAULT_REDECLARED_FOR : MSG_DEFAULT_REDECLARED, name);
                    return;
                }
                has_default = 1;
            } else if (had_default) {
                name = param->name;
                param->default_value = old->default_value;
            } else if (has_default) {
                REPORT_NAME_ERROR(name ? MSG_DEFAULT_MISSING_AFTER : MSG_DEFAULT_MISSING, name);
                return;
            }
        } else if (has_default) {
            REPORT_NAME_ERROR(name ? MSG_DEFAULT_MISSING_AFTER : MSG_DEFAULT_MISSING, name);
            return;
        }
    }
    if (param != old)
        REPORT_SYMBOL_ERROR(MSG_REDECLARED_TYPE, template);
}

/* the template of which QUALIFIER is a class whose arguments are the parameters themselves, in their order: X<T> in
   template <class T> void X<T>::f() */
static SYMBOL near pascal TEMPLATE_OF_QUALIFIER(TYPE qualifier, struct TemplateParam far *parameters)
{
    struct Expansion far *expansion;
    struct TemplateArgument far *argument;
    struct TemplateParam far *param;
    SYMBOL symbol;
    EXPR value;

    if (qualifier->kind == TK_STRUCT) {
        expansion = AS_CLASS(qualifier)->expansion;
        if (expansion) {
            argument = expansion->arguments;
            param = parameters;
            do {
                symbol = param->meaning.symbol;
                if (param->is_value) {
                    value = argument->what.value;
                    if (value->op != EOP_AUTO || value->left.symbol != symbol)
                        return 0;
                } else if (argument->what.type != symbol->type)
                    return 0;
                argument = argument->next;
                param = param->next;
            } while (argument);
            if (param)
                return 0;
            return expansion->template;
        }
    }
    return 0;
}

/* keeps the definition of a member that stands outside of the class; the declarator has been read */
static void near pascal KEEP_MEMBER(SYMBOL template, TYPE type, int distance, struct TemplateParam far *parameters)
{
    struct TemplateMember far *member;
    register unsigned count;

    count = LAST_DECLARATION.this_qualifiers;
    if (type->kind == TK_FUNCTION) {
        if (TOKEN.kind != TOK_LBRACE && TOKEN.kind != TOK_COLON) {
            REPORT_AND_SKIP(MSG_DECLARATION_SYNTAX);
            return;
        }
        count |= type->attributes & FF_FAR ? SYMF_FAR : SYMF_IN_NEAR_SEGMENT;
        if (type->mode == CONV_PASCAL)
            count |= SYMF_PASCAL;
        else if (type->mode == CONV_FASTCALL)
            count |= SYMF_FASTCALL;
    } else if (TOKEN.kind != TOK_SEMICOLON && TOKEN.kind != TOK_ASSIGN && TOKEN.kind != TOK_LPAREN) {
        REPORT_AND_SKIP(MSG_DECLARATION_SYNTAX);
        return;
    }
    if (template->name == LAST_DECLARATION.name) {
        LAST_DECLARATION.name = CONSTRUCTOR_NAME;
        LAST_DECLARATION.name_kind = NAME_CONSTRUCTOR;
    }
    member = KEEP_ALLOC(sizeof(struct TemplateMember), KEEP_TEMPLATE_MEMBER);
    member->name = LAST_DECLARATION.name;
    member->name_kind = LAST_DECLARATION.name_kind;
    member->type = type;
    member->flags = count;
    member->qualifiers = DECL_QUALIFIERS;
    member->distance = distance;
    member->parameters = parameters;
    member->no_type_given = NO_TYPE_GIVEN;
    member->next = AS_TEMPLATE(template)->members;
    AS_TEMPLATE(template)->members = member;
    member->body = START_RECORDING(PEEK_STREAM);
    if (type->kind == TK_FUNCTION) {
        if (TOKEN.kind == TOK_COLON)
            while (TOKEN_USES[NEXT_TOKEN()] & TU_EXPRESSION)
                ;
        if (TOKEN.kind == TOK_LBRACE) {
            count = 0;
            for (;;) {
                switch (TOKEN.kind) {
                case TOK_EOF:
                    REPORT_ERROR(MSG_COMPOUND_NOT_CLOSED);
                    goto end;
                case TOK_LBRACE:
                    count++;
                    break;
                case TOK_RBRACE:
                    if (!--count)
                        goto end;
                }
                NEXT_TOKEN();
            }
        }
    } else {
        while (TOKEN.kind != TOK_SEMICOLON) {
            if (TOKEN.kind == TOK_LBRACE || TOKEN.kind == TOK_EOF) {
                REPORT_ERROR(MSG_SEMICOLON_MISSING);
                break;
            }
            NEXT_TOKEN();
        }
    }
end:
    STOP_RECORDING();
    if (TOKEN.kind == TOK_RBRACE)
        NEXT_TOKEN();
}

/* sets SYMF_USED of the parameters of a template that are in TYPE */
static void near pascal MARK_PARAMETERS(TYPE type)
{
    struct Param far *param;
    struct TemplateArgument far *argument;

    switch (type->kind) {
    case TK_TEMPLATE_PARAM:
        PARAM_OF(type)->meaning.symbol->flags |= SYMF_USED;
        break;
    case TK_FUNCTION:
        MARK_PARAMETERS(type->target);
        for (param = type->more.params; param; param = param->next)
            MARK_PARAMETERS(param->type);
        break;
    case TK_NEAR_PTR:
    case TK_FAR_PTR:
    case TK_HUGE_PTR:
    case TK_SEG_PTR:
        MARK_PARAMETERS(type->target);
        break;
    case TK_ARRAY:
        MARK_PARAMETERS(type->target);
        break;
    case TK_MEMBER_PTR:
        MARK_PARAMETERS(AS_MEMBER_PTR(type)->target);
        MARK_PARAMETERS(AS_MEMBER_PTR(type)->owner);
        break;
    case TK_STRUCT:
        if (AS_CLASS(type)->expansion)
            for (argument = AS_CLASS(type)->expansion->arguments; argument; argument = argument->next)
                if (!argument->is_value)
                    MARK_PARAMETERS(argument->what.type);
        break;
    case TK_ENUM:
        break;
    }
}

/* what stands after template <...> when it is not a class: a function, or a member of a template class */
static void near pascal PARSE_FUNCTION_TEMPLATE(struct TemplateParam far *parameters, int has_values)
{
    struct TemplateParam far *param;
    TYPE type;
    DECLARATOR declarator;
    SYMBOL function;
    SYMBOL template;
    enum StorageClass storage;
    struct Param far *function_param;
    int is_member;
    unsigned function_flags;
    int number;

    ENTER_SCOPE(SCOPE_TEMPLATE, CURRENT_SCOPE);
    number = 0;
    for (param = parameters; param; param = param->next) {
        NAME name = param->name;
        TYPE its_type;
        enum StorageClass its_storage;
        enum Space space;
        SYMBOL symbol;
        unsigned flags;

        flags = SYMF_USED | SYMF_WARNED;
        if (!name) {
            name = BLANK_NAME;
            flags |= SYMF_NAMELESS;
        }
        if (param->is_value) {
            its_storage = SC_GLOBAL;
            space = 0;
            its_type = param->type;
        } else {
            its_storage = SC_TAG;
            space = SPACE_TAG;
            its_type = MAKE_TEMPLATE_PARAM_TYPE((SYMBOL) param);
            its_type->debug_id = ++number;
        }
        symbol = param->meaning.symbol = DECLARE_SYMBOL(name, CURRENT_SCOPE, space, its_storage, its_type, 0, flags);
        PARAM_OF_SYMBOL(symbol) = param;
    }
    FLAG_7FBA = 1;
    DECLARED_PARAMETERS = parameters;
    NO_TYPE_GIVEN = 1;
    type = PARSE_DECL_SPECIFIERS();
    if (!type)
        goto end;
    storage = DECL_STORAGE;
    if (DECL_STORAGE == SC_EXTERN)
        storage = 0;
    else if (storage && storage != SC_INLINE) {
        REPORT_ERROR(MSG_STORAGE_NOT_ALLOWED, (char far *) STORAGE_TEXTS[storage]);
        storage = 0;
    }
    PARAMETER_DEPTH = 1;
    declarator = PARSE_DECLARATOR(1, 0);
    PARAMETER_DEPTH = 0;
    if (!declarator)
        goto end;
    type = BIND_DECLARATOR(declarator, type);
    if (LAST_DECLARATION.qualifier) {
        SYMBOL class_template = TEMPLATE_OF_QUALIFIER(LAST_DECLARATION.qualifier, parameters);

        if (class_template) {
            KEEP_MEMBER(class_template, type, declarator->modifiers.distance, parameters);
            goto end;
        }
        REPORT_ERROR(MSG_BAD_QUALIFIED_NAME, (char far *) SPELL_TYPE(LAST_DECLARATION.qualifier, 0), (char far *) LAST_DECLARATION.name->text);
        REPORT_AND_SKIP(0);
        goto end;
    }
    if (type->kind != TK_FUNCTION) {
        REPORT_AND_SKIP(MSG_NOT_CLASS_OR_FUNCTION);
        goto end;
    }
    if (has_values)
        REPORT_ERROR(MSG_ONLY_TYPE_ARGUMENTS);
    for (param = parameters; param; param = param->next)
        param->meaning.symbol->flags &= ~SYMF_USED;
    for (function_param = type->more.params; function_param; function_param = function_param->next)
        MARK_PARAMETERS(function_param->type);
    for (param = parameters; param; param = param->next)
        if (!(param->meaning.symbol->flags & SYMF_USED)) {
            REPORT_SYMBOL_ERROR(MSG_ARGUMENT_NOT_USED, param->meaning.symbol);
            param->meaning.symbol->flags |= SYMF_USED;
        }
    function_flags = type->attributes & FF_FAR ? SYMF_FAR : SYMF_IN_NEAR_SEGMENT;
    if (type->mode == CONV_PASCAL)
        function_flags |= SYMF_PASCAL;
    else if (type->mode == CONV_FASTCALL)
        function_flags |= SYMF_FASTCALL;
    function_flags |= LAST_DECLARATION.this_qualifiers;
    if (TOKEN.kind == TOK_LBRACE)
        function_flags |= SYMF_ASSIGNED;
    template = DECLARE_CPP_FUNCTION(GLOBAL_SCOPE, storage == SC_INLINE ? SC_STATIC : SC_EXTERN, type, 0,
                                    function_flags | SYMF_USED | SYMF_WARNED, &is_member);
    template->segment = 0;
    AS_FUNCTION(template)->template_params = parameters;
    if (storage == SC_INLINE)
        AS_FUNCTION(template)->flags |= FNF_INLINE;
    if (TOKEN.kind == TOK_LBRACE) {
        KEEP_INLINE_BODY(template);
        if (storage != SC_INLINE)
            AS_FUNCTION(template)->flags &= ~(FNF_INLINE | FNF_EXPANDS);
        if (TOKEN.kind == TOK_RBRACE)
            NEXT_TOKEN();
    }
    /* functions that were declared before the template can be made from it */
    function = FIND_IN_SCOPE(template->name, 0, GLOBAL_SCOPE);
    if (function->type && function->type->kind == TK_FUNCTION)
        do {
            if (AS_FUNCTION(function)->template_params)
                continue;
            if (function->flags & SYMF_ASSIGNED)
                continue;
            MATCH_FUNCTION_TEMPLATE(template, function, 0);
        } while ((function = AS_FUNCTION(function)->overloaded) != 0);
end:
    LEAVE_SCOPE();
    FLAG_7FBA = 0;
}

/* whether two arguments are the same constant */
static int near pascal SAME_VALUE(EXPR a, EXPR b)
{
    if (!a || !b)
        return 0;
    if (a->op != b->op)
        return 0;
    switch (a->op) {
    case EOP_CONST:
        if (a->left.number == b->left.number)
            return 1;
        break;
    case EOP_MEMBER_PTR_CONST:
        if (a->left.symbol == b->left.symbol)
            return 1;
        break;
    case EOP_SYMBOL:
        if (a->left.symbol == b->left.symbol && a->right.offset == b->right.offset)
            return 1;
        break;
    case EOP_ERROR:
        return 1;
    }
    return 0;
}

/* the class that the template gives with these arguments, which come from the heap and are used up. Returns whether it was there
   already. IS_DEPENDENT: an argument is a parameter of another template, so nothing else can find this class */
static int near pascal FIND_EXPANSION(SYMBOL template, struct TemplateArgument far *arguments, int is_dependent, int flags,
                                      struct Expansion far *_ss *result)
{
    struct Expansion far *expansion;
    TYPE type;
    SYMBOL symbol;
    struct TemplateArgument far *old;
    struct TemplateArgument far *argument;

    if (!(flags & EXF_WRONG))
        for (expansion = AS_TEMPLATE(template)->expansions; expansion; expansion = expansion->next) {
            argument = arguments;
            old = expansion->arguments;
            do {
                if (old->is_value) {
                    if (!SAME_VALUE(old->what.value, argument->what.value))
                        goto next;
                } else if (!TYPES_COMPATIBLE(old->what.type, argument->what.type, COMPARE_EXACTLY))
                    goto next;
                argument = argument->next;
                old = old->next;
            } while (argument && old);
            FREE_ARGUMENTS(arguments);
            expansion->only_in_inline &= READING_INLINE_BODY;
            *result = expansion;
            return 1;
        next:;
        }
    type = NEW_STRUCT_TYPE(AS_TEMPLATE(template)->class_flags);
    AS_CLASS(type)->options = AS_TEMPLATE(template)->options;
    symbol = DECLARE_SYMBOL(TEMPLATE_NAME, GLOBAL_SCOPE, SPACE_TAG, SC_TAG, type, 0, SYMF_NAMELESS);
    expansion = KEEP_ALLOC(sizeof(struct Expansion), KEEP_EXPANSION);
    expansion->type = type;
    expansion->mode = TEMPLATE_MODE;
    expansion->flags = flags;
    expansion->template = template;
    expansion->arguments = KEEP_ARGUMENTS(arguments);
    expansion->only_in_inline = READING_INLINE_BODY;
    if (!is_dependent) {
        expansion->next = AS_TEMPLATE(template)->expansions;
        AS_TEMPLATE(template)->expansions = expansion;
    }
    AS_CLASS(type)->tag = symbol;
    AS_CLASS(type)->expansion = expansion;
    *result = expansion;
    return 0;
}

/* a class of a template is used: its body is read now, its functions come at the end of the file */
static void near pascal USE_EXPANSION(struct Expansion far *expansion, int is_known)
{
    SYMBOL template = expansion->template;
    struct WaitingExpansion far *waiting;

    if (!(expansion->flags & EXF_SPECIAL)) {
        expansion->only_in_inline &= READING_INLINE_BODY;
        if (!is_known) {
            waiting = KEEP_ALLOC(sizeof(struct WaitingExpansion), KEEP_WAITING_EXPANSION);
            waiting->next = 0;
            waiting->expansion = expansion;
            waiting->mode = TEMPLATE_MODE;
            if (KEPT_BODIES.first)
                ((struct WaitingExpansion far *) KEPT_BODIES.last)->next = waiting;
            else
                KEPT_BODIES.first = waiting;
            KEPT_BODIES.last = waiting;
        }
        if (AS_TEMPLATE(template)->body && !AS_CLASS(expansion->type)->size && !RECORDING_STREAM)
            MAKE_TEMPLATE_CLASS(expansion);
    }
}

/* TYPE with what the parameters of the template mean now */
static TYPE near pascal SUBSTITUTE_TYPE(TYPE type, int _ss *changed)
{
    int part_changed;
    TYPE target;
    TYPE owner;
    struct Param far *param;
    struct Param far *copy;
    struct Param far *first;
    struct Param far *last;
    struct TemplateArgument far *arguments;
    int are_types;

    switch (type->kind) {
    case TK_TEMPLATE_PARAM:
        *changed = 1;
        return MEANINGS_ARE_TYPES ? PARAM_OF(type)->meaning.type : PARAM_OF(type)->meaning.symbol->type;
    case TK_FUNCTION:
        target = SUBSTITUTE_TYPE(type->target, &part_changed);
        first = last = 0;
        for (param = type->more.params; param; param = param->next) {
            copy = KEEP_ALLOC(sizeof(struct Param), KEEP_PARAM);
            copy->name = param->name;
            copy->wC = param->wC;
            copy->wD = param->wD;
            copy->qualifiers = param->qualifiers;
            copy->default_value = param->default_value;
            copy->type = SUBSTITUTE_TYPE(param->type, &part_changed);
            copy->next = 0;
            if (first)
                last->next = copy;
            else
                first = copy;
            last = copy;
        }
        *changed = 1;
        return NEW_FUNCTION_TYPE(target, first, type->mode, type->attributes);
    case TK_NEAR_PTR:
    case TK_FAR_PTR:
    case TK_HUGE_PTR:
    case TK_SEG_PTR:
        target = SUBSTITUTE_TYPE(type->target, changed);
        if (*changed)
            type = NEW_POINTER_TYPE(target, type->kind, type->attributes, type->more.base, type->mode);
        return type;
    case TK_ARRAY:
        target = SUBSTITUTE_TYPE(type->target, changed);
        if (*changed)
            type = NEW_ARRAY_TYPE(type->more.count, target, type->attributes);
        break;
    case TK_MEMBER_PTR:
        target = SUBSTITUTE_TYPE(AS_MEMBER_PTR(type)->target, changed);
        owner = SUBSTITUTE_TYPE(AS_MEMBER_PTR(type)->owner, &part_changed);
        if (*changed |= part_changed)
            type = NEW_MEMBER_PTR_TYPE(target, owner, AS_MEMBER_PTR(type)->bases, AS_MEMBER_PTR(type)->flags);
        return type;
    case TK_STRUCT:
        if (AS_CLASS(type)->expansion) {
            arguments = PRESENT_ARGUMENTS;
            are_types = MEANINGS_ARE_TYPES;
            type = SUBSTITUTE_CLASS(type, changed);
            PRESENT_ARGUMENTS = arguments;
            MEANINGS_ARE_TYPES = are_types;
            return type;
        }
        break;
    case TK_ENUM:
        break;
    }
    *changed = 0;
    return type;
}

/* a class of a template whose arguments depend on the parameters: the class with the present arguments instead */
static TYPE near pascal SUBSTITUTE_CLASS(TYPE type, int _ss *changed)
{
    struct Expansion far *expansion;
    struct TemplateArgument far *old;
    struct TemplateArgument far *first;
    struct TemplateArgument far *last;
    struct TemplateArgument far *argument;
    int is_known;
    int flags;

    expansion = AS_CLASS(type)->expansion;
    *changed = 0;
    flags = 0;
    first = last = 0;
    for (old = expansion->arguments; old; old = old->next) {
        argument = HEAP_ALLOC(sizeof(struct TemplateArgument));
        argument->next = 0;
        argument->is_value = old->is_value;
        argument->qualifiers = old->qualifiers;
        if (argument->is_value) {
            EXPR value = old->what.value;

            if (value->op == EOP_AUTO) {        /* a parameter: see EXPAND_TEMPLATE */
                SYMBOL symbol = PARAM_OF_SYMBOL(value->left.symbol)->meaning.symbol;

                value = VALUE_ARGUMENT(symbol)->what.value;
            }
            argument->what.value = value;
        } else {
            int its_changed;

            argument->what.type = SUBSTITUTE_TYPE(old->what.type, &its_changed);
            *changed |= its_changed;
            if (!argument->what.type)
                flags |= EXF_WRONG;
        }
        if (last)
            last->next = argument;
        else
            first = argument;
        last = argument;
    }
    *changed = 1;
    is_known = FIND_EXPANSION(expansion->template, first, 0, flags, &expansion);
    USE_EXPANSION(expansion, is_known);
    return expansion->type;
}

/* makes the names of the parameters mean the arguments of EXPANSION. For a class in a scope of its own; for a function in the scope
   of its parameters, which is there */
void far pascal DECLARE_TEMPLATE_NAMES(struct Expansion far *expansion, struct TemplateParam far *param)
{
    struct TemplateArgument far *argument;
    NAME name;
    SYMBOL symbol;
    unsigned flags;

    if (!MEANINGS_ARE_TYPES)
        ENTER_SCOPE(SCOPE_TEMPLATE, CURRENT_SCOPE);
    PRESENT_ARGUMENTS = expansion->arguments;
    for (argument = PRESENT_ARGUMENTS; argument; argument = argument->next, param = param->next) {
        name = param->name;
        flags = SYMF_USED | SYMF_WARNED;
        if (!name) {
            name = BLANK_NAME;
            flags |= SYMF_NAMELESS;
        }
        if (argument->is_value) {
            symbol = DECLARE_SYMBOL(name, CURRENT_SCOPE, 0, SC_TEMPLATE_VALUE, param->type, 0, flags);
            VALUE_ARGUMENT(symbol) = argument;
        } else
            symbol = DECLARE_SYMBOL(name, CURRENT_SCOPE, SPACE_TAG, SC_TAG, argument->what.type, 0, flags);
        param->meaning.symbol = symbol;
    }
}

/* reads the body of the class once more, with the arguments of EXPANSION. What the compiler was reading is put back afterwards */
static void near pascal MAKE_TEMPLATE_CLASS(struct Expansion far *expansion)
{
    SYMBOL template;
    SYMBOL outer_template;
    int outer_inline_body;
    int reading_inline_body;
    struct Expansion far *outer_expansion;
    SCOPE scope;
    int line;
    int file;
    char far *message_file;
    SYMBOL member;
    SYMBOL function;
    struct Token token;
    struct Token next_one;

    if (AS_CLASS(expansion->type)->size || expansion->flags & (EXF_BEING_MADE | EXF_WRONG))
        return;
    template = expansion->template;
    message_file = MESSAGE_FILE;
    file = CURRENT_FILE;
    line = CURRENT_LINE;
    token = TOKEN;
    next_one = NEXT_ONE;
    NEXT_ONE.kind = TOK_NONE;
    scope = CURRENT_SCOPE;
    CURRENT_SCOPE = GLOBAL_SCOPE;
    MEANINGS_ARE_TYPES = 0;
    REPLAY_TOKENS(PEEK_STREAM, AS_TEMPLATE(template)->body);
    expansion->flags |= EXF_BEING_MADE;
    expansion->outer = CURRENT_EXPANSION;
    outer_template = EXPANDED_TEMPLATE;
    EXPANDED_TEMPLATE = template;
    outer_expansion = CURRENT_EXPANSION;
    CURRENT_EXPANSION = expansion;
    outer_inline_body = OUTER_INLINE_BODY;
    OUTER_INLINE_BODY |= READING_INLINE_BODY;
    reading_inline_body = READING_INLINE_BODY;
    READING_INLINE_BODY = 0;
    TEMPLATE_DEPTH++;
    PARSE_CLASS_BODY(expansion->type, 1, 1);
    TEMPLATE_DEPTH--;
    OUTER_INLINE_BODY = outer_inline_body;
    READING_INLINE_BODY = reading_inline_body;
    EXPANDED_TEMPLATE = outer_template;
    CURRENT_EXPANSION = outer_expansion;
    CURRENT_SCOPE = scope;
    if (CURRENT_SCOPE->kind == SCOPE_FUNCTION)
        TEMPORARIES = (struct Temporary far *near *) &FUNCTION_STATE.destructions;
    else
        TEMPORARIES = (struct Temporary far *near *) &FILE_DESTRUCTORS;
    expansion->flags -= EXF_BEING_MADE;
    if (TOKEN.kind == TOK_RBRACE)
        NEXT_TOKEN();
    TOKEN = token;
    NEXT_ONE = next_one;
    MESSAGE_FILE = message_file;
    CURRENT_FILE = file;
    MESSAGE_LINE = CURRENT_LINE = line;
    if (!TEMPLATE_DEPTH && !READING_MEMBERS && !READING_INLINE_BODY && !NESTED_BODIES && WAITING_CLASSES)
        READ_WAITING_CLASSES();
    if (ASSEMBLY_OUTPUT && expansion->mode == TEMPLATES_COMMON)
        for (member = AS_CLASS(expansion->type)->members; member; member = member->next) {
            if (member->storage != SC_MEMBER)
                continue;
            if (member->type->kind == TK_FUNCTION) {
                for (function = member; function; function = AS_MEMBER(function)->overloaded)
                    function->flags |= SYMF_COMMON;
            } else if (AS_MEMBER(member)->flags & FNF_STATIC)
                member->flags |= SYMF_COMMON;
        }
}

/* template <...> class X ...: only keeps the tokens */
static void near pascal PARSE_CLASS_TEMPLATE(struct TemplateParam far *parameters)
{
    SYMBOL template;
    int has_modifier;
    struct Expansion far *expansion;
    register unsigned flags;
    register unsigned options;

    flags = TOKEN.kind == TOK_CLASS ? STF_CLASS : 0;
    options = 0;
    has_modifier = 0;
    for (;;) {
        switch (NEXT_TOKEN()) {
        case TOK_FAR:
            flags |= STF_FAR_THIS;
            break;
        case TOK_HUGE:
            flags |= STF_FAR_THIS | STF_FAR_OBJECT;
            break;
        case TOK_EXPORT:
            flags |= STF_FAR_THIS | STF_FAR_OBJECT | STF_EXPORT;
            break;
        default:
            goto modifiers_read;
        case TOK_NEAR:
            break;
        }
        if (has_modifier)
            REPORT_ERROR(MSG_CONFLICTING_MODIFIERS);
        has_modifier = 1;
    }
modifiers_read:
    if (DEEP_VIRTUAL_BASES | THIS_SIZED_BASES | CLASS_ARGUMENTS_BY_ADDRESS | PASCAL_THIS_FIRST | VTABLE_POINTER_LAST | NO_HIDDEN_MEMBERS) {
        if (DEEP_VIRTUAL_BASES)
            options |= STO_DEEP_VIRTUAL_BASES;
        if (THIS_SIZED_BASES)
            options |= STO_THIS_SIZED_BASES;
        if (CLASS_ARGUMENTS_BY_ADDRESS)
            options |= STO_ARGUMENTS_BY_ADDRESS;
        if (PASCAL_THIS_FIRST)
            options |= STO_PASCAL_THIS_FIRST;
        if (VTABLE_POINTER_LAST)
            options |= STO_VTABLE_POINTER_LAST;
        if (NO_HIDDEN_MEMBERS)
            options |= STO_NO_HIDDEN_MEMBERS;
    }
    if (!has_modifier) {
        if (FAR_VTABLES)
            flags |= STF_FAR_THIS | STF_FAR_OBJECT;
        else if (MODEL_FAR_DATA || DS_IS_NOT_SS)
            flags |= STF_FAR_THIS;
    }
    template = FIND_IN_SCOPE(TOKEN.value.name, 0, GLOBAL_SCOPE);
    if (template) {
        if (template->storage != SC_TEMPLATE) {
        other_type:
            REPORT_NAME_ERROR(MSG_REDECLARED_TYPE, TOKEN.value.name);
            REPORT_AND_SKIP(0);
            return;
        }
        if (AS_TEMPLATE(template)->w28)
            goto other_type;
        CHECK_PARAMETERS(template, parameters);
    } else {
        template = DECLARE_SYMBOL(TOKEN.value.name, GLOBAL_SCOPE, 0, SC_TEMPLATE, BASIC_TYPES[TK_VOID], 0, 0);
        AS_TEMPLATE(template)->class_flags = flags;
        AS_TEMPLATE(template)->options = options;
        AS_TEMPLATE(template)->parameters = parameters;
        AS_TEMPLATE(template)->w28 = 0;
        AS_TEMPLATE(template)->body = 0;
        AS_TEMPLATE(template)->expansions = 0;
    }
    NEXT_TOKEN();
    if (TOKEN.kind == TOK_SEMICOLON)
        return;
    AS_TEMPLATE(template)->parameters = parameters;
    if (AS_TEMPLATE(template)->body)
        REPORT_SYMBOL_ERROR(MSG_MULTIPLE_DECLARATION, template);
    AS_TEMPLATE(template)->body = START_RECORDING(PEEK_STREAM);
    if (TOKEN.kind == TOK_COLON)
        do {
            if (!NEXT_TOKEN()) {
                REPORT_ERROR(MSG_BRACE_EXPECTED);
                return;
            }
        } while (TOKEN.kind != TOK_LBRACE);
    flags = 0;                          /* now it counts braces */
    for (;;) {
        switch (TOKEN.kind) {
        case TOK_EOF:
            REPORT_ERROR(MSG_COMPOUND_NOT_CLOSED);
            goto end;
        case TOK_LBRACE:
            flags++;
            break;
        case TOK_RBRACE:
            if (!--flags)
                goto end;
        }
        NEXT_TOKEN();
    }
end:
    STOP_RECORDING();
    NEXT_TOKEN();
    /* classes that were used when the template was only declared */
    for (expansion = AS_TEMPLATE(template)->expansions; expansion; expansion = expansion->next)
        MAKE_TEMPLATE_CLASS(expansion);
}

/* from the word template on */
void far pascal PARSE_TEMPLATE_DECLARATION(void)
{
    struct TemplateParam far *parameters;
    int file;
    int line;
    unsigned long position;
    NAME name;
    TYPE type;
    struct TemplateParam far *param;
    register int has_values;

    file = TOKEN.file;
    line = TOKEN.line;
    position = LINE_POSITION;
    if (NEXT_TOKEN() != TOK_LT) {
        REPORT_AND_SKIP(MSG_LESS_EXPECTED);
        return;
    }
    if (NEXT_TOKEN() == TOK_GT) {
        REPORT_AND_SKIP(MSG_BAD_ARGUMENT_LIST);
        return;
    }
    has_values = 0;
    parameters = 0;
    FLAG_7FBC = 1;
    for (;;) {
        if (TOKEN.kind == TOK_CLASS && PEEK_KIND() == TOK_IDENT && IS_TYPE_PARAMETER()) {
            NEXT_TOKEN();
            ADD_PARAMETER(&parameters, TOKEN.value.name, 0);
            if (NEXT_TOKEN() == TOK_GT)
                break;
            NEXT_TOKEN();
            continue;
        }
        has_values = 1;
        type = PARSE_DECL_SPECIFIERS();
        if (!type)
            return;
        if (DECL_STORAGE)
            REPORT_ERROR(MSG_STORAGE_NOT_ALLOWED, (char far *) STORAGE_TEXTS[DECL_STORAGE]);
        name = 0;
        if (TOKEN.kind != TOK_COMMA && TOKEN.kind != TOK_GT && TOKEN.kind != TOK_ASSIGN) {
            type = PARSE_TEMPLATE_PARAMETER(type, &name);
            if (!type)
                return;
        }
        if (!(KIND_FLAGS[type->kind] & (KF_INTEGER | KF_REAL | KF_POINTER | KF_MEMBER_PTR)))
            REPORT_ERROR(MSG_ARGUMENT_NOT_SCALAR);
        param = ADD_PARAMETER(&parameters, name, 1);
        param->type = type;
        param->default_value = 0;
        if (TOKEN.kind == TOK_ASSIGN) {
            struct Temporary far *older;
            int is_complete;
            EXPR value;
            register int saved;         /* PARSE_STATE, then ERROR_COUNT */

            NEXT_TOKEN();
            older = *TEMPORARIES;
            saved = PARSE_STATE;
            PARSE_STATE = 1;
            TEMPORARY_COUNT = 0;
            value = PARSE_EXPRESSION(EXPR_TEMPLATE);
            PARSE_STATE = saved;
            if (value->op == EOP_ERROR)
                goto value_read;
            saved = ERROR_COUNT;
            value = CONVERT_FOR_INITIALIZATION(FOR_ARGUMENT, value, 0, type, 0, &is_complete);
            value = SIMPLIFY_EXPRESSION(value);
            if (value->op == EOP_ERROR)
                goto value_read;
            if (saved != ERROR_COUNT) {
                REPORT_NAME_ERROR(name ? MSG_DEFAULT_MISMATCH_FOR : MSG_DEFAULT_MISMATCH, name);
                value = MAKE_ERROR_NODE();
            } else if (!((value->op == EOP_CONST || value->op == EOP_MEMBER_PTR_CONST ||
                          value->op == EOP_ADDR && value->left.expr->op == EOP_SYMBOL) && *TEMPORARIES == older)) {
                REPORT_ERROR(MSG_ARGUMENT_NOT_CONSTANT);
                value = MAKE_ERROR_NODE();
            }
value_read:
            param->default_value = PACK_EXPR(value, older);
        }
        if (TOKEN.kind == TOK_GT)
            break;
        if (TOKEN.kind == TOK_COMMA) {
            NEXT_TOKEN();
            continue;
        }
        REPORT_AND_SKIP(MSG_COMMA_EXPECTED);
        return;
    }
    FLAG_7FBC = 0;
    NEXT_TOKEN();
    DECLARATION_FILE = file;
    DECLARATION_LINE = line;
    DECLARATION_POSITION = position;
    if ((TOKEN.kind == TOK_CLASS || TOKEN.kind == TOK_STRUCT || TOKEN.kind == TOK_UNION) && IS_CLASS_DECLARATION()) {
        PARSE_CLASS_TEMPLATE(parameters);
        return;
    }
    PARSE_FUNCTION_TEMPLATE(parameters, has_values);
}

/* TOKEN is the name of a class template: reads the arguments in <...>. The token becomes the name of the class, and its tag is
   returned. MAY_DEFINE: after class, where { begins a definition of this one class by the program. W8 is not used */
SYMBOL far pascal EXPAND_TEMPLATE(SYMBOL template, int w8, int may_define)
{
    struct TemplateParam far *param;
    struct TemplateArgument far *first;
    struct TemplateArgument far *last;
    struct TemplateArgument far *argument;
    struct Expansion far *expansion;
    int is_known;
    int flags;
    SYMBOL result;
    int storage;
    int qualifiers;
    struct Declaration declaration;
    register int number;
    register int is_dependent;

    storage = DECL_STORAGE;
    qualifiers = DECL_QUALIFIERS;
    declaration = DECLARATION;
    if (PEEK_TOKEN() != TOK_LT) {
        if ((TEMPLATE_DEPTH || FLAG_7FB6) && template == EXPANDED_TEMPLATE) {
            expansion = CURRENT_EXPANSION;      /* inside of the class its name alone is enough */
            goto found;
        }
        REPORT_SYMBOL_ERROR(MSG_TEMPLATE_MISUSED, template);
        REPORT_AND_SKIP(0);
        return 0;
    }
    NEXT_TOKEN();
    NEXT_TOKEN();
    first = last = 0;
    number = 0;
    flags = 0;
    is_dependent = 0;
    for (param = AS_TEMPLATE(template)->parameters; param; param = param->next) {
        NAME name;

        argument = HEAP_ALLOC(sizeof(struct TemplateArgument));
        if (last)
            last->next = argument;
        else
            first = argument;
        last = argument;
        argument->next = 0;
        argument->is_value = param->is_value;
        if (TOKEN.kind == TOK_GT) {
            if (!param->is_value || !param->default_value) {
                REPORT_SYMBOL_ERROR(MSG_TOO_FEW_ARGUMENTS, template);
                NEXT_TOKEN();
                result = 0;
                goto end;
            }
            argument->what.value = param->default_value;
            continue;
        }
        name = param->name;
        number++;
        if (param->is_value) {
            struct Temporary far *older = *TEMPORARIES;
            EXPR value;

            value = PARSE_EXPRESSION(EXPR_TEMPLATE);
            if (value->op == EOP_OVERLOADED)
                value = RESOLVE_OVERLOADED(param->type, value);
            if (value->op == EOP_ERROR)
                goto value_read;
            value = SIMPLIFY_EXPRESSION(value);
            if (!TYPES_COMPATIBLE(value->type, param->type, COMPARE_EXACTLY)) {
                if (name)
                    REPORT_ERROR(MSG_ARGUMENT_MISMATCH, (char far *) name->text, (char far *) template->name->text);
                else
                    REPORT_ERROR(MSG_ARGUMENT_MISMATCH_NUMBER, number, (char far *) template->name->text);
                value = MAKE_ERROR_NODE();
                goto value_read;
            }
            if (*TEMPORARIES == older) {
                if (value->op == EOP_CONST || value->op == EOP_MEMBER_PTR_CONST)
                    goto value_read;
                if (value->op == EOP_ADDR) {
                    value = value->left.expr;
                    if (value->op == EOP_SYMBOL)
                        goto value_read;
                } else if (value->op == EOP_SYMBOL) {   /* a parameter of the template that is being declared? */
                    SCOPE scope = CURRENT_SCOPE;

                    if (scope->kind == SCOPE_PROTOTYPE)
                        scope = scope->outer;
                    if (scope->kind == SCOPE_TEMPLATE) {
                        SYMBOL symbol = value->left.symbol;

                        if (FIND_IN_SCOPE(symbol->name, 0, scope) == symbol) {
                            value->op = EOP_AUTO;
                            is_dependent = 1;
                            goto value_read;
                        }
                    }
                }
            }
            REPORT_ERROR(MSG_ARGUMENT_NOT_CONSTANT);
            value = MAKE_ERROR_NODE();
value_read:
            argument->what.value = value;
        } else {
            TYPE type;
            DECLARATOR declarator;

            NO_TYPE_GIVEN = 0;
            type = PARSE_DECL_SPECIFIERS();
            if (type) {
                if (DECL_STORAGE)
                    REPORT_ERROR(MSG_STORAGE_NOT_ALLOWED, (char far *) STORAGE_TEXTS[DECL_STORAGE]);
                else if (NO_TYPE_GIVEN) {
                    REPORT_AND_SKIP(MSG_TYPE_NAME_EXPECTED);
                    result = 0;
                    goto end;
                }
                declarator = PARSE_TYPE_NAME_DECLARATOR();
                type = declarator ? BIND_DECLARATOR(declarator, type) : 0;
                if (type && type->kind == TK_TEMPLATE_PARAM)
                    is_dependent = 1;
            } else
                flags |= EXF_WRONG;
            argument->what.type = type;
        }
        if (TOKEN.kind == TOK_COMMA)
            NEXT_TOKEN();
        else if (TOKEN.kind != TOK_GT) {
            REPORT_AND_SKIP(MSG_COMMA_EXPECTED);
            result = 0;
            goto end;
        }
    }
    if (TOKEN.kind != TOK_GT) {
        number = 0;                     /* now it counts < */
        REPORT_SYMBOL_ERROR(MSG_EXTRA_ARGUMENT, template);
        for (;;) {
            switch (NEXT_TOKEN()) {
            case TOK_GT:
                if (number--)
                    break;
                goto arguments_read;
            case TOK_LT:
                number++;
                break;
            case TOK_EOF:
            case TOK_LBRACE:
            case TOK_SEMICOLON:
                result = 0;
                goto end;
            }
        }
    }
arguments_read:
    is_known = FIND_EXPANSION(template, first, is_dependent, flags, &expansion);
    if (may_define) {
        int kind = PEEK_KIND();

        if (kind == TOK_LBRACE || kind == TOK_COLON)
            expansion->flags |= EXF_SPECIAL;
    }
    if (!is_dependent)
        USE_EXPANSION(expansion, is_known);
found:
    TOKEN.kind = TOK_QUALIFIED_IDENT;
    TOKEN.value.qualified.kind = TOK_IDENT;
    TOKEN.value.qualified.symbol = result = AS_CLASS(expansion->type)->tag;
end:
    DECL_STORAGE = storage;
    DECL_QUALIFIERS = qualifiers;
    DECLARATION = declaration;
    return result;
}

/* READ_INLINE_BODIES for a class that was made from a template: the names of the parameters are known in the bodies */
void far pascal READ_TEMPLATE_CLASS_BODIES(void)
{
    struct Expansion far *expansion;
    SYMBOL outer_template;
    struct Expansion far *outer_expansion;

    expansion = AS_CLASS(CLASS_STATE.type)->expansion;
    expansion->outer = CURRENT_EXPANSION;
    outer_template = EXPANDED_TEMPLATE;
    EXPANDED_TEMPLATE = expansion->template;
    outer_expansion = CURRENT_EXPANSION;
    CURRENT_EXPANSION = expansion;
    MEANINGS_ARE_TYPES = 0;
    DECLARE_TEMPLATE_NAMES(expansion, AS_TEMPLATE(EXPANDED_TEMPLATE)->parameters);
    ARGUMENT_SCOPE = CURRENT_SCOPE;
    READ_INLINE_BODIES();
    LEAVE_SCOPE();
    EXPANDED_TEMPLATE = outer_template;
    CURRENT_EXPANSION = outer_expansion;
}

/* makes the functions and static members of a class that are defined outside of the template */
static void near pascal MAKE_MEMBERS(struct Expansion far *expansion)
{
    SYMBOL template;
    int is_common;
    struct TemplateMember far *member;
    SYMBOL outer_template;
    struct Expansion far *outer_expansion;
    char far *message_file;
    int changed;
    TYPE type;
    SYMBOL function;
    struct Token token;

    is_common = expansion->mode == TEMPLATES_COMMON ? 1 : 0;
    template = expansion->template;
    message_file = MESSAGE_FILE;
    token = TOKEN;
    expansion->outer = CURRENT_EXPANSION;
    outer_template = EXPANDED_TEMPLATE;
    EXPANDED_TEMPLATE = expansion->template;
    outer_expansion = CURRENT_EXPANSION;
    CURRENT_EXPANSION = expansion;
    for (member = AS_TEMPLATE(template)->members; member; member = member->next) {
        MEANINGS_ARE_TYPES = 0;
        DECLARE_TEMPLATE_NAMES(expansion, member->parameters);
        ARGUMENT_SCOPE = CURRENT_SCOPE;
        type = SUBSTITUTE_TYPE(member->type, &changed);
        function = FIND_MEMBER(member->name, expansion->type);
        if (function && type->kind == TK_FUNCTION) {
            function = FIND_SAME_FUNCTION(function, type, member->flags, 0);
            if (function && function->flags & SYMF_ASSIGNED) {
                LEAVE_SCOPE();          /* the program defines this one itself */
                continue;
            }
        }
        REPLAY_TOKENS(PEEK_STREAM, member->body);
        LAST_DECLARATION.name = member->name;
        LAST_DECLARATION.name_kind = member->name_kind;
        LAST_DECLARATION.qualifier = expansion->type;
        LAST_DECLARATION.conversion_type = type->target;
        LAST_DECLARATION.this_qualifiers = 0;
        LAST_DECLARATION.mark = 0;
        LAST_DECLARATION.param_list = 0;
        DECL_QUALIFIERS = member->qualifiers;
        if (type->kind == TK_FUNCTION) {
            CODE_SEGMENT = DEFAULT_CODE_SEGMENT;
            ENTER_FUNCTION_SCOPE();
            NO_TYPE_GIVEN = member->no_type_given;
            FLAG_7FB6 = 1;
            DEFINE_CPP_FUNCTION(SC_GLOBAL, type, member->flags | SYMF_ASSIGNED, member->distance, is_common);
            FLAG_7FB6 = 0;
        } else {
            TEMPLATE_MEMBER = is_common;
            PARSE_DECLARATORS(SC_GLOBAL, type, AT_MEMBER);
            while (TOKEN.kind != TOK_EOF)
                NEXT_TOKEN();
            LEAVE_SCOPE();
        }
    }
    EXPANDED_TEMPLATE = outer_template;
    CURRENT_EXPANSION = outer_expansion;
    TOKEN = token;
    MESSAGE_FILE = message_file;
}

/* makes the code of a function from its template. When the program has defined it, the assembler only learns its common name */
static void near pascal MAKE_FUNCTION_CODE(struct Expansion far *expansion)
{
    SYMBOL template;
    SYMBOL function;
    char far *message_file;
    int segment;

    template = expansion->template;
    function = expansion->function;
    if (function->flags & SYMF_ASSIGNED) {
        if (ASSEMBLY_OUTPUT && expansion->mode == TEMPLATES_COMMON) {
            function->flags |= SYMF_COMMON;
            PUT_SYMBOL_NAME(function);
            PUT_CODE_STRING("\tequ\t");
            function->flags &= ~SYMF_COMMON;
            PUT_SYMBOL_NAME(function);
            PUT_CODE_STRING("\r\n");
        }
        return;
    }
    if (!(template->flags & SYMF_ASSIGNED))
        return;
    function->flags |= SYMF_ASSIGNED;
    function->storage = SC_GLOBAL;
    CODE_SEGMENT = (segment = DEFAULT_CODE_SEGMENT);
    if (expansion->mode == TEMPLATES_COMMON) {
        if (function->flags & SYMF_FAR)
            segment |= 0x8000;
        segment = DEFINE_COMMON_SEGMENT(COMMON_SEGMENTS + 0x4000, segment, 2, KEEP_TEXT(LINKER_NAME(function)));
        function->flags |= SYMF_COMMON;
        function->value = COMMON_SEGMENTS;
        COMMON_SEGMENTS++;
    }
    function->segment = segment;
    RTL_MEMSET(&FUNCTION_STATE, 0, sizeof(struct FunctionState));
    REPLAY_TOKENS(BODY_STREAM, AS_FUNCTION(template)->body);
    FUNCTION_STATE.file = TOKEN.file;
    FUNCTION_STATE.line = TOKEN.line;
    FUNCTION_STATE.position = 0;
    FUNCTION_SCOPE = ENTER_SCOPE(SCOPE_FUNCTION, CURRENT_SCOPE);
    ENTER_FUNCTION(1, function, function->type->more.params);
    MEANINGS_ARE_TYPES = 1;
    DECLARE_TEMPLATE_NAMES(expansion, AS_FUNCTION(template)->template_params);
    message_file = MESSAGE_FILE;
    READ_FUNCTION_BODY();
    MESSAGE_FILE = message_file;
}

/* at the end of the file: code for what was used. This can add more to the queue */
void far pascal EXPAND_WAITING_TEMPLATES(void)
{
    struct WaitingExpansion far *waiting;
    struct Expansion far *expansion;
    SYMBOL template;
    SYMBOL function;
    SYMBOL constructor;

    for (waiting = KEPT_BODIES.first; waiting; waiting = waiting->next) {
        expansion = waiting->expansion;
        function = expansion->function;
        if (function && function->flags & SYMF_USED)
            expansion->only_in_inline = 0;
        if (expansion->only_in_inline)
            continue;
        if (expansion->is_made)
            continue;
        if (expansion->mode == TEMPLATES_EXTERNAL)
            continue;
        if (function) {
            expansion->is_made = 1;
            MAKE_FUNCTION_CODE(expansion);
            continue;
        }
        if (expansion->flags & EXF_SPECIAL)
            continue;
        if (expansion->mode == TEMPLATES_COMMON && expansion->needs_members == 0 && AS_CLASS(expansion->type)->flags & STF_CONSTRUCTOR) {
            /* without an object of the class nothing needs its functions */
            constructor = FIND_MEMBER(CONSTRUCTOR_NAME, expansion->type);
            do {
                if (constructor->flags & SYMF_USED) {
                    expansion->needs_members = 1;
                    goto needed;
                }
                constructor = AS_MEMBER(constructor)->overloaded;
            } while (constructor);
            continue;
        }
needed:
        template = expansion->template;
        if (!AS_TEMPLATE(template)->body)
            continue;
        expansion->is_made = 1;
        MAKE_TEMPLATE_CLASS(expansion);
        if (AS_TEMPLATE(template)->members)
            MAKE_MEMBERS(expansion);
    }
}

/* makes a function from its template, with the types that MATCH_TYPE has found. FUNCTION is its declaration, or 0. The code comes at
   the end of the file, or for an inline function in each call */
static SYMBOL near pascal MAKE_TEMPLATE_FUNCTION(SYMBOL template, SYMBOL function)
{
    struct TemplateArgument far *first;
    struct TemplateArgument far *argument;
    struct TemplateArgument far *last;
    struct TemplateParam far *param;
    int changed;
    TYPE type;
    struct Expansion far *expansion;
    struct WaitingExpansion far *waiting;
    register int is_inline;

    template->flags |= SYMF_USED;
    first = last = 0;
    for (param = AS_FUNCTION(template)->template_params; param; param = param->next) {
        argument = KEEP_ALLOC(sizeof(struct TemplateArgument), KEEP_TEMPLATE_ARGUMENT);
        argument->next = 0;
        argument->is_value = 0;
        argument->what.type = param->meaning.type;
        argument->qualifiers = param->qualifiers;
        if (last)
            last->next = argument;
        else
            first = argument;
        last = argument;
    }
    PRESENT_ARGUMENTS = first;
    MEANINGS_ARE_TYPES = 1;
    type = SUBSTITUTE_TYPE(template->type, &changed);
    is_inline = 0;
    if (AS_FUNCTION(template)->flags & FNF_INLINE)
        is_inline = 1;
    if (function)
        function->type = type;
    else {
        LAST_DECLARATION.qualifier = 0;
        LAST_DECLARATION.name = template->name;
        LAST_DECLARATION.mark = 0;
        LAST_DECLARATION.name_kind = 0;
        function = DECLARE_CPP_FUNCTION(GLOBAL_SCOPE, is_inline ? SC_STATIC : SC_EXTERN, type, 0,
                                        template->flags & ~(SYMF_USED | SYMF_ASSIGNED), &changed);
    }
    AS_FUNCTION(function)->flags |= FNF_FROM_TEMPLATE;
    expansion = KEEP_ALLOC(sizeof(struct Expansion), KEEP_EXPANSION);
    expansion->type = 0;
    expansion->mode = TEMPLATE_MODE;
    expansion->template = template;
    expansion->function = function;
    expansion->arguments = first;
    expansion->only_in_inline = READING_INLINE_BODY;
    if (is_inline && EXPAND_INLINES) {
        AS_FUNCTION(function)->body = (unsigned long) expansion;
        AS_FUNCTION(function)->flags |= FNF_INLINE | FNF_EXPANDS;
        function->flags |= SYMF_ASSIGNED;
        if (TOKEN.kind == TOK_RBRACE)
            NEXT_TOKEN();
        return function;
    }
    if (ASSEMBLY_OUTPUT && TEMPLATE_MODE == TEMPLATES_COMMON)
        function->flags |= SYMF_COMMON;
    waiting = KEEP_ALLOC(sizeof(struct WaitingExpansion), KEEP_WAITING_EXPANSION);
    waiting->next = 0;
    waiting->expansion = expansion;
    waiting->mode = TEMPLATE_MODE;
    if (KEPT_BODIES.first)
        ((struct WaitingExpansion far *) KEPT_BODIES.last)->next = waiting;
    else
        KEPT_BODIES.first = waiting;
    KEPT_BODIES.last = waiting;
    return function;
}

/* -- whether a type fits the type in a function template. The types for the parameters are found on the way -- */
static int near pascal MATCH_CLASS(TYPE pattern, TYPE type)
{
    struct Expansion far *expansion;
    struct Expansion far *other;
    struct TemplateArgument far *argument;
    struct TemplateArgument far *its_argument;

    expansion = AS_CLASS(pattern)->expansion;
    other = AS_CLASS(type)->expansion;
    if (!expansion || !other)
        return 0;
    if (expansion->template != other->template)
        return 0;
    argument = expansion->arguments;
    its_argument = other->arguments;
    for (; argument && its_argument; argument = argument->next, its_argument = its_argument->next) {
        if (argument->is_value)
            continue;
        if (!MATCH_TYPE(argument->what.type, argument->qualifiers, its_argument->what.type, its_argument->qualifiers, 1))
            return 0;
    }
    return 1;
}

static int near pascal MATCH_FUNCTION(TYPE pattern, TYPE type)
{
    struct Param far *param;
    struct Param far *its_param;

    if (pattern->mode != type->mode)
        return 0;
    if ((pattern->attributes & ~0xB2) != (type->attributes & ~0xB2))
        return 0;
    if (!MATCH_TYPE(pattern->target, 0, type->target, 0, 1))
        return 0;
    param = pattern->more.params;
    its_param = type->more.params;
    while (param && its_param) {
        if ((param->qualifiers & (TA_CONST | TA_VOLATILE)) != (its_param->qualifiers & (TA_CONST | TA_VOLATILE)))
            return 0;
        if (!MATCH_TYPE(param->type, 0, its_param->type, 0, 1))
            return 0;
        param = param->next;
        its_param = its_param->next;
    }
    return param == its_param ? 1 : 0;
}

/* EXACTLY: a reference only fits a reference, and not also what it refers to */
static int near pascal MATCH_TYPE(TYPE pattern, int pattern_qualifiers, TYPE type, int qualifiers, int exactly)
{
    int kind;
    int its_kind;

    for (;;) {
        kind = pattern->kind;
        its_kind = type->kind;
        pattern_qualifiers &= TA_CONST | TA_VOLATILE;
        qualifiers &= TA_CONST | TA_VOLATILE;
        if (pattern_qualifiers & ~qualifiers)
            return 0;
        if (kind == TK_TEMPLATE_PARAM) {
            struct TemplateParam far *param;
            TYPE found;

            qualifiers &= ~pattern_qualifiers;
            param = PARAM_OF(pattern);
            found = param->meaning.type;
            if (found)
                return type == found && param->qualifiers == qualifiers ? 1 : 0;
            param->meaning.type = type;
            param->qualifiers = qualifiers;
            return 1;
        }
        if (qualifiers != pattern_qualifiers)
            return 0;
        if (pattern == type)
            return 1;
        if (kind != its_kind) {
            if (exactly || (KIND_FLAGS[pattern->kind] & KF_POINTER) == 0 || (pattern->attributes & TA_REFERENCE) == 0)
                return 0;
            pattern_qualifiers = 0;
            pattern = pattern->target;
            continue;
        }
        switch (pattern->kind) {
        case TK_NEAR_PTR:
            if (pattern->more.base) {
                if (!type->more.base)
                    return 0;
                if (STRING_COMPARE(pattern->more.base, type->more.base))
                    return 0;
            } else if (type->more.base)
                return 0;
        case TK_FAR_PTR:
        case TK_HUGE_PTR:
        case TK_SEG_PTR:
            if (pattern->mode != type->mode)
                return 0;
            if ((pattern->attributes & TA_REFERENCE) != (type->attributes & TA_REFERENCE)) {
                if (exactly)
                    return 0;
                if (type->attributes & TA_REFERENCE)
                    return 0;
                pattern_qualifiers = pattern->attributes & (TA_CONST | TA_VOLATILE);
                pattern = pattern->target;
                continue;
            }
            pattern_qualifiers = pattern->attributes;
            pattern = pattern->target;
            qualifiers = type->attributes;
            type = type->target;
            continue;
        case TK_ARRAY:
            if (pattern->more.count != type->more.count)
                return 0;
            if (pattern->attributes != type->attributes)
                return 0;
            pattern = pattern->target;
            type = type->target;
            continue;
        case TK_FUNCTION:
            return MATCH_FUNCTION(pattern, type);
        case TK_STRUCT:
            return MATCH_CLASS(pattern, type);
        case TK_ENUM:
            return 0;
        case TK_MEMBER_PTR:
            if (!MATCH_TYPE(AS_MEMBER_PTR(pattern)->owner, 0, AS_MEMBER_PTR(type)->owner, 0, 1))
                return 0;
            if (AS_MEMBER_PTR(pattern)->bases != AS_MEMBER_PTR(type)->bases)
                return 0;
            pattern_qualifiers = AS_MEMBER_PTR(pattern)->flags;
            pattern = AS_MEMBER_PTR(pattern)->target;
            qualifiers = AS_MEMBER_PTR(type)->flags;
            type = AS_MEMBER_PTR(type)->target;
            continue;
        default:
            return 1;
        }
    }
}

/* the arguments of a call */
static int near pascal MATCH_ARGUMENTS(struct Param far *param, EXPR arguments)
{
    while (param) {
        EXPR value;
        TYPE its_type;
        TYPE type;

        if (!arguments)
            return param->default_value ? 1 : 0;
        value = arguments;
        if (value->op == EOP_LIST)
            value = value->left.expr;
        its_type = value->type;
        type = param->type;
        if (value->op == EOP_MEMBER_PTR_CONST && type->kind == TK_MEMBER_PTR &&
            AS_MEMBER_PTR(type)->bases > AS_MEMBER_PTR(its_type)->bases) {
            its_type = NEW_MEMBER_PTR_TYPE(AS_MEMBER_PTR(its_type)->target, AS_MEMBER_PTR(its_type)->owner,
                                           AS_MEMBER_PTR(type)->bases, AS_MEMBER_PTR(its_type)->flags);
            value->type = its_type;
        }
        if (!MATCH_TYPE(type, param->qualifiers, its_type, value->flags, 0))
            return 0;
        param = param->next;
        arguments = arguments->op == EOP_LIST ? arguments->right.expr : 0;
    }
    return arguments == 0 ? 1 : 0;
}

static int near pascal MATCH_PARAMETERS(struct Param far *param, struct Param far *its_param)
{
    while (param) {
        if (!its_param)
            return 0;
        if (!MATCH_TYPE(param->type, param->qualifiers & (TA_CONST | TA_VOLATILE), its_param->type,
                        its_param->qualifiers & (TA_CONST | TA_VOLATILE), 1))
            return 0;
        param = param->next;
        its_param = its_param->next;
    }
    return its_param == 0 ? 1 : 0;
}

SYMBOL far pascal MATCH_FUNCTION_TEMPLATE(SYMBOL template, SYMBOL function, TYPE type)
{
    struct TemplateParam far *param;
    TYPE pattern;

    pattern = template->type;
    if (!type)
        type = function->type;
    if (pattern->mode != type->mode)
        return 0;
    if (pattern->attributes != type->attributes)
        return 0;
    for (param = AS_FUNCTION(template)->template_params; param; param = param->next)
        param->meaning.type = 0;
    if (MATCH_PARAMETERS(pattern->more.params, type->more.params) && MATCH_TYPE(pattern->target, 0, type->target, 0, 1)) {
        AS_FUNCTION(function)->flags &= ~FNF_MADE_BY_CALL;
        return MAKE_TEMPLATE_FUNCTION(template, function);
    }
    return 0;
}

SYMBOL far pascal MATCH_TEMPLATE_CALL(SYMBOL template, EXPR arguments, int expand)
{
    TYPE type;
    struct TemplateParam far *param;

    for (param = AS_FUNCTION(template)->template_params; param; param = param->next)
        param->meaning.type = 0;
    type = template->type;
    if (MATCH_ARGUMENTS(type->more.params, arguments)) {
        if (expand) {
            template = MAKE_TEMPLATE_FUNCTION(template, 0);
            AS_FUNCTION(template)->flags |= FNF_MADE_BY_CALL;
        }
        return template;
    }
    return 0;
}

/* FUNCTION is declared after templates of its name */
void far pascal MATCH_FRIEND_TEMPLATES(SYMBOL function)
{
    SYMBOL template;

    for (template = FIND_IN_SCOPE(function->name, 0, GLOBAL_SCOPE); template; template = AS_FUNCTION(template)->overloaded) {
        if (!AS_FUNCTION(template)->template_params)
            continue;
        MATCH_FUNCTION_TEMPLATE(template, function, 0);
    }
}

/* in BCC: 39 at 0000 */
/* in the IDE: 167 at 0000 */
/* opts: -B -b- -zCCLASSDEF_TEXT */
/* OPNAMES.C: names that are more than one word, operator ... and ~X, and the declaration Base::member; that gives a member of a
   base class other access. */
#include "TREES.H"
#include "CPP.H"
#include "DIAG.H"
#include "TOKEN.H"
#include "INPUT.H"
#include "MEMORY.H"
#include "DECL.H"
#include "CLASSES.H"

#define MSG_ACCESS_CHANGED      0x12
#define MSG_OPERATOR_EXPECTED   0x42
#define MSG_ACCESS_TO_PRIVATE   0x107

/* with -b- an enumeration is a byte, and a local variable of it has a word for itself */
enum Context { LAST_CONTEXT = AFTER_CONVERSION };

extern byte DECLARATOR_CONTEXT;
extern unsigned long LINE_POSITION;
DECLARATOR far pascal PARSE_DECLARATOR_TREE(int names_allowed, int level);

int far pascal PARSE_OPERATOR_NAME(void)
{
    DECLARATOR declarator;
    TYPE type;
    enum Context context;
    int operator;

    if (TOKEN_USES[NEXT_TOKEN()] & TU_OPERATOR) {
        operator = TOKEN.kind;
        NEXT_TOKEN();
        if (operator == TOK_LBRACKET) {
            if (TOKEN.kind == TOK_RBRACKET)
                NEXT_TOKEN();
            else
                REPORT_ERROR(MSG_MISSING_BRACKET, "Operator []");
        } else if (operator == TOK_LPAREN) {
            if (TOKEN.kind == TOK_RPAREN)
                NEXT_TOKEN();
            else
                REPORT_ERROR(MSG_PARENTHESIS_EXPECTED);
        }
        DECLARATION.name_kind = NAME_OPERATOR;
    } else {
        if (!TOKEN_IS_TYPE_START(TOKEN.kind)) {
            REPORT_ERROR(MSG_OPERATOR_EXPECTED);
            NEXT_TOKEN();
            return 0;
        }
        type = PARSE_DECL_SPECIFIERS();
        if (!type)
            return 0;
        if (DECL_STORAGE)
            REPORT_ERROR(MSG_STORAGE_NOT_ALLOWED, (char far *) STORAGE_TEXTS[DECL_STORAGE]);
        context = DECLARATOR_CONTEXT;
        DECLARATOR_CONTEXT = IN_CONVERSION;
        declarator = PARSE_DECLARATOR_TREE(0, -1);
        DECLARATOR_CONTEXT = context;
        DECLARATION.conversion_type = BIND_DECLARATOR(declarator, type);
        operator = TOK_OPERATOR_CONVERSION;
        DECLARATION.name_kind = NAME_CONVERSION;
    }
    DECLARATION.name = KEYWORDS[operator];
    DECLARATION.line = TOKEN.line;
    DECLARATION.file = TOKEN.file;
    DECLARATION.position = LINE_POSITION;
    return 1;
}

/* ~X; OBJECT: after . and -> the class of the object, otherwise 0 */
int far pascal PARSE_DESTRUCTOR_NAME(TYPE object)
{
    SYMBOL symbol;
    struct Expansion far *expansion;

    if (NEXT_TOKEN() != TOK_IDENT) {
        REPORT_ERROR(MSG_IDENTIFIER_EXPECTED);
        return 0;
    }
    if (object) {
        if (AS_CLASS(object)->tag->name != TOKEN.value.name) {
            REPORT_ERROR(MSG_DESTRUCTOR_NAME);
            NEXT_TOKEN();
            return 0;
        }
        NEXT_TOKEN();
        return 1;
    }
    if (!DECLARATION.qualifier && READING_MEMBERS)
        DECLARATION.qualifier = CLASS_BEING_DEFINED;
    symbol = FIND_SYMBOL(TOKEN.value.name, 0);
    if (!symbol) {
        if (!LOOKUP_FAILED)
            REPORT_ERROR(MSG_TYPE_NAME_EXPECTED);
        NEXT_TOKEN();
        return 0;
    }
    if (symbol->storage != SC_TAG && symbol->storage != SC_TYPEDEF) {
        /* the name of a template without < stands for the class that is made from it */
        if (symbol->storage == SC_TEMPLATE && PEEK_TOKEN() != TOK_LT) {
            expansion = AS_CLASS(DECLARATION.qualifier)->expansion;
            if (expansion && expansion->template == symbol)
                goto found;
        }
        REPORT_ERROR(MSG_TYPE_NAME_EXPECTED);
        NEXT_TOKEN();
        return 0;
    }
    if (symbol->type != DECLARATION.qualifier) {
        REPORT_ERROR(MSG_DESTRUCTOR_NAME);
        NEXT_TOKEN();
        return 0;
    }
found:
    DECLARATION.name = DESTRUCTOR_NAME;
    DECLARATION.name_kind = NAME_DESTRUCTOR_KIND;
    NEXT_TOKEN();
    return 1;
}

int far pascal READ_OPERATOR_NAME(void)
{
    int result = PARSE_OPERATOR_NAME();

    LAST_DECLARATION = DECLARATION;
    return result;
}

int far pascal READ_DESTRUCTOR_NAME(TYPE object)
{
    int result = PARSE_DESTRUCTOR_NAME(object);

    LAST_DECLARATION = DECLARATION;
    return result;
}

/* MEMBER of a base class has the same access in the class that is being read */
static void near pascal PUBLISH_MEMBER(SYMBOL member)
{
    struct SymbolList far *entry;

    if ((AS_MEMBER(member)->flags & ACCESS_BITS) != CLASS_STATE.access) {
        REPORT_ERROR(MSG_ACCESS_CHANGED, (char far *) SPELL_SYMBOL(member));
        return;
    }
    entry = HEAP_ALLOC(sizeof(struct SymbolList));
    entry->symbol = member;
    entry->next = CLASS_STATE.published;
    CLASS_STATE.published = entry;
}

/* Base::member; in a class. TOKEN is the whole qualified name. */
void far pascal PARSE_ACCESS_DECLARATION(void)
{
    TYPE base;
    NAME name;
    TYPE conversion_type;
    SYMBOL member;
    struct SymbolList far *entry;

    if (CLASS_STATE.access == ACCESS_PRIVATE)
        REPORT_ERROR(MSG_ACCESS_TO_PRIVATE);
    base = TOKEN.value.qualified.owner;
    TOKEN.kind = TOKEN.value.qualified.kind;
    if (TOKEN.value.qualified.kind == TOK_IDENT) {
        name = TOKEN.value.qualified.name;
        NEXT_TOKEN();
        DECLARATION.name_kind = NAME_ORDINARY;
    } else if (TOKEN.kind == TOK_OPERATOR) {
        if (!READ_OPERATOR_NAME())
            return;
        name = DECLARATION.name;
        conversion_type = DECLARATION.conversion_type;
    } else {
        REPORT_AND_SKIP(MSG_IDENTIFIER_EXPECTED);
        return;
    }
    if (DECLARATION.name_kind == NAME_CONVERSION) {
        member = FIND_CONVERSION(conversion_type, base);
        if (!member) {
            REPORT_ERROR(MSG_MEMBER_EXPECTED, (char far *) SPELL_CONVERSION(conversion_type));
            return;
        }
        if (FIND_CONVERSION(conversion_type, CLASS_STATE.type)) {
            REPORT_ERROR(MSG_MULTIPLE_DECLARATION, (char far *) SPELL_CONVERSION(conversion_type));
            return;
        }
    } else {
        member = FIND_MEMBER(name, base);
        if (!member) {
            for (entry = AS_CLASS(base)->published; entry; entry = entry->next) {
                member = entry->symbol;
                if (member->name == name)
                    goto found;
            }
            REPORT_NAME_ERROR(MSG_MEMBER_EXPECTED, name);
            return;
        }
found:
        if (FIND_MEMBER(name, CLASS_STATE.type)) {
            REPORT_NAME_ERROR(MSG_MULTIPLE_DECLARATION, name);
            return;
        }
        if (member->storage == SC_MEMBER && member->type->kind == TK_FUNCTION) {
            do {
                PUBLISH_MEMBER(member);
                member = AS_MEMBER(member)->overloaded;
            } while (member);
            return;
        }
    }
    PUBLISH_MEMBER(member);
}

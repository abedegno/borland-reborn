/* in BCC: 35 at 0000 */
/* in the IDE: 163 at 0243 */
/* NEWSYM.C: a symbol that nothing is checked for, and types that stand in a class. */
#include "TREES.H"
#include "CPP.H"
#include "CPPFILE.H"

/* one of the whole file goes into ALL_SYMBOLS; it is not in the list of its name */
SYMBOL far pascal NEW_SYMBOL(NAME name, byte storage, TYPE type, int segment, unsigned flags, SCOPE scope)
{
    SYMBOL symbol;
    symbol = KEEP_ALLOC(0x30, KEEP_SYMBOL);
    symbol->storage = storage;
    symbol->type = type;
    symbol->name = name;
    SYMBOL_SPACE(symbol) = 0;
    symbol->flags = flags;
    symbol->segment = segment;
    if (scope == GLOBAL_SCOPE) {
        symbol->scope_number = GLOBAL_SCOPE_NUMBER;
        symbol->all_next = ALL_SYMBOLS;
        ALL_SYMBOLS = symbol;
    }
    return symbol;
}

/* for programs that were written when a type in a class belonged to the file: 0 when the file has the name as well, or two classes */
SYMBOL far pascal FIND_NESTED_TYPE(NAME name, int warn)
{
    SYMBOL symbol, found;
    symbol = name->symbols;
    found = 0;
    for (; FP_SEG(symbol); symbol = NEXT_IN_SCOPE(symbol)) {
        if (symbol->scope_number == GLOBAL_SCOPE_NUMBER) return 0;
        if (symbol->storage == SC_TAG || symbol->storage == SC_TYPEDEF) {
            if (found) return 0;
            found = symbol;
        }
    }
    if (found && warn) REPORT_WARNING(MSG_USE_QUALIFIED_NAME, (char far *) SPELL_SYMBOL(found));
    return found;
}

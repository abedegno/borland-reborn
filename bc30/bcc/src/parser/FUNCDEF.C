/* in BCC: 43 at 0FC4 */
/* in the IDE: 172 at 0FDE */
/* FUNCDEF.C: what is set when the body of a function begins, and cleared behind it. */
#include "TREES.H"
#include "CPP.H"
#include "TOKEN.H"
#include "DECL.H"
#include "OPTIONS.H"
#include "CLASSES.H"

extern NAME MAIN_NAME;
#define FF_SAVEREGS     0x20

/* MAKES_CODE: 0 when the body only becomes an inline function. The result: how many parameters there are. */
int far pascal ENTER_FUNCTION(int makes_code, SYMBOL function, struct Param far *params)
{
    TYPE type;
    struct FriendFunction far *friend_function;
    int saveregs;
    register unsigned count;
    type = function->type;
    FUNCTION_STATE.result = type->target;
    FUNCTION_STATE.symbol = function;
    FRIEND_CLASSES = 0;
    for (friend_function = FRIEND_FUNCTIONS; friend_function; friend_function = friend_function->next)
        if (friend_function->function == function) {
            FRIEND_CLASSES = friend_function->classes;
            break;
        }
    FUNCTION_STATE.destructions = 0;
    FUNCTION_STATE.name = function->name->text;
    saveregs = 0;
    if (SAVEREGS_PENDING) saveregs = FF_SAVEREGS;
    SAVEREGS_PENDING = 0;
    FUNCTION_STATE.weight = 1;
    if (function->storage == SC_MEMBER) {
        LOOKUP_CLASS = AS_MEMBER(function)->owner;
        LOOKUP_SCOPE = AS_CLASS(LOOKUP_CLASS)->scope;
    }
    if (makes_code) {
        if (VTABLE_MODE == 3) {
            int segment;
            segment = function->segment;
            if (segment != -1 && segment != CODE_SEGMENT) {
                CODE_SEGMENT = segment;
                FUNCTION_STATE.file = COPY_FILE_NUMBER(FUNCTION_STATE.file);
            }
        }
        FUNCTION_STATE.blocks = INIT_FUNCTION_STATE(function, FUNCTION_STATE.result, type->more.params, type->mode,
                                                    type->attributes | saveregs, CODE_SEGMENT, FUNCTION_STATE.file,
                                                    FUNCTION_STATE.line, FUNCTION_STATE.position);
    }
    if (makes_code) {
        FUNCTION_STATE.scope_block = NEW_SCOPE_ENTER_BLOCK(FUNCTION_SCOPE, 0);
        APPEND_BLOCK_CHAIN(FUNCTION_STATE.blocks, FUNCTION_STATE.scope_block, FUNCTION_STATE.weight);
    }
    count = DECLARE_PARAMETERS(params);
    if (function->name == MAIN_NAME && function->storage != SC_MEMBER) {
        if (LANGUAGE == LANG_ANSI && type->target->kind != TK_INT) REPORT_ERROR(MSG_MAIN_RESULT);
        if (count) {
            DECLARE_NAMED_GLOBAL(OPTION_UNDERSCORES ? "_setargv__" : "__setargv__", 0);
            if (count >= 3) DECLARE_NAMED_GLOBAL(OPTION_UNDERSCORES ? "_setenvp__" : "__setenvp__", 0);
        }
    }
    FUNCTION_STATE.this_symbol = FIND_IN_SCOPE(THIS_NAME, 0, FUNCTION_SCOPE);
    return count;
}

void far pascal LEAVE_FUNCTION(int makes_code)
{
    if (makes_code) {
        APPEND_BLOCK_CHAIN(FUNCTION_STATE.blocks, NEW_SCOPE_EXIT_BLOCK(FUNCTION_STATE.scope_block), FUNCTION_STATE.weight);
        FINISH_FUNCTION_BLOCKS(FUNCTION_STATE.blocks, TOKEN.file, TOKEN.line);
    }
    RTL_MEMSET(&FUNCTION_STATE, 0, sizeof(FUNCTION_STATE));
    ARGSUSED_PENDING = 0;
    LOOKUP_CLASS = 0;
    LOOKUP_SCOPE = 0;
    CURRENT_SCOPE = GLOBAL_SCOPE;
}

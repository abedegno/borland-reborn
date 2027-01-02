/* in the IDE: 76 at 5C68 */
/* in BCC: 8 at 00C2 */
/* HOOKS.C: what happens with a finished expression, and with an object whose value is needed: in C nothing. COMPILE_ONE_FILE takes
   one of the two records. */
#include "TREES.H"
#include "CPP.H"
#include "COMPILER.H"

EXPR far pascal KEEP_EXPRESSION(EXPR value), KEEP_VALUE(EXPR value);      /* EXPRPARS.C: both return it as it is */
EXPR far pascal LOWER_CPP_EXPR(EXPR value), CLASS_TO_VALUE(EXPR value);   /* CPPEXPR.C */

struct ExprHooks C_HOOKS = { KEEP_EXPRESSION, KEEP_VALUE };
struct ExprHooks CPP_HOOKS = { LOWER_CPP_EXPR, CLASS_TO_VALUE };

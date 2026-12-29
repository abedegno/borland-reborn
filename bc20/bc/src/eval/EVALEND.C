/* target: ovr200 */
/* opts: -mm -p -Y -Z -d -y -DIDE */
/* EVALEND.C: the debugger's evaluator is done with the compiler: give back its pool when the last use ends */
#include "IDE.H"
#include "EVALUATE.H"
#include "IDEMAIN.H"

/* the heap's function takes a char; here, as in bcc/src/driver/BACKINIT.C, a word is pushed */
extern void FREE_OWNER_TAG(unsigned pool);

void endEvaluation(void)
{
	evalDepth--;
	if (evalDepth > 0) return;
	FREE_OWNER_TAG(SESSION_OWNER_TAG);
	JOB = 0;
}

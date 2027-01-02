/* target: ovr200 */
/* opts: -mm -p -Y -Z -d -y -DIDE */
/* in 3.0: 183 at 0000 */
/* cc in 3.0: BC30 */
/* opts in 3.0: -K -d */
/* EVALEND.C: the debugger's evaluator is done with the compiler: give back its pool when the last use ends */
#include "NAMES30.H"
#include "IDEMAIN.H"
#include "IDE.H"
#include "EVALUATE.H"

/* the heap's function takes a char; here, as in bcc/src/driver/BACKINIT.C, a word is pushed */
extern void FREE_OWNER_TAG(unsigned pool);
#ifdef BC30
#define SESSION_OWNER_TAG	FILE_JOB
extern unsigned FILE_JOB;
extern void FREE_EXPRESSION_MEMORY(void);	/* of the compiler */
#endif

void endEvaluation(void)
{
	evalDepth--;
	if (evalDepth > 0) return;
#ifdef BC30
	FREE_EXPRESSION_MEMORY();
#endif
	FREE_OWNER_TAG(SESSION_OWNER_TAG);
	JOB = 0;
}

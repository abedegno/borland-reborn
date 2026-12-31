/* target: ovr074 */
/* tprof: ovr109 */
/* td286: seg077 */
/* td286 bc30: seg081 */
/* tdw: seg023_02AC */
/* opts: -mm -O -d -Y -Z */
/* tprof bc30: ovr117 */
/* tdw bc30: seg028_02AC */
/* tprofw bc30: seg022_1BC8 */
/* td bc30: ovr075 */
/* EMSERROR.C: the end of the program when the EMS driver reports an error */
#include "EMS.H"
#include "TOOLS.H"

char emsDevice[] = "EMMXXXX0";		/* the driver's name; only EMS.C uses it */

void far emsError(void)
{
	fatal("Fatal EMS error");
}

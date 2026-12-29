/* target: ovr074 */
/* tprof: ovr109 */
/* td286: seg078_0004 */
/* td286 part: 0004-000F */
/* tdw: seg023_02AC */
/* opts: -mm -O -d -Y -Z */
/* EMSERROR.C: the end of the program when the EMS driver reports an error */
#include "EMS.H"
#include "TOOLS.H"

char emsDevice[] = "EMMXXXX0";		/* the driver's name; only EMS.C uses it */

void far emsError(void)
{
	fatal("Fatal EMS error");
}

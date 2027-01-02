/* target: ovr189 */
/* opts: -mm -p -Y -O -Z -d -y -zRTRANSLAT_TEXT -zA@OVYDATA -zT@OVYDATA -zS */
/* in 3.0: 100 at 0000 */
/* opts in 3.0: -mm -zRTRANSLAT_TEXT -zA@OVYDATA -zT@OVYDATA -zS */
/* TRANSLAT.C: an item of the project can need one of these that the list no longer has; the IDE then asks to install it */
#include "TRANSFER.H"

/* 1.01 has no translators besides the ones in TRANSFER.C */
#ifndef TC101
transferProgram defaultTranslators[] = {
	{ TRANSLATOR, "~Turbo Assembler", "TASM", "/MX /ZI /O $TASM", 0 },
	{ TRANSLATOR, "R~esource Compiler", "RC", "$RC", 0 },
	{ TRANSLATOR, "~Import Librarian", "IMPLIB", "$IMPLIB", 0 },
	LAST_PROGRAM
};
#endif

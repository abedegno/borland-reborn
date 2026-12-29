/* data: DS:32E0 */
/* opts: -mm -O -d -Y -Z */
/* CHANGES.C: what each instruction changes. The disassembler looks here when a step is recorded, so that HISTORY.C can keep the
   old contents and UNDOSTEP.C can write them back. The tables are in F2.H, beside the names of their entries */
#define CHANGE_TABLES
#include "TD.H"
#include "E1.H"
#include "C1.H"
#include "F2.H"

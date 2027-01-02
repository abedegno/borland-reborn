/* in the IDE: 76 at 3FFE */
/* in BCC: 8 at 52D4 */
/* REGMASKS.C: registers that can do something special, as masks */
#include "CODE.H"

unsigned SEGMENT_REGISTERS = 1 << REG_ES;       /* for the segment of an address */
unsigned INDEX_REGISTERS = 1 << REG_BX | 1 << REG_SI | 1 << REG_DI;
unsigned WORD_ONLY_REGISTERS = 1 << REG_SI | 1 << REG_DI;
unsigned COUNT_REGISTERS = 1 << REG_CX;         /* of a shift */
unsigned HIGH_BYTE_REGISTERS = REGS_HIGH_BYTES;
unsigned LOW_BYTE_REGISTERS = REGS_GENERAL;

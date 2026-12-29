/* EXPRASM.H: expressions of the assembler (ASMPARSE.C). The assembler reads its text with the same scanner and its operands
   with the same parser (ASSEMBLE.H).

   The value of a name is the address of what it names, as soon as brackets, a size (byte ptr) or offset are round it: then
   the parser puts an OP_AND above the name's node, and an OP_MULTIPLY above the brackets. */
#ifndef EXPRASM_H
#define EXPRASM_H

#include "EXPR.H"

/* operatorOfToken for a keyword of the assembler. The first ones are ST_ */
#define AK_ST		0		/* a register of the coprocessor */
#define AK_BYTE		1
#define AK_WORD		2
#define AK_DWORD	3
#define AK_QWORD	4
#define AK_TBYTE	5
#define AK_FWORD	6
#define AK_PWORD	7
#define AK_NEAR		8
#define AK_FAR		9
#define AK_PTR		0x0A
#define AK_HERE		0x0B		/* $ */
#define AK_OFFSET	0x0C
#define AK_SEG		0x0D

/* ---- ASMPARSE.C */
char far pascal translateAssemblerText(char *text);	/* the top of the tree. Here $ is where the program stands */
void far pascal startAssemblerText(char *text);		/* gets the scanner and the parser ready for TEXT; reads nothing */
char far parseInstructionOperand(void);			/* the operand of an instruction, from the current token on. Gives the top
							   of its tree. Names are looked up at *dollarAt */
void far pascal adaptAsmValue(char target, char *number);	/* puts a cast above node NUMBER when node TARGET needs it */
tokenReader far assemblerTokenReader(void);		/* scanAssemblerToken() */
int far typeInAssembler(void);				/* the type that is named at exprText, or UNKNOWN_TYPE */

extern char wantsAddress;		/* inside of a size, offset or seg: a name stands for its address */
#ifdef TD286
#define inOperand insideOperands	/* its name there has to fit another order of the variables */
#define bracketDepth bracketsCount	/* likewise */
#endif
extern char inOperand;			/* of an instruction: there a size may stand before something without a type */
extern char bracketDepth;		/* of [ ]: here, too, a name stands for its address */
extern address *dollarAt;		/* what $ stands for */
extern char *sizeNames[];		/* by AK_ */

#define ST_STACK	0		/* "st" */
#define ST_BYTE		1
#define ST_WORD		2
#define ST_DWORD	3
#define ST_QWORD	4
#define ST_TBYTE	5

#endif

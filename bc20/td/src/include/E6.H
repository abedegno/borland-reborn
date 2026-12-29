/* E6.H: package E6: expressions of the assembler. TD.H, E1.H, A2.H, A4.H, E8.H, E3.H and E2.H come first

   ovr138 ASMPARSE.C. The assembler (ovr091 to ovr093) reads its text with the same scanner and its operands with the same parser.

   The value of a name is the address of what it names, as soon as brackets, a size (byte ptr) or offset are round it: then
   the parser puts an OP_AND above the name's node, and an OP_MULTIPLY above the brackets. */

/* ---- two more kinds of tokens. They belong to the TK_ of E2.H */
#define TK_KEYWORD	7		/* tokenOperator is its place in sizeNames */
#define TK_REGISTER	8		/* tokenOperator is its place in pseudoRegisters */

/* tokenOperator for a keyword of the assembler. The first ones are the ST_ of F2.H */
#define KW_ST		0		/* a register of the coprocessor */
#define KW_BYTE		1
#define KW_WORD		2
#define KW_DWORD	3
#define KW_QWORD	4
#define KW_TBYTE	5
#define KW_FWORD	6
#define KW_PWORD	7
#define KW_NEAR		8
#define KW_FAR		9
#define KW_PTR		0x0A
#define KW_HERE		0x0B		/* $ */
#define KW_OFFSET	0x0C
#define KW_SEG		0x0D

/* ---- more numbers of types that every table has */
#define TYPE_LONG	6
#define TYPE_UINT	0x0A
#define TYPE_ULONG	0x0C
#define TYPE_LONG_DOUBLE 0x10
#define TYPE_QUAD	0x16
#define TYPE_TBYTE	0x17

/* ---- more messages for noteMistakeOnce() */
#define ERROR_CHARACTER		0x2A
#define ERROR_UNKNOWN		0x2B	/* "Unknown character" */
#define ERROR_END		0x30	/* "Unexpected end of line" */
#define ERROR_KEYWORD		0x31
#define ERROR_NO_CLOSE		0x32	/* "')' expected" */
#define ERROR_NO_INDEX_END	0x38	/* "']' expected" */
#define ERROR_NOT_STRUCT	0x39	/* on the left side of a . */
#define ERROR_NOT_MEMBER	0x3A
#define ERROR_CHANGES		0x4C	/* "Expression with side effects not permitted" */

/* ---- ASMPARSE.C (ovr138). The variables' names put them where the original has them */
int far scanAssemblerToken(void);		/* the nextToken() of the assembler. It also gives the TK_ */
char far pascal translateAssemblerText(char *text);	/* the top of the tree. Here $ is where the program stands */
void far pascal startAssemblerText(char *text);	/* gets the scanner and the parser ready for TEXT. It reads nothing yet */
char far parseInstructionOperand(void);		/* the operand of an instruction, from the current token on. Gives the top of its
						   tree. Names are looked up at *dollarAt */
void far pascal adaptAsmValue(char target, char *number);	/* puts a cast above node NUMBER when node TARGET needs it */
tokenReader far assemblerTokenReader(void);	/* scanAssemblerToken() */
int far typeInAssembler(void);			/* the type that is named at textAt, or UNKNOWN_TYPE */

extern char wantsAddress;		/* 97A0h: inside of a size, offset or seg: a name stands for its address */
extern char inOperand;			/* 97A1h: of an instruction: there a size may stand before something without a type */
extern char bracketDepth;		/* 97A2h: of [ ]: here, too, a name stands for its address */
extern char wordsAreNames;		/* 97A3h: while an instruction is read: not, and, shl ... are no operators, and names
					   are not cut */
extern char usuallyDecimal;		/* 97A4h: a number without a letter behind it is decimal and not hexadecimal: for
					   the numbers of lines */
extern address *dollarAt;		/* 97A8h: what $ stands for */
extern char dotWillDo;			/* 97AAh: a name may begin with a dot, because no member can follow here */
extern char *sizeNames[];		/* 5146h: by KW_ */

/* ---- texts that several files use */
extern char equalsText[], plusText[], minusText[], slashText[];	/* 5B53h, 5B55h, 5B57h, 5B51h */
extern char colonText[], commaText[];				/* 5B45h, 5B47h */
extern char byteText[], wordText[], dwordText[];		/* 5AC3h, 5ABEh, 5AB8h */
extern char qwordText[], tbyteText[], pwordText[];		/* 5AB2h, 5AA6h, 5AACh */
extern char nearText[], farWord[];				/* 5B13h, 5B18h */
extern char ptrWord[];						/* 5B5Fh: "ptr"; ptrText has a blank behind it */
extern char notText[], modText[], shlText[], shrText[], andText[], orText[], xorText[];	/* 587Eh, 587Ah, 588Ah to 5895h */

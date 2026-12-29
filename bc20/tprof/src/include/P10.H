/* P10.H: the CPU window (CODEWIN.C, ovr085) and the addresses that the user types (ADDRTEXT.C, ovr086). Not together with CPUWIN.H,
   which has Turbo Debugger's CPU window: some functions have the same names there, but others parameters */
#ifndef P10_H
#define P10_H

#include "WINDOWS.H"
#include "SYMBOLS.H"
#include "PROGRAM.H"

/* ---- CODEWIN.C (ovr085). In Turbo Debugger's CPU window of five panes only that of the code is left */
#define MIX_NO		0		/* only instructions: source lines where there is no name */
#define MIX_YES		1		/* the lines of the source, too */
#define MIX_BOTH	2		/* the line of the source instead of the instruction */
int far pascal instructionAddress(window *w, address *to);	/* 0F4C: of the selected line. Always 1 */
int far pascal showCodeAt(window *w, address *at);	/* 1322: always 1 */
int far pascal displayProgramInCpu(window *w);		/* 13B2: W shows where the program stands */
void far revealCpuWindow(void);				/* 13E7: opens it when there is none; it goes to the program */
void far followProgram(int always);			/* 140C: the lines are made anew when the program has another CS, or ALWAYS */
void far dropCpuTexts(void);				/* 144E: the names of places in the code are new */
int far pascal makeCpuWindow(address *code, place *size, int mixed);	/* 1524: MIXED: MIX_. SIZE 0: the usual one. CODE becomes
							   the address in the overlay's stub */
int far pascal howCpuIsMixed(window *w);			/* 164A: MIX_ */
void far moveCpuWindowTo(address *at);			/* 165D: when there is a CPU window */

/* ---- ADDRTEXT.C (ovr086). SYMBOLS.H declares isNameStart() 0000 and isNameCharacter() 0069. The text is a line, a name, or
   module#file#line and module#name */
int far scanNextWord(void);				/* 0102 */
int far pascal evaluateLocation(char *text, int module, address *to, char complain);	/* 0556: what TEXT means in MODULE (0: that of
							   the Module window): NAME_, or 0 when it is wrong; COMPLAIN: a message then */
int far pascal evaluateCodeLine(char *text, int module, address *to);	/* 062A: only for a line: NAME_LINE, or 0. No message */
int far getHex(char *text);				/* 0697: 0 when it is not one */
int far pascal tryQualifiedName(int class, address *to, int *flags);	/* 06DC: "::name" follows in the text: its type, or -1 */
void far foundTwoNames(void);				/* 0752: a name has several meanings */

/* ---- FINDNAME.C (ovr099) */
int far pascal findSymbolAnywhere(address *at, char *name);	/* 01CA: from AT outwards, in the chosen module, then in all: the type, or -1 */
int far pascal evaluateRoutine(address *to, char *text, char complain);	/* 02F6: where a routine or line is: NAME_, or 0 when TEXT is
							   neither; COMPLAIN: a message then */
int far pascal evaluateLineOnly(address *to, char *text);	/* 034D: only for a line: NAME_LINE, or 0 */
int far pascal knownTypeSize(int type);			/* 0373: 0 without a type */
int far pascal isLabelKind(int kind);			/* 03CD */

#endif

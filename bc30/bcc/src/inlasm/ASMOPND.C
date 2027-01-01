/* in BCC: 19 at 1FCF */
/* in the IDE: 146 at 0000 */
/* opts in the IDE: -K -b- -zCCODE8 */
/* opts: -zCCODE8 */
/* ASMOPND.C: what the built-in assembler (INLINASM.ASM) needs from the compiler. It knows nothing of C: it is given the text of an
   instruction, asks here what a name means, and gives back bytes and fixups.
   ASMSTMT.C has put a code into the text for each name of the program: @S and the address of the symbol, or @V and the number of the
   variable, as eight letters, then a letter for the size. A letter stands for four bits, 'a' for 0 to 'p' for 15.
   A result that is not 0 ends the instruction; a negative one would be reported (EMIT_ASM_STATEMENT). */
#include "OUTPUT.H"
#include "OMF.H"
#include "MSG.H"

/* what a name means (struct Name in INLINASM.ASM) */
struct AsmName {
    unsigned long structure;            /* of an operand before a point, and 0 when there is none; nothing uses it in C */
    SYMBOL symbol;                      /* 4h: or NEAR_BP */
    unsigned long offset;               /* 8h: to add to the symbol or to BP */
    int size;                           /* Ch: only its low four bits: asm fsave buffer is an error for char buffer[94] */
    int in_code_segment;                /* Eh: it needs the prefix CS: */
};
#define NEAR_BP ((SYMBOL) -3L)          /* no symbol: it stands at BP + offset */

/* what a fixup is for: the first parameter of EMIT_ASM_FIXUP (FIXUP_... in ASMDEFS.INC) */
#define ASM_FIX_NEAR    0               /* a near call or jump */
#define ASM_FIX_OFFSET  1
#define ASM_FIX_SEGMENT 2
#define ASM_FIX_FAR     3

/* the parts of CODE_OUTPUT_FLAGS */
#define CODE_IS_WRITTEN 8               /* without it the assembler only looks for errors */

#define HEX_LETTER(number, shift) ((char) ((unsigned long) (number) >> (shift)) & 15) + 'a'

/* writes an address as eight letters, without a 0 at the end */
void far pascal ENCODE_ASM_ADDRESS(char far *text, void far *address)
{
    text[0] = HEX_LETTER(address, 28);
    text[1] = HEX_LETTER(address, 24);
    text[2] = HEX_LETTER(address, 20);
    text[3] = HEX_LETTER(address, 16);
    text[4] = HEX_LETTER(address, 12);
    text[5] = HEX_LETTER(address, 8);
    text[6] = HEX_LETTER(address, 4);
    text[7] = HEX_LETTER(address, 0);
}

#define HEX_VALUE(letter, shift) ((long) (((letter) - 'a') & 15) << (shift))

/* the address that the eight letters stand for */
static void far *far pascal DECODE_ASM_ADDRESS(char far *text)
{
    unsigned long address;

    address = HEX_VALUE(text[0], 28);
    address |= HEX_VALUE(text[1], 24);
    address |= HEX_VALUE(text[2], 20);
    address |= HEX_VALUE(text[3], 16);
    address |= HEX_VALUE(text[4], 12);
    address |= HEX_VALUE(text[5], 8);
    address |= HEX_VALUE(text[6], 4);
    address |= HEX_VALUE(text[7], 0);
    return (void far *) address;
}

/* The assembler has read a word that it doesn't know. text is the character before the word. Of a variable in a register only the
   size is set: there is nothing to be done with it. */
int far pascal DECODE_ASM_SYMBOL(char far *text, struct AsmName far *name)
{
    text++;
    if (*text == '@') {
        name->structure = 0;
        text++;
        if (*text++ == 'S') {
            SYMBOL symbol = DECODE_ASM_ADDRESS(text);

            name->symbol = symbol;
            name->offset = 0;
            name->in_code_segment = SYMBOL_SEGMENT(symbol) == CODE_SEGMENT;
        } else {
            register struct Variable near *variable = (struct Variable near *) DECODE_ASM_ADDRESS(text);

            if ((VARIABLE(variable, flags) & VARF_IN_REGISTER) == 0) {
                name->symbol = NEAR_BP;
                name->offset = VARIABLE(variable, offset);
                name->in_code_segment = 0;
            }
        }
        text += 8;
        name->size = ((byte) *text - 'a') & 15;
    } else {
        REPORT_ERROR(MSG_UNDEFINED_SYMBOL, text);
        return MSG_UNDEFINED_SYMBOL;
    }
    return 0;
}

/* a label before an instruction: the compiler has dealt with it already */
int far pascal DEFINE_ASM_LABEL(char far *name)
{
    return 0;
}

int far pascal EMIT_ASM_BYTE(byte value)
{
    if (!(CODE_OUTPUT_FLAGS & CODE_IS_WRITTEN))
        return 0;
    if (FIND_SEGMENT(DATA_SEGMENT) == SELECTED_SEGMENT)
        EMIT_BYTE(value);               /* asm outside of a function */
    else
        OBJ_PUT_CODE_BYTE(value);
    return 0;
}

int far pascal EMIT_ASM_FIXUP(char kind, SYMBOL symbol, unsigned high, unsigned low)
{
    register unsigned fixup;

    if (!(CODE_OUTPUT_FLAGS & CODE_IS_WRITTEN))
        return 0;
    switch (kind) {
    case ASM_FIX_SEGMENT:
        fixup = FIX_SEGMENT;
        break;
    case ASM_FIX_NEAR:
        fixup = FIX_SEGMENT;            /* wrong: asm call near ptr f gets the segment of f. */
        break;
    case ASM_FIX_OFFSET:
        fixup = FIX_OFFSET;
        break;
    case ASM_FIX_FAR:
        fixup = FIX_FAR_POINTER;
        break;
    }
    ADD_FIXUP(fixup, symbol);
    OBJ_PUT_CODE_WORD(low);
    if (kind == ASM_FIX_FAR)
        OBJ_PUT_CODE_WORD(high);
    return 0;
}

/* a short jump to a symbol: in C all of them go to labels, and ASMSTMT.C makes blocks of them */
int far pascal EMIT_ASM_SHORT_JUMP(byte opcode, SYMBOL target)
{
    return 0;
}

/* the first byte of an 8087 instruction with its prefix, or 0 for none */
int far pascal EMIT_ASM_8087(byte opcode, char prefix, byte for_emulator)
{
    if (!(CODE_OUTPUT_FLAGS & CODE_IS_WRITTEN))
        return 0;
    switch (prefix) {
    case 0x3E:
        if (for_emulator) {
            ADD_NAMED_FIXUP("FIARQQ");
            OBJ_PUT_CODE_BYTE(0x9B);
            ADD_NAMED_FIXUP("FJARQQ");
        }
        OBJ_PUT_CODE_BYTE(0x3E);
        break;
    case 0x26:
        if (for_emulator) {
            ADD_NAMED_FIXUP("FIERQQ");
            OBJ_PUT_CODE_BYTE(0x9B);
        }
        OBJ_PUT_CODE_BYTE(0x26);
        break;
    case 0x36:
        if (for_emulator) {
            ADD_NAMED_FIXUP("FISRQQ");
            OBJ_PUT_CODE_BYTE(0x9B);
            ADD_NAMED_FIXUP("FJSRQQ");
        }
        OBJ_PUT_CODE_BYTE(0x36);
        break;
    case 0x2E:
        if (for_emulator) {
            ADD_NAMED_FIXUP("FICRQQ");
            OBJ_PUT_CODE_BYTE(0x9B);
            ADD_NAMED_FIXUP("FJCRQQ");
        }
        OBJ_PUT_CODE_BYTE(0x2E);
        break;
    default:
        if (for_emulator) {
            ADD_NAMED_FIXUP("FIDRQQ");
            OBJ_PUT_CODE_BYTE(0x9B);
        }
    }
    OBJ_PUT_CODE_BYTE(opcode);
    return 0;
}

/* in BCC: 14 at 0000 */
/* in the IDE: 161 at 0000 */
/* opts: -d */
/* ASMSTMT.C: the asm statement, one line or { ... }. Its text is not read as C: SCAN_ASM_TOKEN reads the characters itself and knows
   the words of an assembler. Each instruction is put together again as text in ASM_TEXT, with names of the program replaced by
   something that the built-in assembler (INLINASM.ASM) or TASM understands; in a function it becomes a block of its code,
   elsewhere it goes into the data at once. A jump to a label becomes a jump of the function, which is no text.
   2.0 had three files for this (ASMSTMT.C; ASMENC.C for C, ASMENC2.C for C++). */
#include "TREES.H"
#include "COMPILER.H"
#include "CPPEXPR.H"
#include "CPPFILE.H"
#include "CPP.H"
#include "OPTIONS.H"
#include "INPUT.H"
#include "RTL.H"
#include "DECL.H"
#include "EXPRPARS.H"
#include "OPCODE.H"

/* the lexer */
extern unsigned long LINE_POSITION;
int far pascal READ_ASM_NAME(int c);    /* LEXER.C: a word; not 0 when it was a macro: a character to go on with */
void far pascal BEGIN_LINE(void);       /* SCANTOK.INC: the character is in AX */
void far pascal SKIP_COMMENT(void);
void far pascal SKIP_LINE_COMMENT(void);
extern char far *DATA_GROUP_NAME;

/* the library */
int far pascal RTL_TOUPPER(int c);
#ifdef IDE
void far pascal RTL_LTOA(long number, char far *text, int base);
#define RTL_LTOA10(number, text) RTL_LTOA(number, text, 10)
#else
void far pascal RTL_LTOA10(long number, char far *text);
#endif
void far *far pascal RTL_BSEARCH(void far *key, void far *first, int count, unsigned size,
                                 int (far pascal *compare)(char far *key, char near *far *element));

/* code and data; the numbers are blocks */
int far pascal NEW_LABEL(void);
int far pascal NEW_ASM_BLOCK(char far *text, int known, int file, int line);
int far pascal NEW_JUMP_BLOCK(int target, int file, int line, int end_file, int end_line);
void far pascal FIX_BLOCK_JUMP(int block, int jump);
void far pascal EMIT_ASM_STATEMENT(char far *text, int output);
void far pascal MARK_USED_REGISTERS(unsigned registers);

void far pascal ENCODE_ASM_ADDRESS(char far *text, void far *address);  /* 19:1FCF: eight letters from `a' to `p' */
SYMBOL far pascal FIND_ASM_MEMBER(NAME name);                   /* 34:1D7A: a member of this name in any class */
static void near pascal ADD_ASM_TOKEN(void);
static int near pascal READ_ASM_START(void);
static int near pascal PARSE_ASM_OPERANDS(void);
static int near pascal PARSE_ASM_JUMP(void);
static void near pascal ENCODE_ASM_SYMBOL(void);
static int near pascal PARSE_ASM_MEMBER(void);
static void near pascal ADD_ASM_JUMP(int jump);

#define TOKEN_TEXT      NUMBER_TEXT     /* the text of the token is there */
#define VARIABLE_MARK   0x1A            /* in text for TASM: eight letters follow, the variable; its place is not known yet */

/* the words of an assembler, in order; of a jump its number in OPCODE.H */
struct AsmKeyword { char near *name; byte token, jump; };
#define INSTRUCTION     TOK_ASM_INSTRUCTION
#define CALL_WORD       TOK_ASM_CALL
#define REP             TOK_ASM_REP
#define STRING          TOK_ASM_STRING
#define JUMP            TOK_ASM_JUMP
#define SIZE            TOK_ASM_SIZE
#define REGISTER        TOK_ASM_REGISTER
static struct AsmKeyword ASM_KEYWORDS[] = {
    { "$", REGISTER }, { "aaa", INSTRUCTION }, { "aad", INSTRUCTION }, { "aam", INSTRUCTION }, { "aas", INSTRUCTION },
    { "adc", INSTRUCTION }, { "add", INSTRUCTION }, { "ah", REGISTER }, { "al", REGISTER }, { "and", INSTRUCTION },
    { "arpl", INSTRUCTION }, { "ax", REGISTER }, { "bh", REGISTER }, { "bl", REGISTER }, { "bound", INSTRUCTION },
    { "bp", REGISTER }, { "bx", REGISTER }, { "byte", SIZE }, { "call", CALL_WORD }, { "cbw", INSTRUCTION }, { "ch", REGISTER },
    { "cl", REGISTER }, { "clc", INSTRUCTION }, { "cld", INSTRUCTION }, { "cli", INSTRUCTION }, { "cmc", INSTRUCTION },
    { "cmp", INSTRUCTION }, { "cmps", STRING }, { "cmpsb", STRING }, { "cmpsw", STRING }, { "cs", REGISTER },
    { "cwd", INSTRUCTION }, { "cx", REGISTER }, { "daa", INSTRUCTION }, { "das", INSTRUCTION }, { "db", INSTRUCTION },
    { "dd", INSTRUCTION }, { "dec", INSTRUCTION }, { "dh", REGISTER }, { "di", REGISTER }, { "div", INSTRUCTION },
    { "dl", REGISTER }, { "ds", REGISTER }, { "dw", INSTRUCTION }, { "dword", SIZE }, { "dx", REGISTER },
    { "enter", INSTRUCTION }, { "es", REGISTER }, { "extrn", INSTRUCTION }, { "f2xm1", INSTRUCTION },
    { "fabs", INSTRUCTION }, { "fadd", INSTRUCTION }, { "faddp", INSTRUCTION }, { "far", TOK_ASM_DISTANCE },
    { "fbld", INSTRUCTION }, { "fbstp", INSTRUCTION }, { "fchs", INSTRUCTION }, { "fclex", INSTRUCTION },
    { "fcom", INSTRUCTION }, { "fcomp", INSTRUCTION }, { "fcompp", INSTRUCTION }, { "fdecstp", INSTRUCTION },
    { "fdisi", INSTRUCTION }, { "fdiv", INSTRUCTION }, { "fdivp", INSTRUCTION }, { "fdivr", INSTRUCTION },
    { "fdivrp", INSTRUCTION }, { "feni", INSTRUCTION }, { "ffree", INSTRUCTION }, { "fiadd", INSTRUCTION },
    { "ficom", INSTRUCTION }, { "ficomp", INSTRUCTION }, { "fidiv", INSTRUCTION }, { "fidivr", INSTRUCTION },
    { "fild", INSTRUCTION }, { "fimul", INSTRUCTION }, { "fincstp", INSTRUCTION }, { "finit", INSTRUCTION },
    { "fist", INSTRUCTION }, { "fistp", INSTRUCTION }, { "fisub", INSTRUCTION }, { "fisubr", INSTRUCTION },
    { "fld", INSTRUCTION }, { "fld1", INSTRUCTION }, { "fldcw", INSTRUCTION }, { "fldenv", INSTRUCTION },
    { "fldl2e", INSTRUCTION }, { "fldl2t", INSTRUCTION }, { "fldlg2", INSTRUCTION }, { "fldln2", INSTRUCTION },
    { "fldpi", INSTRUCTION }, { "fldz", INSTRUCTION }, { "fmul", INSTRUCTION }, { "fmulp", INSTRUCTION },
    { "fnclex", INSTRUCTION }, { "fndisi", INSTRUCTION }, { "fneni", INSTRUCTION }, { "fninit", INSTRUCTION },
    { "fnop", INSTRUCTION }, { "fnsave", INSTRUCTION }, { "fnstcw", INSTRUCTION }, { "fnstenv", INSTRUCTION },
    { "fnstsw", INSTRUCTION }, { "fpatan", INSTRUCTION }, { "fprem", INSTRUCTION }, { "fptan", INSTRUCTION },
    { "frndint", INSTRUCTION }, { "frstor", INSTRUCTION }, { "fsave", INSTRUCTION }, { "fscale", INSTRUCTION },
    { "fsqrt", INSTRUCTION }, { "fst", INSTRUCTION }, { "fstcw", INSTRUCTION }, { "fstenv", INSTRUCTION },
    { "fstp", INSTRUCTION }, { "fstsw", INSTRUCTION }, { "fsub", INSTRUCTION }, { "fsubp", INSTRUCTION },
    { "fsubr", INSTRUCTION }, { "fsubrp", INSTRUCTION }, { "ftst", INSTRUCTION }, { "fwait", INSTRUCTION },
    { "fword", SIZE }, { "fxam", INSTRUCTION }, { "fxch", INSTRUCTION }, { "fxtract", INSTRUCTION },
    { "fyl2x", INSTRUCTION }, { "fyl2xp1", INSTRUCTION }, { "hlt", INSTRUCTION }, { "idiv", INSTRUCTION },
    { "imul", INSTRUCTION }, { "in", INSTRUCTION }, { "inc", INSTRUCTION }, { "ins", STRING }, { "insb", STRING },
    { "insw", STRING }, { "int", INSTRUCTION }, { "into", INSTRUCTION }, { "iret", INSTRUCTION }, { "ja", JUMP, JUMP_JA },
    { "jae", JUMP, JUMP_JAE }, { "jb", JUMP, JUMP_JB }, { "jbe", JUMP, JUMP_JBE }, { "jc", JUMP, JUMP_JC },
    { "jcxz", JUMP, JUMP_JCXZ }, { "je", JUMP, JUMP_JE }, { "jg", JUMP, JUMP_JG }, { "jge", JUMP, JUMP_JGE },
    { "jl", JUMP, JUMP_JL }, { "jle", JUMP, JUMP_JLE }, { "jmp", JUMP, JUMP_JMP }, { "jna", JUMP, JUMP_JBE },
    { "jnae", JUMP, JUMP_JB }, { "jnb", JUMP, JUMP_JAE }, { "jnbe", JUMP, JUMP_JA }, { "jnc", JUMP, JUMP_JNC },
    { "jne", JUMP, JUMP_JNE }, { "jng", JUMP, JUMP_JLE }, { "jnge", JUMP, JUMP_JL }, { "jnl", JUMP, JUMP_JGE },
    { "jnle", JUMP, JUMP_JG }, { "jno", JUMP, JUMP_JNO }, { "jnp", JUMP, JUMP_JNP }, { "jns", JUMP, JUMP_JNS },
    { "jnz", JUMP, JUMP_JNE }, { "jo", JUMP, JUMP_JO }, { "jp", JUMP, JUMP_JP }, { "jpe", JUMP, JUMP_JP },
    { "jpo", JUMP, JUMP_JNP }, { "js", JUMP, JUMP_JS }, { "jz", JUMP, JUMP_JE }, { "lahf", INSTRUCTION },
    { "lar", INSTRUCTION }, { "lds", INSTRUCTION }, { "lea", INSTRUCTION }, { "leave", INSTRUCTION },
    { "les", INSTRUCTION }, { "lock", TOK_ASM_LOCK }, { "lods", STRING }, { "lodsb", STRING }, { "lodsw", STRING },
    { "loop", JUMP, JUMP_LOOP }, { "loope", JUMP, JUMP_LOOPZ }, { "loopne", JUMP, JUMP_LOOPNZ },
    { "loopnz", JUMP, JUMP_LOOPNZ }, { "loopz", JUMP, JUMP_LOOPZ }, { "lsl", INSTRUCTION }, { "mov", INSTRUCTION },
    { "movs", STRING }, { "movsb", STRING }, { "movsw", STRING }, { "mul", INSTRUCTION }, { "near", TOK_ASM_DISTANCE2 },
    { "neg", INSTRUCTION }, { "nop", INSTRUCTION }, { "not", INSTRUCTION }, { "offset", INSTRUCTION },
    { "or", INSTRUCTION }, { "out", INSTRUCTION }, { "outs", STRING }, { "outsb", STRING }, { "outsw", STRING },
    { "pop", INSTRUCTION }, { "popa", INSTRUCTION }, { "popf", INSTRUCTION }, { "ptr", TOK_ASM_PTR }, { "push", INSTRUCTION },
    { "pusha", INSTRUCTION }, { "pushf", INSTRUCTION }, { "pword", SIZE }, { "qword", SIZE }, { "rcl", INSTRUCTION },
    { "rcr", INSTRUCTION }, { "rep", REP }, { "repe", REP }, { "repne", REP }, { "repnz", REP }, { "repz", REP },
    { "ret", INSTRUCTION }, { "rol", INSTRUCTION }, { "ror", INSTRUCTION }, { "sahf", INSTRUCTION }, { "sal", INSTRUCTION },
    { "sar", INSTRUCTION }, { "sbb", INSTRUCTION }, { "scas", STRING }, { "scasb", STRING }, { "scasw", STRING },
    { "seg", INSTRUCTION }, { "shl", INSTRUCTION }, { "short", TOK_ASM_DISTANCE3 }, { "shr", INSTRUCTION }, { "si", REGISTER },
    { "smsw", INSTRUCTION }, { "sp", REGISTER }, { "ss", REGISTER }, { "st", REGISTER }, { "stc", INSTRUCTION },
    { "std", INSTRUCTION }, { "sti", INSTRUCTION }, { "stos", STRING }, { "stosb", STRING }, { "stosw", STRING },
    { "sub", INSTRUCTION }, { "tbyte", SIZE }, { "test", INSTRUCTION }, { "verr", INSTRUCTION }, { "verw", INSTRUCTION },
    { "wait", INSTRUCTION }, { "word", SIZE }, { "xchg", INSTRUCTION }, { "xlat", INSTRUCTION }, { "xor", INSTRUCTION }
};
#define ASM_KEYWORD_COUNT (sizeof ASM_KEYWORDS / sizeof ASM_KEYWORDS[0])
#define TOK_ASM_FAR     TOK_ASM_DISTANCE
#define TOK_ASM_NEAR    TOK_ASM_DISTANCE2
#define TOK_ASM_SHORT   TOK_ASM_DISTANCE3

#define MAX_ASM_TEXT    480
extern int ASM_STATEMENT_SEEN;          /* 349C: nothing reads it */
static byte ASM_JUMP_KIND;              /* of the word read last, when it is a jump: JUMP_... */
static char ASM_TEXT[MAX_ASM_TEXT + 32];        /* the instruction */
static char far *ASM_CURSOR;            /* its end */

/* adds a character to the instruction. Too long a one is reported at its end, a 0. */
void far pascal ADD_ASM_CHAR(int c)
{
    if ((unsigned) ASM_CURSOR < (unsigned) &ASM_TEXT[MAX_ASM_TEXT]) {
        *ASM_CURSOR = c;
        ASM_CURSOR++;
    } else if (c == 0)
        REPORT_ERROR(MSG_ASM_TOO_LONG);
}

int far pascal COMPARE_ASM_KEYWORD(char far *name, char near *far *keyword)
{
    return STRING_COMPARE_NOCASE(name, *keyword);
}

/* reads a token of an assembler into TOKEN_TEXT; a macro is expanded. Blanks go into the instruction, and comments nowhere. */
int far pascal SCAN_ASM_TOKEN(void)
{
    register int c;
    int hex;

    for (;;) {
        TEXT_POINTER = TOKEN_TEXT;
        c = GET_CHAR();
again:
        EMIT_CHAR(c);
        hex = 0;
        switch (c) {
        case '\t':
        case ' ':
            ADD_ASM_CHAR(c);
            break;
        case '{':
            return TOK_LBRACE;
        case '}':
            return TOK_RBRACE;
        case '/': {
            register int next = GET_CHAR();

            if (next == '*') {
                SKIP_COMMENT();
                TEXT_POINTER = TOKEN_TEXT;
                break;
            }
            if (next == '/') {
                SKIP_LINE_COMMENT();
                TEXT_POINTER = TOKEN_TEXT;
                break;
            }
            UNGET_CHAR();
            return TOK_ASM_PUNCTUATION;
        }
        case '$': case '@': case '_':
        case 'A': case 'B': case 'C': case 'D': case 'E': case 'F': case 'G': case 'H': case 'I': case 'J': case 'K': case 'L':
        case 'M': case 'N': case 'O': case 'P': case 'Q': case 'R': case 'S': case 'T': case 'U': case 'V': case 'W': case 'X':
        case 'Y': case 'Z':
        case 'a': case 'b': case 'c': case 'd': case 'e': case 'f': case 'g': case 'h': case 'i': case 'j': case 'k': case 'l':
        case 'm': case 'n': case 'o': case 'p': case 'q': case 'r': case 's': case 't': case 'u': case 'v': case 'w': case 'x':
        case 'y': case 'z': {
            struct AsmKeyword far *keyword;

            c = READ_ASM_NAME(c);
            if (c > 0)
                goto again;
            keyword = RTL_BSEARCH(TOKEN_TEXT, ASM_KEYWORDS, ASM_KEYWORD_COUNT, sizeof(struct AsmKeyword), COMPARE_ASM_KEYWORD);
            if (keyword) {
                ASM_JUMP_KIND = keyword->jump;
                return keyword->token;
            }
            return TOK_IDENT;
        }
        case '0':
            c = GET_CHAR();
            if (c == 'x' || c == 'X')
                hex = 1;
            else
                UNGET_CHAR();
        case '1': case '2': case '3': case '4': case '5': case '6': case '7': case '8': case '9':
            for (;;) {
                c = GET_CHAR();
                if (!(CHAR_TYPES[c] & CT_HEX_DIGIT))
                    break;
                EMIT_CHAR(c);
            }
            if (c == '.' || c == 'h' || c == 'H')
                EMIT_CHAR(c);
            else
                UNGET_CHAR();
            if (hex)
                EMIT_CHAR('H');
            return TOK_INT_CONST;
        case ';':
            return TOK_SEMICOLON;
        case '\n':
        case '\r':
        case CHAR_EOF:
            UNGET_CHAR();
            return TOK_ASM_END;
        case '(':
            return TOK_LPAREN;
        case '.':
            return TOK_DOT;
        case '\'':
            do {
                c = GET_CHAR();
                EMIT_CHAR(c);
            } while (c != '\'');
            return TOK_INT_CONST;
        case CHAR_SEPARATOR:
            break;
        default:
            return TOK_ASM_PUNCTUATION;
        }
    }
}

/* what READ_ASM_START returns besides TOK_LBRACE, TOK_RBRACE and TOK_ASM_END */
#define START_COMPLETE  1               /* the word is in the instruction, and anything can follow */
#define START_JUMP      2
#define START_UNKNOWN   3
#define START_DIRECTIVE 4               /* it begins with a point */

/* PARSE_ASM: where it is */
#define BRACES_NONE     0               /* yet */
#define BRACES_OPEN     1
#define BRACES_ONE_LINE 2

/* asm is the token */
void far pascal PARSE_ASM(void)
{
    register int braces, at_brace;
    int known, has_text;

    braces = BRACES_NONE;
    ASM_STATEMENT_SEEN = 1;
    IN_ASM = IN_DIRECTIVE = 1;
    for (;;) {
        known = 1;
again:
        has_text = 0;
        at_brace = 0;
        ASM_CURSOR = ASM_TEXT;
        switch (READ_ASM_START()) {
        case START_COMPLETE:
            ADD_ASM_CHAR('\t');
        case START_DIRECTIVE:
            has_text = 1;
            at_brace = PARSE_ASM_OPERANDS();
            break;
        case START_JUMP:
            has_text = PARSE_ASM_JUMP();
            if (has_text)
                at_brace = PARSE_ASM_OPERANDS();
            break;
        case TOK_RBRACE:
            TEXT_POINTER = TOKEN_TEXT;
            at_brace = 1;
            break;
        case TOK_LBRACE:
            TEXT_POINTER = TOKEN_TEXT;
            if (braces == BRACES_NONE) {
                braces = BRACES_OPEN;
                goto again;
            }
            REPORT_ERROR(MSG_ASM_NOT_ALLOWED);
            goto again;
        case TOK_ASM_END:
            if (braces == BRACES_OPEN) {
                int c = GET_CHAR();

                if (c == CHAR_EOF) {
                    TEXT_POINTER = TOKEN_TEXT;
                    REPORT_ERROR(MSG_COMPOUND_NOT_CLOSED);
                    braces = BRACES_NONE;
                    break;
                }
                _AX = c;
                BEGIN_LINE();
                TOKEN.line = CURRENT_LINE;
                TOKEN.file = CURRENT_FILE;
#ifdef IDE
                TOKEN.column = INPUT_POSITION() - LINE_POSITION + 1;
#endif
                ASM_CURSOR = ASM_TEXT;
                TEXT_POINTER = TOKEN_TEXT;
                goto again;
            }
            /* asm and nothing behind it */
        case START_UNKNOWN:
            REPORT_WARNING(MSG_UNKNOWN_INSTRUCTION);
            known = 0;
            has_text = 1;
            ADD_ASM_CHAR('\t');
            at_brace = PARSE_ASM_OPERANDS();
        }
        TEXT_POINTER = TOKEN_TEXT;
        if (braces == BRACES_NONE)
            braces = BRACES_ONE_LINE;
        if (has_text) {
            ADD_ASM_CHAR(0);
            if (CURRENT_SCOPE != GLOBAL_SCOPE) {
                EMIT_ASM_STATEMENT(ASM_TEXT, 0);        /* only looks for errors */
                APPEND_BLOCK_CHAIN(FUNCTION_STATE.blocks, NEW_ASM_BLOCK(ASM_TEXT, known, TOKEN.file, TOKEN.line),
                                   FUNCTION_STATE.weight);
            } else {
                SELECT_SEGMENT(DATA_SEGMENT);
                EMIT_ASM_STATEMENT(ASM_TEXT, 1);
                EMIT_ASM_STATEMENT("\r\n", 1);
            }
        }
        if (at_brace) {
            if (braces != BRACES_OPEN)
                REPORT_ERROR(MSG_ASM_NOT_ALLOWED);
            break;
        }
        if (braces != BRACES_OPEN)
            break;
    }
    IN_ASM = IN_DIRECTIVE = 0;
}

/* behind the word of a jump. To a name it becomes a jump of the function: 0, and the instruction has been read to its end */
static int near pascal PARSE_ASM_JUMP(void)
{
    register int token, jump;

    jump = ASM_JUMP_KIND;
    ADD_ASM_CHAR('\t');
    token = SCAN_ASM_TOKEN();
    switch (token) {
    case TOK_ASM_SHORT:
        jump |= JUMP_SHORT;
        ADD_ASM_TOKEN();
        token = SCAN_ASM_TOKEN();
        break;
    case TOK_ASM_NEAR:
        if ((token = SCAN_ASM_TOKEN()) != TOK_ASM_PTR)
            ADD_ASM_TOKEN();
        else {
            jump |= JUMP_NEAR;
            ADD_ASM_TOKEN();
            token = SCAN_ASM_TOKEN();
        }
        break;
    case TOK_ASM_FAR:
        if ((token = SCAN_ASM_TOKEN()) != TOK_ASM_PTR)
            ADD_ASM_TOKEN();
        else {
            jump |= JUMP_FAR;
            ADD_ASM_TOKEN();
            token = SCAN_ASM_TOKEN();
        }
        break;
    }
    switch (token) {                    /* a label can have a name that is also a word of the assembler */
    case TOK_IDENT:
    case TOK_ASM_INSTRUCTION:
    case TOK_ASM_CALL:
    case TOK_ASM_REP:
    case TOK_ASM_STRING:
    case TOK_ASM_JUMP:
    case TOK_ASM_PUNCTUATION:
    case TOK_ASM_END:
    case TOK_ASM_LOCK:
    case TOK_ASM_FAR:
    case TOK_ASM_NEAR:
    case TOK_ASM_SHORT:
        if (CURRENT_SCOPE != GLOBAL_SCOPE) {
            ADD_ASM_JUMP(jump);
            if (PARSE_ASM_OPERANDS())
                UNGET_CHAR();           /* the } */
            return 0;
        }
    }
    ADD_ASM_TOKEN();
    return 1;
}

/* the rest of the instruction; 1 when it ends with } */
static int near pascal PARSE_ASM_OPERANDS(void)
{
    for (;;) {
        switch (SCAN_ASM_TOKEN()) {
        case TOK_ASM_END:
            return 0;
        case TOK_RBRACE:
            return 1;
        case TOK_SEMICOLON:
            return 0;
        case TOK_INT_CONST:
            ADD_ASM_TOKEN();
            break;
        case TOK_ASM_REGISTER: {
            char name[4];
            register struct PseudoRegister near *reg;

            name[0] = '_';
            name[1] = RTL_TOUPPER((byte) TOKEN_TEXT[0]);
            name[2] = RTL_TOUPPER((byte) TOKEN_TEXT[1]);
            name[3] = 0;
            for (reg = PSEUDO_REGISTERS; reg->name; reg++) {
                if (STRING_COMPARE(reg->name, name) == 0) {
                    MARK_USED_REGISTERS(1 << reg->number);
                    break;
                }
            }
            ADD_ASM_TOKEN();
            break;
        }
        case TOK_ASM_SIZE:              /* and ptr after it */
            ADD_ASM_TOKEN();
            SCAN_ASM_TOKEN();
            ADD_ASM_TOKEN();
            break;
        case TOK_IDENT:
            ENCODE_ASM_SYMBOL();
        case TOK_ASM_INSTRUCTION:
        case TOK_ASM_REP:
        case TOK_ASM_STRING:
        case TOK_ASM_JUMP:
        case TOK_ASM_LOCK:
        case TOK_ASM_FAR:
        case TOK_ASM_NEAR:
        case TOK_ASM_SHORT:
            ADD_ASM_TOKEN();
            break;
        case TOK_DOT:
            switch (PARSE_ASM_MEMBER()) {
            case 0:
                return 0;
            case 1:
                ADD_ASM_TOKEN();
                break;
            default:
                break;
            }
            break;
        default:
            ADD_ASM_TOKEN();
        }
    }
}

/* the first word of an instruction, and a prefix before it: START_... */
static int near pascal READ_ASM_START(void)
{
    byte separator = '\t';
    int token;

    token = SCAN_ASM_TOKEN();
    if (token == TOK_ASM_END || token == TOK_LBRACE || token == TOK_RBRACE)
        return token;
    if (token == TOK_ASM_LOCK) {
        ADD_ASM_CHAR(separator);
        ADD_ASM_TOKEN();
        token = SCAN_ASM_TOKEN();
        separator = ' ';
    }
    if (token == TOK_ASM_INSTRUCTION || token == TOK_ASM_STRING || token == TOK_ASM_CALL) {
        if (token == TOK_ASM_CALL)
            MARK_USED_REGISTERS(0x1055);        /* those that a function need not keep */
        ADD_ASM_CHAR(separator);
        ADD_ASM_TOKEN();
        return START_COMPLETE;
    }
    if (token == TOK_ASM_JUMP) {
        ADD_ASM_CHAR(separator);
        ADD_ASM_TOKEN();
        return START_JUMP;
    }
    if (token == TOK_ASM_REP) {
        ADD_ASM_CHAR(separator);
        ADD_ASM_TOKEN();
        token = SCAN_ASM_TOKEN();
        if (token == TOK_ASM_STRING) {
            ADD_ASM_TOKEN();
            return START_COMPLETE;
        }
    } else if (token == TOK_DOT) {
        ADD_ASM_CHAR(separator);
        ADD_ASM_TOKEN();
        return START_DIRECTIVE;
    } else
        ADD_ASM_CHAR(separator);
    ADD_ASM_TOKEN();
    return START_UNKNOWN;
}

static void near pascal ADD_ASM_TOKEN(void)
{
    register char near *text;

    for (text = TOKEN_TEXT; *text; text++)
        ADD_ASM_CHAR((byte) *text);
}

#define HEX_LETTER(number, shift) ((char) ((unsigned long) (number) >> (shift)) & 15) + 'a'

/* as ENCODE_ASM_ADDRESS, and a 0 after it */
static void near pascal PUT_ASM_ADDRESS(register char near *text, void far *address)
{
    *text++ = HEX_LETTER(address, 28);
    *text++ = HEX_LETTER(address, 24);
    *text++ = HEX_LETTER(address, 20);
    *text++ = HEX_LETTER(address, 16);
    *text++ = HEX_LETTER(address, 12);
    *text++ = HEX_LETTER(address, 8);
    *text++ = HEX_LETTER(address, 4);
    *text++ = ((char) (unsigned long) address & 15) + 'a';
    *text++ = 0;
}

/* the name in TOKEN_TEXT is replaced by what the assembler needs. For the built-in one that is @S and the address of the symbol, or
   @V and the address of the variable in the table of the code generator, both in letters, and the size as a letter. */
static void near pascal ENCODE_ASM_SYMBOL(void)
{
    char far *name_text;
    void near *variable;                /* in VARIABLES */
    NAME name;
    SYMBOL symbol;
    register char near *text;

    _SI = (unsigned) TOKEN_TEXT;
    name = FIND_NAME();
    symbol = FIND_SYMBOL(name, 0);
    if (!symbol) {
        if (!ASSEMBLY_OUTPUT)
            REPORT_NAME_ERROR(MSG_UNDEFINED_SYMBOL, name);
        return;
    }
    TOKEN_TEXT[0] = 0;
    symbol->flags |= SYMF_USED | SYMF_WARNED;
    if (!(symbol->flags & SYMF_REGISTER))
        symbol->flags |= SYMF_ADDRESSED;
    if (symbol->storage != SC_KNOWN_CONST) {
        variable = (void near *) FIND_OR_ADD_VARIABLE(symbol, 0, symbol->flags);
        COUNT_VARIABLE_USE((int) variable);
    }
    if (!ASSEMBLY_OUTPUT) {
        switch (symbol->storage) {
        case SC_GLOBAL:
        case SC_EXTERN:
        case SC_STATIC:
        case SC_BLOCK_STATIC:
            TOKEN_TEXT[0] = '@';
            TOKEN_TEXT[1] = 'S';
            ENCODE_ASM_ADDRESS(&TOKEN_TEXT[2], symbol);
            TOKEN_TEXT[10] = TYPE_SIZE(symbol->type) + 'a';
            TOKEN_TEXT[11] = 0;
            break;
        case SC_AUTO:
        case SC_PARAM:
            TOKEN_TEXT[0] = '@';
            TOKEN_TEXT[1] = 'V';
            ENCODE_ASM_ADDRESS(&TOKEN_TEXT[2], variable);
            TOKEN_TEXT[10] = TYPE_SIZE(symbol->type) + 'a';
            TOKEN_TEXT[11] = 0;
            break;
        case SC_KNOWN_CONST:
            RTL_LTOA10(*(long far *) &symbol->value, TOKEN_TEXT);
            break;
        case SC_ENUM_CONST:
            RTL_ITOA10(symbol->value, TOKEN_TEXT);
            break;
        case SC_TYPEDEF:
            REPORT_SYMBOL_ERROR(MSG_TYPEDEF_MISUSED, symbol);
            break;
        default:
            REPORT_ERROR(MSG_EXPRESSION_SYNTAX);
        }
        return;
    }
    switch (symbol->storage) {
    case SC_GLOBAL:
        if (symbol->type->kind != TK_FUNCTION && DATA_GROUP_NAME) {
            STRING_COPY(TOKEN_TEXT, DATA_GROUP_NAME);
            STRING_APPEND(TOKEN_TEXT, ":");
        }
    case SC_EXTERN:                     /* the name as the linker knows it, but for C++ (only read in the code) */
        text = TOKEN_TEXT + STRING_LENGTH(TOKEN_TEXT);
        name_text = symbol->name->text;
        if (symbol->flags & SYMF_PASCAL) {
            while (*name_text) {
                *text++ = RTL_TOUPPER((byte) *name_text);
                name_text++;
            }
            *text++ = 0;
        } else if (symbol->flags & SYMF_FASTCALL) {
            *text++ = '@';
            STRING_COPY(text, name_text);
            text += STRING_LENGTH(text);
        } else {
            if (OPTION_UNDERSCORES)
                *text++ = '_';
            STRING_COPY(text, name_text);
        }
        break;
    case SC_STATIC:
    case SC_BLOCK_STATIC:
    case SC_AUTO:
    case SC_PARAM:
        TOKEN_TEXT[0] = VARIABLE_MARK;
        PUT_ASM_ADDRESS(&TOKEN_TEXT[1], variable);
        break;
    case SC_KNOWN_CONST:
        RTL_LTOA10(*(long far *) &symbol->value, TOKEN_TEXT);
        break;
    case SC_ENUM_CONST:
        RTL_ITOA10(symbol->value, TOKEN_TEXT);
        break;
    case SC_TYPEDEF:
        REPORT_SYMBOL_ERROR(MSG_TYPEDEF_MISUSED, symbol);
        break;
    default:
        REPORT_ERROR(MSG_EXPRESSION_SYNTAX);
    }
}

/* after a point: .member or (type).member, where .member can follow again, becomes + and the offset of the member. 1 to go on, 0 when
   the instruction has ended, 2 after a mistake. */
static int near pascal PARSE_ASM_MEMBER(void)
{
    TYPE type;
    NAME name;
    SYMBOL member;
    register int token;

    token = SCAN_ASM_TOKEN();
    if (token == TOK_LPAREN) {
        if (!TOKEN_IS_TYPE_START(NEXT_TOKEN()) || CPLUSPLUS && !IS_TYPE_IN_PARENTHESES()) {
            REPORT_ERROR(MSG_EXPRESSION_SYNTAX);
            return 2;
        }
        type = PARSE_TYPE_NAME();
        if (!type)
            return 0;
        if (type->kind != TK_STRUCT) {
            REPORT_ERROR(MSG_TYPE_NOT_ALLOWED);
            type = 0;
        }
        if (TOKEN.kind != TOK_IDENT) {
            REPORT_ERROR(MSG_INVALID_DOT);
            return 2;
        }
        STRING_COPY(TOKEN_TEXT, TOKEN.value.name->text);
        token = TOK_IDENT;
    } else
        type = 0;
    for (;;) {
        switch (token) {
        case TOK_IDENT:
        case TOK_ASM_INSTRUCTION:
        case TOK_ASM_REP:
        case TOK_ASM_STRING:
        case TOK_ASM_JUMP:
        case TOK_ASM_SIZE:
        case TOK_ASM_REGISTER:
        case TOK_ASM_PUNCTUATION:
        case TOK_ASM_END:
        case TOK_ASM_LOCK:
        case TOK_ASM_FAR:
        case TOK_ASM_NEAR:
        case TOK_ASM_SHORT:
        case TOK_ASM_PTR:
            _SI = (unsigned) TOKEN_TEXT;
            name = FIND_NAME();
            member = !type ? FIND_ASM_MEMBER(name) : FIND_MEMBER(name, type);
            if (!member || member->storage != SC_MEMBER || member->type->kind == TK_FUNCTION) {
                ADD_ASM_CHAR('.');
                return 1;
            }
            TOKEN_TEXT[0] = '+';
            RTL_ITOA10(member->value, &TOKEN_TEXT[1]);
            ADD_ASM_TOKEN();
            token = SCAN_ASM_TOKEN();
            if (token != TOK_DOT) {
                if (token == TOK_ASM_END || token == TOK_SEMICOLON)
                    return 0;
                return 1;
            }
            token = SCAN_ASM_TOKEN();
            type = member->type;
            break;
        default:
            ADD_ASM_CHAR('.');
            if (token == TOK_ASM_END || token == TOK_SEMICOLON)
                return 0;
            return 1;
        }
    }
}

/* a jump to the label in TOKEN_TEXT */
static void near pascal ADD_ASM_JUMP(int jump)
{
    SYMBOL label;
    NAME name;
    register int block;

    ADD_ASM_CHAR('@');
    _SI = (unsigned) TOKEN_TEXT;
    name = FIND_NAME();
    label = FIND_IN_SCOPE(name, SPACE_LABEL, FUNCTION_SCOPE);
    if (!label) {
        label = DECLARE_SYMBOL(name, FUNCTION_SCOPE, SPACE_LABEL, SC_LABEL, 0, 0, 0);
        label->value = NEW_LABEL();
    }
    label->flags |= SYMF_USED;
    block = NEW_JUMP_BLOCK(label->value, TOKEN.file, TOKEN.line, TOKEN.file, TOKEN.line);
    FIX_BLOCK_JUMP(block, jump);
    APPEND_BLOCK_CHAIN(FUNCTION_STATE.blocks, block, FUNCTION_STATE.weight);
}

/* to the end of an asm statement whose text is only looked through */
void far pascal SKIP_ASM_STATEMENT(void)
{
    for (;;) {
        int c = GET_CHAR();

        if (c == '\r' || c == '\n' || c == ';')
            return;
        if (c == '\'') {
            do {
                c = GET_CHAR();
            } while (c != '\'');
        } else if (c == '/') {
            c = GET_CHAR();
            if (c == '*')
                SKIP_COMMENT();
            else if (c == '/')
                SKIP_LINE_COMMENT();
            else
                UNGET_CHAR();
        }
    }
}

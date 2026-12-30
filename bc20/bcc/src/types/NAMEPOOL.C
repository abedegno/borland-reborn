/* target: ovr104_C140UNIT */
/* opts: -mm -O -Z -p -Y -B -TjNOSMART */
/* Role: types and symbols: the symbol-name pool: hashes and interns names, copying new name
   text into pool banks. Entry points: BCC_SYMBOL_CREATE. Map of all sources:
   docs/SOURCE-MAP.md. */
/* Overview: the identifier table. Every identifier, keyword and macro name the compiler
   sees is turned into one name record by BCC_SYMBOL_CREATE, so that two spellings of the
   same name always give the same record number and later code can compare names as
   16-bit numbers. Callers: the lexer for each identifier, the start-up code that enters
   the keywords (driver/INITTYPE.C, with their token code as value), the preprocessor
   for macro names, and code that invents names (GENERATE_TEMP_NAME in
   expr/EXPRPOOL.C, the C symbol table in types/CSYMTAB.C, the inline assembler).
   Data: NAME_HASH_TABLE (1024 chain heads), the two parallel 6-byte record pools
   NAME_POOL_SEG and HASH_CHAIN_LINK_SEG described below, and the text banks TEXT_BANKS
   with CURRENT_BANK_INDEX, which this file advances when a bank is nearly full (64K
   segments, so text never crosses a segment). Names are never removed.
   The search and the copy are partly inline assembler. */
#include <dos.h>
#include "RTL.H"
#include "DATA.H"
#include "POOL.H"
#include "IDE.H"

/* The symbol-name pool. Names are interned once: BCC_SYMBOL_CREATE hashes a name,
   searches the hash chain and, if the name is new, copies it into the current pool
   bank. */

struct PoolBank { unsigned int segment,capacity,used,free_list; };
extern struct PoolBank near TEXT_BANKS[];
extern unsigned int NAME_POOL_SEG,HASH_CHAIN_LINK_SEG;
extern unsigned int NAME_HASH_TABLE[];
extern void far pascal POOL_INIT(unsigned int far *pool,int units);
extern unsigned int far pascal POOL_ALLOC(unsigned int far *pool,unsigned int size);

/* Name records live at the same offset in two pools, which are always
   allocated in lockstep (6 bytes each, initialised alike in SYMSCANC), so
   only the NAME_POOL_SEG allocation's offset is kept.
   HASH_CHAIN_LINK_SEG: +0 hash-chain link, +2 macro definition (0 if none),
               +4 value (token or keyword code).
   NAME_POOL_SEG: +0 head of the symbols bound to this name, +2 offset of the
               text, +4 near pointer to its PoolBank entry. */

#ifdef TC101
/* Where a name's text is: the last two words of its NAME_POOL_SEG record. */
struct NameText { unsigned int offset; struct PoolBank near *bank; };

/* Copy text into the current pool bank, opening a new bank when used+length reaches 0xFF00.
   As the original has it, the index is counted up in each of the four places that set up the
   new bank, not once: capacity and used go to bank+2, extra to bank+3, and only bank+4 gets a
   segment and is used from then on. */
struct NameText far pascal COPY_NAME_TO_BANK(char far *text)
{
    struct NameText copy;
    register unsigned int length;

    length=STRING_LENGTH(text)+1;
    if(TEXT_BANKS[CURRENT_BANK_INDEX].used+length>=0xFF00) {
        TEXT_BANKS[++CURRENT_BANK_INDEX].used=TEXT_BANKS[++CURRENT_BANK_INDEX].capacity=1;
        TEXT_BANKS[++CURRENT_BANK_INDEX].free_list=0;
        POOL_INIT(&TEXT_BANKS[++CURRENT_BANK_INDEX].segment,1);
    }
    copy.bank=&TEXT_BANKS[CURRENT_BANK_INDEX];
    copy.offset=POOL_ALLOC(&TEXT_BANKS[CURRENT_BANK_INDEX].segment,length);
    STRING_COPY((char far *)MK_FP(copy.bank->segment,copy.offset),text);
    return copy;
}

/* Return the record for the name text, creating it with value if it is new. */
unsigned int far pascal BCC_SYMBOL_CREATE(char far *text,unsigned int value)
{
    int hash;
    register unsigned int node;
    register unsigned int created;

    /* hash: for two or more characters, the length and the first and last two
       characters; otherwise the first character, sign-extended and unmasked */
    hash=STRING_LENGTH(text);
    if(hash>1)
        hash=((hash<<6)+*(unsigned int far *)text
              +(*(unsigned int far *)&text[hash-2]<<3))&0x3FF;
    else
        hash=*text;
    /* bucket empty: the new record becomes the chain head */
    if(NAME_HASH_TABLE[hash]==0) {
        node=POOL_ALLOC(&NAME_POOL_SEG,6);
        POOL_ALLOC(&HASH_CHAIN_LINK_SEG,6);
        NAME_HASH_TABLE[hash]=node;
        HLINK_W(node,HLINK_NEXT)=0;
        NAME_W(node,NAME_SYMBOLS)=0;
        HLINK_W(node,HLINK_MACRO)=0;
        HLINK_W(node,HLINK_TOKEN)=value;
        *(struct NameText far *)MK_FP(NAME_POOL_SEG,node+NAME_TEXT_OFFSET)=COPY_NAME_TO_BANK(text);
        return node;
    }
    node=NAME_HASH_TABLE[hash];
    for(;;) {
        if(STRING_COMPARE((char far *)MK_FP(((struct PoolBank near *)NAME_W(node,NAME_TEXT_BANK))->segment,
                                            NAME_W(node,NAME_TEXT_OFFSET)),text)==0) return node;
        if(HLINK_W(node,HLINK_NEXT)==0) break;
        node=HLINK_W(node,HLINK_NEXT);
    }
    /* not found: node is the last record of the chain; append a new one */
    created=POOL_ALLOC(&NAME_POOL_SEG,6);
    POOL_ALLOC(&HASH_CHAIN_LINK_SEG,6);
    HLINK_W(node,HLINK_NEXT)=created;
    HLINK_W(created,HLINK_NEXT)=0;
    NAME_W(created,NAME_SYMBOLS)=0;
    HLINK_W(created,HLINK_MACRO)=0;
    HLINK_W(created,HLINK_TOKEN)=value;
    *(struct NameText far *)MK_FP(NAME_POOL_SEG,created+NAME_TEXT_OFFSET)=COPY_NAME_TO_BANK(text);
    return created;
}
#elif defined(IDE)
/* The IDE has both functions without assembly, on the library's string functions. */
struct NamePlace { unsigned int offset; struct PoolBank near *bank; };

/* COPY_NAME_TO_BANK: copies text, length bytes with its NUL, into the current pool
   bank; opens the next bank when used+length reaches 0xFF00. Returns the bank and the
   offset of the copy in its segment. */
static struct NamePlace near pascal COPY_NAME_TO_BANK(char far *text,unsigned int length)
{
    struct NamePlace place;
    struct PoolBank near *bank;

    bank=&TEXT_BANKS[CURRENT_BANK_INDEX];
    if(bank->used+length>=0xFF00) {
        CURRENT_BANK_INDEX++;
        bank++;
        bank->used=bank->capacity=1;
        bank->free_list=0;
        POOL_INIT(&bank->segment,1);
    }
    place.bank=bank;
    place.offset=POOL_ALLOC(&bank->segment,length);
    STRING_COPY(MK_FP(place.bank->segment,place.offset),text);
    return place;
}

/* BCC_SYMBOL_CREATE: return the record for the name text, creating it with token if it is new. */
unsigned int far pascal BCC_SYMBOL_CREATE(char far *text,unsigned int token)
{
    unsigned int node;
    unsigned int created;
    unsigned int length;
    unsigned int hash;

    length=STRING_LENGTH(text)+1;
    /* the hash of the assembly version below */
    if(length>2)
        hash=((length<<6)+*(unsigned int far *)text
              +(*(unsigned int far *)(text+(length-3))<<3))&0x3FF;
    else
        hash=*text;
    if(NAME_HASH_TABLE[hash]==0) {
        node=POOL_ALLOC(&NAME_POOL_SEG,6);
        POOL_ALLOC(&HASH_CHAIN_LINK_SEG,6);
        NAME_HASH_TABLE[hash]=node;
        HLINK_W(node,HLINK_NEXT)=0;
        NAME_W(node,NAME_SYMBOLS)=0;
        HLINK_W(node,HLINK_MACRO)=0;
        HLINK_W(node,HLINK_TOKEN)=token;
        *(struct NamePlace far *)MK_FP(NAME_POOL_SEG,node+NAME_TEXT_OFFSET)=COPY_NAME_TO_BANK(text,length);
        return node;
    }
    node=NAME_HASH_TABLE[hash];
    for(;;) {
        if(STRING_COMPARE(MK_FP(((struct PoolBank near *)NAME_W(node,NAME_TEXT_BANK))->segment,NAME_W(node,NAME_TEXT_OFFSET)),text)==0)
            return node;
        if(HLINK_W(node,HLINK_NEXT)==0)
            break;
        node=HLINK_W(node,HLINK_NEXT);
    }
    created=POOL_ALLOC(&NAME_POOL_SEG,6);
    POOL_ALLOC(&HASH_CHAIN_LINK_SEG,6);
    HLINK_W(node,HLINK_NEXT)=created;
    HLINK_W(created,HLINK_NEXT)=0;
    NAME_W(created,NAME_SYMBOLS)=0;
    HLINK_W(created,HLINK_MACRO)=0;
    HLINK_W(created,HLINK_TOKEN)=token;
    *(struct NamePlace far *)MK_FP(NAME_POOL_SEG,created+NAME_TEXT_OFFSET)=COPY_NAME_TO_BANK(text,length);
    return created;
}
#else
/* COPY_NAME_TO_BANK: copy length bytes of text into the current pool bank, opening the
   next bank when used+length reaches 0xFF00. Returns DX = near pointer to the PoolBank
   entry and AX = offset of the copy within bank->segment.
   The asm block takes POOL_ALLOC's AX directly as the copy destination (mov di,ax) and
   leaves it untouched.
   Documented exception (falls off the end): the inline asm leaves the result in DX:AX,
   and there is no return statement. */
static unsigned long near pascal COPY_NAME_TO_BANK(char far *text,unsigned int length)
{
    struct PoolBank near *bank;

    bank=&TEXT_BANKS[CURRENT_BANK_INDEX];
    if(bank->used+length>=0xFF00) {
        CURRENT_BANK_INDEX++;
        bank++;
        bank->used=bank->capacity=1;
        bank->free_list=0;
        POOL_INIT(&bank->segment,1);
    }
    POOL_ALLOC(&bank->segment,length);
    asm mov di,ax;
    asm mov bx,word ptr bank;
    asm mov dx,bx;
    asm mov es,word ptr [bx];
    asm mov cx,word ptr length;
    asm push ds;
    asm lds si,dword ptr text;
    asm shr cx,1;
    asm rep movsw;
    asm adc cx,cx;
    asm rep movsb;
    asm pop ds;
}

/* BCC_SYMBOL_CREATE: return the record for the name text, creating it with token if it
   is new.
   Documented exception (falls off the end): the chain search is inline asm that returns
   a found record with mov ax,bx and a jump to the end. */
unsigned int far pascal BCC_SYMBOL_CREATE(char far *text,unsigned int token)
{
    unsigned int node;
    unsigned int created;
    unsigned int length;
    unsigned int hash;

    asm cld;
    asm les di,dword ptr text;
    asm mov cx,0FFFFh;
    asm xor al,al;
    asm repne scasb;
    asm not cx;
    asm mov word ptr length,cx;    /* strlen + 1: includes the NUL */
    /* hash: for two or more characters, the length, the first two bytes and the last
       two characters; otherwise the first character, sign-extended and unmasked (a byte
       >= 0x80 reads before NAME_HASH_TABLE) */
    if(length>2)
        hash=((length<<6)+*(unsigned int far *)text
              +(*(unsigned int far *)(text+(length-3))<<3))&0x3FF;
    else
        hash=*text;
    /* bucket empty: the new record becomes the chain head */
    if(NAME_HASH_TABLE[hash]==0) {
        node=POOL_ALLOC(&NAME_POOL_SEG,6);
        POOL_ALLOC(&HASH_CHAIN_LINK_SEG,6);
        NAME_HASH_TABLE[hash]=node;
        HLINK_W(node,HLINK_NEXT)=0;
        NAME_W(node,NAME_SYMBOLS)=0;
        HLINK_W(node,HLINK_MACRO)=0;
        HLINK_W(node,HLINK_TOKEN)=token;
        *(unsigned long far *)MK_FP(NAME_POOL_SEG,node+NAME_TEXT_OFFSET)=COPY_NAME_TO_BANK(text,length);
        return node;
    }
    /* chain search: BX = current record and AX = length carry across the
       loop; DX = the previous record; the compare includes the NUL */
    asm mov bx,word ptr hash;
    asm shl bx,1;
    asm mov bx,word ptr DGROUP:NAME_HASH_TABLE[bx];
    asm mov ax,word ptr length;
compare:
    asm mov es,word ptr DGROUP:NAME_POOL_SEG;
    asm mov si,word ptr es:[bx+4];
    asm mov di,word ptr es:[bx+2];
    asm mov es,word ptr [si];
    asm push ds;
    asm lds si,dword ptr text;
    asm mov cx,ax;
    asm repe cmpsb;
    asm pop ds;
    asm jne next;
    asm mov ax,bx;
    asm jmp done;
next:
    asm mov es,word ptr DGROUP:HASH_CHAIN_LINK_SEG;
    asm mov dx,bx;
    asm mov bx,word ptr es:[bx];
    asm or bx,bx;
    asm jne compare;
    /* not found: DX (stored in node) is the last record of the chain; append a new one */
    asm mov word ptr node,dx;
    created=POOL_ALLOC(&NAME_POOL_SEG,6);
    POOL_ALLOC(&HASH_CHAIN_LINK_SEG,6);
    HLINK_W(node,HLINK_NEXT)=created;
    HLINK_W(created,HLINK_NEXT)=0;
    NAME_W(created,NAME_SYMBOLS)=0;
    HLINK_W(created,HLINK_MACRO)=0;
    HLINK_W(created,HLINK_TOKEN)=token;
    *(unsigned long far *)MK_FP(NAME_POOL_SEG,created+NAME_TEXT_OFFSET)=COPY_NAME_TO_BANK(text,length);
    return created;
done:
    ;
}
#endif

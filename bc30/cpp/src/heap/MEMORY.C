/* segment: 1 at 06EF */
/* in BCC: 2 at 0551 */
/* in the IDE: 148 at 0000 */
/* opts: -B */
/* MEMORY.C: the memory of the program.  Every kind of it comes from GET_BLOCK, which takes it from YOM, Borland's heap library
   (DPMIMEM.DLL).  MALLOC cuts small pieces that are never given back; HEAP_ALLOC and HEAP_FREE (the work is done in HEAPLIST.ASM)
   are for anything; "keep" memory lasts as long as the file that is compiled, "scratch" memory as long as a function; a Pool has
   records of its own. */
#include "TREES.H"
#include "CPP.H"
#include "DIAG.H"
#include "MEMORY.H"
#include "OPTIONS.H"

#define FP_OFF(pointer)         ((unsigned) (pointer))
#define KB                      1024
#define NO_LIMIT                0xFFFFFFFFL

/* the free blocks of GET_BLOCK before it used the library, by address */
struct FreeBlock { struct FreeBlock far *next; unsigned long size; };

struct ScratchChunk { struct ScratchChunk far *next; unsigned size; };

struct TrackedBlock { struct TrackedBlock far *next; };
#ifdef IDE
struct ExpressionBlock { struct ExpressionBlock far *next; };      /* the memory for the expression comes behind it */
#endif

extern byte EXTENDER_MODE;
#define MODE_OS286      8
extern unsigned PROGRAM_SEGMENT;        /* the program's PSP */
extern unsigned EXT_SEGMENT, EXT_FIRST_PARAGRAPH;       /* the memory of MODE_OS286 */
extern byte CHAR_TYPES[];
#define CT_DIGIT        2

extern char far *HEAP_START;
extern char far *HEAP_LIMIT;
extern char far *HEAP_NEXT;
/* the compiler puts the last one first */
char far *KEEP_NEXT;
unsigned KEEP_END;
int SCRATCH_COUNT;

struct TrackedBlock far *TRACKED_BLOCKS;

struct FreeBlock far *FREE_LIST_HEAD;
struct FreeBlock FREE_LIST;
char far *MALLOC_NEXT;
unsigned MALLOC_END;

struct KeepChunk far *KEEP_FIRST, far *KEEP_LAST;
int KEEP_COUNT;

struct ScratchChunk far *SCRATCH_LAST, far *SCRATCH_FIRST;
struct ScratchChunk far *SCRATCH_FREE;  /* chunks to use again */
char far *SCRATCH_NEXT;
unsigned SCRATCH_END;
#ifdef IDE
struct ExpressionBlock far *EXPRESSION_BLOCKS;
#endif

/* the library */
extern char far *far EXT_HEAP;
int far pascal YOM_STARTUP(unsigned long ext_size, unsigned long real_size, unsigned long keep_free, int, int,
                           void (far pascal *out_of_memory)(void), long);
#define YOM_NO_LIBRARY  0x5000
void far pascal YOM_SHUTDOWN(void);
void far pascal YOM_SHRINK(void);
void far pascal YOM_GROW(void);
byte far pascal GETCURJOB(void);
void far pascal SETCURJOB(byte job);
void far *far pascal NEWHANDLE(unsigned size);
void far pascal DISPOSEHANDLE(void far *handle);
void far pascal LOCKBLOCK(void far *handle);
unsigned long far pascal HEAPAVAIL(void);

/* HEAPLIST.ASM */
void far pascal HEAP_LIST_INIT(void);
void far pascal HEAP_LIST_FREE(void);
void far pascal HEAP_LIST_ALLOC(void);          /* AX bytes, the block is at ES:DI */
void far pascal HEAP_LIST_DISPOSE(void);        /* the block at ES:DI */
#define SAVE_SI     _SI                 /* they change SI; that it is mentioned makes the compiler save it */

char far *far pascal RTL_STRNCPY(char far *to, char far *from, int count);
long far pascal RTL_ATOL(char far *text);

unsigned long MIN_FREE_MEMORY = 0x7FFFFFFF;
byte HEAP_STARTED = 0;
byte ON_COMMAND_LINE = 1;

static void far *near pascal TRACK_BLOCK(void far *block);

#ifdef IDE
extern unsigned SESSION_JOB;            /* YOM's numbers for the memory of the whole Make or Build and for that of one file */
extern unsigned FILE_JOB;
extern int COMPILE_JMPBUF[];            /* where the IDE goes on after a compile that had to stop */
void far pascal LONG_JUMP(int far *buffer, int value);
#endif

/* fills the memory from a far pointer to an offset with 0 */
#define CLEAR(from, to) \
    asm xor ax, ax; \
    asm les di, from; \
    asm mov cx, to; \
    asm sub cx, di; \
    asm shr cx, 1; \
    asm rep stosw; \
    asm adc cx, cx; \
    asm rep stosb

/* gives the memory behind a paragraph back; 0 or the last paragraph that is possible */
static unsigned near pascal SET_MEMORY_END(unsigned paragraph)
{
    if (EXTENDER_MODE != MODE_OS286) {
        asm {
            mov     es, PROGRAM_SEGMENT
        }
        _BX = paragraph - PROGRAM_SEGMENT;
        asm {
            mov     ah, 4Ah
            int     21h
            jnc     resized
            mov     ax, bx
            add     ax, PROGRAM_SEGMENT
        }
        return _AX;
    resized:
        return 0;
    }
    asm {
        mov     ax, paragraph
        mov     dx, EXT_FIRST_PARAGRAPH
        sub     ax, dx
        xor     dx, dx
        mov     cx, 10h
        mul     cx
        mov     cx, dx
        mov     dx, ax
        mov     bx, EXT_SEGMENT
        mov     ax, 0E905h
        int     21h
        jnc     ext_resized
        shr     cx, 1
        rcr     dx, 1
        shr     cx, 1
        rcr     dx, 1
        shr     cx, 1
        rcr     dx, 1
        shr     cx, 1
        rcr     dx, 1
        mov     ax, dx
    }
    return _AX;
ext_resized:
    return 0;
}

#if defined(BCC) && !defined(IDE)
/* while another program runs: gives the memory that is not used to it, and takes it back */
void far pascal LEND_MEMORY(void)
{
    if (HEAP_STARTED)
        YOM_SHRINK();
}

void far pascal TAKE_MEMORY_BACK(void)
{
    if (HEAP_STARTED)
        YOM_GROW();
}
#endif

void far pascal _loadds OUT_OF_MEMORY(void)
{
    if (SESSION_PHASE == PHASE_NONE) {
        MAX_ERRORS = 0;
        REPORT_ERROR(MSG_OUT_OF_MEMORY);
#ifdef IDE
        LONG_JUMP(COMPILE_JMPBUF, 2);
#else
        EXIT(1);
#endif
        return;
    }
    REPORT_FATAL(MSG_OUT_OF_MEMORY);
}

#ifdef IDE
/* the IDE has started the library already */
static void near pascal START_HEAP(void)
{
    return;

    /* the old heap; nothing comes here any more */
    if (FP_OFF(HEAP_NEXT) != 0)
        HEAP_NEXT = (char far *) (void _seg *) (FP_SEG(HEAP_NEXT) + 1);
    FREE_LIST_HEAD = &FREE_LIST;
    FREE_LIST.next = 0;
}
#else
/* -Qx is needed before any memory is there, so it is looked for here; -Qx alone is all the extended memory, -Qx=n is n KB */
void far pascal READ_MEMORY_OPTION(int argc, char far *far *argv)
{
    int i;
    char number[6];
    char far *digit;
    byte c;

    OPTION_EXT_MEMORY = 4096L * KB;
    for (i = 1; i < argc; i++)
        if ((argv[i][0] == '-' || argv[i][0] == '/') && argv[i][1] == 'Q' && argv[i][2] == 'x') {
            c = argv[i][3];
            if (c == 0) {
                OPTION_EXT_MEMORY = NO_LIMIT;
                return;
            }
            if (c == '=' && (CHAR_TYPES[(byte) argv[i][4]] & CT_DIGIT)) {
                RTL_STRNCPY(number, argv[i] + 4, 5);
                number[5] = 0;
                for (digit = number; *digit; digit++)
                    if (!(CHAR_TYPES[(byte) *digit] & CT_DIGIT))
                        goto wrong;
                OPTION_EXT_MEMORY = RTL_ATOL(number) << 10;
                return;
            }
        wrong:
            REPORT_ERROR(MSG_BAD_OPTION, "command line", argv[i]);
            EXIT(1);
        }
}

static void near pascal START_HEAP(int argc, char far *far *argv)
{
    int error;

    READ_MEMORY_OPTION(argc, argv);
    error = YOM_STARTUP(OPTION_EXT_MEMORY, NO_LIMIT, EXTENDER_MODE ? 512L * KB : 128L * KB, 1, 0xFE, OUT_OF_MEMORY, 0);
    switch (error) {
    case 0:
        break;
    case YOM_NO_LIBRARY:
        REPORT_ERROR(MSG_CANNOT_OPEN, "dpmimem.dll");
        EXIT(1);                        /* does not return */
    default:
        REPORT_ERROR(MSG_OUT_OF_MEMORY);
        EXIT(1);
    }
    HEAP_START = EXT_HEAP;
    HEAP_NEXT = EXT_HEAP;
    HEAP_LIMIT = 0;
    HEAP_STARTED = 1;
    if (FP_OFF(HEAP_NEXT) != 0)
        HEAP_NEXT = (char far *) (void _seg *) (FP_SEG(HEAP_NEXT) + 1);
    FREE_LIST_HEAD = &FREE_LIST;
    FREE_LIST.next = 0;
}
#endif

/* looks for a free block and cuts the size from its end: the last thing the old heap did before it asked DOS for more.  DX:AX is
   the memory behind the header, or AX is 0. */
static void near pascal TAKE_FREE_BLOCK(unsigned size)
{
    asm {
        mov     cx, size
        lds     si, FREE_LIST_HEAD
        mov     ax, ds
    }
next:
    asm {
        cmp     cx, [si + 4]
        jbe     found
        cmp     word ptr [si + 6], 0
        jne     found
        mov     es, ax
        mov     di, si
        lds     si, [si]
        mov     ax, ds
        or      ax, ax
        jnz     next
        mov     ax, ss
        mov     ds, ax
    }
    return;
found:
    asm {
        cmp     cx, [si + 4]
        jne     cut
        cmp     word ptr [si + 6], 0
        jne     cut
        mov     ax, [si]                /* the whole block */
        mov     es:[di], ax
        mov     ax, [si + 2]
        mov     es:[di + 2], ax
        mov     ax, si
        mov     dx, ds
        jmp     done
    }
far_end:
    asm {
        mov     cl, 12
        shr     ax, cl
        mov     cx, ds
        add     cx, ax
        mov     ds, cx
        jmp     normalize
    }
cut:
    asm {
        sub     [si + 4], cx
        sbb     word ptr [si + 6], 0
        mov     ax, [si + 6]
        add     si, [si + 4]
        adc     ax, 0
        jnz     far_end
    }
normalize:
    asm {
        mov     ax, si
        and     ax, 15
        mov     cl, 4
        shr     si, cl
        mov     dx, ds
        add     dx, si
        mov     ds, dx
        mov     si, ax
        mov     cx, size
        mov     [si + 4], cx
        mov     word ptr [si + 6], 0
    }
done:
    asm {
        mov     cx, ss
        mov     ds, cx
        add     ax, 8
    }
}

/* a block from the library, which stays where it is.  Its first four bytes are its handle. */
static void far *near pascal GET_BLOCK(unsigned size, int kind)
{
    unsigned far *handle;
    void far *block;
    byte job;

    size += 15;
    size &= 0xFFF8;
    job = GETCURJOB();
#ifdef IDE
    SETCURJOB(kind ? SESSION_JOB : FILE_JOB);
#else
    SETCURJOB(0);
#endif
    handle = NEWHANDLE(size);
    if (EXTENDER_MODE != MODE_OS286)
        LOCKBLOCK(handle);
    SETCURJOB(job);
    block = (void _seg *) *handle;
    *(void far *far *) block = handle;
    return (char far *) block + 4;

    /* the old heap; nothing comes here any more */
    asm {
        mov     ax, word ptr FREE_LIST
        or      ax, word ptr FREE_LIST + 2
        jz      extend
    }
    TAKE_FREE_BLOCK(size);
    asm jnz     done
extend:
    asm {
        mov     ax, size
        mov     dx, word ptr HEAP_NEXT + 2
        add     ax, word ptr HEAP_NEXT
        jc      next_64k
    }
add:
    asm {
        mov     cx, ax
        shr     cx, 1
        shr     cx, 1
        shr     cx, 1
        shr     cx, 1
        add     dx, cx
        and     ax, 15
        cmp     dx, word ptr HEAP_LIMIT + 2
        jae     full
        xchg    ax, word ptr HEAP_NEXT
        xchg    dx, word ptr HEAP_NEXT + 2
        mov     es, dx
        mov     di, ax
        mov     bx, size
        mov     es:[di + 4], bx
        mov     word ptr es:[di + 6], 0
        add     ax, 8
    }
    return (void _seg *) _DX + (void near *) _AX;
next_64k:
    asm {
        add     dx, 1000h
        jmp     add
    }
full:
    REPORT_FATAL(MSG_OUT_OF_MEMORY);
    return;                             /* match: the address is in DX:AX already */
done:
    return;
}

static void near pascal FREE_BLOCK(void far *memory)
{
    struct FreeBlock far *block;
    unsigned long size;
    struct FreeBlock far *end;
    unsigned low;
    struct FreeBlock far *previous;
    struct FreeBlock far *next;
    unsigned long next_size;

    (char far *) memory -= 4;
    DISPOSEHANDLE(*(void far *far *) memory);
    return;

    /* the old heap; nothing comes here any more */
    asm {
        les     bx, block
        mov     ax, es:[bx + 4]
        mov     word ptr size, ax
        mov     word ptr size + 2, 0
        mov     low, ax
        mov     dx, es
        add     ax, bx
        jnc     same_64k
        add     dx, 1000h
    }
same_64k:
    asm {
        mov     bx, ax
        and     bx, 15
        mov     word ptr end, bx
        mov     cl, 4
        shr     ax, cl
        add     ax, dx
        mov     word ptr end + 2, ax
    }
    previous = FREE_LIST_HEAD;
    for (;;) {
        next = previous->next;
        if (FP_SEG(next) == 0)
            goto link;
        if (FP_SEG(next) > FP_SEG(block))
            break;
        previous = next;
    }
    if (next == end) {                  /* join it with the one behind it */
        next_size = next->size;
        asm {
            mov     ax, word ptr next_size
            mov     dx, word ptr next_size + 2
            mov     bx, word ptr end + 2
            add     ax, word ptr end
            adc     dx, 0
            jz      near_end
            mov     cl, 12
            shl     dx, cl
            add     bx, dx
        }
    near_end:
        asm {
            mov     dx, ax
            and     dx, 15
            mov     cl, 4
            shr     ax, cl
            add     ax, bx
            mov     word ptr end, dx
            mov     word ptr end + 2, ax
        }
        size = block->size += next_size;
        next = next->next;
    }
link:
    block->next = next;
    asm {
        les     bx, previous
        mov     dx, es:[bx + 6]
        add     bx, es:[bx + 4]
        adc     dx, 0
        mov     ax, bx
        and     bx, 15
        mov     cl, 4
        shr     ax, cl
        mov     cx, es
        add     ax, cx
        and     dx, dx
        jz      previous_end
        mov     cl, 12
        mov     dx, es:[bx + 6]         /* bug: BX is not the block any more */
        shl     dx, cl
        add     ax, dx
    }
previous_end:
    asm {
        cmp     ax, word ptr block + 2
        jne     apart
        cmp     bx, word ptr block
        jne     apart
    }
    previous->size += size;             /* join it with the one before it */
    previous->next = block->next;
    if (end != (struct FreeBlock far *) HEAP_NEXT)
        return;
    goto give_back;
apart:
    if (end == (struct FreeBlock far *) HEAP_NEXT) {
        HEAP_NEXT = (char far *) block;
        block = 0;
    }
    previous->next = block;
    return;
give_back:                              /* the last block: take it out of the list */
    asm {
        mov     bx, word ptr previous
        mov     dx, word ptr previous + 2
        push    ds
        lds     si, FREE_LIST_HEAD
    }
search:
    asm {
        mov     ax, ds
        mov     es, ax
        mov     di, si
        lds     si, [si]
        mov     ax, ds
        cmp     ax, dx
        jne     search
        cmp     si, bx
        jne     search
        pop     ds
        xor     ax, ax
        mov     es:[di], ax
        mov     es:[di + 2], ax
        mov     word ptr HEAP_NEXT, bx
        mov     word ptr HEAP_NEXT + 2, dx
    }
}

unsigned long far pascal FREE_MEMORY(void)
{
    return HEAPAVAIL();
}

void far *far pascal MALLOC(unsigned size)
{
    unsigned end, chunk;

    for (;;) {
        end = FP_OFF(MALLOC_NEXT) + size;
        if (end <= MALLOC_END)
            break;
        chunk = 1 * KB;
        if (chunk < size)
            chunk = size;
        MALLOC_NEXT = GET_BLOCK(chunk, 1);
        MALLOC_END = FP_OFF(MALLOC_NEXT) + chunk;
    }
    FP_OFF(MALLOC_NEXT) = end;
    return MALLOC_NEXT - size;
}

static void near pascal INIT_MALLOC(void)
{
    MALLOC_NEXT = (char near *) (MALLOC_END + 1);
    MALLOC(0);
}

void far *far pascal HEAP_ALLOC(unsigned size)
{
    _AX = size;
    HEAP_LIST_ALLOC();
    SAVE_SI;
    return (void _es *) _DI;
}

void far pascal HEAP_FREE(void far *block)
{
    asm les di, block
    HEAP_LIST_DISPOSE();
    SAVE_SI;
}

/* for HEAPLIST.ASM: AX bytes */
void far *far pascal GET_HEAP_CHUNK(void)
{
    unsigned size = _AX;

    return GET_BLOCK(size, 0);
}

/* for HEAPLIST.ASM: the block at ES:DI */
void far pascal FREE_HEAP_CHUNK(void)
{
    FREE_BLOCK((void _es *) _DI);
}

static void near pascal INIT_HEAP_LIST(void)
{
    HEAP_LIST_INIT();
}

static void near pascal FREE_HEAP_LIST(void)
{
    HEAP_LIST_FREE();
}

/* "keep" memory */

static void near pascal INIT_KEEP(void)
{
    KEEP_NEXT = 0;
    KEEP_END = 0;
    KEEP_FIRST = KEEP_LAST = 0;
    KEEP_COUNT = 0;
}

#define KEEP_CHUNK_OFFSET 0x20

static void near pascal ADD_KEEP_CHUNK(unsigned size)
{
    struct KeepChunk far *chunk;
#ifdef BCC
    unsigned start;
    unsigned total = size + sizeof(struct KeepChunk) + KEEP_CHUNK_OFFSET + 15;

    total &= ~15;
    chunk = GET_BLOCK(total + sizeof(struct TrackedBlock), 0);
    chunk = TRACK_BLOCK(chunk);
    start = FP_OFF(chunk);
    FP_OFF(chunk) = KEEP_CHUNK_OFFSET;
    chunk->start = start;
#else
    unsigned total = size + sizeof(struct KeepChunk);

    chunk = GET_BLOCK(total + sizeof(struct TrackedBlock), 0);
    chunk = TRACK_BLOCK(chunk);
#endif
    chunk->size = size;
    chunk->total = total;
    chunk->number = ++KEEP_COUNT;
    if (KEEP_LAST) {
        KEEP_LAST->left_free = FP_OFF(KEEP_NEXT);
        KEEP_LAST->left_end = KEEP_END;
        KEEP_LAST->next = chunk;
        chunk->previous = KEEP_LAST;
#ifdef BCC
        if (FP_OFF(KEEP_NEXT) < KEEP_END)
            *KEEP_NEXT = KEEP_END_OF_CHUNK;
#endif
    } else {
        chunk->previous = 0;
        KEEP_FIRST = chunk;
    }
    chunk->next = 0;
    KEEP_LAST = chunk;
    KEEP_NEXT = (char far *) (chunk + 1);
#ifdef BCC
    KEEP_END = start + total;
#else
    KEEP_END = FP_OFF(chunk) + total;
#endif
    CLEAR(KEEP_NEXT, KEEP_END);
}

/* CX bytes, which are 0; in the compiler the first of them gets what is in AL, and the address is that of the second */
void far *far pascal KEEP_ALLOC_CX(void)
{
again:
    asm {
        les     di, KEEP_NEXT
        add     cx, di
        jc      full
        cmp     cx, KEEP_END
        ja      full
        mov     word ptr KEEP_NEXT, cx
        cld
    }
#ifdef BCC
    asm stosb
#endif
    return (void _es *) _DI;
full:
    asm sub cx, di
#ifdef BCC
    asm push ax
#endif
    asm push cx
    ADD_KEEP_CHUNK(1 * KB);
    asm pop cx
#ifdef BCC
    asm pop ax
#endif
    goto again;
}

/* a chunk with at least SIZE bytes, for one that cuts it up himself */
struct KeepChunk far *far pascal NEW_KEEP_CHUNK(unsigned size)
{
    if (size < 1 * KB)
        size = 1 * KB;
    ADD_KEEP_CHUNK(size);
    return KEEP_LAST;
}

/* as many records of SIZE bytes as the chunk has room for, behind a header; but a new chunk when there are not 16 */
#ifdef BCC
void far *far pascal KEEP_ALLOC_SOME(unsigned header, unsigned size, byte what, unsigned far *count)
#else
void far *far pascal KEEP_ALLOC_SOME(unsigned header, unsigned size, unsigned far *count)
#endif
{
    unsigned room;
    unsigned n = 128;

    room = KEEP_END - FP_OFF(KEEP_NEXT);
    if (header + size * 16 > room)
        room = 1 * KB;
    *count = n = (room - header) / size;
    return KEEP_ALLOC(header + n * size, what);
}

/* puts the number of the chunk in the place of its segment */
void far pascal KEEP_ADDRESS_TO_NUMBER(struct KeepChunk far *far *address)
{
    struct KeepChunk far *chunk = *address;

#ifdef BCC
    if (chunk) {
        FP_OFF(chunk) = KEEP_CHUNK_OFFSET;
        ((unsigned far *) address)[1] = chunk->number;
    }
#else
    if (chunk)
        ((unsigned far *) address)[1] = chunk->number;
#endif
}

/* "scratch" memory */

static void near pascal ADD_SCRATCH_CHUNK(void)
{
    struct ScratchChunk far *chunk;
    unsigned size;

    if (SCRATCH_FREE) {
        chunk = SCRATCH_FREE;
        SCRATCH_FREE = chunk->next;
        size = chunk->size;
    } else {
        size = !SCRATCH_LAST ? 1 * KB : 1 * KB;         /* the first could be larger */
        chunk = GET_BLOCK(size, 0);
        chunk->size = size;
    }
    SCRATCH_NEXT = (char far *) (chunk + 1);
    SCRATCH_END = FP_OFF(chunk) + size;
    CLEAR(SCRATCH_NEXT, SCRATCH_END);
    if (!SCRATCH_LAST)
        SCRATCH_FIRST = chunk;
    chunk->next = SCRATCH_LAST;
    SCRATCH_LAST = chunk;
    SCRATCH_COUNT++;
}

/* AX bytes, which are 0 */
void far *far pascal SCRATCH_ALLOC_AX(void)
{
    asm xchg cx, ax
again:
    asm {
        les     ax, SCRATCH_NEXT
        add     cx, ax
        jc      full
        cmp     cx, SCRATCH_END
        ja      full
        mov     word ptr SCRATCH_NEXT, cx
        mov     dx, es
    }
    return (void _seg *) _DX + (void near *) _AX;
full:
    asm sub cx, ax
    asm push cx
    ADD_SCRATCH_CHUNK();
    asm pop cx
    goto again;
}

/* all the chunks can be used again */
void far pascal RESET_SCRATCH(void)
{
    unsigned long available = FREE_MEMORY();

    if (available < MIN_FREE_MEMORY)
        MIN_FREE_MEMORY = available;
    SCRATCH_END = 0;
    SCRATCH_NEXT = 0;
    SCRATCH_FIRST->next = SCRATCH_FREE;
    SCRATCH_FREE = SCRATCH_LAST;
    SCRATCH_LAST = SCRATCH_FIRST = 0;
    SCRATCH_COUNT = 0;
}

static void near pascal INIT_SCRATCH(void)
{
    SCRATCH_NEXT = 0;
    SCRATCH_END = 0;
    SCRATCH_COUNT = 0;
    SCRATCH_LAST = SCRATCH_FIRST = 0;
}

static void near pascal FREE_SCRATCH(void)
{
    struct ScratchChunk far *chunk;

    while (SCRATCH_COUNT) {
        chunk = SCRATCH_LAST;
        SCRATCH_LAST = SCRATCH_LAST->next;
        FREE_BLOCK(chunk);
        SCRATCH_COUNT--;
    }
    SCRATCH_FIRST = 0;
    SCRATCH_END = 0;
    SCRATCH_NEXT = 0;
    while (SCRATCH_FREE) {
        chunk = SCRATCH_FREE;
        SCRATCH_FREE = SCRATCH_FREE->next;
        FREE_BLOCK(chunk);
    }
}

/* pools */

/* fills what the pool has left with 0 */
#define CLEAR_POOL(pool) \
    asm les di, pool; \
    asm mov cx, es:[di].end; \
    asm les di, es:[di].free; \
    asm sub cx, di; \
    asm xor ax, ax; \
    asm shr cx, 1; \
    asm rep stosw; \
    asm adc cx, cx; \
    asm rep stosb

void far pascal POOL_INIT(struct Pool far *pool, unsigned block_size, byte keep)
{
    pool->first = pool->last = 0;
    pool->block_size = block_size;
    pool->keep = keep;
    pool->end = FP_OFF(pool->free);     /* no room, so the first POOL_ALLOC gets a block */
}

void far pascal POOL_FREE(struct Pool far *pool)
{
    struct PoolBlock far *block;
    union {
        unsigned long available;
        struct PoolBlock far *next;
    } u;

    u.available = FREE_MEMORY();
    if (u.available < MIN_FREE_MEMORY)
        MIN_FREE_MEMORY = u.available;
    for (block = pool->first; block; block = u.next) {
        u.next = block->next;
        FREE_BLOCK(block);
    }
    pool->first = 0;
}

/* gives all blocks but the last back and begins that one again */
void far pascal POOL_RESET(struct Pool far *pool)
{
    struct PoolBlock far *block;
    union {
        unsigned long available;
        struct PoolBlock far *next;
    } u;

    u.available = FREE_MEMORY();
    if (u.available < MIN_FREE_MEMORY)
        MIN_FREE_MEMORY = u.available;
    block = pool->first;
    if (block) {
        for (;;) {
            u.next = block->next;
            if (u.next == 0)
                break;
            block->next = u.next->next;
            FREE_BLOCK(u.next);
        }
        pool->free = block->data;
        pool->end = FP_OFF(block) + pool->block_size;
        pool->first = pool->last = block;
        CLEAR_POOL(pool);
    }
}

static void near pascal ADD_POOL_BLOCK(struct Pool far *pool)
{
    struct PoolBlock far *block;

    if (pool->keep) {
        block = GET_BLOCK(pool->block_size + sizeof(struct TrackedBlock), 0);
        block = TRACK_BLOCK(block);
    } else
        block = GET_BLOCK(pool->block_size, 0);
    block->next = 0;
    block->size = pool->block_size;
    if (pool->first)
        pool->last->next = block;
    else
        pool->first = block;
    pool->last = block;
    pool->free = block->data;
    pool->end = FP_OFF(block) + pool->block_size;
    CLEAR_POOL(pool);
}

void far *far pascal POOL_ALLOC(struct Pool far *pool, unsigned size)
{
again:
    asm {
        les     di, pool
        mov     ax, word ptr es:[di].free
        mov     cx, size
        add     cx, ax
        cmp     cx, es:[di].end
        ja      full
        mov     dx, word ptr es:[di].free + 2
        mov     word ptr es:[di].free, cx
    }
    return (void _seg *) _DX + (void near *) _AX;
full:
    ADD_POOL_BLOCK(pool);
    goto again;
}

/* blocks that FREE_ALL_MEMORY finds */

static void far *near pascal TRACK_BLOCK(void far *block)
{
    ((struct TrackedBlock far *) block)->next = TRACKED_BLOCKS;
    TRACKED_BLOCKS = block;
    return (struct TrackedBlock far *) block + 1;
}

void far pascal FORGET_TRACKED_BLOCKS(void)
{
    TRACKED_BLOCKS = 0;
}

/* the memory of one file */
void far pascal FREE_ALL_MEMORY(void)
{
    struct TrackedBlock far *block;

    FREE_HEAP_LIST();
    FREE_SCRATCH();
    INIT_KEEP();
    while (TRACKED_BLOCKS) {
        block = TRACKED_BLOCKS;
        TRACKED_BLOCKS = TRACKED_BLOCKS->next;
        FREE_BLOCK(block);
    }
}

#ifdef IDE
void far pascal INIT_MEMORY_MANAGER(void)
#else
void far pascal INIT_MEMORY_MANAGER(int argc, char far *far *argv)
#endif
{
    TRACKED_BLOCKS = 0;
#ifdef IDE
    START_HEAP();
#else
    START_HEAP(argc, argv);
#endif
    INIT_MALLOC();
    INIT_KEEP();
    INIT_SCRATCH();
    INIT_HEAP_LIST();
}

#ifndef IDE
void far pascal SHUTDOWN_MEMORY(void)
{
    HEAP_STARTED = 0;
    YOM_SHUTDOWN();
}
#endif

#ifdef BCC
/* the "keep" memory as a precompiled header has it: the chunks one after the other. In the file the addresses in their records have
   the number of a chunk in the place of its segment. */

struct KeepChunk far *far pascal FIRST_KEEP_CHUNK(void)
{
    return KEEP_FIRST;
}

/* what a chunk has: where its records begin, the offset where they end, and how much was asked for */
void far pascal GET_KEEP_CHUNK_PARTS(struct KeepChunk far *chunk, char far *far *records, unsigned far *end, unsigned far *size)
{
    *records = (char far *) (chunk + 1);
    *end = chunk->start + chunk->total;
    if (chunk == KEEP_LAST)
        *end = FP_OFF(KEEP_NEXT);
    *size = chunk->size;
}

/* the same for a chunk that is to be filled: its end is that of its memory */
void far pascal GET_KEEP_CHUNK_ROOM(struct KeepChunk far *chunk, char far *far *records, unsigned far *end, unsigned far *size)
{
    *records = (char far *) (chunk + 1);
    *end = chunk->start + chunk->total;
    *size = chunk->size;
}

struct KeepChunk far *far pascal NEXT_KEEP_CHUNK(struct KeepChunk far *chunk)
{
    return chunk->next;
}

/* turns the addresses in all records into numbers. Nothing calls it. Its end of a chunk leaves out the size of the KeepChunk, unlike
   in the function after it (only read in the code). */
void far pascal KEEP_ADDRESSES_TO_NUMBERS(void)
{
    struct KeepChunk far *chunk = KEEP_FIRST;
    char far *records;
    unsigned end;

    while (chunk) {
        records = (char far *) (chunk + 1);
        end = chunk->start + chunk->size;
        if (chunk == KEEP_LAST)
            end = FP_OFF(KEEP_NEXT);
        CONVERT_KEEP_RECORDS(records, end, 1);
        chunk = chunk->next;
    }
}

/* and back, when a header has been read */
void far pascal KEEP_NUMBERS_TO_ADDRESSES(void)
{
    struct KeepChunk far *chunk = KEEP_FIRST;
    char far *records;
    unsigned end;

    while (chunk) {
        records = (char far *) (chunk + 1);
        end = chunk->start + chunk->total;
        if (chunk == KEEP_LAST)
            end = FP_OFF(KEEP_NEXT);
        CONVERT_KEEP_RECORDS(records, end, 0);
        chunk = chunk->next;
    }
}
#endif

#ifdef IDE
/* memory for an expression of the debugger: one list, which is given back as a whole */
void far *far pascal EXPRESSION_ALLOC(unsigned size)
{
    struct ExpressionBlock far *block;
    void far *memory;

    block = HEAP_ALLOC(size + sizeof(struct ExpressionBlock));
    memory = block + 1;
    block->next = EXPRESSION_BLOCKS;
    EXPRESSION_BLOCKS = block;
    RTL_MEMSET(memory, 0, size);
    return memory;
}

void far pascal FREE_EXPRESSION_MEMORY(void)
{
    struct ExpressionBlock far *block;
    struct ExpressionBlock far *next;

    block = EXPRESSION_BLOCKS;
    INIT_HEAP_LIST();
    INIT_SCRATCH();
    INIT_KEEP();
    while (block) {
        next = block->next;
        HEAP_FREE(block);
        block = next;
    }
    EXPRESSION_BLOCKS = 0;
}
#endif

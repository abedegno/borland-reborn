/* in BCC: 15 at 0000 */
/* in the IDE: 162 at 0000 */
/* opts: -d */
/* PCH.C: precompiled headers, the options -H.

   LOAD_HEADER runs before the first token of a file is read. It reads the lines at the start of the file that are directives, or
   extern "C" { and }, and keeps them in a list; the first other line ends it. What comes from an unclosed #if or extern on is left
   out, and then the #defines at the end. If the header file has a state that was saved after the same directives, or after the first
   ones of them, and the options, the macros from before the list and (not with -Hu) the times of the included files are also the
   same, that state is loaded and the compiler goes on as if it had read those files. The directives that are left go back to the
   input as text.

   Otherwise REPLAY_HEADER carries the directives out one by one. An #include opens the file and the function returns; it is called
   again at the end of that file. After the last one the state is saved, unless there were errors, the headers made code or data, or an
   extern "C" is still open. Then a state that the file already has for these directives is made unusable. With -Hu nothing is saved.

   The file, BCDEF.SYM unless an option gives another name, can hold many states. It has
     - struct FileHeader at 0; the states begin at 200h;
     - each state, in a place whose size is a multiple of 2 KB: struct StateHeader; the macros it depends on (name, number of
       parameters, text); the names and times of the files that were included; the table of strings that the program has so far; the
       list of the chunks of kept memory (struct SavedChunk), then the chunks themselves with all types, symbols and macros; the table
       of names by their hash; in C++ the two token streams; the warnings and options that a #pragma in the headers changed; the
       table of source files;
     - behind the last state the tree of the directives (struct TreeNode): a path from its root is a list of directives, and
       the node where it ends says where the state is. Behind it are the places in the file that are free, twice (only the first
       list is read).
   Far pointers into the kept memory are written as the number of the chunk and the offset. */
#define PCH_C
#include "TREES.H"
#include "CODE.H"
#include "CPP.H"
#include "DIAG.H"
#include "INPUT.H"
#include "MEMORY.H"
#include "FILES.H"
#include "OPTIONS.H"
#include "OUTPUT.H"
#include "RTL.H"
#include "PCH.H"
#include "TYPEPOOL.H"

int far pascal RTL_CREAT(char far *name, int attributes);
unsigned far pascal RTL_WRITE(int handle, void far *from, unsigned size);
#ifdef IDE
/* the IDE's own functions for files; a file can also be the text of an editor window. They take the segment of an address through a
   pointer, as in 2.0, where the memory could move. */
int far pascal IDE_OPEN(unsigned far *segment, unsigned offset, int mode);
int far pascal IDE_CREAT(unsigned far *segment, unsigned offset, int attributes);
int far pascal IDE_READ(int handle, unsigned far *segment, unsigned offset, unsigned count);
int far pascal IDE_WRITE(int handle, unsigned far *segment, unsigned offset, unsigned count);
void far pascal RTL_STRUPR(char far *text);
#endif
int far pascal IS_DEFINED(char near *name);
int far pascal READ_CONDITION(void);
int far pascal ANY_SEGMENT_HAS_DATA(void);
void far pascal FOR_EACH_SOURCE_FILE(void (far pascal *function)(void far *record), char far *records, unsigned end);
void far pascal RENAME_SOURCE_FILES(void (far pascal *function)(void far *record), char far *old_name, char far *new_name);

extern char NAME_BUFFER[];
extern char far *MAIN_FILE;
extern NAME far NAME_TABLE[1024];
extern unsigned LAST_SCOPE_NUMBER;
extern unsigned HIDDEN_NAMES;
extern int FAR_SEGMENT;
extern struct Table STRING_POOL;
extern char far *KEEP_NEXT;

#define MSG_UNKNOWN_LANGUAGE    0x36
#define MSG_UNEXPECTED_BRACE    0x96
#define TEXT_HEADER_LOADED      0x14    /* for GET_TEXT */

#define FP_OFF(pointer) ((unsigned) (pointer))
#define CHC_LINE_END    (-40)
#define IS_LINE_END(c)  (CHAR_CLASSES[c] == CHC_LINE_END)
#define SKIP_CHAR() \
    if (INPUT_LIMIT <= (unsigned) INPUT_POINTER) \
        REFILL_INPUT(); \
    else \
        INPUT_POINTER++
/* match: the character goes into AX by hand, as with KEEP_ALLOC; a plain call leaves out the move when AX has it already */
#define COUNT_LINE(c)   (_AX = (c), END_LINE(_AX))
#define LINKAGE_C       1
#define LINKAGE_CPP     2
#define RESTART_WITH_ASSEMBLER 3        /* for ABANDON_FILE */
#define MAX_FILE_NAME   80
#define TEXT_END        (NUMBER_TEXT + TEXT_SIZE - 2)
#define BUFFER_SIZE     0x800
#define NAMES_SIZE      (1024 * sizeof(NAME))

/* a directive at the start of the file */
struct Directive {
    struct Directive far *next;
    struct Directive far *previous;     /* 4h */
    int line;                           /* 8h */
#ifdef IDE
    unsigned column;
#endif
    byte kind;                          /* Ah: HD_... */
    char text[1];                       /* Bh: what stands behind the word */
};
#define HD_INCLUDE      0               /* #include <> */
#define HD_INCLUDE_QUOTE 1              /* #include "" */
#define HD_DEFINE       2
#define HD_IF           3
#define HD_IFDEF        4
#define HD_IFNDEF       5
#define HD_ENDIF        6
#define HD_LINKAGE      7               /* extern "text" { */
#define HD_LINKAGE_END  8               /* } */

/* the same in the file. A state belongs to the directives from the root to this one. */
struct TreeNodeStart {
    struct TreeNode far *next;          /* another directive in the same place */
    struct TreeNode far *child;         /* 4h: the one after this one */
    long position;                      /* 8h: of the state in the file, 0 when there is none */
    long size;                          /* Ch: of its place */
    byte kind;                          /* 10h: HD_... */
    unsigned length;                    /* 11h: of the text */
};
struct TreeNode {
    struct TreeNode far *next;
    struct TreeNode far *child;
    long position;
    long size;
    byte kind;
    unsigned length;
    char text[1];                       /* 13h */
};

/* a place in the file that is free; its size is 0 when it was used again */
struct FreePlace {
    struct FreePlace far *next;
    long position;
    long size;
};

/* an option or a warning that a #pragma in a header changed */
struct SavedOption {
    struct SavedOption far *next;
    byte kind;                          /* 4h: = an option; + - . a warning that is switched on, off, or back to what it was */
    char text[1];                       /* 5h */
};

/* a file that was included */
struct IncludedFile {
    struct IncludedFile far *next;
    long time;                          /* 4h */
    char name[1];                       /* 8h */
};

/* a macro that was there before the first directive */
struct SavedMacro {
    struct SavedMacro far *next;
    unsigned size;                      /* 4h: of what follows */
    char data[1];                       /* 6h: the name, the number of parameters, the text */
};

/* the start of the file */
struct FileHeader {
    unsigned magic, version;
    long tree_position;                 /* 4h: also the end of the last state */
    unsigned long tree_size;            /* 8h */
    unsigned free_size;                 /* Ch: what the free places take behind the tree, and how many there are */
    int free_count;                     /* Eh */
};
#define FILE_MAGIC      0x2BAD
#define OLD_FILE_MAGIC  0xD03C          /* of Borland C++ 2.0 */
#define FILE_VERSION    0x11
#define FIRST_STATE     0x200L

/* the start of a state */
#define SAVED_SETTINGS  12
#define SAVED_TABLES    1
struct StateHeader {
    unsigned magic, version;
    unsigned macros_size;               /* 4h */
    unsigned file_count, files_size;    /* 6h: the included files */
    unsigned option_count, options_size;        /* Ah */
    unsigned setting_count;             /* Eh */
    void far *variables[SAVED_VARIABLES];       /* 10h: the values of VARIABLES_TO_SAVE */
    unsigned last_scope_number;         /* ECh */
    unsigned hidden_names;              /* EEh */
    int pointer_types_left;             /* F0h */
    unsigned chunk_count;               /* F2h */
    byte needs_assembler;               /* F4h: there is inline assembler in the headers */
    byte settings[SAVED_SETTINGS];      /* F5h */
    unsigned source_files_size;         /* 101h */
    unsigned table_count;               /* 103h */
    unsigned table_sizes[SAVED_TABLES]; /* 105h */
};
#define STATE_MAGIC     0xBEEF
#define STATE_VERSION   0x10
#define STATE_UNIT      0x800L          /* the size of its place is a multiple of this */

/* what is kept of the first record of SOURCE_FILES, the file that is compiled: its first 16 bytes */
struct MainFile {
    char far *name;
    char w4[12];
};

/* the compiler puts the last one first */
int HEADER_LOADED;
struct SavedChunk far *KEEP_CHUNKS;
static unsigned CHUNK_COUNT;
static struct Pool POOL;                /* the records of this file, but not the included files */
static struct FreePlace far *FREE_PLACES;
static struct SavedMacro far *MACROS;
static unsigned MACROS_SIZE;
static struct IncludedFile far *FIRST_FILE;
static struct IncludedFile far *LAST_FILE;
static unsigned FILE_COUNT;
static unsigned FILES_SIZE;
static struct SavedOption far *FIRST_OPTION_SAVED;
static struct SavedOption far *LAST_OPTION_SAVED;
static unsigned OPTION_COUNT;
static unsigned OPTIONS_SIZE;
static char PUSHED_BACK[128];           /* the start of the line that ended the list, as text */
static struct Directive far *FIRST_DIRECTIVE;
static struct Directive far *LAST_DIRECTIVE;
static struct Directive far *NEXT_TO_REPLAY;
static struct Directive far *LEFT_DIRECTIVES;   /* they do not belong to the header and go back to the input */
static struct Directive far *UNMATCHED;         /* the first directive that FIND_NODE did not find */
static int NEEDS_ASSEMBLER;
static int SAVE_PENDING;
static int NOTE_FILES;                  /* NOTE_SOURCE_FILE has something to do */
static int NOTE_OPTIONS;                /* and SAVE_OPTION, SAVE_WARNING_SWITCH */
static int HEADER_FILE;                 /* the open file, or -1 */
static int OPEN_CONDITIONS;             /* #ifs in the list without their #endif */
static struct TreeNode far *TREE;
static struct FileHeader FILE_HEADER;
static char far *WRITE_BUFFER;
static char far *WRITE_POINTER;
static unsigned WRITE_ROOM;
static char far *READ_BUFFER;
static char far *READ_POINTER;
static unsigned READ_LEFT;
static struct TreeNode far *TREE_TEXT;  /* where the tree is read from, or 0: from the file */
static int TREE_FAILED;
static long NODE_COUNT;                 /* of no use */
static int REBUILT_LINE;
static struct TreeNodeStart NODE_START;

static struct Table near *TABLES_TO_SAVE[SAVED_TABLES] = { &STRING_POOL };

/* a state is good only for the same values of these */
static byte near *SETTINGS[SAVED_SETTINGS] = {
    &MEMORY_MODEL, &DS_IS_NOT_SS, &OPTION_UNDERSCORES, &NAME_LIMIT, (byte near *) &WINDOWS_MODE, &OPTION_ALIGN,
    &CALLING_CONVENTION, &ENUMS_ARE_INT, &UNSIGNED_CHAR, &VTABLE_MODE, &LANGUAGE, &CPLUSPLUS
};

#ifdef IDE
static int far pascal OPEN_FOR_IDE(char far *name, int mode)
{
    unsigned segment = (unsigned long) name >> 16;

    return IDE_OPEN(&segment, FP_OFF(name), mode);
}

static int far pascal CREAT_FOR_IDE(char far *name, int attributes)
{
    unsigned segment = (unsigned long) name >> 16;

    return IDE_CREAT(&segment, FP_OFF(name), 0);
}

static unsigned far pascal READ_FOR_IDE(int handle, void far *to, unsigned count)
{
    unsigned segment = (unsigned long) to >> 16;

    return IDE_READ(handle, &segment, FP_OFF(to), count);
}

static unsigned far pascal WRITE_FOR_IDE(int handle, void far *from, unsigned count)
{
    unsigned segment = (unsigned long) from >> 16;

    return IDE_WRITE(handle, &segment, FP_OFF(from), count);
}

#define RTL_OPEN    OPEN_FOR_IDE
#define RTL_CREAT   CREAT_FOR_IDE
#define RTL_READ    READ_FOR_IDE
#define RTL_WRITE   WRITE_FOR_IDE
#endif

/* reading and writing. All these functions return 0 when it went well. */

static int near pascal READ_DIRECTLY(void far *to, register unsigned size)
{
    if (!size)
        return 0;
    return RTL_READ(HEADER_FILE, to, size) != size;
}

/* when it does not work the file is deleted */
static int near pascal WRITE_DIRECTLY(void far *from, register unsigned size)
{
    if (!size)
        return 0;
    if (RTL_WRITE(HEADER_FILE, from, size) == size)
        return 0;
    RTL_CLOSE(HEADER_FILE);
    HEADER_FILE = -1;
    DELETE_FILE(HEADER_FILE_NAME);
    return 1;
}

static int near pascal BEGIN_WRITING(long position)
{
    if (RTL_LSEEK(HEADER_FILE, position, 0) != position)
        return 1;
    WRITE_POINTER = WRITE_BUFFER;
    WRITE_ROOM = BUFFER_SIZE;
    return 0;
}

static int near pascal WRITE_BYTES(char far *from, unsigned size)
{
    unsigned part;

    while (size) {
        part = size;
        if (part > WRITE_ROOM)
            part = WRITE_ROOM;
        if (part == BUFFER_SIZE) {
            if (WRITE_DIRECTLY(from, BUFFER_SIZE))
                return 1;
        } else {
            RTL_MEMMOVE(WRITE_POINTER, from, part);
            WRITE_POINTER += part;
            WRITE_ROOM -= part;
            if (WRITE_ROOM == 0) {
                WRITE_POINTER = WRITE_BUFFER;
                WRITE_ROOM = BUFFER_SIZE;
                if (WRITE_DIRECTLY(WRITE_BUFFER, BUFFER_SIZE))
                    return 1;
            }
        }
        from += part;
        size -= part;
    }
    return 0;
}

static int near pascal FINISH_WRITING(void)
{
    if (WRITE_ROOM != BUFFER_SIZE)
        return WRITE_DIRECTLY(WRITE_BUFFER, WRITE_POINTER - WRITE_BUFFER);
    return 0;
}

static int near pascal BEGIN_READING(long position)
{
    if (RTL_LSEEK(HEADER_FILE, position, 0) != position)
        return 1;
    READ_LEFT = 0;
    return 0;
}

static int near pascal READ_BYTES(char far *to, unsigned size)
{
    unsigned part;

    while (size) {
        part = size;
        if (part > READ_LEFT)
            part = READ_LEFT;
        if (!part) {
            READ_POINTER = READ_BUFFER;
            READ_LEFT = RTL_READ(HEADER_FILE, READ_POINTER, BUFFER_SIZE);
            if (READ_LEFT == 0)
                return 1;
        } else {
            RTL_MEMMOVE(to, READ_POINTER, part);
            READ_POINTER += part;
            READ_LEFT -= part;
            to += part;
            size -= part;
        }
    }
    return 0;
}

/* for the token streams */
static int far pascal WRITE_FOR_STREAMS(void far *from, unsigned size)
{
    return WRITE_BYTES(from, size);
}

static int far pascal READ_FOR_STREAMS(void far *to, unsigned size)
{
    return READ_BYTES(to, size);
}

/* the tree of directives */

static struct TreeNode far *near pascal NEW_NODE(struct Directive far *directive)
{
    struct TreeNode far *node;
    unsigned size = STRING_LENGTH(directive->text) + sizeof(struct TreeNode);

    node = POOL_ALLOC(&POOL, size);
    node->next = 0;
    node->child = 0;
    node->position = 0;
    node->size = 0;
    node->kind = directive->kind;
    node->length = STRING_LENGTH(directive->text);
    STRING_COPY(node->text, directive->text);
    FILE_HEADER.tree_size += size;
    return node;
}

/* the node of the last directive of the list; the nodes that are missing are made */
static struct TreeNode far *near pascal FIND_OR_ADD_NODE(struct Directive far *directive)
{
    struct TreeNode far *node = TREE;
    struct TreeNode far *last;

    if (!node)
        TREE = node = NEW_NODE(directive);
    for (;;) {
        last = node;
        if (directive->kind == node->kind && STRING_COMPARE(directive->text, node->text) == 0) {
            node = node->child;
            directive = directive->next;
            if (!directive)
                return last;
            if (!node)
                last->child = node = NEW_NODE(directive);
        } else {
            node = node->next;
            if (!node)
                last->next = node = NEW_NODE(directive);
        }
    }
}

/* each node is followed by those at NEXT and then by those at CHILD. That a write failed is not noticed for the nodes at NEXT. */
static int near pascal WRITE_NODES(struct TreeNode far *node)
{
    while (node) {
        if (WRITE_DIRECTLY(node, STRING_LENGTH(node->text) + sizeof(struct TreeNode)))
            return 1;
        if (node->next)
            WRITE_NODES(node->next);
        node = node->child;
    }
    return 0;
}

/* the tree and the free places */
static int near pascal WRITE_TREE(void)
{
    struct FreePlace far *place;

    if (WRITE_NODES(TREE))
        return 1;
    for (place = FREE_PLACES; place; place = place->next) {
        if (WRITE_DIRECTLY(place, sizeof(struct FreePlace)))
            return 1;
    }
    return 0;
}

static struct TreeNode far *near pascal READ_NODES(void)
{
    struct TreeNode far *last = 0;
    struct TreeNode far *first = 0;
    struct TreeNode far *node;
    unsigned size;

    if (_SP < STACK_LIMIT)
        REPORT_FATAL(MSG_OUT_OF_MEMORY);
    do {
        NODE_COUNT++;
        if (TREE_TEXT) {
            size = TREE_TEXT->length + sizeof(struct TreeNode);
            node = POOL_ALLOC(&POOL, size);
            RTL_MEMMOVE(node, TREE_TEXT, size);
            (char far *) TREE_TEXT += size;
        } else {
            TREE_FAILED |= READ_BYTES((char far *) &NODE_START, sizeof(NODE_START));
            if (TREE_FAILED)
                return 0;
            node = POOL_ALLOC(&POOL, NODE_START.length + sizeof(struct TreeNode));
            *(struct TreeNodeStart far *) node = NODE_START;
            TREE_FAILED |= READ_BYTES(node->text, NODE_START.length + 1);
            if (TREE_FAILED)
                return 0;
        }
        if (!first)
            first = node;
        if (last)
            last->child = node;
        if (node->next)
            node->next = READ_NODES();
        last = node;
        node = node->child;
    } while (node);
    return first;
}

/* TEXT is where the tree is when it has been read already, or 0 */
static int near pascal READ_TREE(struct TreeNode far *text)
{
    TREE_FAILED = 0;
    TREE_TEXT = text;
    TREE = READ_NODES();
    return TREE_FAILED;
}

static struct Directive far *near pascal JOIN_DIRECTIVES(struct Directive far *list, struct Directive far *rest)
{
    struct Directive far *last;

    if (!list)
        return rest;
    for (last = list; last->next; last = last->next)
        ;
    last->next = rest;
    return list;
}

/* the node of the longest start of the list that the tree has, or 0. UNMATCHED is the first directive after it. */
static struct TreeNode far *near pascal FIND_NODE(struct Directive far *directive)
{
    struct TreeNode far *node = TREE;
    struct TreeNode far *found = 0;

    for (;;) {
        if (!node)
            return found;
        if (directive->kind == node->kind && STRING_COMPARE(directive->text, node->text) == 0) {
            found = node;
            node = node->child;
            directive = directive->next;
            if (!directive)
                return found;
            if (!node) {
                UNMATCHED = directive;
                return found;
            }
        } else {
            node = node->next;
            if (!node) {
                UNMATCHED = directive;
                return found;
            }
        }
    }
}

/* the kept memory */

/* what the chunks and their list take in the file; sets CHUNK_COUNT */
static long near pascal COUNT_CHUNKS(void)
{
    struct KeepChunk far *chunk;
    long total;
    char far *records;
    unsigned end, size;

    CHUNK_COUNT = 0;
    total = 0;
    for (chunk = FIRST_KEEP_CHUNK(); chunk; chunk = NEXT_KEEP_CHUNK(chunk)) {
        GET_KEEP_CHUNK_PARTS(chunk, &records, &end, &size);
        total += end - FP_OFF(records) + sizeof(struct SavedChunk);
        CHUNK_COUNT++;
    }
    return total;
}

/* the chunks, the table of names and the token streams. The header is not used. */
static int near pascal WRITE_RECORDS(struct StateHeader _ss *header)
{
    struct KeepChunk far *chunk;
    unsigned length;
    struct SavedChunk far *saved;
    NAME far *name;
    unsigned count;
    char far *buffer;
    char far *records;
    unsigned end, size;
    register int failed = 1;
    unsigned largest;

    length = CHUNK_COUNT * sizeof(struct SavedChunk);
    KEEP_CHUNKS = HEAP_ALLOC(length);
    largest = NAMES_SIZE;
    saved = KEEP_CHUNKS;
    for (chunk = FIRST_KEEP_CHUNK(); chunk; chunk = NEXT_KEEP_CHUNK(chunk)) {
        GET_KEEP_CHUNK_PARTS(chunk, &records, &end, &size);
        if (end - FP_OFF(records) > largest)
            largest = end - FP_OFF(records);
        saved->segment = (unsigned long) chunk >> 16;
        saved->start = FP_OFF(records);
        saved->end = end;
        saved->size = size;
        saved++;
    }
    if (WRITE_BYTES((char far *) KEEP_CHUNKS, length))
        return failed;
    buffer = HEAP_ALLOC(largest);
    for (chunk = FIRST_KEEP_CHUNK(); chunk; chunk = NEXT_KEEP_CHUNK(chunk)) {
        GET_KEEP_CHUNK_PARTS(chunk, &records, &end, &size);
        size = end - FP_OFF(records);
        RTL_MEMMOVE(buffer, records, size);
        CONVERT_KEEP_RECORDS(buffer, FP_OFF(buffer) + size, 1);
        if (WRITE_BYTES(buffer, size)) {
            HEAP_FREE(buffer);
            return failed;
        }
    }
    RTL_MEMMOVE(buffer, NAME_TABLE, NAMES_SIZE);
    name = (NAME far *) buffer;
    count = 1024;
    do {
        KEEP_ADDRESS_TO_NUMBER((struct KeepChunk far *far *) name);
        name++;
    } while (--count);
    if (WRITE_BYTES(buffer, NAMES_SIZE)) {
        HEAP_FREE(buffer);
        return failed;
    }
    if (CPLUSPLUS && WRITE_TOKEN_STREAMS(WRITE_FOR_STREAMS))
        return failed;
    failed = 0;
    HEAP_FREE(buffer);
    return failed;
}

static int near pascal READ_RECORDS(struct StateHeader _ss *header)
{
    NAME far *name;
    unsigned length;
    struct SavedChunk far *saved;
    struct KeepChunk far *chunk;
    unsigned size;
    struct KeepChunk far *target;
    char far *records;
    unsigned end;
    unsigned count;

    CHUNK_COUNT = header->chunk_count;
    length = CHUNK_COUNT * sizeof(struct SavedChunk);
    KEEP_CHUNKS = HEAP_ALLOC(length);
    if (READ_BYTES((char far *) KEEP_CHUNKS, length))
        return 1;
    chunk = FIRST_KEEP_CHUNK();
    for (saved = KEEP_CHUNKS, count = CHUNK_COUNT; count; saved++, count--) {
        size = saved->size;
        target = chunk ? chunk : NEW_KEEP_CHUNK(size);
        GET_KEEP_CHUNK_ROOM(target, &records, &end, &size);
        size = saved->end - saved->start;
        KEEP_NEXT = records + size;
        if (READ_BYTES(records, size))
            return 1;
        saved->segment = (unsigned long) target >> 16;
        saved->start = FP_OFF(records) - saved->start;
        if (chunk)
            chunk = NEXT_KEEP_CHUNK(chunk);
    }
    if (READ_BYTES((char far *) NAME_TABLE, NAMES_SIZE))
        return 1;
    KEEP_NUMBERS_TO_ADDRESSES();
    for (name = NAME_TABLE; name < NAME_TABLE + 1024; name++)
        KEEP_NUMBER_TO_ADDRESS((void far *far *) name);
    if (CPLUSPLUS && READ_TOKEN_STREAMS(READ_FOR_STREAMS))
        return 1;
    return 0;
}

/* what must be the same: options, macros, files */

static void near pascal GET_SETTINGS(byte far *to)
{
    register byte near *near *setting;

    for (setting = SETTINGS; setting < SETTINGS + SAVED_SETTINGS; setting++, to++)
        *to = **setting;
}

static int near pascal SETTINGS_DIFFER(byte far *saved)
{
    register byte near *near *setting;

    for (setting = SETTINGS; setting < SETTINGS + SAVED_SETTINGS; setting++, saved++) {
        if (*saved != **setting)
            return 1;
    }
    return 0;
}

/* lists the macros that are defined now */
static void near pascal COLLECT_MACROS(void)
{
    NAME far *list;
    NAME name;
    char far *text;
    char far *body;
    unsigned body_size;
    struct SavedMacro far *macro;
    unsigned size, total;

    MACROS = 0;
    MACROS_SIZE = 0;
    for (list = NAME_TABLE; list < NAME_TABLE + 1024; list++) {
        for (name = *list; name; name = name->next) {
            if (name->macro != NO_MACRO) {
                text = name->text;
                size = STRING_LENGTH(text) + 1;
                body = name->macro;
                body_size = STRING_LENGTH(body + 1) + 2;
                total = size + body_size;
                macro = POOL_ALLOC(&POOL, total + (sizeof(struct SavedMacro) - 1));
                MACROS_SIZE += total;
                macro->size = total;
                macro->next = MACROS;
                MACROS = macro;
                RTL_MEMMOVE(macro->data, text, size);
                RTL_MEMMOVE(macro->data + size, body, body_size);
            }
        }
    }
}

static int near pascal WRITE_MACROS(void)
{
    struct SavedMacro far *macro;

    for (macro = MACROS; macro; macro = macro->next) {
        if (WRITE_BYTES(macro->data, macro->size))
            return 1;
    }
    return 0;
}

/* fills the sizes of TABLES_TO_SAVE, and returns their sum */
static long near pascal GET_TABLE_SIZES(unsigned _ss *size)
{
    long total = 0;
    register struct Table near *near *table;

    for (table = TABLES_TO_SAVE; table < TABLES_TO_SAVE + SAVED_TABLES; table++) {
        *size++ = (*table)->used;
        total += (*table)->used;
    }
    return total;
}

/* #pragma warn in a header; SIGN is + - or . */
void far pascal SAVE_WARNING_SWITCH(char near *name, int sign)
{
    struct SavedOption far *option;
    unsigned size;

    if (NOTE_OPTIONS) {
        size = STRING_LENGTH(name) + sizeof(struct SavedOption);
        option = POOL_ALLOC(&POOL, size);
        OPTION_COUNT++;
        OPTIONS_SIZE += size;
        if (FIRST_OPTION_SAVED)
            LAST_OPTION_SAVED->next = option;
        else
            FIRST_OPTION_SAVED = option;
        LAST_OPTION_SAVED = option;
        option->next = 0;
        option->kind = sign;
        STRING_COPY(option->text, name);
    }
}

/* inline assembler: when the headers are loaded, the output has to go through the assembler as well */
void far pascal HEADER_NEEDS_ASSEMBLER(void)
{
    NEEDS_ASSEMBLER = 1;
}

/* #pragma option in a header */
void far pascal SAVE_OPTION(char near *text)
{
    struct SavedOption far *option;
    unsigned size;

    if (NOTE_OPTIONS) {
        size = STRING_LENGTH(text) + sizeof(struct SavedOption);
        option = POOL_ALLOC(&POOL, size);
        OPTION_COUNT++;
        OPTIONS_SIZE += size;
        if (FIRST_OPTION_SAVED)
            LAST_OPTION_SAVED->next = option;
        else
            FIRST_OPTION_SAVED = option;
        LAST_OPTION_SAVED = option;
        option->next = 0;
        option->kind = '=';
        STRING_COPY(option->text, text);
    }
}

static void near pascal APPLY_SAVED_OPTIONS(void)
{
    struct SavedOption far *option;
    char far *text;
    register struct Warning near *warning;

    for (option = FIRST_OPTION_SAVED; option; option = option->next) {
        text = option->text;
        if (option->kind == '=')
            APPLY_OPTION(text, PASS_ALL);
        else {
            int number;

            for (number = 0, warning = WARNINGS; warning->letters[0]; warning++, number++) {
                if (text[0] == warning->letters[0] && text[1] == warning->letters[1] && text[2] == warning->letters[2]) {
                    switch (option->kind) {
                    case '.': WARNING_ENABLED[number] = warning->on; break;
                    case '+': WARNING_ENABLED[number] = 1; break;
                    default: WARNING_ENABLED[number] = 0; break;
                    }
                }
            }
        }
    }
}

static int near pascal WRITE_OPTIONS(void)
{
    struct SavedOption far *option;

    for (option = FIRST_OPTION_SAVED; option; option = option->next) {
        if (WRITE_BYTES((char far *) option, STRING_LENGTH(option->text) + sizeof(struct SavedOption)))
            return 1;
    }
    return 0;
}

/* Makes the list again. SAVED is never moved to the next option, so that the list has the first one COUNT times (only read in the
   code). */
static void near pascal READ_OPTIONS(struct SavedOption far *saved, unsigned count)
{
    struct SavedOption far *option;
    unsigned size;

    FIRST_OPTION_SAVED = LAST_OPTION_SAVED = 0;
    while (count--) {
        size = STRING_LENGTH(saved->text) + sizeof(struct SavedOption);
        option = POOL_ALLOC(&POOL, size);
        if (FIRST_OPTION_SAVED)
            LAST_OPTION_SAVED->next = option;
        else
            FIRST_OPTION_SAVED = option;
        LAST_OPTION_SAVED = option;
        option->next = 0;
        option->kind = saved->kind;
        STRING_COPY(option->text, saved->text);
    }
}

/* the file that is read now was included */
void far pascal NOTE_SOURCE_FILE(void)
{
    struct IncludedFile far *file;
    unsigned size;

    if (NOTE_FILES) {
        size = STRING_LENGTH(MESSAGE_FILE) + sizeof(struct IncludedFile);
        file = HEAP_ALLOC(size);
        if (FIRST_FILE)
            LAST_FILE->next = file;
        else
            FIRST_FILE = file;
        LAST_FILE = file;
        FILES_SIZE += size;
        FILE_COUNT++;
        file->next = 0;
        file->time = FILE_TIME(MESSAGE_FILE);
        STRING_COPY(file->name, MESSAGE_FILE);
    }
}

static int near pascal WRITE_FILES(void)
{
    struct IncludedFile far *file;

    for (file = FIRST_FILE; file; file = file->next) {
        if (WRITE_BYTES((char far *) file, STRING_LENGTH(file->name) + sizeof(struct IncludedFile)))
            return 1;
    }
    return 0;
}

static void near pascal READ_FILES(struct IncludedFile far *saved, unsigned count)
{
    struct IncludedFile far *file;
    unsigned size;

    FIRST_FILE = LAST_FILE = 0;
    do {
        size = STRING_LENGTH(saved->name) + sizeof(struct IncludedFile);
        file = HEAP_ALLOC(size);
        RTL_MEMMOVE(file, saved, size);
        if (LAST_FILE)
            LAST_FILE->next = file;
        else
            FIRST_FILE = file;
        LAST_FILE = file;
        file->next = 0;
        (char far *) saved += size;
    } while (--count);
}

static int near pascal FILES_CHANGED(void)
{
    struct IncludedFile far *file;

    for (file = FIRST_FILE; file; file = file->next) {
        if (FILE_TIME(file->name) != file->time)
            return 1;
    }
    return 0;
}

static void near pascal FREE_FILES(void)
{
    struct IncludedFile far *file, far *next;

    for (file = FIRST_FILE; file; file = next) {
        next = file->next;
        HEAP_FREE(file);
    }
    FIRST_FILE = LAST_FILE = 0;
}

/* the output names the files that were not opened, too */
static void near pascal EMIT_DEPENDENCIES(void)
{
    struct IncludedFile far *file;

    for (file = FIRST_FILE; file; file = file->next)
        EMIT_DEPENDENCY(file->name);
}

/* places in the file */

/* A place for SIZE bytes: a free one, or at the end. A free place is taken when it is larger, but not twice as large; one of exactly
   this size is not. */
static long near pascal ALLOC_PLACE(long size)
{
    struct FreePlace far *place;
    struct FreePlace far *best = 0;
    long spare;
    long least;

    least = size;
    for (place = FREE_PLACES; place; place = place->next) {
        spare = place->size - size;
        if (spare > 0 && spare < least) {
            least = spare;
            best = place;
        }
    }
    if (best) {
        best->size = 0;
        return best->position;
    } else {
        long position = FILE_HEADER.tree_position;

        FILE_HEADER.tree_position += size;
        return position;
    }
}

static void near pascal FREE_PLACE(long position, long size)
{
    struct FreePlace far *place;

    if (size) {
        for (place = FREE_PLACES; place; place = place->next) {
            if (!place->size)
                goto found;
        }
        place = POOL_ALLOC(&POOL, sizeof(struct FreePlace));
        place->next = FREE_PLACES;
        FREE_PLACES = place;
        FILE_HEADER.free_size += sizeof(struct FreePlace);
        FILE_HEADER.free_count++;
found:
        place->position = position;
        place->size = size;
    }
}

static int near pascal WRITE_FREE_PLACES(void)
{
    struct FreePlace far *place;

    for (place = FREE_PLACES; place; place = place->next) {
        if (WRITE_DIRECTLY(place, sizeof(struct FreePlace)))
            return 1;
    }
    return 0;
}

static void near pascal READ_FREE_PLACES(struct FreePlace far *saved, register int count)
{
    struct FreePlace far *last = 0;
    struct FreePlace far *place;

    for (; count; count--) {
        place = POOL_ALLOC(&POOL, sizeof(struct FreePlace));
        if (last)
            last->next = place;
        else
            FREE_PLACES = place;
        last = place;
        RTL_MEMMOVE(place, saved, sizeof(struct FreePlace));
        saved++;
    }
}

/* a state */

/* a state that the file has for these directives is not to be loaded any more */
static void near pascal SPOIL_STATE(void)
{
    struct TreeNode far *node;
    long position;
    struct StateHeader header;

    if (HEADER_FILE < 0)
        return;
    node = FIND_OR_ADD_NODE(FIRST_DIRECTIVE);
    if (!node->position)
        return;
    position = node->position;
    if (RTL_LSEEK(HEADER_FILE, position, 0) != position)
        return;
    if (RTL_READ(HEADER_FILE, &header, sizeof(header)) != sizeof(header))
        return;
    if (header.magic != STATE_MAGIC || header.version != STATE_VERSION)
        return;
    header.magic++;
    if (RTL_LSEEK(HEADER_FILE, position, 0) != position)
        return;
    WRITE_DIRECTLY(&header, sizeof(header));
}

static void near pascal SAVE_STATE(void)
{
    struct TreeNode far *node;
    long size;
    void far *far *far *variable;
    void far *far *far *end;
    void far *far *saved;
    char far *files;
    int failed;
    struct StateHeader header;
    register struct Table near *near *table;
    register struct Table near *pool;

    if (HEADER_FILE < 0) {
        HEADER_FILE = RTL_CREAT(HEADER_FILE_NAME, 0);
        if (HEADER_FILE < 0)
            return;
        FILE_HEADER.magic = FILE_MAGIC;
        FILE_HEADER.version = FILE_VERSION;
        FILE_HEADER.tree_position = FIRST_STATE;
        FILE_HEADER.tree_size = 0;
        FILE_HEADER.free_size = 0;
        FILE_HEADER.free_count = 0;
        FREE_PLACES = 0;
        if (WRITE_DIRECTLY(&FILE_HEADER, sizeof(FILE_HEADER)))
            return;
    }
    node = FIND_OR_ADD_NODE(FIRST_DIRECTIVE);
    header.magic = STATE_MAGIC;
    header.version = STATE_VERSION;
    header.setting_count = SAVED_SETTINGS;
    header.needs_assembler = NEEDS_ASSEMBLER;
    GET_SETTINGS(header.settings);
    header.macros_size = MACROS_SIZE;
    header.file_count = FILE_COUNT;
    header.files_size = FILES_SIZE;
    header.option_count = OPTION_COUNT;
    header.options_size = OPTIONS_SIZE;
    header.source_files_size = SOURCE_FILES.used;
    end = CPLUSPLUS ? VARIABLES_TO_SAVE + SAVED_VARIABLES : VARIABLES_TO_SAVE + C_VARIABLES;
    for (variable = VARIABLES_TO_SAVE, saved = header.variables; variable < end; variable++, saved++) {
        *saved = **variable;
        KEEP_ADDRESS_TO_NUMBER((struct KeepChunk far *far *) saved);
    }
    header.hidden_names = HIDDEN_NAMES;
    header.last_scope_number = LAST_SCOPE_NUMBER;
    header.pointer_types_left = POINTER_TYPES.left;
    header.table_count = SAVED_TABLES;
    size = header.macros_size + header.files_size + header.options_size + COUNT_CHUNKS() + GET_TABLE_SIZES(header.table_sizes)
        + header.source_files_size + TOKEN_STREAMS_SIZE + (NAMES_SIZE + sizeof(header));
    if (node->size < size) {
        FREE_PLACE(node->position, node->size);
        size = (size + STATE_UNIT - 1) & ~(STATE_UNIT - 1);
        node->position = ALLOC_PLACE(size);
        node->size = size;
    }
    header.chunk_count = CHUNK_COUNT;
    if (BEGIN_WRITING(node->position))
        return;
    if (WRITE_BYTES((char far *) &header, sizeof(header)))
        return;
    if (WRITE_MACROS())
        return;
    if (WRITE_FILES())
        return;
    for (table = TABLES_TO_SAVE; table < TABLES_TO_SAVE + SAVED_TABLES; table++) {
        pool = *table;
        if (WRITE_BYTES(MK_FP(pool->segment, 0), pool->used))
            return;
    }
    if (WRITE_RECORDS(&header))
        return;
    if (WRITE_OPTIONS())
        return;
    if (header.source_files_size > 2) {
        files = HEAP_ALLOC(header.source_files_size);
        RTL_MEMMOVE(files, MK_FP(SOURCE_FILES.segment, 0), header.source_files_size);
        FOR_EACH_SOURCE_FILE((void (far pascal *)(void far *)) KEEP_ADDRESS_TO_NUMBER, files, FP_OFF(files) + header.source_files_size);
        failed = WRITE_BYTES(files, header.source_files_size);
        HEAP_FREE(files);
        if (failed)
            return;
    }
    FINISH_WRITING();
    if (RTL_LSEEK(HEADER_FILE, FILE_HEADER.tree_position, 0) != FILE_HEADER.tree_position)
        return;
    if (WRITE_TREE())
        return;
    if (WRITE_FREE_PLACES())
        return;
    if (RTL_LSEEK(HEADER_FILE, 0L, 0) != 0)
        return;
    if (WRITE_DIRECTLY(&FILE_HEADER, sizeof(FILE_HEADER)))
        return;
}

/* whether MACROS are others than those of the state */
static int near pascal MACROS_DIFFER(char far *saved, unsigned size)
{
    struct SavedMacro far *macro;
    char far *data;
    unsigned left = size;
    unsigned length;

    for (macro = MACROS; macro; macro = macro->next) {
        length = macro->size;
        data = macro->data;
        while (length) {
            if (*saved != *data)
                return 1;
            length--;
            saved++;
            data++;
        }
        left -= length;                 /* LENGTH is always 0 here */
        if (left == 0 || left > size)
            return 1;
    }
    return 0;
}

/* Takes the state that fits the directives best. 1 when there was one; otherwise the file may still be open, for SAVE_STATE. */
static int near pascal LOAD_STATE(void)
{
    struct FreePlace far *places;
    struct TreeNode far *node;
    char far *macros;
    struct IncludedFile far *files;
    unsigned _ss *size;
    struct Table near *near *table;
    void far *far *saved;
    void far *far *far *variable;
    void far *far *far *end;
    unsigned files_used;
    char far *text;
    struct StateHeader header;
    struct MainFile main_file;

#ifdef IDE
    HEADER_FILE = RTL_OPEN(HEADER_FILE_NAME, 0);
    if (HEADER_FILE < 0)
        return 0;
    RTL_CLOSE(HEADER_FILE);
#endif
    HEADER_FILE = RTL_OPEN(HEADER_FILE_NAME, 2);
    if (HEADER_FILE < 0)
        return 0;
    if (READ_DIRECTLY(&FILE_HEADER, sizeof(FILE_HEADER)))
        return 0;
    if (FILE_HEADER.magic != FILE_MAGIC && FILE_HEADER.magic != OLD_FILE_MAGIC)
        return 0;
    if (FILE_HEADER.magic == OLD_FILE_MAGIC || FILE_HEADER.version != FILE_VERSION) {
        RTL_CLOSE(HEADER_FILE);
        HEADER_FILE = -1;
        return 0;
    }
    if (FILE_HEADER.tree_size <= 0x8000) {
        node = HEAP_ALLOC((unsigned) FILE_HEADER.tree_size);
        if (RTL_LSEEK(HEADER_FILE, FILE_HEADER.tree_position, 0) != FILE_HEADER.tree_position)
            return 0;
        if (READ_DIRECTLY(node, (unsigned) FILE_HEADER.tree_size)) {
            HEAP_FREE(node);
            return 0;
        }
        READ_TREE(node);
        HEAP_FREE(node);
    } else {
        if (BEGIN_READING(FILE_HEADER.tree_position))
            return 0;
        if (READ_TREE(0))
            return 0;
    }
    FREE_PLACES = 0;
    if (FILE_HEADER.free_size) {
        places = HEAP_ALLOC(FILE_HEADER.free_size);
        if (READ_DIRECTLY(places, FILE_HEADER.free_size)) {
            HEAP_FREE(places);
            return 0;
        }
        READ_FREE_PLACES(places, FILE_HEADER.free_count);
        HEAP_FREE(places);
    }
    if (HEADER_MODE <= 1)
        return 0;
    node = FIND_NODE(FIRST_DIRECTIVE);
    if (!node || !node->position)
        return 0;
    if (BEGIN_READING(node->position))
        return 0;
    if (READ_BYTES((char far *) &header, sizeof(header)))
        return 0;
    if (header.needs_assembler && !(byte) ASSEMBLY_OUTPUT) {
        RTL_CLOSE(HEADER_FILE);
        HEADER_FILE = -1;
        ABANDON_FILE(RESTART_WITH_ASSEMBLER);
    }
    if (header.magic != STATE_MAGIC || header.version != STATE_VERSION)
        return 0;
    if (header.setting_count != SAVED_SETTINGS || SETTINGS_DIFFER(header.settings))
        return 0;
    if (header.macros_size != MACROS_SIZE)
        return 0;
    if (header.macros_size) {
        macros = HEAP_ALLOC(header.macros_size);
        if (READ_BYTES(macros, header.macros_size)) {
            HEAP_FREE(macros);
            return 0;
        }
        if (MACROS_DIFFER(macros, header.macros_size)) {
            HEAP_FREE(macros);
            return 0;
        }
        HEAP_FREE(macros);
    }
    files = HEAP_ALLOC(header.files_size);
    if (READ_BYTES((char far *) files, header.files_size)) {
        HEAP_FREE(files);
        return 0;
    }
    READ_FILES(files, header.file_count);
    HEAP_FREE(files);
    if (HEADER_MODE == HEADERS_MAKE && FILES_CHANGED())
        return 0;
    BEGIN_OUTPUT();
    if (header.table_count != SAVED_TABLES)
        return 0;
    /* from here on a failure leaves things half done */
    files_used = SOURCE_FILES.used;
    if (files_used > 2)
        main_file = *(struct MainFile far *) MK_FP(SOURCE_FILES.segment, FIRST_SOURCE_FILE);
    for (size = header.table_sizes, table = TABLES_TO_SAVE; table < TABLES_TO_SAVE + SAVED_TABLES; size++, table++) {
        register struct Table near *pool = *table;

        if (!pool->segment) {
            INIT_TABLE(*pool, 0);
        }
        TABLE_EXTEND(pool, *size - pool->used);
        if (READ_BYTES(MK_FP(pool->segment, 0), *size))
            return 0;
    }
    if (READ_RECORDS(&header))
        return 0;
    end = CPLUSPLUS ? VARIABLES_TO_SAVE + SAVED_VARIABLES : VARIABLES_TO_SAVE + C_VARIABLES;
    for (variable = VARIABLES_TO_SAVE, saved = header.variables; variable < end; variable++, saved++) {
        KEEP_NUMBER_TO_ADDRESS(saved);
        **variable = *saved;
    }
    HIDDEN_NAMES = header.hidden_names;
    LAST_SCOPE_NUMBER = header.last_scope_number;
    POINTER_TYPES.left = header.pointer_types_left;
    if (header.option_count) {
        text = HEAP_ALLOC(header.options_size);
        if (READ_BYTES(text, header.options_size)) {
            HEAP_FREE(text);
            return 0;
        }
        READ_OPTIONS((struct SavedOption far *) text, header.option_count);
        HEAP_FREE(text);
        APPLY_SAVED_OPTIONS();
    }
    if (header.source_files_size > 2) {
        TABLE_EXTEND(&SOURCE_FILES, header.source_files_size - SOURCE_FILES.used);
        if (READ_BYTES(MK_FP(SOURCE_FILES.segment, 0), header.source_files_size))
            return 0;
    }
    if (files_used > 2) {
        /* the first source file is the one that is compiled now */
        text = main_file.name;
        MESSAGE_FILE = KEEP_ALLOC(STRING_LENGTH(MAIN_FILE) + 1, KEEP_FILE_NAME);
        STRING_COPY(MESSAGE_FILE, MAIN_FILE);
        *(struct MainFile far *) MK_FP(SOURCE_FILES.segment, FIRST_SOURCE_FILE) = main_file;
        RENAME_SOURCE_FILES((void (far pascal *)(void far *)) KEEP_NUMBER_TO_ADDRESS, text, MESSAGE_FILE);
    } else {
        SOURCE_FILES.free = 0;
        SOURCE_FILES.used = files_used;
    }
#ifndef IDE
    RTL_DPRINTF(GET_TEXT(TEXT_HEADER_LOADED));
#endif
    HEADER_LOADED = 1;
    return 1;
}

/* reading the directives */

/* 1 when the next line that is not empty is a directive; its word is the next to be read */
static int near pascal AT_DIRECTIVE(void)
{
    register int c;

    for (;;) {
        c = SKIP_BLANKS(' ');
        if (c == '#') {
            MESSAGE_LINE = CURRENT_LINE;
            SET_MESSAGE_COLUMN();
            c = SKIP_BLANKS(' ');
            if (IS_LINE_END(c)) {
                COUNT_LINE(c);
                continue;
            }
            if (c == CHAR_EOF)
                return 0;
            break;
        } else {
            if (IS_LINE_END(c)) {
                COUNT_LINE(c);
                continue;
            }
            UNGET_CHAR();
            return 0;
        }
    }
    UNGET_CHAR();
    return 1;
}

/* a directive that does not go into the list: it is carried out now, or it ends the list. Returns RUN. */
static int near pascal RUN_OR_PUSH_BACK(char near *word, register int run)
{
    STRING_COPY(PUSHED_BACK, "#");
    STRING_APPEND(PUSHED_BACK, word);
    STRING_APPEND(PUSHED_BACK, " ");
    UNGET_CHAR();
    if (run) {
        READ_TEXT(PUSHED_BACK + 1);
        READ_DIRECTIVE(' ');
        PUSHED_BACK[0] = 0;
    }
    return run;
}

/* The functions for the directives get the character after the word, and return 0 when the list ends before this line. */

/* #pragma hdrfile "name" and #pragma hdrstop are only for this file */
static int near pascal LIST_PRAGMA(int c)
{
    int end;

    c = READ_WORD_AGAIN();
    if (STRING_COMPARE("hdrfile", NAME_BUFFER) == 0) {
        c = SKIP_BLANKS(c);
        TEXT_POINTER = NUMBER_TEXT;
        NUMBER_TEXT[0] = 0;
        if (c == '"') {
            end = c;
            c = GET_CHAR();
        } else
            end = CHAR_EOF;
        do {
            EMIT_CHAR(c);
            c = GET_CHAR();
        } while (c != CHAR_EOF && c != '\n' && c != '\r' && c != end);
        TEXT_POINTER = NUMBER_TEXT;
        HEADER_FILE_NAME = MALLOC(STRING_LENGTH(TEXT_POINTER) + 1);
        STRING_COPY(HEADER_FILE_NAME, TEXT_POINTER);
        SKIP_LINE(c);
        return 1;
    }
    if (STRING_COMPARE("hdrstop", NAME_BUFFER) == 0) {
        SKIP_LINE(c);
        return 0;
    }
    STRING_COPY(NUMBER_TEXT, "pragma ");
    STRING_APPEND(NUMBER_TEXT, NAME_BUFFER);
    return RUN_OR_PUSH_BACK(NUMBER_TEXT, FIRST_DIRECTIVE == 0 ? 1 : 0);
}

static void near pascal ADD_DIRECTIVE(byte kind, register char near *text)
{
    struct Directive far *directive;

    directive = POOL_ALLOC(&POOL, STRING_LENGTH(text) + sizeof(struct Directive));
    directive->next = 0;
    directive->kind = kind;
    directive->line = MESSAGE_LINE;
#ifdef IDE
    directive->column = MESSAGE_COLUMN;
#endif
    STRING_COPY(directive->text, text);
    if (FIRST_DIRECTIVE)
        LAST_DIRECTIVE->next = directive;
    else
        FIRST_DIRECTIVE = directive;
    directive->previous = LAST_DIRECTIVE;
    LAST_DIRECTIVE = directive;
}

/* #include; with a macro instead of the name it ends the list */
static int near pascal LIST_INCLUDE(int c)
{
    register char near *name;
    register int end;
    char near *last;
    int length;

    TEXT_POINTER = NUMBER_TEXT;
    if (c == '<' || c == '"') {
        NUMBER_TEXT[0] = 0;
        if (c == '<')
            end = '>';
        else
            end = '"';
        do {
#ifdef IDE
            if (TEXT_POINTER < TEXT_END) {
                *TEXT_POINTER++ = c;
                *TEXT_POINTER = 0;
            }
#else
            EMIT_CHAR(c);
#endif
            c = GET_CHAR();
        } while (c != CHAR_EOF && c != '\n' && c != '\r' && c != end);
        if (c == end) {
            EMIT_CHAR(c);
            c = ' ';
        }
        TEXT_POINTER = NUMBER_TEXT;
        SKIP_LINE(c);
    } else {
        UNGET_CHAR();
        STRING_COPY(PUSHED_BACK, "#");
        STRING_APPEND(PUSHED_BACK, NUMBER_TEXT);
        STRING_APPEND(PUSHED_BACK, " ");
        return 0;
    }
    name = TRIM_TEXT();
    last = name + STRING_LENGTH(name) - 1;
    if (*name != '"' && *name != '<') {
        REPORT_ERROR(MSG_BAD_FILE_NAME, (char far *) "include");
        return 0;
    }
    if ((*name == '"' && *last != '"') || (*name == '<' && *last != '>')) {
        REPORT_ERROR(MSG_NO_FILE_NAME_END);
        return 0;
    }
    end = (byte) *name;
    *last = 0;
    name++;
    length = STRING_LENGTH(name);
    if (length > MAX_FILE_NAME) {
        REPORT_ERROR(MSG_FILE_NAME_TOO_LONG);
        return 0;
    }
    ADD_DIRECTIVE(end == '<' ? HD_INCLUDE : HD_INCLUDE_QUOTE, name);
    return 1;
}

/* #else and #elif */
static int near pascal LIST_ELSE(int c)
{
    return RUN_OR_PUSH_BACK(NUMBER_TEXT, FIRST_DIRECTIVE == 0 ? 1 : 0);
}

/* the rest of the line, without blanks around it */
static char near *near pascal READ_REST(int c)
{
    TEXT_POINTER = NUMBER_TEXT;
    while (c != CHAR_EOF && c != '\n' && c != '\r') {
        if (TEXT_POINTER < TEXT_END) {
            *TEXT_POINTER++ = c;
            *TEXT_POINTER = 0;
        }
        c = GET_CHAR();
    }
    TEXT_POINTER = NUMBER_TEXT;
    SKIP_LINE(c);
    return TRIM_TEXT();
}

/* before the first #include these are carried out: what they define counts as a macro from before the list */
static int near pascal LIST_DEFINE(int c)
{
    if (!FIRST_DIRECTIVE)
        RUN_OR_PUSH_BACK(NUMBER_TEXT, 1);
    else
        ADD_DIRECTIVE(HD_DEFINE, READ_REST(c));
    return 1;
}

static int near pascal LIST_CONDITION(int c, byte kind)
{
    if (!FIRST_DIRECTIVE)
        RUN_OR_PUSH_BACK(NUMBER_TEXT, 1);
    else {
        ADD_DIRECTIVE(kind, READ_REST(c));
        OPEN_CONDITIONS++;
    }
    return 1;
}

static int near pascal LIST_IF(int c)
{
    return LIST_CONDITION(c, HD_IF);
}

static int near pascal LIST_IFDEF(int c)
{
    return LIST_CONDITION(c, HD_IFDEF);
}

static int near pascal LIST_IFNDEF(int c)
{
    return LIST_CONDITION(c, HD_IFNDEF);
}

static int near pascal LIST_ENDIF(int c)
{
    if (OPEN_CONDITIONS <= 0)
        RUN_OR_PUSH_BACK(NUMBER_TEXT, 1);
    else {
        ADD_DIRECTIVE(HD_ENDIF, READ_REST(c));
        OPEN_CONDITIONS--;
    }
    return 1;
}

static int near pascal SKIP_BLANKS_AND_LINES(register int c)
{
    for (;;) {
        c = SKIP_BLANKS(c);
        if (IS_LINE_END(c)) {
            COUNT_LINE(c);
            c = GET_CHAR();
        } else
            return c;
    }
}

/* a line that is not a directive: extern "text" { and } belong to the list, anything else ends it */
static int near pascal LIST_LINKAGE(void)
{
    int c;
    register char near *p;

    c = GET_CHAR();
    MESSAGE_LINE = CURRENT_LINE;
    if (c == '}') {
        ADD_DIRECTIVE(HD_LINKAGE_END, "");
        return 1;
    }
    p = NUMBER_TEXT;
    while (CHAR_TYPES[c] & CT_LETTER) {
        *p++ = c;
        c = GET_CHAR();
    }
    *p = 0;
    if (STRING_COMPARE("extern", NUMBER_TEXT)) {
        STRING_COPY(PUSHED_BACK, NUMBER_TEXT);
        UNGET_CHAR();
        return 0;
    }
    c = SKIP_BLANKS_AND_LINES(c);
    if (c != '"') {
        STRING_COPY(PUSHED_BACK, "extern ");
        UNGET_CHAR();
        return 0;
    }
    c = GET_CHAR();
    p = NUMBER_TEXT;
    while (c != '"') {
        *p++ = c;
        c = GET_CHAR();
    }
    *p = 0;
    if (c == '"')
        c = GET_CHAR();
    c = SKIP_BLANKS_AND_LINES(c);
    if (c != '{') {
        STRING_COPY(PUSHED_BACK, "extern \"");
        STRING_APPEND(PUSHED_BACK, NUMBER_TEXT);
        STRING_APPEND(PUSHED_BACK, "\"\r\n");
        CURRENT_LINE--;
        UNGET_CHAR();
        return 0;
    }
    ADD_DIRECTIVE(HD_LINKAGE, NUMBER_TEXT);
    return 1;
}

static struct DirectiveName { char near *name; int (near pascal *list)(int c); } DIRECTIVE_NAMES[] = {
    { "pragma", LIST_PRAGMA },
    { "include", LIST_INCLUDE },
    { "define", LIST_DEFINE },
    { "if", LIST_IF },
    { "ifdef", LIST_IFDEF },
    { "ifndef", LIST_IFNDEF },
    { "else", LIST_ELSE },
    { "elif", LIST_ELSE },
    { "endif", LIST_ENDIF },
};
#define NUMBER_OF_NAMES (sizeof(DIRECTIVE_NAMES) / sizeof(DIRECTIVE_NAMES[0]))

/* one line; 0 when the list ends before it */
static int near pascal LIST_LINE(void)
{
    int c;
    register char near *p;
    register struct DirectiveName near *name;

    if (!AT_DIRECTIVE())
        return LIST_LINKAGE();
    c = GET_CHAR();
    MESSAGE_LINE = CURRENT_LINE;
    p = NUMBER_TEXT;
    while (CHAR_TYPES[c] & CT_LETTER) {
        *p++ = c;
        c = GET_CHAR();
    }
    *p = 0;
    c = SKIP_BLANKS(c);
    for (name = DIRECTIVE_NAMES; name < DIRECTIVE_NAMES + NUMBER_OF_NAMES; name++) {
        if (STRING_COMPARE(name->name, NUMBER_TEXT) == 0)
            return name->list(c);
    }
    STRING_COPY(PUSHED_BACK, "#");
    STRING_APPEND(PUSHED_BACK, NUMBER_TEXT);
    STRING_APPEND(PUSHED_BACK, " ");
    UNGET_CHAR();
    return 0;
}

static void near pascal FORGET_DIRECTIVES(void)
{
    POOL_FREE(&POOL);
    NOTE_OPTIONS = NEEDS_ASSEMBLER = 0;
}

/* the #endif of an #if whose next directive this is */
static struct Directive far *near pascal FIND_ENDIF(struct Directive far *directive)
{
    register int depth = 1;

    for (;;) {
        switch (directive->kind) {
        case HD_IF:
        case HD_IFDEF:
        case HD_IFNDEF:
            depth++;
            break;
        case HD_ENDIF:
            if (!--depth)
                return directive;
            break;
        }
        if (directive->next)
            directive = directive->next;
        else
            return directive;
    }
}

/* The #endif or } that stands at the level where the list begins, or 0. An #if or extern without its end is given back itself, but
   inside another one (NESTED) the result is 0. */
static struct Directive far *near pascal FIND_BLOCK_END(struct Directive far *directive, register int nested)
{
    struct Directive far *end;

    for (; directive; directive = directive->next) {
        switch (directive->kind) {
        case HD_LINKAGE:
            end = FIND_BLOCK_END(directive->next, 1);
            if (end && end->kind == HD_LINKAGE_END)
                directive = end;
            else {
                if (nested)
                    return 0;
                else
                    return directive;
            }
            break;
        case HD_ENDIF:
        case HD_LINKAGE_END:
            return directive;
        case HD_IF:
        case HD_IFDEF:
        case HD_IFNDEF:
            end = FIND_BLOCK_END(directive->next, 1);
            if (end && end->kind == HD_ENDIF)
                directive = end;
            else {
                if (nested)
                    return 0;
                else
                    return directive;
            }
            break;
        }
    }
    return directive;
}

/* the first directive that is left out of the header, or 0: the first one that is not closed, or the #defines before it */
static struct Directive far *near pascal FIND_LEFT_DIRECTIVES(struct Directive far *directive)
{
    struct Directive far *left;

    left = FIND_BLOCK_END(directive, 0);
    if (left)
        directive = left->previous;
    else
        directive = LAST_DIRECTIVE;
    while (directive && directive->kind == HD_DEFINE) {
        left = directive;
        directive = directive->previous;
    }
    return left;
}

/* directives as text again */

static void near pascal ADD_TEXT(char far *text)
{
    register unsigned size = STRING_LENGTH(text) + 1;

    if (TEXT_POINTER + size > TEXT_END) {
        MESSAGE_LINE = REBUILT_LINE;
        REPORT_FATAL(MSG_OUT_OF_MEMORY);
    }
    RTL_MEMMOVE(TEXT_POINTER, text, size);
    TEXT_POINTER += size - 1;
}

/* with so many ends of lines that each directive stands in its own line */
static void near pascal REBUILD_TEXT(struct Directive far *directive)
{
    int last_line = CURRENT_LINE;

    REBUILT_LINE = MESSAGE_LINE = CURRENT_LINE = directive->line - 1;
    for (; directive; directive = directive->next) {
        while (directive->line > REBUILT_LINE) {
            ADD_TEXT("\r\n");
            REBUILT_LINE++;
        }
        switch (directive->kind) {
        case HD_INCLUDE:
            ADD_TEXT("#include <");
            ADD_TEXT(directive->text);
            ADD_TEXT(">");
            break;
        case HD_INCLUDE_QUOTE:
            ADD_TEXT("#include \"");
            ADD_TEXT(directive->text);
            ADD_TEXT("\"");
            break;
        case HD_DEFINE:
            ADD_TEXT("#define ");
            ADD_TEXT(directive->text);
            break;
        case HD_IF:
            ADD_TEXT("#if ");
            ADD_TEXT(directive->text);
            break;
        case HD_IFDEF:
            ADD_TEXT("#ifdef ");
            ADD_TEXT(directive->text);
            break;
        case HD_IFNDEF:
            ADD_TEXT("#ifndef ");
            ADD_TEXT(directive->text);
            break;
        case HD_ENDIF:
            ADD_TEXT("#endif ");
            break;
        case HD_LINKAGE:
            ADD_TEXT("extern \"");
            ADD_TEXT(directive->text);
            ADD_TEXT("\" {");
            break;
        case HD_LINKAGE_END:
            ADD_TEXT("}");
            break;
        }
    }
    while (REBUILT_LINE < last_line) {
        ADD_TEXT("\r\n");
        REBUILT_LINE++;
    }
}

/* carrying the directives out */

static void near pascal BEGIN_LINKAGE(char far *language)
{
    struct Linkage far *linkage;

    linkage = HEAP_ALLOC(sizeof(struct Linkage));
    linkage->language = CURRENT_LINKAGE;
    linkage->outer = LINKAGE_STACK;
    LINKAGE_STACK = linkage;
    if (STRING_COMPARE(language, "C") == 0)
        CURRENT_LINKAGE = LINKAGE_C;
    else if (STRING_COMPARE(language, "C++") == 0)
        CURRENT_LINKAGE = LINKAGE_CPP;
    else {
        REPORT_ERROR(MSG_UNKNOWN_LANGUAGE);
        CURRENT_LINKAGE = LINKAGE_CPP;
    }
}

static void near pascal END_LINKAGE(void)
{
    struct Linkage far *linkage;

    if (!LINKAGE_STACK)
        REPORT_ERROR(MSG_UNEXPECTED_BRACE);
    else {
        linkage = LINKAGE_STACK;
        LINKAGE_STACK = linkage->outer;
        CURRENT_LINKAGE = linkage->language;
        HEAP_FREE(linkage);
    }
}

/* Goes on with the list up to the next #include, or to its end. It is called again whenever a file that the main file includes ends,
   and does nothing when the list is done. */
void far pascal REPLAY_HEADER(void)
{
    struct Directive far *directive;
    char far *copy;
    char text[256];
    register char near *start;

    for (directive = NEXT_TO_REPLAY; directive; directive = directive->next) {
        STRING_COPY(text, directive->text);
        MESSAGE_LINE = directive->line;
#ifdef IDE
        MESSAGE_COLUMN = directive->column;
#endif
        switch (directive->kind) {
        case HD_INCLUDE:
        case HD_INCLUDE_QUOTE:
#ifdef IDE
            RTL_STRUPR(text);
#endif
            if ((directive->kind == HD_INCLUDE_QUOTE || text[1] == ':' || text[0] == '/' || text[0] == '\\' || *INCLUDE_GIVEN == 0)
                && OPEN_INPUT_FILE(text)) {
                RECORD_SOURCE_NAME();
                NEXT_TO_REPLAY = directive->next;
                return;
            }
            if (!OPEN_INCLUDE_FILE(text))
                REPORT_ERROR(MSG_CANNOT_OPEN_INCLUDE, (char far *) text);
            RECORD_SOURCE_NAME();
            NEXT_TO_REPLAY = directive->next;
            return;
        case HD_DEFINE:
            STRING_COPY(text, "define ");
            STRING_APPEND(text, directive->text);
            STRING_APPEND(text, "\n");
            READ_TEXT(text);
            READ_DIRECTIVE(' ');
            if (IS_LINE_END(GET_CHAR()))
                SKIP_CHAR();
            UNGET_CHAR();
            break;
        case HD_IF:
            STRING_APPEND(text, "\n");
            READ_TEXT(text);
            if (!READ_CONDITION())
                directive = FIND_ENDIF(directive->next);
            SKIP_CHAR();
            UNGET_CHAR();
            break;
        case HD_IFDEF:
            if (!IS_DEFINED((char near *) text))
                directive = FIND_ENDIF(directive->next);
            break;
        case HD_IFNDEF:
            if (IS_DEFINED((char near *) text))
                directive = FIND_ENDIF(directive->next);
            break;
        case HD_LINKAGE:
            BEGIN_LINKAGE(text);
            break;
        case HD_LINKAGE_END:
            END_LINKAGE();
            break;
        }
    }
    NEXT_TO_REPLAY = 0;
    if (SAVE_PENDING) {
        SAVE_PENDING = 0;
        BEGIN_OUTPUT();
        if (ERROR_COUNT || ANY_SEGMENT_HAS_DATA() || FAR_SEGMENT || LINKAGE_STACK)
            SPOIL_STATE();
        else {
            WRITE_BUFFER = HEAP_ALLOC(BUFFER_SIZE);
            SAVE_STATE();
            HEAP_FREE(WRITE_BUFFER);
        }
    }
    NOTE_FILES = 0;
    if (HEADER_FILE >= 0) {
        RTL_CLOSE(HEADER_FILE);
        HEADER_FILE = -1;
    }
    /* what was read too much goes back to the input */
    start = TEXT_POINTER;
    if (LEFT_DIRECTIVES) {
        REBUILD_TEXT(LEFT_DIRECTIVES);
        LEFT_DIRECTIVES = 0;
    }
    if (PUSHED_BACK[0]) {
        if (TEXT_POINTER == start) {
            ADD_TEXT("\r\n");
            CURRENT_LINE--;
        }
        ADD_TEXT(PUSHED_BACK);
        PUSHED_BACK[0] = 0;
    }
    FORGET_DIRECTIVES();
    if (TEXT_POINTER != start) {
        copy = HEAP_ALLOC(STRING_LENGTH(start) + 1);
        STRING_COPY(copy, start);
        TEXT_POINTER = start;
        READ_TEXT(copy);
    }
}

/* before a file */
void far pascal INIT_PRECOMPILED_HEADER(void)
{
    NEXT_TO_REPLAY = LAST_DIRECTIVE = UNMATCHED = LEFT_DIRECTIVES = FIRST_DIRECTIVE = 0;
    FIRST_FILE = LAST_FILE = 0;
    FILE_COUNT = FILES_SIZE = 0;
    FIRST_OPTION_SAVED = LAST_OPTION_SAVED = 0;
    OPTION_COUNT = OPTIONS_SIZE = 0;
    PUSHED_BACK[0] = 0;
    SAVE_PENDING = NOTE_FILES = 0;
    HEADER_FILE = -1;
    NOTE_OPTIONS = 1;
    POOL_INIT(&POOL, 1024, 0);
}

/* the start of a file: see the head of this source */
void far pascal LOAD_HEADER(void)
{
    int loaded;

    HEADER_LOADED = 0;
    TREE = 0;
    if (HEADER_MODE != HEADERS_NONE) {
        OPEN_CONDITIONS = 0;
        while (LIST_LINE())
            ;
        NEXT_TO_REPLAY = FIRST_DIRECTIVE;
        LEFT_DIRECTIVES = FIND_LEFT_DIRECTIVES(FIRST_DIRECTIVE);
        if (LEFT_DIRECTIVES) {
            if (LEFT_DIRECTIVES->previous)
                LEFT_DIRECTIVES->previous->next = 0;
            else
                NEXT_TO_REPLAY = 0;
        }
        if (NEXT_TO_REPLAY) {
            COLLECT_MACROS();
            READ_BUFFER = HEAP_ALLOC(BUFFER_SIZE);
            loaded = LOAD_STATE();
            HEAP_FREE(READ_BUFFER);
            if (loaded) {
                EMIT_DEPENDENCIES();
                RTL_CLOSE(HEADER_FILE);
                HEADER_FILE = -1;
                NEXT_TO_REPLAY = 0;
                LEFT_DIRECTIVES = JOIN_DIRECTIVES(UNMATCHED, LEFT_DIRECTIVES);
            } else if (HEADER_MODE != HEADERS_USE)
                NOTE_FILES = SAVE_PENDING = 1;
        }
        FREE_FILES();
        REPLAY_HEADER();
        TOKEN.kind = TOK_NONE;
    }
}

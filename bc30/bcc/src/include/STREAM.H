/* STREAM.H: the record of a stream of kept tokens and the marks between the tokens, for TOKSTRM.C and for precompiled headers */
#ifndef STREAM_H
#define STREAM_H

#define TOK_STREAM_NEXT_BLOCK 0x86
#define TOK_STREAM_ADD_LINE   0x87
#define TOK_STREAM_NEW_FILE   0x88
#define TOK_STREAM_NEXT_PART  0x89
#define TOK_STREAM_DECLARATION 0x8A

struct StreamBlock {
    struct StreamBlock far *next;
    byte data[1];
};
typedef struct StreamBlock far *BLOCK;

struct Stream {
    int line;                           /* 0h: where reading has come to */
    int file;
    unsigned block_size;                /* 4h */
    char w6[4];
    BLOCK first;                        /* Ah */
    BLOCK read_block;                   /* Eh */
    byte far *read_pointer;             /* 12h */
    unsigned read_end;                  /* 16h */
    BLOCK write_block;                  /* 18h */
    byte far *write_pointer;            /* 1Ch */
    unsigned write_end;                 /* 20h */
    unsigned long length;               /* 22h */
    char w26[8];
    byte used;                          /* 2Eh */
    byte kept;                          /* 2Fh: in the memory that goes into a precompiled header */
    int w30;
    byte being_read;                    /* 32h */
    byte being_written;
    int number;                         /* 34h */
    int previous;                       /* 36h: the one that was read before */
    struct Stream far *next_saved;      /* 38h */
};

#define STREAMS_COUNT   10
#ifndef TOKSTRM_C
extern struct Stream STREAMS[STREAMS_COUNT];            /* 654A */
#endif
/* a kept block of tokens in a precompiled header (TOKCONV.C): calls CONVERT for each address in RECORD, and returns how long it is */
int far pascal CONVERT_TOKENS(char far *record, void (far pascal *convert)(void far *far *pointer));       /* 16:01AE */
#endif

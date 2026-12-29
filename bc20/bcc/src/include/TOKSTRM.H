/* TOKSTRM.H: the declarations and record layouts of lexer/TOKSTRM.C. */
#ifndef TOKSTRM_H
#define TOKSTRM_H
#include "RTL.H"
#include "DATA.H"
#include "OVL.H"
struct TokenStream {
    unsigned int line,file,block;
    int index,cursor;
    unsigned int first;
};
struct StreamBlock { unsigned char data[510]; unsigned int next; };
union TokenValue { unsigned int name; long number; unsigned char real[10]; };
struct TokenRecord {
    unsigned int kind;
    unsigned char flags;
    unsigned int location[3];
    union TokenValue value;
};
extern unsigned int TOKEN_RECORD_STREAM; extern unsigned int CURRENT_TOKEN_VALUE; extern unsigned int SRCFILE_POOL_SEG;
extern unsigned int near REPLAY_STREAM_1[4];
extern struct TokenRecord CURRENT_TOKEN_RECORD,TOKEN_TYPE;
static void far pascal STREAM_PUT_BYTE(unsigned char,unsigned int);
static void far pascal STREAM_PUT_INT(int,unsigned int);
static void far pascal STREAM_PUT_LONG(long,unsigned int);
static void far pascal STREAM_PUT_REAL(struct TokenRecord far *,unsigned int);
static void far pascal STREAM_ENCODE_TOKEN(struct TokenRecord far *,unsigned int);
static unsigned char far pascal STREAM_GET_BYTE(unsigned int);
static int far pascal STREAM_GET_INT(unsigned int);
static long far pascal STREAM_GET_LONG(unsigned int);
static void far pascal STREAM_GET_REAL(unsigned char far *,unsigned int);
static void far pascal STREAM_DECODE_TOKEN(struct TokenRecord far *,unsigned int);
void far pascal STREAM_PUT_TOKEN(unsigned int,struct TokenRecord far *);
void far pascal STREAM_GET_TOKEN(unsigned int,struct TokenRecord far *);
/* bytes of a recorded stream besides the token codes */
#define STREAM_LINE       0x83   /* the difference to the last line follows */
#define STREAM_FILE       0x84   /* the serial number of the file follows */
#define STREAM_WIDE       0xFF   /* a number of its full size follows */
#define STREAM_BLOCK_DATA 510    /* bytes of data in a block of 512 */
#endif

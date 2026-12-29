/* target: CODE_6_RFILEIO */
/* opts: -mm -G -O -Z -p */
/* Role: run-time library. Entry points: CREATE_OUTPUT_FILE, BCC_OUTPUT_STRING, OUTPUT_CHAR,
   CLOSE_OUTPUT_FILE, DISCARD_OUTPUT_FILE. Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: BCC's one buffered output file.  It is used for the assembler
   output written by output/ASMTEXT.C and inlasm/ASMCODE.C and for the
   linker response file written by DRVLINK.  Only one such file is open at
   a time: OUTPUT_FILE_HANDLE is its DOS handle (-1 when none),
   OUTPUT_BUFFER_SEG the segment of a 4096-byte buffer taken from the far
   heap, and OUTPUT_BUFFER_FILL the number of bytes in the buffer.
   CREATE_OUTPUT_FILE creates the file and the buffer, OUTPUT_CHAR and
   BCC_OUTPUT_STRING add text and write each full buffer, CLOSE_OUTPUT_FILE
   writes the rest and closes, and DISCARD_OUTPUT_FILE (used by the Ctrl-C
   cleanup in RCTRL23.C) closes without writing and deletes the file.
   Things to know: a write error is fatal (REPORT_FATAL with
   MSG_ERROR_WRITING_OUTPUT); DISCARD_OUTPUT_FILE always deletes the file
   named by ASM_OUTPUT_PATH, whichever file is open; and SET_DEFAULT_OWNER_TAG
   stores HEAP_DEFAULT_OWNER_TAG (heap/OWNERTAG.C).  This is a
   tiny stand-in for stdio's fopen, fputc, fputs and fclose. */
#include <dos.h>
#include "DATA.H"
#include "HEAP.H"
#include "MSG.H"
extern unsigned int STRING_POOL_SEG;
extern unsigned char CURRENT_OWNER_TAG;
#ifdef IDE
/* the IDE's file functions, which also write to an editor window's text; see IDE.H */
extern int far pascal IDE_CREATE(unsigned int far *,unsigned int,int);
extern int far pascal IDE_WRITE(int,unsigned int far *,unsigned int,unsigned int);
#endif
extern int far pascal RTL_CREAT(char far *,unsigned int);
extern void far pascal POOL_INIT(unsigned int far *,unsigned int);
extern unsigned int far pascal FREE_HANDLE_BLOCK(unsigned int far *);
extern int far pascal RTL_WRITE(int,void far *,unsigned int);
extern int far pascal RTL_CLOSE(int);
extern int far pascal DELETE_FILE(char far *);
extern void far cdecl REPORT_FATAL(int,...);
void far pascal OUTPUT_CHAR(char value);
#define OUTPUT_BUFFER_SIZE 4096         /* bytes in the output buffer */
#ifdef IDE
#define WRITE_BUFFER(size) IDE_WRITE(OUTPUT_FILE_HANDLE,&OUTPUT_BUFFER_SEG,0,size)
#else
#define WRITE_BUFFER(size) RTL_WRITE(OUTPUT_FILE_HANDLE,MK_FP(OUTPUT_BUFFER_SEG,0),size)
#endif
/* Create name for writing and set up the 4096-byte buffer.  The buffer is
   allocated under CURRENT_OWNER_TAG: the default heap owner tag is
   switched for the POOL_INIT call and then put back.  Returns the handle,
   or -1 if the file could not be created (ASMTEXT and ASMCODE report that);
   the buffer is set up either way. */
int far pascal CREATE_OUTPUT_FILE(char far *name)
{
    unsigned int saved_tag;
#ifdef IDE
    unsigned int segment=FP_SEG(name);
    OUTPUT_FILE_HANDLE=IDE_CREATE(&segment,FP_OFF(name),0);
#else
    OUTPUT_FILE_HANDLE=RTL_CREAT(name,0);
#endif
    saved_tag=GET_DEFAULT_OWNER_TAG();
    SET_DEFAULT_OWNER_TAG(CURRENT_OWNER_TAG);
    POOL_INIT(&OUTPUT_BUFFER_SEG,OUTPUT_BUFFER_SIZE);
    SET_DEFAULT_OWNER_TAG(saved_tag);
    OUTPUT_BUFFER_FILL=0;
    return OUTPUT_FILE_HANDLE;
}
/* Write a NUL-terminated string to the output file (like fputs). */
void far pascal BCC_OUTPUT_STRING(char far *text)
{
    while(*text) OUTPUT_CHAR(*text++);
}
/* Store one character in the buffer (like fputc) and write the buffer to
   the file when it holds 4096 bytes.  A short write empties the buffer
   and reports a fatal error. */
void far pascal OUTPUT_CHAR(char value)
{
    ((char far *)MK_FP(OUTPUT_BUFFER_SEG,0))[OUTPUT_BUFFER_FILL]=value;
    ++OUTPUT_BUFFER_FILL;
    if(OUTPUT_BUFFER_FILL>=OUTPUT_BUFFER_SIZE) {
        if(WRITE_BUFFER(OUTPUT_BUFFER_SIZE)!=OUTPUT_BUFFER_SIZE) {
            OUTPUT_BUFFER_FILL=0;
            REPORT_FATAL(MSG_ERROR_WRITING_OUTPUT);
        }
        OUTPUT_BUFFER_FILL=0;
    }
}
/* Write what is left in the buffer, free the buffer, close the file and
   mark it closed.  A failed write is reported, fatally, only after the
   file has been closed.  Does nothing when no file is open. */
void far pascal CLOSE_OUTPUT_FILE(void)
{
    register int error;
    if(OUTPUT_FILE_HANDLE<0) return;
    if(OUTPUT_BUFFER_FILL) error=WRITE_BUFFER(OUTPUT_BUFFER_FILL)!=OUTPUT_BUFFER_FILL;
    else error=0;
    FREE_HANDLE_BLOCK(&OUTPUT_BUFFER_SEG);
    RTL_CLOSE(OUTPUT_FILE_HANDLE);
    OUTPUT_FILE_HANDLE=-1;
    if(error) REPORT_FATAL(MSG_ERROR_WRITING_OUTPUT);
}
/* Abandon the open output file: close it without writing the buffer,
   free the buffer and delete the file at ASM_OUTPUT_PATH (an offset in the
   string pool).  Used when compilation is interrupted. */
void far pascal DISCARD_OUTPUT_FILE(void)
{
    if(OUTPUT_FILE_HANDLE>=0) {
        RTL_CLOSE(OUTPUT_FILE_HANDLE);
        FREE_HANDLE_BLOCK(&OUTPUT_BUFFER_SEG);
        OUTPUT_FILE_HANDLE=-1;
        DELETE_FILE((char far *)MK_FP(STRING_POOL_SEG,ASM_OUTPUT_PATH));
    }
}

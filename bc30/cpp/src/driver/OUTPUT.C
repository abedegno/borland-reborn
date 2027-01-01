/* segment: 9 at 0000 */
/* in BCC: 18 at 0000 */
/* in the IDE: 163 at 0000 */
/* OUTPUT.C: the output file */
#include "TREES.H"
#include "CPP.H"
#include "DIAG.H"
#include "INPUT.H"
#include "MEMORY.H"
#include "RTL.H"

#define BUFFER_SIZE     0x1000

char far *OUTPUT_NAME;
char far *OUTPUT_BUFFER, far *OUTPUT_POINTER;
int OUTPUT_HANDLE = -1;

void far pascal OUTPUT_CHAR(byte c);
int far pascal RTL_CREAT(char far *name, int attributes);
unsigned far pascal RTL_WRITE(int handle, char far *buffer, unsigned length);
int far pascal DELETE_FILE(char far *name);

/* returns the handle, or -1 */
int far pascal CREATE_OUTPUT(char far *name)
{
    do
        OUTPUT_HANDLE = RTL_CREAT(name, 0);
    while (OUTPUT_HANDLE == -1 && RTL_ERRNO == ERR_TOO_MANY_FILES && CLOSE_OUTER_FILE());
    OUTPUT_POINTER = OUTPUT_BUFFER = HEAP_ALLOC(BUFFER_SIZE);
    return OUTPUT_HANDLE;
}

void far pascal OUTPUT_TEXT(char far *text)
{
    while (*text)
        OUTPUT_CHAR(*text++);
}

void far pascal OUTPUT_CHAR(byte c)
{
    *OUTPUT_POINTER = c;
    OUTPUT_POINTER++;
    if ((unsigned) OUTPUT_BUFFER + BUFFER_SIZE <= (unsigned) OUTPUT_POINTER) {
        if (RTL_WRITE(OUTPUT_HANDLE, OUTPUT_BUFFER, BUFFER_SIZE) != BUFFER_SIZE) {
            OUTPUT_POINTER = OUTPUT_BUFFER;
            REPORT_FATAL(MSG_WRITE_ERROR);
        }
        OUTPUT_POINTER = OUTPUT_BUFFER;
    }
}

void far pascal CLOSE_OUTPUT(void)
{
    register unsigned failed;

    if (OUTPUT_HANDLE >= 0) {
        failed = 0;
        if ((unsigned) OUTPUT_POINTER > (unsigned) OUTPUT_BUFFER) {
            failed = (unsigned) OUTPUT_POINTER - (unsigned) OUTPUT_BUFFER;
            failed = RTL_WRITE(OUTPUT_HANDLE, OUTPUT_BUFFER, failed) != failed;
        }
        HEAP_FREE(OUTPUT_BUFFER);
        RTL_CLOSE(OUTPUT_HANDLE);
        OUTPUT_HANDLE = -1;
        if (failed) {
            DELETE_FILE(OUTPUT_NAME);
            REPORT_FATAL(MSG_WRITE_ERROR);
        }
    }
}

/* closes the file and deletes it */
void far pascal DISCARD_OUTPUT(void)
{
    if (OUTPUT_HANDLE >= 0) {
        HEAP_FREE(OUTPUT_BUFFER);
        RTL_CLOSE(OUTPUT_HANDLE);
        OUTPUT_HANDLE = -1;
        DELETE_FILE(OUTPUT_NAME);
    }
}

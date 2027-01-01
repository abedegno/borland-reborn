/* in BCC: 49 at 00AA */
/* in the IDE: 124 at 0000 */
/* BACKINIT.C: start and end of the back end. Its tables are blocks of the memory library and belong to a job of their own, so they
   are all given back at once. */
#include "CODE.H"
#include "RTL.H"

char far pascal YOMNEWJOB(void);
void far pascal SETCURJOB(byte job);
void far pascal DISPOSEJOB(int job);
void far pascal YOMFORGETJOB(int job);
extern void (far pascal *FINISH_OUTPUT_HOOK)(void);             /* 8436 */
extern unsigned LAST_FILE_NUMBER;       /* 8102 */

#ifdef IDE
#define BACKEND_JOB     2               /* the IDE gives its parts fixed numbers, and frees only the memory */
#else
static int CURRENT_JOB, BACKEND_JOB;
#endif

/* clears the numbers that are counted in a file */
void far pascal CLEAR_BACKEND_COUNTERS(void)
{
    RTL_MEMSET(&LAST_FILE_NUMBER, 0, 0x4F);
}

/* the start of a file; FILE is for the output */
void far pascal START_BACKEND(char far *file)
{
#ifndef IDE
    CURRENT_JOB = YOMNEWJOB();
    BACKEND_JOB = YOMNEWJOB();
#endif
    SETCURJOB(BACKEND_JOB);
    INIT_TABLE(BLOCKS, 2);
    INIT_TABLE(BLOCK_DATA, 2);
    INIT_TABLE(BLOCK_INFOS, 2);
    INIT_TABLE(UNUSED_TABLE, 2);
    INIT_TABLE(OP_FLAG_WORDS, 2);
    INIT_TABLE(LEFT_OPERANDS, 2);
    INIT_TABLE(OP_REGISTERS, 2);
    INIT_TABLE(RIGHT_OPERANDS, 2);
    INIT_TABLE(OPCODES, 2);
    INIT_TABLE(STRING_POOL, 0);
    INIT_TABLE(LIVE_VALUES, 0);
    INIT_TABLE(REGISTER_HISTORY, 0);
    INIT_TABLE(LINE_NUMBERS, 0);
    INIT_TABLE(VARIABLES, 2);
    INIT_TABLE(TARGET_VARIABLES, 0);
    INIT_TABLE(LIVENESS, 0);
    INIT_TABLE(REGISTER_DATA, 0);
    INIT_TABLE(LOOP_DATA, 2);
    INIT_CODEGEN_POOLS(file);
}

/* the start of the program */
void far pascal INIT_BACKEND(void)
{
    SETCURJOB(0);
    INIT_TABLE(SOURCE_FILES, 2);
}

void far pascal END_BACKEND(void)
{
    DISPOSEBLOCK(&SOURCE_FILES);
}

/* the end of a file */
void far pascal FINISH_OUTPUT(int failed)
{
    if (failed)
        DISCARD_OUTPUT();
    else {
        FINISH_OUTPUT_HOOK();
        CLOSE_OUTPUT();
    }
    DISPOSEJOB(BACKEND_JOB);
#ifndef IDE
    YOMFORGETJOB(BACKEND_JOB);
    DISPOSEJOB(CURRENT_JOB);
    YOMFORGETJOB(CURRENT_JOB);
#endif
    RESET_TEMP_POOL();
}

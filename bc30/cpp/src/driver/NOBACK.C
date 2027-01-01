/* segment: 15 at 0000 */
/* NOBACK.C: what CPP.EXE has in place of the parts that only the compiler needs: precompiled headers, the table of the file names
   and the code generator. Most of it does nothing. */
#include "TREES.H"
#include "CPP.H"
#include "OPTIONS.H"

void far pascal CLOSE_OUTPUT(void);
void far pascal DISCARD_OUTPUT(void);

/* by operator, from EOP_EQ on */
static int SWAPPED_COMPARISONS[] = { EOP_EQ, EOP_NE, EOP_LT, EOP_GT, EOP_LE, EOP_GE };
static int OPPOSITE_COMPARISONS[] = { EOP_NE, EOP_EQ, EOP_LE, EOP_GE, EOP_LT, EOP_GT };

void far pascal DO_NOTHING_WITH(void far *unused)
{
}

void far pascal INIT_PRECOMPILED_HEADER(void)
{
}

void far pascal DO_NOTHING_WITH_BLOCK(void far *block)
{
    DO_NOTHING_WITH(block);
}

void far pascal END_PRECOMPILED_HEADER(void)
{
}

void far pascal FINISH_OUTPUT(int failed)
{
    if (failed)
        DISCARD_OUTPUT();
    else
        CLOSE_OUTPUT();
}

int far pascal SAME_NUMBER(int number)
{
    return number;
}

/* the compiler gives every file a number of its own */
int far pascal FILE_NUMBER(char far *name)
{
    return 1;
}

int far pascal SAME_FILE_NUMBER(int number)
{
    return number;
}

void far pascal FORGET_NUMBER(int number)
{
}

/* the operator for the operands the other way round */
int far pascal SWAP_COMPARISON(int op)
{
    return SWAPPED_COMPARISONS[op - EOP_EQ];
}

/* the operator that is true when this one is not */
int far pascal NEGATE_COMPARISON(int op)
{
    return OPPOSITE_COMPARISONS[op - EOP_EQ];
}

char far *far pascal FILE_NAME(int number)
{
    return "[fileIndexToName]";
}

void far pascal INIT_BACKEND(void)
{
}

void far pascal END_BACKEND(void)
{
}

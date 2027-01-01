/* in the IDE: 164 at 1391 */
/* opts: -K */
/* DEFAULTS.C: which warnings are on without an option, and how long pointers are. BCC.EXE has the first two in OPTIONS.C. */
#include "TREES.H"
#include "CPP.H"
#include "DIAG.H"
#include "OPTIONS.H"

void far pascal RESET_WARNINGS_TO_DEFAULT(void)
{
    register unsigned i;

    for (i = 0; i <= NUMBER_OF_WARNINGS - 1; i++)
        WARNING_ENABLED[i] = WARNINGS[i].on;
}

void far pascal SAVE_WARNINGS_AS_DEFAULT(void)
{
    register unsigned i;

    for (i = 0; i <= NUMBER_OF_WARNINGS - 1; i++)
        WARNINGS[i].on = WARNING_ENABLED[i];
}

/* from the memory model */
void far SET_MODEL_POINTER_SIZES(void)
{
    MODEL_FAR_DATA = MODELS[MEMORY_MODEL].far_data;
    MODEL_FAR_CODE = MODELS[MEMORY_MODEL].far_code;
}

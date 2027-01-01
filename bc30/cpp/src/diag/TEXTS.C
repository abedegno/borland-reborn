/* segment: 13 at 0000 */
/* in BCC: 16 at 0000 */
/* TEXTS.C: the texts of the program other than its messages, by number: TEXT_... of DIAG.H. Most are for the compiler. */
#include "TREES.H"
#include "CPP.H"
#include "DIAG.H"

extern char far *MEMBER_TEXTS[], far *MONTH_TEXTS[];

char near *TEXTS[] = {
    "true",
    "false",
    "command line",
    "configuration file",
    "static data member",
    "Constructor",
    "Destructor",
    "constructor",
    "destructor",
    "DDVT id",
    "non-inline function",
    "Constant",
    "Reference",
    "Delete array size",
    "Array bounds",
    "local destructors",
    "some if statements",
    "static variables",
    "aggregate initializers",
    "Subscripting",
    "Loaded pre-compiled headers.\n",
    "pragma directive",
    "Borland C++ Preprocessor Version ",
    " Copyright (c) 1991 Borland International\r\n",
    "\r\n\tAvailable memory %ld\r\n",
    "\nFATAL ERROR: GP FAULT\n",
    "*** %d errors in Compile ***\n",
    "Error",
    "Fatal",
    "Warning",
    " in function %s",
    (char near *) MEMBER_TEXTS,
    (char near *) MONTH_TEXTS,
    "Syntax is: CPP [ options ] file[s]     * = default; -x- = turn switch x off\r\n"
    "  -Ax     Disable extensions        -C      Allow nested comments\r\n"
    "  -Dxxx   Define macro              -Ixxx   Include files directory\r\n"
    "  -P    * Include source line info  -Uxxx   Undefine macro\r\n"
    "  -gnnn   Stop after N warnings     -innn   Maximum identifier length N\r\n"
    "  -jnnn   Stop after N errors       -mc     Compact model\r\n"
    "  -mh     Huge Model                -ml     Large Model\r\n"
    "  -mm     Medium Model              -ms   * Small Model\r\n"
    "  -mt     Tiny Model                -nxxx   Output file directory\r\n"
    "  -oxxx   Output file name          -p      Pascal calls\r\n"
    "  -w      Enable all warnings       -wxxx   Enable warning xxx\r\n"
    "  -w-xxx  Disable warning xxx\r\n"
};

char far *MEMBER_TEXTS[] = { "default constructor", "copy constructor", "default destructor", "operator=" };
char far *MONTH_TEXTS[] = { "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec" };

char far *far pascal GET_TEXT(byte number)
{
    return TEXTS[number];
}

/* one text of a list: the entry of TEXTS is a table of addresses */
char far *far pascal GET_LISTED_TEXT(byte list, int index)
{
    return ((char far *near *) TEXTS[list])[index];
}

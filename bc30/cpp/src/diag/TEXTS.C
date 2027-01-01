/* segment: 13 at 0000 */
/* in BCC: 2 at 418A */
/* in the IDE: 74 at 0000 */
/* opts in the IDE: -K -b- */
/* TEXTS.C: the texts of the program other than its messages, by number: TEXT_... of DIAG.H. Most are for the compiler. */
#include "TREES.H"
#include "CPP.H"
#include "DIAG.H"

extern char far *MEMBER_TEXTS[], far *MONTH_TEXTS[];

char near *TEXTS[] = {
    "true",
    "false",
#ifndef IDE
    "command line",
    "configuration file",
#endif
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
#ifdef IDE
    "pragma directive",
    "project override",
#else
    "Loaded pre-compiled headers.\n",
    "pragma directive",
#ifdef BCC
    "Borland C++  Version ",
#else
    "Borland C++ Preprocessor Version ",
#endif
    " Copyright (c) 1991 Borland International\r\n",
    "\r\n\tAvailable memory %ld\r\n",
    "\nFATAL ERROR: GP FAULT\n",
    "*** %d errors in Compile ***\n",
    "Error",
    "Fatal",
    "Warning",
#endif
    " in function %s",
    (char near *) MEMBER_TEXTS,
    (char near *) MONTH_TEXTS,
#ifndef IDE
#ifdef BCC
    "Syntax is: BCC [ options ] file[s]     * = default; -x- = turn switch x off\r\n"
    "  -1      80186/286 Instructions    -2      80286 Protected Mode Inst.\r\n"
    "  -Ax     Disable extensions        -B      Compile via assembly\r\n"
    "  -C      Allow nested comments     -Dxxx   Define macro\r\n"
    "  -Exxx   Alternate Assembler name  -G      Generate for speed\r\n"
    "  -Hxxx   Use pre-compiled headers  -Ixxx   Include files directory\r\n"
    "  -K      Default char is unsigned  -Lxxx   Libraries directory\r\n"
    "  -M      Generate link map         -N      Check stack overflow\r\n"
    "  -Ox     Optimizations             -P      Force C++ compile\r\n"
    "  -Qxxx   Memory usage control      -S      Produce assembly output\r\n"
    "  -Txxx   Set assembler option      -Uxxx   Undefine macro\r\n"
    "  -Vx     Virtual table control     -Wxxx   Create Windows application\r\n"
    "  -X      Suppress autodep. output  -Yx     Overlay control\r\n"
    "  -Z      Suppress register reloads -a      Generate word alignment\r\n"
    "  -b    * Treat enums as integers   -c      Compile only\r\n"
    "  -d      Merge duplicate strings   -exxx   Executable file name\r\n"
    "  -fxx    Floating point options    -gN     Stop after N warnings\r\n"
    "  -iN     Max. identifier length    -jN     Stop after N errors\r\n"
    "  -k      Standard stack frame      -lx     Set linker option\r\n"
    "  -mx     Set Memory Model          -nxxx   Output file directory\r\n"
    "  -oxxx   Object file name          -p      Pascal calls\r\n"
    "  -r    * Register variables        -u    * Underscores on externs\r\n"
    "  -v      Source level debugging    -wxxx   Warning control\r\n"
    "  -y      Produce line number info  -zxxx   Set segment names"
#else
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
#endif
#endif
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

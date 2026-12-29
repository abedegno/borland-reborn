/* BREAKS.H: breakpoints */
#ifndef BREAKS_H
#define BREAKS_H

struct breakpoint { int line; char other[15]; };
#define BREAKPOINTS	21		/* the table; a word of -1 is behind it */
extern struct breakpoint far *breakpoints;	/* DS:8D70 */

#endif

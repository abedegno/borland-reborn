/* target: HPRELFIX */
/* compiler: TC201 */
/* opts: -mm -G -O -Z -p -zCCODE2 */
/* link: -zCCODE2 puts the heap's files into one code segment. */
/* The same file as bcc's src/heap/HPRELFIX.C; compiled by Turbo C 2.01 (see CPPHEAP.H). */
/* Role: far-memory heap: UNFIX_NODE releases a fixed node through UNFIX_LOW_NODE or
   UNFIX_HIGH_NODE. */
/* Overview: used by RH_RELEASE_DESCRIPTOR when the node being freed is fixed
   (flag 8 or 10h): releases the fix at the right end.  Returns 1 when the
   node was the innermost block of its fixed region, so the region shrank and
   the node is now inside the movable area, else 0 (it stays a hole in the
   fixed region). */
#include "CPPHEAP.H"
#include "HEAPNODE.H"
extern unsigned int near pascal UNFIX_LOW_NODE(HeapNode near *node);
extern unsigned int near pascal UNFIX_HIGH_NODE(HeapNode near *node);
/* link: UNFIX_NODE is not static here: other files call it (CPP.EXE has no overlay stubs to reach a static). */
unsigned int near pascal UNFIX_NODE(HeapNode near *node)
{
    if(node->flags&NODE_FIXED_LOW)
        return UNFIX_LOW_NODE(node);
    else
        return UNFIX_HIGH_NODE(node);
}

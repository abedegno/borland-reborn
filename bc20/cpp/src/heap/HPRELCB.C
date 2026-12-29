/* target: HPRELCB */
/* compiler: TC201 */
/* opts: -mm -G -O -Z -p -zCCODE2 */
/* link: -zCCODE2 puts the heap's files into one code segment. */
/* The same file as bcc's src/heap/HPRELCB.C; compiled by Turbo C 2.01 (see CPPHEAP.H). */
/* Role: far-memory heap: RELEASE_DISCARDED_NODE, a release callback that unlinks a
   pool node and returns 0. Entry points: RELEASE_DISCARDED_NODE (the name is
   BCC's). */
/* Overview: the null bank's release hook (release_node, installed by
   INIT_DISCARD_BANK; bank 4 in CPP.EXE, BCC's bank 5): a node there has no
   memory, so releasing it only takes it out of the chain and returns its
   descriptor (UNLINK_HEAP_NODE, RRETNDES.C). */
struct PoolNode;
extern void near pascal UNLINK_HEAP_NODE(struct PoolNode near *);
unsigned int near pascal RELEASE_DISCARDED_NODE(struct PoolNode near *node)   /* Null bank release hook: unlinks the node and frees its descriptor, then returns 0. */
{
    UNLINK_HEAP_NODE(node);
    return 0;
}

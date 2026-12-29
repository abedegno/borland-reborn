/* target: TL_HPRELCB */
/* opts: -mm -G -O -Z -p -zCCODE2 */
/* Role: far-memory heap: RELEASE_DISCARDED_NODE, a release callback that unlinks a
   pool node and returns 0. Entry points: RELEASE_DISCARDED_NODE. */
/* Overview: bank 4's release hook (release_node): a bank-4 node has no memory, so
   releasing it only takes it out of the chain and returns its descriptor
   (RRETNDES, which callers name RRETNDES). */
struct PoolNode;
extern void near pascal RRETNDES(struct PoolNode near *);
unsigned int near pascal RELEASE_DISCARDED_NODE(struct PoolNode near *node)
{
    RRETNDES(node);
    return 0;
}

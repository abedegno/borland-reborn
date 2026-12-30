/* target: CODE_2_R19EC */
/* opts: -mm -G -O -Z -p */
/* compiler101: TC201 */
/* opts101: -a -mm -G -O -Z -p -k */
/* Role: far-memory heap: RELEASE_DISCARDED_NODE, a release callback that unlinks a
   pool node and returns 0. Entry points: RELEASE_DISCARDED_NODE. Map of all sources:
   docs/SOURCE-MAP.md. */
/* Overview: bank 5's release hook (release_node): a bank-5 node has no memory, so
   releasing it only takes it out of the chain and returns its descriptor
   (RRETNDES, which callers name UNLINK_HEAP_NODE). */
struct PoolNode;
extern void near pascal UNLINK_HEAP_NODE(struct PoolNode near *);
unsigned int near pascal RELEASE_DISCARDED_NODE(struct PoolNode near *node)   /* Bank 5's release hook: unlinks node and returns its descriptor; returns 0. */
{
    UNLINK_HEAP_NODE(node);
    return 0;
}

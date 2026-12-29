/* target: PM_HPGATHLO */
/* opts: -mm -G -O -Z -p -r- -1 */
/* Role: far-memory heap: GATHER_FREE_AT_LOW_END moves nodes to collect a free block of the
   needed size at the low end of the heap. Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: the mirror of GATHER_FREE_AT_HIGH_END: from start walking up
   toward stop it adds up free space until needed units are found, then
   slides the used blocks in that span up (move_node_higher) and makes one free
   node at the low end of the span, at start's old key.  Returns it when big
   enough, else 0.  Used by ALLOC_FIXED_LOW and RESIZE_NODE. */
/* Protected mode: key, size, needed and the running space total are 32-bit byte
   counts (HeapNode.key/size are unsigned long), so space and key are kept as
   unsigned long locals and the move callback takes a 32-bit key. */
#include "RHHEAP.H"
#include "HEAPNODE.H"
extern void near pascal RHUNLINK(HeapNode near *node);
struct PoolNode;
extern void near pascal UNLINK_HEAP_NODE(struct PoolNode near *node);
extern HeapNode near * near pascal RNEWNODE(void);
extern void near pascal RHLINK(HeapNode near *after,HeapNode near *node);
extern void near pascal ADD_FREE_NODE(HeapNode near *node);
static HeapNode near * near pascal GATHER_FREE_AT_LOW_END(unsigned long needed,
    HeapNode near *start,HeapNode near *stop)
{
    HeapNode near *cursor=start;
    unsigned long space=0;
    while(cursor!=stop && space<needed) {
        if(cursor->flags&NODE_FREE)
            space+=cursor->size;
        cursor=cursor->next;
    }
    if(space) {
        unsigned long key=cursor->key;
        HeapNode near *before=cursor;
        ACTIVE_HEAP.head=ACTIVE_HEAP.head->previous;
        while(before!=start) {
            before=cursor->previous;
            if(before->flags&NODE_FREE) {
                RHUNLINK(before);
                UNLINK_HEAP_NODE((struct PoolNode near *)before);
            } else {
                key-=before->size;
                if(before->key!=key)
                    ACTIVE_HEAP.move_node_higher(before,key);
                cursor=before;
            }
        }
        RHLINK(cursor->previous,RNEWNODE());
        cursor=cursor->previous;
        cursor->size=space;
        cursor->key=key-space;
        ADD_FREE_NODE(cursor);
        ACTIVE_HEAP.current=cursor;
        ACTIVE_HEAP.free_cursor=cursor;
        ACTIVE_HEAP.head=ACTIVE_HEAP.head->next;
    }
    if(space<needed)
        return 0;
    return cursor;
}

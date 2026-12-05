/* target: TL_RNOOPS */
/* opts: -mm -G -O -Z -p */
/* Role: far-memory heap: the empty bank's do-nothing hooks. Entry points:
   BANK5_NOOP_NODE_HOOK, BANK5_NOOP_REQUEST_HOOK. */
/* Overview: bank 4's empty hooks (installed by INIT_NULL_BANK): bank 4 has
   no memory, so writing a block into it, reading it out, moving it and
   finding free space there do nothing. */
/* Protected mode (TLINKX.OVY): BCCX.OVY's source, as TLINK.EXE's but with
   32-bit arguments: the node hooks take a near node plus a 32-bit key
   (ret 6) and the request hook one 32-bit request (ret 4); TLINK.EXE's real-mode
   hooks take words (ret 4 / ret 2).  The bank's paths do not consume an AX
   result. */
struct HeapNode;
void near pascal BANK5_NOOP_NODE_HOOK(struct HeapNode near *node,unsigned long value)
{
}
void near pascal BANK5_NOOP_REQUEST_HOOK(unsigned long request)
{
}

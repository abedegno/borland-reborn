/* target: CODE_2_RNOOPS */
/* opts: -mm -G -O -Z -p */
/* compiler101: TC201 */
/* opts101: -a -mm -G -O -Z -p -k -B */
/* Role: far-memory heap: the empty bank's do-nothing hooks. Entry points:
   DISCARD_BANK_NO_MOVE, DISCARD_BANK_NO_SPACE. Map of all sources: docs/SOURCE-MAP.md. */
/* Overview: bank 5's empty hooks (installed by INIT_DISCARD_BANK): bank 5 has
   no memory, so writing a block into it, reading it out, moving it and
   finding free space there do nothing. */
/* Bank5 callbacks: slot28h/2Ah/2Ch use a near node plus a WORD;
   slot26h uses one WORD. The bank5 paths do not consume an AX result. */
struct HeapNode;
void near pascal DISCARD_BANK_NO_MOVE(struct HeapNode near *node,unsigned int value)   /* Bank 5's write, read and move hooks: does nothing. */
{
}
void near pascal DISCARD_BANK_NO_SPACE(unsigned int request)   /* Bank 5's find-free-space hook: does nothing. */
{
}

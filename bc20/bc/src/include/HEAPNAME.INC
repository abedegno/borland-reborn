; HEAPNAME.INC: functions of the heap (bcc/src/heap) that have another name in 3.0
ifdef	BC30
POOL_INIT		equ	<NEWBLOCK>
RESIZE_POOL_BLOCK	equ	<SETBLOCKSIZE>
FREE_HANDLE_BLOCK	equ	<DISPOSEBLOCK>
FIX_HEAP_NODE_LOW	equ	<LOCKBLOCK>
endif

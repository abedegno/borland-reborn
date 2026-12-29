; The numbers of the messages in M4's table (TMSG_SEG), which TRACE_MESSAGE prints for the driver
; and, through RQ_TRACE, for the kernel. The kernel is "Hummingboard" and the driver "base" in the
; older texts.
TM_PAGING_REQUIRED	equ	1	; Paging must be enabled
TM_NO_A20	equ	2	; Cannot enable A20
TM_OBSOLETE_PARAMETER	equ	3	; %s parameter obsolete, ignored
TM_BAD_MONITOR	equ	4	; Unrecognized monitor type
TM_VALUE_NEEDED	equ	5	; Need value for %s parameter
TM_HEX_TOO_BIG	equ	6	; Hex value too big for %s parameter
TM_DECIMAL_TOO_BIG	equ	7	; Decimal value too big for %s parameter
TM_CANNOT_OPEN_FILE	equ	8	; Unable to open file %s
TM_INVALID_VALUE	equ	9	; Invalid value for %s parameter
TM_BAD_PARAMETER	equ	0Ah	; Bad parameter: %s
TM_BAD_DIGIT	equ	0Bh	; Invalid character in value for %s parameter
TM_NO_GDT_SELECTOR	equ	0Ch	; No GDT selectors available
TM_AMBIGUOUS_KEYWORD	equ	0Dh	; Ambiguous abbreviation -- choices are:
TM_NOT_INSTALLED	equ	0Eh	; Kernel not installed
TM_INIT_FAILED	equ	0Fh	; Failed to initialize kernel
TM_PARAMETER_ERROR	equ	10h	; Error processing parameters, no action taken
TM_INSTALLED	equ	11h	; Kernel installed
TM_REMOVED	equ	12h	; Kernel removed
TM_ALREADY_INSTALLED	equ	13h	; Kernel already installed -- please remove and reinstall
TM_TRACE_BUFFER_EXISTS	equ	14h	; Trace buffer already allocated
TM_VECTOR_ACCESS	equ	15h	; Application accesses vector %x
TM_ENVIRONMENT_TRUNCATED	equ	16h	; Environment too large to copy; truncated
TM_NO_BASE_PACKET	equ	17h	; Failed to get base packet
TM_BAD_PACKET_DATA	equ	18h	; Packet contains bad data: %x
TM_INVALID_PACKET	equ	19h	; Packet is invalid: %x
TM_TEST_PACKET	equ	1Ah	; Received test packet
TM_BAD_DOS_PACKET	equ	1Bh	; Base received bad DOS packet
TM_COPY_FROM_BASE	equ	1Ch	; Error in copy (base to packet)
TM_COPY_IN_BASE	equ	1Dh	; Error in copy (base to base)
TM_KERNEL_QUEUE_LEFT	equ	1Eh	; Hummingboard queue not empty
TM_BASE_QUEUE_LEFT	equ	1Fh	; Base queue not empty
TM_UNLOCK_ERROR	equ	20h	; Error while unlocking communication area
TM_NO_FREE_PACKET	equ	21h	; Communication resources exhausted
TM_BUFFER_TOO_LARGE	equ	22h	; Comm data buffer is too large: %x
TM_UNEXPECTED_PACKET	equ	23h	; Packet not expected
TM_NESTED_INTERRUPT	equ	24h	; Nested interrupt failure
TM_SPURIOUS_DEBUG	equ	25h	; Detected spurious debug exception at %x%x
TM_STRAY_IRET	equ	26h	; IRET not inside interrupt
TM_UNSUPPORTED_SERVICE	equ	27h	; Application requested an unsupported service
TM_UNSUPPORTED_DOS	equ	28h	; Unsupported DOS function requested: %x
TM_UNSUPPORTED_SERVICE_AT	equ	29h	; Unsupported service requested: %x%xat %x%x
TM_FCB_RECORD_TOO_BIG	equ	2Ah	; FCB I/O function has record size above 4kb
TM_NO_SETVEC	equ	2Bh	; Protected mode SETVEC not supported
TM_NO_VECTOR_ACCESS	equ	2Ch	; Cannot access vector
TM_UNSUPPORTED_DISK	equ	2Dh	; Unsupported diskette call: %x
TM_V86_ONLY	equ	2Eh	; Function is only supported for V86 tasks
TM_DISK_IO_TOO_LONG	equ	2Fh	; Attempted diskette I/O of more than 8 sectors
TM_PROGRAM_READ_ERROR	equ	30h	; Error reading program file
TM_PROGRAM_LENGTH_ERROR	equ	31h	; Data length error reading program file
TM_NO_LDT_ENTRY	equ	32h	; No local descriptors available
TM_NO_ENVIRONMENT_MEMORY	equ	33h	; No memory available for environment block
TM_SEGMENT_BASE_TOO_LOW	equ	34h	; Base of 1st segment must be at least 100h
TM_NO_LOAD_MEMORY	equ	35h	; Insufficient memory to load program
TM_ALIAS_BEFORE_SEGMENT	equ	36h	; True segment required before alias
TM_SEGMENT_TABLE_ERROR	equ	37h	; Error reading segment table of program
TM_USE32_SEGMENT	equ	38h	; program contains USE32 segment
TM_PROTECTION_VIOLATION	equ	39h	; Protection violation: %x%x%x
TM_NO_PROTECTED_MODE	equ	3Ah	; This release does not support protected mode
TM_IOCTL_TOO_LARGE	equ	3Bh	; IOCTL call with data size above 4kb
TM_BAD_FILE_FORMAT	equ	3Ch	; Bad file format
TM_CONTROL_TASK_FAILED	equ	3Dh	; Control task initialization failure
TM_SIGNAL_TASK_FAILED	equ	3Eh	; Signal task initialization failure
TM_V86_BLOCKS_CORRUPT	equ	3Fh	; V86 memory blocks have been corrupted
TM_NO_SYSTEM_HEAP	equ	40h	; Unable to create system heap
TM_LINEAR_SPACE_FULL	equ	41h	; System linear address space exhausted
TM_BAD_BASE_CALL	equ	42h	; Bad base call
TM_OUT_OF_MEMORY	equ	43h	; Ran out of memory
TM_RELEASE_FAILED	equ	44h	; Unable to release memory blocks
TM_LDT_TOO_LARGE	equ	45h	; Local descriptor table too large
TM_TOO_MANY_TASKS	equ	46h	; Maximum number of tasks exceeded
TM_BIOS_TABLE_ACCESS	equ	47h	; Cannot access BIOS table: %x
TM_VECTOR_READ	equ	48h	; Cannot read vector %x (from address %x%x)
TM_NO_ALIAS	equ	49h	; Unable to find alias for selector %x
TM_BAD_RELOC_SEGMENT	equ	4Ah	; Bad segment in relocation entry: %x
TM_BAD_RELOC_KEY	equ	4Bh	; Reloc entry %x %x points to bad key: %x
TM_BAD_EXTENDED_REQUEST	equ	4Ch	; Invalid extended memory request
TM_NO_SELECTOR	equ	4Dh	; Unable to allocate selector
TM_TASK_START_FAILED	equ	4Eh	; Failed to start task
TM_BASE_BASE_COMPARE	equ	4Fh	; Attempted base/base compare
TM_BAD_SELECTOR	equ	50h	; Bad selector: %x
TM_MOVE_OUT_OF_RANGE	equ	51h	; Move out of range
TM_REMOTE_CALL_ERROR	equ	52h	; Error in remote call
TM_CANNOT_CONTINUE	equ	53h	; Kernel cannot continue
TM_NO_PACKET_SENT	equ	54h	; No packet was sent
TM_HEAP_CORRUPT	equ	55h	; System heap blocks have been corrupted
TM_DOUBLE_FREE	equ	56h	; Freeing an already freed system heap block
TM_CANNOT_REMOVE	equ	57h	; Cannot remove kernel. Another program has been installed on 
TM_TABLE_NOT_MAPPED	equ	58h	; Table is not mapped to the base processor
TM_NO_VCPI_MEMORY	equ	59h	; No memory available from VCPI (QEMM/386max)
TM_UNKNOWN_MACHINE	equ	5Ah	; Unknown machine - Please run TKINST to customize TKERNEL for
TM_NO_EXTENDED_MEMORY	equ	5Bh	; No extended memory available, using real memory
TM_NO_RELIABLE_FPU	equ	5Ch	; Numeric co-processor unreliable because it is reset during r
TM_BAD_MEMORY_MANAGER	equ	5Dh	; Machine is running incompatible expanded memory manager
TM_MEMORY_SIZE_UNKNOWN	equ	5Eh	; Cannot determine memory size
TM_EXCEPTION_FATAL	equ	5Fh	; Cannot recover from exception

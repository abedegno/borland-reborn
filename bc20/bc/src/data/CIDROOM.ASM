; /* target: seg385 */
; /* place: _BSS DS:A05E */
; /* opts: /mu */
; In BCX.OVY the free memory before a program is loaded (PROGRESS.C, DEBUGRUN.C) stands in front of MENU.C's data; in BC.EXE it is
; LOADPROG.ASM's. Which source has it here is not known
DGROUP	group	_BSS
_BSS	segment word public 'BSS'
	public	programRoom
programRoom	dd	?
_BSS	ends
	end

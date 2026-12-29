; SEGORDER.ASM: the resident code segments of BCCX.OVY, declared empty in the order of the image.
; TLINK lays segments out in the order in which it first meets them, and this file is linked first.  Each segment
; has a code descriptor of its own (tools/bccx_ovy.py); its name is F and its first paragraph's address in the image.
	.286p
F00000	segment byte public 'CODE'
F00000	ends
F00410	segment byte public 'CODE'
F00410	ends
F00940	segment byte public 'CODE'
F00940	ends
F05BB0	segment byte public 'CODE'
F05BB0	ends
F05C90	segment byte public 'CODE'
F05C90	ends
F05E60	segment byte public 'CODE'
F05E60	ends
F06030	segment byte public 'CODE'
F06030	ends
F06180	segment byte public 'CODE'
F06180	ends
F07960	segment byte public 'CODE'
F07960	ends
F09910	segment byte public 'CODE'
F09910	ends
F09FB0	segment byte public 'CODE'
F09FB0	ends
F0A020	segment byte public 'CODE'
F0A020	ends
F0A1F0	segment byte public 'CODE'
F0A1F0	ends
F0A3B0	segment byte public 'CODE'
F0A3B0	ends
F0A430	segment byte public 'CODE'
F0A430	ends
F0A550	segment byte public 'CODE'
F0A550	ends
F0A600	segment byte public 'CODE'
F0A600	ends
F0A660	segment byte public 'CODE'
F0A660	ends
F0A680	segment byte public 'CODE'
F0A680	ends
F0A930	segment byte public 'CODE'
F0A930	ends
F0A9A0	segment byte public 'CODE'
F0A9A0	ends
F0A9D0	segment byte public 'CODE'
F0A9D0	ends
F0A9F0	segment byte public 'CODE'
F0A9F0	ends
F0AA10	segment byte public 'CODE'
F0AA10	ends
F0AA70	segment byte public 'CODE'
F0AA70	ends
F0AAC0	segment byte public 'CODE'
F0AAC0	ends
F0AAF0	segment byte public 'CODE'
F0AAF0	ends
F0AB80	segment byte public 'CODE'
F0AB80	ends
F0ABB0	segment byte public 'CODE'
F0ABB0	ends
F0ABD0	segment byte public 'CODE'
F0ABD0	ends
F0ABF0	segment byte public 'CODE'
F0ABF0	ends
F0AC10	segment byte public 'CODE'
F0AC10	ends
F0AC90	segment byte public 'CODE'
F0AC90	ends
F0ACB0	segment byte public 'CODE'
F0ACB0	ends
F0AD20	segment byte public 'CODE'
F0AD20	ends
F0AD30	segment byte public 'CODE'
F0AD30	ends
F0AD80	segment byte public 'CODE'
F0AD80	ends
F0ADA0	segment byte public 'CODE'
F0ADA0	ends
F0ADC0	segment byte public 'CODE'
F0ADC0	ends
F0B050	segment byte public 'CODE'
F0B050	ends
F0B130	segment byte public 'CODE'
F0B130	ends
F0B160	segment byte public 'CODE'
F0B160	ends
F0B280	segment byte public 'CODE'
F0B280	ends
F0B300	segment byte public 'CODE'
F0B300	ends
F0B350	segment byte public 'CODE'
F0B350	ends
	end

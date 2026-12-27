; For 0 to 5 octaves: 0, the edge (p8, p17), the way from the middle of the
; whole cycle to that of the copy (the low byte of p3, p12), half its length
; (p2, p11).
wave_octave_words:
	dc.b	0,$7f,$00,$40
	dc.b	0,$7e,$60,$20
	dc.b	0,$7c,$90,$10
	dc.b	0,$78,$a8,$08
	dc.b	0,$70,$b4,$04
	dc.b	0,$60,$ba,$02

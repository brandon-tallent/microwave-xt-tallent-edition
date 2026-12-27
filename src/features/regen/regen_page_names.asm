; Regen envelopes: the [Envelopes] page's caption, title and parameter names
; (features/region_mw1.asm).

regen_attack_name:
	dc.b	"Atk Curve",0
regen_decay_name:
	dc.b	"Dec Curve",0
regen_page_caption:
	dc.b	"Atk Curve|Dec Curve",0
regen_page_title:
	dc.b	"[Envelopes]",0
	if	(*-regen_attack_name)&1
	dc.b	0
	endif

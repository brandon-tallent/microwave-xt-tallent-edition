; Regen envelopes: the two curves on the panel (features/region_modpages.asm).

regen_display:
	cmpi.b	#ENV_CURVE_FORMAT,d1
	beq.b	regen_display_curve
	jmp	ui_display_case_default.l
regen_display_curve:
	eori.w	#ENV_CURVE_SIGN,d3
	jmp	ui_display_case_signed_centered.l

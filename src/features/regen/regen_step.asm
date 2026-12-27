; Regen envelopes: a dial's step of a curve (features/region_lookup.asm).

regen_page_step:
	move.b	UI_PARAMETER_METADATA_STEP_OFFSET(a3),d0
	ext.w	d0
	cmpi.b	#ENV_CURVE_FORMAT,UI_PARAMETER_METADATA_DISPLAY_ID_OFFSET(a3)
	bne.b	regen_step_done
	eori.b	#ENV_CURVE_SIGN,d1
	add.w	d4,d1
	moveq	#ENV_CURVE_LAST,d0
	cmp.w	d0,d1
	bls.b	regen_step_store
	spl	d1
	and.w	d0,d1
regen_step_store:
	eori.b	#ENV_CURVE_SIGN,d1
	moveq	#0,d0
regen_step_done:
	rts

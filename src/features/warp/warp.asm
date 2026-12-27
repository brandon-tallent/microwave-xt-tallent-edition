; Warp: each oscillator's read position through its wave, reshaped per Sound
; (Osc1 bytes $15/$14, Osc2 $20/$17: mode and amount).

warp_display:
	movea.l	d2,a0
	lea	warp_mode_names.l,a1
	move.w	d3,d0
	cmpi.w	#WARP_MODE_LAST,d0
	bls.b	warp_display_known
	moveq	#WARP_MODE_OFF,d0
warp_display_known:
	mulu.w	#WARP_MODE_NAME_CHARS,d0
	adda.w	d0,a1
	moveq	#WARP_MODE_NAME_CHARS-1,d0
warp_display_char:
	move.b	(a1)+,(a0)+
	dbf	d0,warp_display_char
	jmp	ui_dispatch_display_parameter_return.l

warp_amount_display:
	moveq	#SOUND_WARP1_MODE,d0
	cmpi.b	#WARP1_AMOUNT_FORMAT,d1
	beq.b	warp_amount_display_mode
	moveq	#SOUND_WARP2_MODE,d0
	cmpi.b	#WARP2_AMOUNT_FORMAT,d1
	bne.b	warp_amount_display_plain
warp_amount_display_mode:
	movem.l	d0/d2,-(sp)
	jsr	ui_get_edited_sound.l
	movea.l	d0,a0
	movem.l	(sp)+,d0/d2
	move.b	(a0,d0.w),d0
	cmpi.b	#WARP_MODE_BEND_PLUS_MINUS,d0
	beq.b	warp_amount_display_signed
	cmpi.b	#WARP_MODE_ASYM_PLUS_MINUS,d0
	bne.b	warp_amount_display_plain
warp_amount_display_signed:
	jmp	ui_display_case_signed_centered.l
warp_amount_display_plain:
	jmp	regen_display.l

warp_page_install:
	; The [Warp] page's handler (edition_osc_pages), called after the stock slot
	; callbacks are installed: the mode fields, slots 0 and 2, adjust through
	; warp_mode_adjust.
	lea	warp_mode_adjust.l,a0
	move.l	a0,UI_PARAMETER_CALLBACK_0.l
	move.l	a0,UI_PARAMETER_CALLBACK_2.l
	rts

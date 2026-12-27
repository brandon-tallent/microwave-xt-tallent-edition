; ---- Filter 1 ----
frame_filter1_type_past:
	; A type past the last (a controller can store one) plays as the type of its
	; low four bits, but without the code those that have some.
	moveq	#F1_TYPE_SELECTOR_MASK,d2
	and.l	d2,d1
	lea	(filter1_types.l,d1.w*8),a0
	move.l	(a0)+,d5
	bpl.b	frame_filter1_type_ready
	cmpi.w	#F1_TYPE_WAVESHAPER,d1
	beq.b	frame_filter1_waveshaper
	moveq	#0,d5
	bra.b	frame_filter1_type_ready
frame_filter1_waveshaper:
	move.w	FRAME_SUM_F1_EXTRA(a4),d2
	cmpi.w	#CONTROL_7BIT_MAX,d2
	bls.b	frame_filter1_shape
	tst.w	d2
	spl	d2
	andi.w	#CONTROL_7BIT_MAX,d2
frame_filter1_shape:
	lsl.w	#7,d2
	move.b	#F1_SHAPER_COMMAND_LOW_BYTE,d2
	moveq	#VOICE_SELECTOR_PACK_BIAS,d5
	add.b	VOICE_RECORD_SELECTOR_LOW(a3),d5
	swap	d5
	lsr.l	#WAVE_SELECTOR_WORD_SHIFT,d5
	add.w	d2,d5
	add.l	d5,d5
	addq.w	#1,d5
frame_filter1_type_ready:
	jmp	frame_filter1_level.l
frame_filter1_dual:
	cmp.l	d6,d0
	bls.b	frame_filter1_dual_extra
	jsr	frame_filter1_extra_end.l
frame_filter1_dual_extra:
	lsr.l	#Q16_TO_Q8_SHIFT,d0
	tblu.l	(filter1_curve_table).l,d0
	jmp	frame_filter1_own_words.l
frame_filter1_fm:
	; The low byte is the address of the voice's Osc2 sample.
	cmp.l	d6,d0
	bls.b	frame_filter1_fm_extra
	jsr	frame_filter1_extra_end.l
frame_filter1_fm_extra:
	move.w	dsp_voice_row_index.w,d1
	add.w	d1,d1
	addi.b	#FM_FILTER_OSC2_SAMPLE_BASE,d1
	move.b	d1,d0
	jmp	frame_filter1_own_words.l

; ---- X-Mod on Board #1 (features/xmod/xmod_frame.asm) ----
xmod_frame_board1:
	; Board #1 gets v2.33's frame, which plays FM and ends at p28.
	lsr.l	#Q16_TO_Q8_SHIFT,d0
	move.w	d0,d1
	mulu.w	d0,d0
	swap	d0
	mulu.w	d1,d0
	lsr.l	#8,d0
	move.l	d0,(a6)
	move.l	SOUND_MIX_NOISE(a4),d0
	clr.w	d0
	move.l	d0,(a6)
	jmp	voice_frame_end.l

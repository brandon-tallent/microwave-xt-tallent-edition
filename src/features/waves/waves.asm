; Waves: a slot's wavetable goes to the DSPs behind the music.

waves_give_way:
	tst.b	WAVES_PENDING.w
	beq.w	waves_give_way_return
	moveq	#0,d2
	move.b	WAVES_SLOT.w,d2
	cmp.w	d1,d2
	beq.b	waves_give_way_drop
	; A block that something still plays or will play gets the rest of its waves
	; first: each Instrument's, that of the Sound that is chosen, and in Sound
	; mode those of the Sounds before it until their last voice is silent.
	movem.l	d0-d1/a0,-(sp)
	tst.w	MULTI_MODE_FLAG.w
	bne.b	waves_give_way_finish
	jsr	ui_get_edited_sound.l
	movea.l	d0,a1
	moveq	#OSC2_TABLE_SLOT_MASK,d3
	and.w	SOUND_SELECTOR_WORD(a1),d3
	cmp.w	d2,d3
	beq.b	waves_give_way_finish
	lea	VOICE_TABLE_BASE.w,a1
	move.w	VOICE_COUNT.w,d4
	subq.w	#1,d4
waves_give_way_voice:
	; The partner block (features/osc2_table) counts as the slot's own.
	move.b	VOICE_RECORD_SELECTOR_LOW(a1),d3
	eor.b	d2,d3
	andi.b	#OSC2_TABLE_SLOT_MASK-OSC2_TABLE_PARTNER_FLIP,d3
	bne.b	waves_give_way_next_voice
	tst.w	VOICE_AMP_ENVELOPE(a1)
	bne.b	waves_give_way_finish
	cmpi.b	#ENV_STAGE_RELEASE,VOICE_AMP_ENV_STAGE(a1)
	bhi.b	waves_give_way_finish
waves_give_way_next_voice:
	lea	VOICE_RECORD_STRIDE(a1),a1
	dbra	d4,waves_give_way_voice
	lea	UI_SLOT_LOADED_WAVETABLES.w,a1
	move.w	#UI_SLOT_WAVETABLE_NONE,(a1,d2.w*2)
	bra.b	waves_give_way_known
waves_give_way_finish:
	bsr.b	waves_next
	tst.b	WAVES_PENDING.w
	bne.b	waves_give_way_finish
waves_give_way_known:
	movem.l	(sp)+,d0-d1/a0
waves_give_way_drop:
	clr.b	WAVES_PENDING.w
waves_give_way_return:
	rts

	if	*>WAVES_TRUE_PWM_ADDRESS
	error	"The waves overflow into platform_build_true_pwm_wavetable"
	endif
	if	*<WAVES_TRUE_PWM_ADDRESS
	dc.b	[WAVES_TRUE_PWM_ADDRESS-*]$ff
	endif

platform_build_true_pwm_wavetable:
	; SYNTH_LOAD_SLOT_WAVETABLE calls this for wavetable 065 instead of a
	; builder.
	lea	SYNTH_RAM_WAVE_STATE.l,a4
	jsr	SYNTH_FILL_TRIANGLE_ROW.l
	jsr	SYNTH_FILL_SQUARE_ROW.l

waves_start:
	move.b	d1,WAVES_SLOT.w
	move.b	#WAVE_LAST,WAVES_CURSOR.w
	moveq	#-1,d0
	move.l	d0,WAVES_TODO.w
	move.l	d0,WAVES_TODO+4.w
	moveq	#0,d0
	bset	d1,d0
	move.b	d0,WAVES_PENDING.w
	rts

waves_service:
	; Changes D0, D1, A0 and A1.
	tst.b	WAVES_PENDING.w
	beq.b	waves_give_way_return
	bsr.b	waves_next
	tst.b	WAVES_PENDING.w
	bne.b	waves_give_way_return
	jmp	osc2_table_poll.l

waves_next:
	; Sends the next missing wave; without one the table is there.
	moveq	#0,d0
	move.b	WAVES_CURSOR.w,d0
waves_next_test:
	bsr.b	waves_take
	bne.b	waves_next_send
	dbra	d0,waves_next_test
	clr.b	WAVES_PENDING.w
	rts
waves_next_send:
	move.b	d0,WAVES_CURSOR.w
	jmp	wave_upload.l

waves_take:
	move.w	d0,d1
	lsr.w	#3,d1
	lea	WAVES_TODO.w,a0
	bclr	d0,(a0,d1.w)
	rts

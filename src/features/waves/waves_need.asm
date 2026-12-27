waves_need:
	; The waves that the voice's frame is about to read go first.
	movem.l	d0-d7/a0-a1,-(sp)
	moveq	#0,d5
	move.l	d0,d2
	lsr.l	#WAVE_INDEX_WORD_SHIFT,d2
	move.l	VOICE_WAVE1_READS(a3),d7
	bsr.w	waves_need_read

	move.w	VOICE_WAVE2_DEPTH(a3),d1
	muls.w	VOICE_WAVE_ENVELOPE(a3),d1
	move.w	PLAN_WAVE2_KEYTRACK(a4),d0
	muls.w	d4,d0
	move.l	VOICE_WAVE2_READS(a3),d7
	bmi.b	waves_need_blend
	clr.w	d0
	clr.w	d1
waves_need_blend:
	add.l	d1,d0
	add.l	FRAME_SUM_WAVE2_START(a4),d0
	swap	d0
	asr.w	#1,d0
	bpl.b	waves_need_not_below
	moveq	#0,d0
waves_need_not_below:
	moveq	#WAVE_LAST,d1
	tst.b	SOUND_WAVE2_LIMIT(a4)
	beq.b	waves_need_last
	moveq	#WAVE_LIMITED_LAST,d1
waves_need_last:
	cmp.w	d1,d0
	bls.b	waves_need_wave2
	move.w	d1,d0
waves_need_wave2:
	move.l	d7,d2
	lsr.l	#WAVE_INDEX_WORD_SHIFT-1,d2
	add.w	d0,d2
	bsr.w	waves_need_read

	; The wave that WaveShapr reads, and the start of the next one.
	moveq	#F1_TYPE_SELECTOR_MASK,d0
	and.b	SOUND_F1_TYPE(a4),d0
	cmpi.b	#F1_TYPE_WAVESHAPER,d0
	bne.b	waves_need_restart
	move.w	FRAME_SUM_F1_EXTRA(a4),d2
	cmpi.w	#CONTROL_7BIT_MAX,d2
	bls.b	waves_need_extra
	tst.w	d2
	spl	d2
	andi.w	#CONTROL_7BIT_MAX,d2
waves_need_extra:
	lsr.w	#1,d2
	moveq	#0,d0
	move.b	VOICE_RECORD_SELECTOR_LOW(a3),d0
	lsl.w	#WAVE_SLOT_SHIFT,d0
	add.w	d0,d2
	moveq	#-1,d7
	bsr.w	waves_need_read

waves_need_restart:
	tst.b	d5
	beq.b	waves_need_return
	lea	-HDI08_DATA_OFFSET(a6),a0
	moveq	#PLATFORM_DSP_STATUS_POLL_STEP,d0
	jsr	platform_dsp_channel_wait_hf2_count.l
waves_need_cursor:
	tst.b	FRAME_PORT_CVR(a6)
	bmi.b	waves_need_cursor
	tblu.l	(PITCH_STEPS).l,d6
	move.l	FRAME_ROW_SELECTOR.w,(a6)
	nop
	nop
	nop
	nop
	move.l	d6,(a6)
waves_need_return:
	movem.l	(sp)+,d0-d7/a0-a1
	rts

waves_need_read:
	bsr.b	waves_need_wave
	tst.l	d7
	bpl.b	waves_need_wave_return
	addq.w	#1,d2
	moveq	#WAVE_LAST,d0
	and.w	d2,d0
	beq.b	waves_need_wave_return
waves_need_wave:
	move.w	d2,d0
	lsr.w	#WAVE_SLOT_SHIFT,d0
	btst	d0,WAVES_PENDING.w
	beq.b	waves_need_wave_return
	moveq	#WAVE_LAST,d0
	and.w	d2,d0
	jsr	waves_take.l
	beq.b	waves_need_wave_return
	tas	d5
	bmi.b	waves_need_send
waves_need_command:
	; The DSP leaves the packet that it is getting, and is ready for another.
	tst.b	FRAME_PORT_CVR(a6)
	bmi.b	waves_need_command
	move.b	#DSP_HOST_COMMAND_ENABLE_HOST_PORT,FRAME_PORT_CVR(a6)
waves_need_send:
	jmp	wave_upload.l
waves_need_wave_return:
	rts

wave_upload:
	movem.l	d2-d5/a2-a5,-(sp)
	lea	-WAVE_WORK_BYTES(sp),sp
	movea.l	sp,a2
	moveq	#0,d1
	move.b	WAVES_SLOT.w,d1
	moveq	#VOICE_SELECTOR_PACK_BIAS,d4
	add.w	d1,d4
	swap	d4
	lsr.l	#WAVE_SELECTOR_WORD_SHIFT,d4
	move.w	d0,d2
	lsl.w	#WAVE_INDEX_WORD_SHIFT,d2
	add.w	d2,d4
	lea	WAVE_WORK_SAMPLE_0(a2),a1
	moveq	#SYNTH_SAMPLE_BIAS-256,d2
	cmpi.w	#WAVETABLE_TRUE_PWM,(UI_SLOT_LOADED_WAVETABLES.l,d1.w*2)
	beq.b	wave_upload_true_pwm

wave_upload_row:
	; The row has the first half of the cycle; the second is the first from its
	; end, negated.
	lsl.w	#SYNTH_WAVE_ROW_SHIFT,d0
	lea	SYNTH_RAM_WAVE_TABLE_BASE.w,a0
	adda.w	d0,a0
	lea	2*WAVE_WORK_CYCLE_WORDS(a1),a3
	moveq	#SYNTH_WAVE_ROW_SIZE-1,d1
wave_upload_sample:
	move.b	(a0)+,d0
	eor.b	d2,d0
	lsl.w	#8,d0
	move.w	d0,(a1)+
	neg.w	d0
	bvc.b	wave_upload_mirrored
	move.w	#SYNTH_SIGNED_BYTE_MAX<<8,d0
wave_upload_mirrored:
	move.w	d0,-(a3)
	dbra	d1,wave_upload_sample
	bra.b	wave_upload_copies

wave_upload_true_pwm:
	cmpi.w	#TRUE_PWM_PULSES,d0
	bcs.b	wave_upload_pulse
	beq.b	wave_upload_row
	moveq	#0,d2
	cmpi.w	#WAVE_LAST,d0
	bne.b	wave_upload_row
	moveq	#WAVE_WORK_CYCLE_WORDS-1,d1
	move.w	#TRUE_PWM_SAW_START,d0
wave_upload_saw:
	move.w	d0,(a1)+
	subi.w	#TRUE_PWM_SAW_STEP,d0
	dbra	d1,wave_upload_saw
	bra.b	wave_upload_copies
wave_upload_pulse:
	movea.l	a1,a0
	moveq	#WAVE_WORK_CYCLE_WORDS/2-1,d1
wave_upload_clear:
	clr.l	(a0)+
	dbra	d1,wave_upload_clear
	moveq	#TRUE_PWM_WIDTH-1,d1
	sub.w	d0,d1
	cmpi.w	#TRUE_PWM_SKIP_1,d0
	bcs.b	wave_upload_width
	subq.w	#1,d1
	cmpi.w	#TRUE_PWM_SKIP_2,d0
	bcs.b	wave_upload_width
	subq.w	#1,d1
wave_upload_width:
	lea	2*TRUE_PWM_FIRST_SAMPLE(a1),a1
wave_upload_level:
	move.w	#TRUE_PWM_LEVEL,(a1)+
	dbra	d1,wave_upload_level

wave_upload_copies:
	; The cycle begins with its last three samples.
	move.l	2*WAVE_WORK_CYCLE_WORDS(a2),(a2)
	move.w	2*WAVE_WORK_CYCLE_WORDS+4(a2),4(a2)
	lea	2*WAVE_WORK_CYCLE_WORDS(a2),a1
	movea.l	a2,a3
	moveq	#WAVE_WORK_CYCLE_WORDS/2,d3
wave_upload_copy:
	movea.l	a3,a0
	lea	(a3,d3.w*4),a3
	move.w	-6(a3),d2
	move.w	-4(a3),d1
	move.w	-2(a3),d0
	move.w	d3,d5
	subq.w	#1,d5
	bra.b	wave_upload_smooth
wave_upload_smooth_next:
	move.w	(a0)+,d1
	move.w	(a0)+,d0
	bra.b	wave_upload_smooth_known
wave_upload_smooth:
	asr.w	#2,d2
wave_upload_smooth_known:
	asr.w	#1,d1
	add.w	d2,d1
	asr.w	#2,d0
	add.w	d0,d1
	move.w	d1,(a1)+
	move.w	d0,d2
	dbra	d5,wave_upload_smooth_next
	lsr.w	#1,d3
	cmpi.w	#1,d3
	bne.b	wave_upload_copy

	; Three packets of 85 samples.
	movea.w	#PLATFORM_DSP_HOST_DATA,a3
	movea.w	#PLATFORM_DSP_EXPANSION2_HOST_DATA,a4
	movea.w	#PLATFORM_DSP_EXPANSION1_HOST_DATA,a5
	moveq	#WAVE_PACKETS-1,d5
wave_upload_packet:
	moveq	#DSP_CHANNEL_LAST,d3
wave_upload_ready:
	move.w	d3,d0
	jsr	platform_dsp_channel_wait_hf2_command.l
	dbra	d3,wave_upload_ready
	moveq	#DSP_CHANNEL_LAST,d3
wave_upload_place:
	move.w	d3,d1
	move.l	d4,d0
	jsr	platform_dsp_channel_write_data.l
	dbra	d3,wave_upload_place
	moveq	#WAVE_PACKET_WORDS-1,d3
wave_upload_word:
	movep.l	0(a2),d0
	addq.w	#6,a2
	lsr.l	#8,d0
	move.l	d0,(a3)
	move.l	d0,(a4)
	move.l	d0,(a5)
	dbra	d3,wave_upload_word
	subq.w	#WAVE_PACKET_OVERRUN,a2
	addi.w	#WAVE_PACKET_SAMPLES,d4
	moveq	#DSP_CHANNEL_LAST,d3
wave_upload_commit:
	move.w	d3,d1
	moveq	#FRAME_DSP_COMMAND_STOP,d0
	jsr	platform_dsp_channel_issue_command.l
	dbra	d3,wave_upload_commit
	dbra	d5,wave_upload_packet
	lea	WAVE_WORK_BYTES(sp),sp
	movem.l	(sp)+,d2-d5/a2-a5
	rts

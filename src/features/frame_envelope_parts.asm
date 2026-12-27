frame_amp_silent:
	; A note at its end gives up the DSP's pass in 15 frames, after which its
	; level is the last frame's again if a command cleared it.
	lsr.w	VOICE_REGEN_GAIN(a3)
	tst.b	d0
	beq.b	frame_amp_silent_decay
	tst.w	VOICE_REGEN_GAIN(a3)
	beq.b	frame_amp_silent_done
	pea	frame_amp_level_back(pc)
frame_amp_silent_done:
	jmp	frame_amp_commit.l
frame_amp_silent_decay:
	jmp	frame_amp_falls.l

frame_filter_env_shared:
	; Single trigger: the Sound's voices share one Filter envelope, which the
	; first to refresh moves.
	move.w	SOUND_SHARED_FILTER_ENV_OUTPUT(a4),VOICE_FILTER_ENVELOPE(a3)
	move.b	SOUND_SHARED_FILTER_ENV_STAGE(a4),VOICE_FILTER_ENV_STAGE(a3)
	tst.b	SOUND_SHARED_MODULATORS_UPDATED(a4)
	bne.b	frame_filter_env_taken
	jmp	frame_filter_env_own.l
frame_filter_env_taken:
	jmp	frame_wave_env.l

frame_wave_env_shared:
	move.w	SOUND_SHARED_WAVE_ENV_OUTPUT(a4),VOICE_WAVE_ENVELOPE(a3)
	tst.b	SOUND_SHARED_MODULATORS_UPDATED(a4)
	bne.b	frame_wave_env_done
	move.b	SOUND_SHARED_WAVE_ENV_SEGMENT(a4),VOICE_WAVE_ENV_SEGMENT(a3)
	move.b	SOUND_SHARED_WAVE_ENV_START_LEVEL(a4),VOICE_WAVE_ENV_START_LEVEL(a3)
	move.w	SOUND_SHARED_WAVE_ENV_PHASE(a4),VOICE_WAVE_ENV_PHASE(a3)
	move.b	SOUND_SHARED_WAVE_ENV_STAGE(a4),VOICE_WAVE_ENV_STAGE(a3)
	jmp	frame_wave_env_own.l
frame_wave_env_segment_ends:
	; The segment's level starts the next one, from its beginning.
	moveq	#0,d2
	move.w	d2,VOICE_WAVE_ENV_PHASE(a3)
	move.w	d2,SOUND_SHARED_WAVE_ENV_PHASE(a4)
	move.b	(a0),d2
	move.b	d2,SOUND_SHARED_WAVE_ENV_START_LEVEL(a4)
	lsl.w	#ENV_LEVEL_WORD_SHIFT,d2
	move.w	d2,VOICE_WAVE_ENV_START_LEVEL(a3)
	move.w	d2,VOICE_WAVE_ENVELOPE(a3)
	move.w	d2,SOUND_SHARED_WAVE_ENV_OUTPUT(a4)
	moveq	#0,d1
	move.b	VOICE_WAVE_ENV_SEGMENT(a3),d1
	lea	SOUND_WAVE_KEY_ON_LOOP(a4),a0
	cmpi.b	#ENV_STAGE_RELEASE,VOICE_WAVE_ENV_STAGE(a3)
	bne.b	frame_wave_env_loop_test
	addq.w	#WAVE_KEY_OFF_LOOP_DELTA,a0
frame_wave_env_loop_test:
	tst.b	(a0)+
	beq.b	frame_wave_env_next_segment
	cmp.b	WAVE_LOOP_END_FROM_START(a0),d1
	bne.b	frame_wave_env_next_segment
	move.b	(a0),d1
	bra.b	frame_wave_env_segment_store
frame_wave_env_next_segment:
	addq.w	#1,d1
	cmpi.b	#WAVE_ENV_SEGMENT_LIMIT,d1
	bge.b	frame_wave_env_done
frame_wave_env_segment_store:
	move.b	d1,VOICE_WAVE_ENV_SEGMENT(a3)
	move.b	d1,SOUND_SHARED_WAVE_ENV_SEGMENT(a4)
frame_wave_env_done:
	jmp	frame_free_env.l

frame_free_env_shared:
	move.w	SOUND_SHARED_FREE_ENV_OUTPUT(a4),VOICE_FREE_ENVELOPE(a3)
	tst.b	SOUND_SHARED_MODULATORS_UPDATED(a4)
	bne.b	frame_free_env_done
	move.b	SOUND_SHARED_FREE_ENV_SEGMENT(a4),VOICE_FREE_ENV_SEGMENT(a3)
	move.b	SOUND_SHARED_FREE_ENV_STAGE(a4),VOICE_FREE_ENV_STAGE(a3)
	move.w	SOUND_SHARED_FREE_ENV_START_LEVEL(a4),VOICE_FREE_ENV_START_LEVEL(a3)
	jmp	frame_free_env_own.l
frame_free_env_segment_ends:
	moveq	#0,d2
	move.w	d2,VOICE_FREE_ENV_PHASE(a3)
	move.w	d2,SOUND_SHARED_FREE_ENV_PHASE(a4)
	move.b	(a0),d2
	lsl.w	#ENV_LEVEL_WORD_SHIFT,d2
	move.w	d2,VOICE_FREE_ENV_START_LEVEL(a3)
	move.w	d2,SOUND_SHARED_FREE_ENV_START_LEVEL(a4)
	subi.w	#FREE_ENV_BIPOLAR_CENTER_LEVEL,d2
	add.w	d2,d2
	move.w	d2,VOICE_FREE_ENVELOPE(a3)
	cmpi.b	#FREE_ENV_LAST_KEY_ON_SEGMENT,d1
	bhi.b	frame_free_env_done
	addq.w	#1,d1
	move.b	d1,VOICE_FREE_ENV_SEGMENT(a3)
	move.b	d1,SOUND_SHARED_FREE_ENV_SEGMENT(a4)
frame_free_env_done:
	jmp	frame_lfo1.l

; ---- v2.33's Filter envelope ----
; With Decay Curve 0; an Attack Curve takes its Attack.

frame_filter_stock:
	tst.b	d0
	beq.b	frame_filter_stock_decay
	bgt.b	frame_filter_stock_attack
	addq.b	#1,d0
	bne.b	frame_filter_stock_commit
	move.w	FRAME_SUM_FILTER_ENV_RELEASE(a4),d0
	bsr.b	frame_env_coefficient
	mulu.w	d5,d0
	bra.b	frame_filter_stock_fall
frame_filter_stock_decay:
	move.w	FRAME_SUM_FILTER_ENV_DECAY(a4),d0
	bsr.b	frame_env_coefficient
	move.l	FRAME_SUM_FILTER_ENV_SUSTAIN(a4),d1
	bsr.b	frame_env_target
	neg.w	d1
	add.w	d5,d1
	beq.b	frame_filter_stock_commit
	muls.w	d1,d0
frame_filter_stock_fall:
	add.l	d0,d0
	addi.l	#FRAME_SIGNED_WORD_MIN,d0
	swap	d0
	sub.w	d0,d5
	bra.b	frame_filter_stock_store
frame_filter_stock_attack:
	tst.w	d4
	bne.b	frame_filter_stock_curve
	move.w	FRAME_SUM_FILTER_ENV_ATTACK(a4),d0
	bsr.b	frame_env_increment
	add.w	d0,d5
	bpl.b	frame_filter_stock_store
	move.w	#ENV_SIGNED_WORD_MAX,d5
	move.b	#ENV_STAGE_DECAY,VOICE_FILTER_ENV_STAGE(a3)
	move.b	#ENV_STAGE_DECAY,SOUND_SHARED_FILTER_ENV_STAGE(a4)
frame_filter_stock_store:
	move.w	d5,VOICE_FILTER_ENVELOPE(a3)
frame_filter_stock_commit:
	jmp	frame_filter_env_commit.l
frame_filter_stock_curve:
	lea	FRAME_SUM_FILTER_ENV_ATTACK(a4),a5
	movea.l	a3,a2
	bra.w	frame_filter_rises

frame_env_increment:
	lea	ENV_ATTACK_INCREMENT_CURVE.l,a0
	bra.b	frame_env_curve
frame_env_coefficient:
	lea	ENV_TIME_COEFFICIENT_CURVE.l,a0
frame_env_curve:
	cmp.w	d7,d0
	bls.b	frame_env_curve_read
	tst.w	d0
	spl	d0
	and.w	d7,d0
frame_env_curve_read:
	move.w	d0,d1
	move.w	(a0,d0.w*2),d0
	rts
frame_env_target:
	cmp.l	d7,d1
	bls.b	frame_env_target_level
	tst.l	d1
	spl	d1
	extb.l	d1
	and.l	d7,d1
frame_env_target_level:
	lsr.l	#Q16_TO_Q8_SHIFT,d1
	rts

frame_amp_stock:
	tst.b	d0
	beq.b	frame_amp_stock_decay
	bgt.b	frame_amp_stock_attack
	addq.b	#1,d0
	bne.b	frame_amp_stock_commit
	move.w	FRAME_SUM_AMP_ENV_RELEASE(a4),d0
	bsr.w	frame_env_coefficient
	mulu.w	d5,d0
	neg.l	d0
	bra.b	frame_amp_stock_fall
frame_amp_stock_decay:
	move.w	FRAME_SUM_AMP_ENV_DECAY(a4),d0
	bsr.w	frame_env_coefficient
	tst.w	d1
	bne.b	frame_amp_stock_decay_target
	move.b	#AMP_RAMP_SHIFT_ZERO_DECAY,VOICE_AMP_RAMP_SHIFT(a3)
frame_amp_stock_decay_target:
	move.l	FRAME_SUM_AMP_ENV_SUSTAIN(a4),d1
	bsr.w	frame_env_target
	sub.w	d5,d1
	beq.b	frame_amp_stock_commit
	muls.w	d1,d0
frame_amp_stock_fall:
	add.l	d0,d0
	swap	d0
	add.w	d0,d5
	bpl.b	frame_amp_stock_store
	moveq	#0,d5
	bra.b	frame_amp_stock_store
frame_amp_stock_attack:
	tst.w	d4
	bne.b	frame_amp_stock_curve
	move.w	FRAME_SUM_AMP_ENV_ATTACK(a4),d0
	bsr.w	frame_env_increment
	bpl.b	frame_amp_stock_attack_step
	move.b	d1,VOICE_AMP_RAMP_SHIFT(a3)
frame_amp_stock_attack_step:
	add.w	d0,d5
	bpl.b	frame_amp_stock_store
	move.w	#ENV_SIGNED_WORD_MAX,d5
	move.b	#ENV_STAGE_DECAY,VOICE_AMP_ENV_STAGE.w(a3)
	move.b	#ENV_STAGE_DECAY,SOUND_SHARED_AMP_ENV_STAGE(a4)
frame_amp_stock_store:
	move.w	d5,VOICE_AMP_ENVELOPE(a3)
frame_amp_stock_commit:
	jmp	frame_amp_commit.l
frame_amp_stock_curve:
	lea	FRAME_SUM_AMP_ENV_ATTACK(a4),a5
	lea	REGEN_AMP(a3),a2
	bra.w	frame_amp_rises

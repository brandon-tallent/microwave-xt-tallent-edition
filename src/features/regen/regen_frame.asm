; Regen envelopes: their words of a voice frame (p30-p33), after X-Mod's.

regen_frame:
	moveq	#REGEN_DSP_START,d0
	tst.w	VOICE_REGEN_GAIN(a3)
	beq.b	regen_frame_still
	moveq	#REGEN_DSP_ON+REGEN_DSP_START,d0
	moveq	#0,d6
	move.w	REGEN_KEY+REGEN_AMP(a3),d6
	bmi.b	regen_frame_still
	moveq	#REGEN_DSP_HOLD,d0
	move.b	REGEN_MAKE+REGEN_AMP(a3),d3
	beq.b	regen_frame_still
	clr.b	REGEN_MAKE+REGEN_AMP(a3)
	moveq	#0,d5
	move.w	#ENV_FULL,d5
	sub.w	d6,d5
	moveq	#0,d0
	move.w	PLAN_FALL+REGEN_STAGE_OCTAVES(a4),d0
	swap	d0
	move.l	d5,d1
	lsr.l	#REGEN_KAPPA_RANGE_SHIFT,d1
	divu.l	d1,d0
	cmpi.l	#REGEN_DSP_KAPPA_MAX,d0
	bls.b	regen_frame_kappa
	move.l	#REGEN_DSP_KAPPA_MAX,d0
regen_frame_kappa:
	tst.w	PLAN_FALL+REGEN_STAGE_FLIP(a4)
	beq.b	regen_frame_kappa_signed
	neg.l	d0
regen_frame_kappa_signed:
	move.l	d0,(a6)
	; L and its flags
	lsl.l	#REGEN_DSP_LEVEL_SHIFT,d6
	addq.l	#REGEN_DSP_ON,d6
	move.l	VOICE_FALL_STEEPEST(a3),d0
	tst.b	d3
	bmi.w	to_regen_frame_starts
	move.l	d6,(a6)
	; G: the steepest rate of a stage of the whole range, times the range
	lsl.l	#REGEN_PEAK_RANGE_SHIFT,d5
	mulu.l	d5,d2:d0
	move.l	d2,(a6)
	moveq	#0,d0
	move.l	d0,(a6)
	bra.b	regen_frame_done
regen_frame_still:
	moveq	#0,d1
	move.l	d1,(a6)
	move.l	d0,(a6)
	move.l	d1,(a6)
	moveq	#0,d0
	move.l	d1,(a6)
regen_frame_done:

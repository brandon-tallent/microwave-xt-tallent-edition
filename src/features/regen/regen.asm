; Regen envelopes: Sound bytes $5b (Attack Curve) and $76 (Decay Curve) give
; all four envelopes of a Sound a regenerative response, as in the Serge DUSG
; and the Make Noise Maths, from log through linear to exponential: the
; Attacks and the rising Wave and Free segments by the one, the Decays, the
; Releases and the falling segments by the other.

frame_amp_rises:
	bsr.b	regen_rise
	bpl.b	frame_amp_place
	bsr.w	regen_amp_attack_ends
frame_amp_place:
	; Where the note's Amp envelope runs: in the DSP, which holds the level the
	; Attack reaches and falls from there, or, with a gain of 0, in the CPU's
	; frames: with Decay Curve 0 and on Board #1, whose DSP does not run it.
	move.w	d5,VOICE_REGEN_GAIN(a3)
	tst.b	d4
	beq.b	frame_amp_in_frames
	tst.b	BOARD1_FLAG.w
	beq.b	frame_amp_placed
frame_amp_in_frames:
	clr.w	VOICE_REGEN_GAIN(a3)
frame_amp_placed:
	jmp	frame_amp_commit.l

frame_filter_rises:
	bsr.b	regen_rise
	bpl.b	frame_filter_rises_on
	move.b	#ENV_STAGE_DECAY,VOICE_FILTER_ENV_STAGE(a3)
	move.b	#ENV_STAGE_DECAY,SOUND_SHARED_FILTER_ENV_STAGE(a4)
frame_filter_rises_on:
	jmp	frame_filter_env_commit.l

regen_rise:
	moveq	#0,d0
	move.w	(a5),d0
	cmp.w	d7,d0
	bhi.b	regen_rise_time_clamp
regen_rise_time:
	tst.w	REGEN_KEY(a2)
	bpl.b	regen_rise_enter
	cmp.w	REGEN_LAST(a2),d5
	bne.b	regen_rise_enter
	move.w	REGEN_PART(a2),d1
	move.w	PLAN_RISE+REGEN_STAGE_FLIP(a4),d3
regen_rise_step:
	move.w	(ENV_ATTACK_INCREMENT_CURVE.l,d0.w*2),d2
	add.w	d2,d2
	bcs.b	regen_rise_ends
	add.w	d2,d1
	bcs.b	regen_rise_ends
	move.w	d1,REGEN_PART(a2)
	eor.w	d3,d1
	REGEN_TABLE_PLACE d1
	movea.l	PLAN_RISE+REGEN_STAGE_TABLE(a4),a0
	tblu.w	(a0),d1
	eor.w	d3,d1
	; Times ENV_FULL over 65536: half of what is one lower, past $8000 two.
	subq.w	#1,d1
	bcs.b	regen_rise_none
	bpl.b	regen_rise_half
	subq.w	#1,d1
regen_rise_half:
	lsr.w	#1,d1
	move.w	d1,d5
	move.w	d5,REGEN_LAST(a2)
	move.w	d5,REGEN_LEVEL(a2)
	rts
regen_rise_none:
	moveq	#0,d1
	bra.b	regen_rise_half
regen_rise_ends:
	move.w	#ENV_FULL,d5
	move.w	d5,REGEN_LAST(a2)
	move.w	d5,REGEN_LEVEL(a2)
	moveq	#-1,d1
	rts
regen_rise_time_clamp:
	tst.w	d0
	spl	d0
	and.w	d7,d0
	bra.b	regen_rise_time
regen_rise_enter:
	; Another stage, or another level than the last frame's.
	move.w	#REGEN_KEY_RISE,REGEN_KEY(a2)
	lea	PLAN_RISE(a4),a0
	move.w	(a0)+,d3
	move.w	d5,d2
	swap	d2
	clr.w	d2
	divu.w	#ENV_FULL,d2
	bvc.b	regen_rise_enter_part
	moveq	#-1,d2
regen_rise_enter_part:
	movea.w	d0,a1
	moveq	#0,d0
	jsr	regen_fall_enter_part.l
	move.w	a1,d0
	bra.w	regen_rise_step

regen_amp_attack_ends:
	; The Amp envelope's Attack of time D0.w is over: the Decay starts, the CPU's
	; from full in the next frame and the DSP's in this one.
	cmpi.w	#REGEN_ATTACK_INSTANT_LAST,d0
	bhi.b	regen_amp_attack_ramp
	move.b	d0,VOICE_AMP_RAMP_SHIFT(a3)
regen_amp_attack_ramp:
	move.b	#ENV_STAGE_DECAY,VOICE_AMP_ENV_STAGE.w(a3)
	move.b	#ENV_STAGE_DECAY,SOUND_SHARED_AMP_ENV_STAGE(a4)
	move.l	FRAME_SUM_AMP_ENV_SUSTAIN(a4),d1
	bsr.w	frame_env_target
	move.w	d1,REGEN_KEY(a2)
	clr.w	REGEN_PART(a2)
	move.w	FRAME_SUM_AMP_ENV_DECAY(a4),d0
	bsr.w	frame_env_coefficient
	move.b	d1,REGEN_SENT(a2)
	move.b	#REGEN_MAKE_START,REGEN_MAKE(a2)
	moveq	#0,d0
	move.b	d1,d0
	bsr.w	regen_rate_dsp
	mulu.l	PLAN_FALL_PEAK(a4),d0
	move.l	d0,VOICE_FALL_STEEPEST(a3)
	rts

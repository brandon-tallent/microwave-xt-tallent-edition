; Growl: a delay whose length moves with its own sound.
GROWL_LENGTH           equ  1
GROWL_DEPTH            equ  2
GROWL_GAIN             equ  3
GROWL_FEEDBACK         equ  4
GROWL_DAMPING          equ  6
GROWL_OUTPUT           equ  8
GROWL_LOWPASS          equ  12
GROWL_TONE_START       equ  $0ccccd
GROWL_DEPTH_SAMPLE     equ  32
GROWL_DEPTH_MAX        equ  4000*GROWL_DEPTH_SAMPLE
GROWL_DEPTH_DIVISOR    equ  17921

growl_words:
	FX_KERNEL	DSP_EFFECT_GROWL_KERNEL,FX_RING_WORDS
	FX_X	5,FX_RING_MASK
	FX_Y_RING	5,0
	FX_END	DSP_EFFECT_BUFFER_INIT

growl_set_damping:
	FX_Y_LINE	GROWL_DAMPING,0,EFFECT_DAMPING_STEP
	FX_END	0
growl_set_mix:
	; Below 64 the echoes fade out, above it the dry sound does.
	FX_CODE
	move.l	#DSP_MINUS_ONE,d2
	move.l	d2,d3
	bsr.w	fx_mix_setting
	bmi.b	growl_mix_less
	mulu.l	#FX_DRY_STEP,d0
	add.l	d0,d3
	bra.b	growl_send_mix
growl_mix_less:
	neg.l	d0
	moveq	#17,d1
	lsl.l	d1,d0
	add.l	d0,d2
growl_send_mix:
	moveq	#GROWL_OUTPUT,d4
	bsr.w	fx_x
	move.l	d3,d2
	bra.w	fx_y
growl_set_time:
	FX_CODE
	bsr.w	fx_period
	moveq	#GROWL_LENGTH,d4
	bsr.w	fx_length
growl_set_depth:
	FX_CODE
	moveq	#0,d5
	move.w	FX_ROW_PARA_1(a1),d5
	bsr.w	fx_period
	lsr.l	#6,d2
	move.w	FX_ROW_PARA_4(a1),d0
	mulu.w	d0,d0
	mulu.l	d0,d1:d2
	divu.l	#GROWL_DEPTH_DIVISOR,d1:d2
	move.l	#GROWL_DEPTH_MAX,d0
	cmp.l	d0,d2
	bls.b	growl_depth_known
	move.l	d0,d2
growl_depth_known:
	moveq	#GROWL_DEPTH,d4
	bra.w	fx_x
growl_set_feedback:
	FX_CODE
	move.l	d5,d2
	mulu.w	#FX_FEEDBACK_SCALE,d2
	moveq	#GROWL_FEEDBACK,d4
	bsr.w	fx_x
	bsr.w	fx_gain
	moveq	#GROWL_GAIN,d4
	bra.w	fx_x
growl_set_tone:
	; The lowpass of the sound that moves the delay, half an octave for each 6
	FX_CODE
	moveq	#FX_ROW_PARA_6,d0
	bsr.w	fx_signed_setting
	neg.l	d0
	asr.l	#1,d0
	move.l	#GROWL_TONE_START,d2
	bsr.w	fx_rate
	moveq	#GROWL_LOWPASS,d4
	move.l	d2,d3
	bsr.w	fx_y
	move.l	d3,d2
	lsr.l	#5,d2
	bra.w	fx_x

; Spiral: a frequency shifter in the loop of a delay, so each echo is shifted
; once more.
SPIRAL_LENGTH          equ  1
SPIRAL_GAIN            equ  2
SPIRAL_STEADY          equ  5
SPIRAL_TURN            equ  7
SPIRAL_DAMPING         equ  8
SPIRAL_STEP            equ  8
SPIRAL_ROTATION        equ  11
SPIRAL_ROTATIONS       equ  $1f8
SPIRAL_STEP_SQUARE     equ  105
SPIRAL_PULL            equ  7
SPIRAL_ALLPASS_A1      equ  $8830da
SPIRAL_ALLPASS_A2      equ  $feba9e
SPIRAL_ALLPASS_B1      equ  $8164cb
SPIRAL_ALLPASS_B2      equ  $a3c20c
SPIRAL_H_START         equ  $200000
SPIRAL_FILTER_DELAY    equ  FX_SAMPLE/2
SPIRAL_TURN_SCALE      equ  809
SPIRAL_TURN_SHIFT      equ  7
SPIRAL_PULL_WORD_SHIFT equ  4
SPIRAL_PUSH_HALF       equ  1<<31
SPIRAL_GAIN_FADE       equ  8

spiral_words:
	FX_KERNEL	DSP_EFFECT_SPIRAL_KERNEL,FX_RING_WORDS
	FX_X	3,SPIRAL_ALLPASS_A1
	FX_X	4,SPIRAL_ALLPASS_A2
	FX_X	12,SPIRAL_ALLPASS_B1
	FX_X	10,SPIRAL_ALLPASS_B2
	FX_X	6,SPIRAL_H_START
	FX_Y_RING	11,0
	FX_END	DSP_EFFECT_BUFFER_INIT

spiral_set_damping:
	FX_X_LINE	SPIRAL_DAMPING,0,EFFECT_DAMPING_STEP
	FX_END	0
spiral_set_spread:
	; 0 also turns the outputs back to where they stand without a Spread.
	FX_CODE
	move.l	#SPIRAL_ROTATIONS,d3
	add.w	d6,d3
	move.l	d3,d2
	moveq	#SPIRAL_ROTATION,d4
	bsr.w	fx_x
	tst.l	d5
	bne.b	spiral_send_step
	move.l	d3,d1
	move.l	#DSP_MINUS_ONE,d2
	moveq	#MIDI_DSP_MEMORY_FLAG_X,d0
	jsr	ui_dsp_memory_write.l
	move.l	d3,d1
	moveq	#0,d2
	moveq	#MIDI_DSP_MEMORY_FLAG_Y,d0
	jsr	ui_dsp_memory_write.l
spiral_send_step:
	mulu.w	d5,d5
	mulu.l	#SPIRAL_STEP_SQUARE,d5
	addi.l	#BYTE_MASK,d5
	lsr.l	#8,d5
	move.l	d5,d2
	moveq	#SPIRAL_STEP,d4
	bra.w	fx_y
spiral_set_time:
	FX_CODE
	bsr.w	fx_period
	subi.l	#SPIRAL_FILTER_DELAY,d2
	moveq	#SPIRAL_LENGTH,d4
	bra.w	fx_length
spiral_set_loop:
	FX_CODE
	moveq	#FX_ROW_PARA_4,d0
	bsr.w	fx_signed_setting
	move.l	d0,d2
	move.l	d0,d3
	muls.w	d2,d3
	muls.l	d2,d3
	muls.l	#SPIRAL_TURN_SCALE,d3
	asr.l	#SPIRAL_TURN_SHIFT,d3
	seq	d2
	andi.l	#$80,d2
	lsl.l	#SPIRAL_PULL_WORD_SHIFT,d2
	moveq	#SPIRAL_PULL,d4
	bsr.w	fx_y
	move.l	d3,d2
	bsr.w	fx_x
	asr.l	#8,d3
	muls.w	d3,d3
	lsr.l	#3,d3
	move.l	d3,d0
	lsr.l	#7,d0
	add.l	d0,d3
	moveq	#CONTROL_7BIT_MAX,d5
	sub.w	FX_ROW_PARA_2(a1),d5
	move.l	d5,d0
	mulu.w	d0,d0
	move.l	d0,d2
	mulu.w	#243,d2
	lsr.l	#7,d2
	neg.w	d2
	addi.w	#32276,d2
	tst.w	FX_ROW_PARA_4(a1)
	bne.b	spiral_no_push
	move.l	#SPIRAL_PUSH_HALF,d1
	divu.l	d2,d1
	add.l	d1,d1
	add.l	d1,d3
spiral_no_push:
	muls.w	d2,d2
	moveq	#9,d1
	lsr.l	d1,d2
	sub.l	d2,d3
	mulu.w	#91,d0
	mulu.w	#18165,d5
	add.l	d0,d5
	addi.l	#419430,d5
	moveq	#0,d0
	move.w	FX_ROW_PARA_2(a1),d0
	cmpi.w	#SPIRAL_GAIN_FADE,d0
	bhs.b	spiral_gain_known
	mulu.l	d0,d5
	lsr.l	#3,d5
spiral_gain_known:
	move.l	d3,d2
	moveq	#SPIRAL_STEADY,d4
	bsr.w	fx_x
	move.l	d5,d2
	bsr.w	fx_mix_input
	moveq	#SPIRAL_GAIN,d4
	bra.w	fx_x

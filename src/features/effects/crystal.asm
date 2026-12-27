; Crystal: a pitch shifter in the loop of a delay, so each echo is shifted
; once more.
CRYSTAL_MASK           equ  1
CRYSTAL_CURSOR         equ  1
CRYSTAL_FEEDBACK       equ  3
CRYSTAL_GAIN           equ  4
CRYSTAL_STEP           equ  6
CRYSTAL_HALF           equ  11
CRYSTAL_DAMPING        equ  9
CRYSTAL_DISTANCE       equ  8
CRYSTAL_WINDOW_HALF    equ  1024
CRYSTAL_WINDOW_STEP    equ  109
CRYSTAL_WINDOW_BITS    equ  4
CRYSTAL_DISTANCE_SCALE equ  256
CRYSTAL_PITCH_BIAS     equ  8
CRYSTAL_STEP_FULL      equ  8192
CRYSTAL_STEP_SCALE     equ  25894
CRYSTAL_STEP_SHIFT     equ  22

crystal_words:
	FX_KERNEL	DSP_EFFECT_CRYSTAL_KERNEL,FX_RING_WORDS
	FX_X	CRYSTAL_MASK,FX_RING_MASK
	FX_Y_RING	CRYSTAL_CURSOR,0
	FX_END	DSP_EFFECT_BUFFER_INIT

crystal_set_time:
	FX_CODE
	bsr.b	crystal_window
crystal_send_time:
	moveq	#0,d5
	move.w	FX_ROW_PARA_1(a1),d5
	bsr.w	fx_period
	lsr.l	#3,d2
	move.l	d3,d0
	lsl.l	#8,d0
	add.l	d0,d2
	moveq	#CRYSTAL_DISTANCE,d4
	bra.w	fx_y
crystal_set_window:
	FX_CODE
	bsr.b	crystal_window
	bsr.b	crystal_send_time
	move.l	d3,d2
	moveq	#CRYSTAL_HALF,d4
	bsr.w	fx_x
crystal_set_pitch:
	FX_CODE
	bsr.b	crystal_window
	moveq	#FX_ROW_PARA_4,d0
	bsr.w	fx_signed_setting
	moveq	#FX_CENTER+CRYSTAL_PITCH_BIAS,d5
	add.l	d0,d5
	bsr.w	fx_semitone
	mulu.w	#CRYSTAL_STEP_SCALE,d2
	moveq	#CRYSTAL_STEP_SHIFT,d0
	sub.w	d1,d0
	lsr.l	d0,d2
	neg.l	d2
	addi.l	#CRYSTAL_STEP_FULL,d2
	muls.l	#CRYSTAL_WINDOW_HALF,d2
	divs.l	d3,d2
	moveq	#CRYSTAL_STEP,d4
	bra.w	fx_y
crystal_window:
	moveq	#FX_ROW_PARA_6,d0
	bsr.w	fx_signed_setting
	move.l	#CRYSTAL_WINDOW_HALF,d3
	tst.l	d0
	bmi.b	crystal_window_shorter
	mulu.w	#CRYSTAL_WINDOW_STEP,d0
	add.l	d0,d3
	rts
crystal_window_shorter:
	addi.w	#FX_CENTER,d0
	move.w	d0,d1
	lsr.w	#CRYSTAL_WINDOW_BITS,d1
	addq.w	#2,d1
	moveq	#(1<<CRYSTAL_WINDOW_BITS)-1,d3
	and.w	d0,d3
	addi.w	#1<<CRYSTAL_WINDOW_BITS,d3
	lsl.l	d1,d3
	rts
crystal_set_damping:
	FX_X_LINE	CRYSTAL_DAMPING,0,EFFECT_DAMPING_STEP
	FX_END	0
crystal_set_feedback:
	; Feedback or Mix
	FX_CODE
	moveq	#0,d5
	move.w	FX_ROW_PARA_2(a1),d5
	move.l	d5,d2
	mulu.w	#FX_FEEDBACK_SCALE,d2
	moveq	#9,d0
	lsr.l	d0,d2
	moveq	#CRYSTAL_FEEDBACK,d4
	bsr.w	fx_x
	bsr.w	fx_gain
	lsr.l	#1,d2
	bsr.w	fx_mix_input
	moveq	#CRYSTAL_GAIN,d4
	bra.w	fx_x

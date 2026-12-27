TANK_PHASE             equ  1
TANK_RATE              equ  1
TANK_RATE_TARGET       equ  12
TANK_DRY               equ  2
TANK_DRY_TARGET        equ  12
TANK_SEND              equ  10
TANK_DIRECT            equ  7
TANK_OCTAVE            equ  10
TANK_GAIN              equ  8
TANK_POINTER           equ  2
TANK_LOWPASS           equ  6
TANK_CLEAN             equ  11
TANK_CUT               equ  11
TANK_RING_PART         equ  13952
TANK_FIRST_STORE       equ  13947
TANK_FULL              equ  $7fffff
TANK_RATE_START        equ  $266666
TANK_LAST              equ  127
TANK_SIZE_PARTS        equ  8
TANK_SIZE_PARTS_SHIFT  equ  3
ROOM_SIZE_PARTS        equ  5
TANK_SIZE_SEMITONE     equ  5
TANK_SIZE_SCALE        equ  31529
TANK_SIZE_STEP         equ  183
TANK_SIZE_STEP_SHIFT   equ  2
TANK_SIZE_SHIFT        equ  9+8
; From 72 to 104 it also raises TANK_CLEAN to .5 and opens the lowpass from .7
; to .95.
TANK_CLEAN_FROM        equ  72
TANK_CLEAN_STEPS       equ  32
TANK_LOWPASS_LEAST     equ  $5a0000
; Tone takes it from there to 1, or to .05 at -64.
TANK_LOWPASS_CLOSED    equ  $066666
; Feedback: up to 32 half 2 opens.
TANK_FEEDBACK_LOOP     equ  32
TANK_FEEDBACK_ENDLESS  equ  112-TANK_FEEDBACK_LOOP
TANK_GAIN_STEP         equ  37449
TANK_GAIN_STEP_MORE    equ  42443
TANK_GAIN_SHIFT        equ  2
TANK_FEEDBACK_LEFT     equ  72
TANK_MIX_SEND          equ  96
TANK_MIX_SEND_STEP     equ  4369
TANK_MIX_DRY           equ  TANK_LAST-TANK_MIX_SEND
TANK_MIX_DRY_STEP      equ  1057
TANK_COSINE_ROOT       equ  65241
TANK_DIRECT_STEP       equ  1463
TANK_DIRECT_SHIFT      equ  11
TANK_OCTAVE_MOST       equ  $16db6d

TANK_START	macro
	FX_X	TANK_PHASE,$800000
	FX_Y	TANK_RATE,TANK_RATE_START
	FX_Y	TANK_DRY,TANK_FULL
	FX_Y	TANK_DRY_TARGET,TANK_FULL>>8
	FX_X_RING	TANK_POINTER,TANK_FIRST_STORE
	FX_END	DSP_EFFECT_BUFFER_INIT
	endm

; Chorus: the words of the moving read, in the external RAM, one a group, at
; DSP_ROOM_LATE_Y and the address of the group's record.
ROOM_LATE_LEAST        equ  16

room_words:
	FX_KERNEL	DSP_ROOM_KERNEL,TANK_RING_PART
	TANK_START
tank_words:
	FX_KERNEL	DSP_TANK_KERNEL,TANK_RING_PART
	TANK_START

hall_set_mix:
	FX_CODE
	move.l	d5,d2
	moveq	#TANK_MIX_SEND,d0
	bsr.w	tank_limit
	mulu.w	#TANK_MIX_SEND_STEP,d2
	moveq	#TANK_SEND,d4
	bsr.w	fx_x
	moveq	#TANK_LAST,d2
	sub.l	d5,d2
	moveq	#TANK_MIX_DRY,d0
	bsr.w	tank_limit
	mulu.w	#TANK_MIX_DRY_STEP,d2
	moveq	#TANK_DRY_TARGET,d4
	bra.w	fx_y
room_set_echoes:
	FX_CODE
	moveq	#0,d3
	bra.b	tank_echoes
hall_set_echoes:
	FX_CODE
	moveq	#0,d3
	move.w	FX_ROW_PARA_4(a1),d3
tank_echoes:
	moveq	#0,d5
	move.w	FX_ROW_PARA_2(a1),d5
	moveq	#TANK_FEEDBACK_LOOP,d0
	bsr.w	tank_above
	moveq	#-TANK_FEEDBACK_ENDLESS,d0
	add.l	d2,d0
	mulu.w	#TANK_GAIN_STEP,d2
	tst.l	d0
	ble.b	tank_gain_known
	mulu.w	#TANK_GAIN_STEP_MORE,d0
	add.l	d0,d2
tank_gain_known:
	lsr.l	#TANK_GAIN_SHIFT,d2
	moveq	#TANK_GAIN,d4
	bsr.w	fx_y
	move.l	d3,d0
	bsr.w	tank_cosine
	moveq	#TANK_DIRECT,d4
	bsr.w	fx_y
	moveq	#TANK_LAST,d0
	sub.l	d3,d0
	bsr.w	tank_cosine
	move.l	d2,d0
	lsr.l	#1,d0
	add.l	d0,d2
	lsr.l	#1,d0
	add.l	d0,d2
	move.l	#TANK_OCTAVE_MOST,d0
	bsr.w	tank_limit
	moveq	#TANK_OCTAVE,d4
	bra.w	fx_y
room_set_size:
	FX_CODE
	moveq	#ROOM_SIZE_PARTS,d5
	bra.b	tank_size
tank_set_size:
	; Size, Tone and Low Cut together
	FX_CODE
	moveq	#TANK_SIZE_PARTS,d5
tank_size:
	mulu.w	FX_ROW_PARA_1(a1),d5
	move.l	d5,-(sp)
	lsr.l	#TANK_SIZE_PARTS_SHIFT,d5
	moveq	#TANK_CLEAN_FROM,d0
	bsr.w	tank_above
	moveq	#TANK_CLEAN_STEPS,d0
	bsr.w	tank_limit
	swap	d2
	move.l	d2,d3
	add.l	d2,d2
	moveq	#TANK_CLEAN,d4
	bsr.w	fx_x
	move.l	#TANK_LOWPASS_LEAST,d2
	add.l	d3,d2
	moveq	#FX_ROW_PARA_5,d0
	bsr.w	fx_signed_setting
	bpl.b	tank_tone_open
	neg.l	d0
	move.l	#TANK_LOWPASS_CLOSED,d3
	bra.b	tank_tone_way
tank_tone_open:
	move.l	#TANK_FULL,d3
tank_tone_way:
	bsr.w	fx_way
	moveq	#TANK_LOWPASS,d4
	bsr.w	fx_y
	move.l	#TANK_LAST*TANK_SIZE_PARTS,d0
	sub.l	(sp)+,d0
	divu.w	#TANK_SIZE_SEMITONE*TANK_SIZE_PARTS,d0
	moveq	#0,d5
	move.w	d0,d5
	swap	d0
	mulu.w	#TANK_SIZE_STEP,d0
	lsr.l	#TANK_SIZE_STEP_SHIFT,d0
	addi.w	#TANK_SIZE_SCALE,d0
	move.w	d0,d3
	bsr.w	fx_semitone
	mulu.w	d3,d2
	moveq	#TANK_SIZE_SHIFT,d0
	sub.w	d1,d0
	lsr.l	d0,d2
	move.l	d2,d3
	lsl.l	#8,d3
	moveq	#TANK_RATE_TARGET,d4
	bsr.w	fx_x
	moveq	#0,d5
	move.w	FX_ROW_PARA_6(a1),d5
	bsr.w	fx_low_cut
	add.l	d2,d3
	move.l	#TANK_FULL,d0
	mulu.l	d0,d1:d2
	divu.l	d3,d1:d2
	moveq	#TANK_CUT,d4
	bra.w	fx_y

tank_cosine:
	mulu.w	d0,d0
	move.w	#TANK_COSINE_ROOT,d1
	sub.w	d0,d1
	neg.w	d0
	addi.w	#TANK_LAST*TANK_LAST,d0
	mulu.w	d0,d1
	lsl.l	#2,d1
	swap	d1
	moveq	#TANK_FEEDBACK_LOOP,d0
	move.l	d5,d2
	bsr.b	tank_limit
	mulu.w	#TANK_DIRECT_STEP,d2
	mulu.w	d1,d2
	moveq	#TANK_DIRECT_SHIFT,d0
	lsr.l	d0,d2
	rts
tank_above:
	move.l	d5,d2
	sub.l	d0,d2
	bcc.b	tank_limited
	moveq	#0,d2
	rts
tank_limit:
	cmp.l	d0,d2
	bls.b	tank_limited
	move.l	d0,d2
tank_limited:
	rts

room_set_chorus:
	FX_CODE
	moveq	#ROOM_LATE_LEAST,d2
	add.l	d5,d2
	move.l	#DSP_ROOM_LATE_Y,d1
	add.l	a4,d1
	moveq	#MIDI_DSP_MEMORY_FLAG_Y,d0
	jmp	ui_dsp_memory_write.l

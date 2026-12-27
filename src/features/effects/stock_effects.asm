DSP_ONE               equ  $7fffff
DSP_FIVE_EIGHTHS      equ  $500000
DSP_THREE_QUARTERS    equ  $600000
DSP_MINUS_ONE         equ  -$800000
EFFECT_DAMPING_STEP   equ  $f800

; ---- Chorus and the Flangers ----
CHORUS_GAIN           equ  1
CHORUS_CENTRE         equ  10
CHORUS_DEPTH          equ  9
CHORUS_CURSORS        equ  4
CHORUS_LOOP           equ  5
CHORUS_WET            equ  6
CHORUS_DRY            equ  6
CHORUS_RING_WORDS     equ  512
CHORUS_RING_MIDDLE    equ  128
CHORUS_RING_LAST      equ  255
CHORUS_LOOP_START     equ  $199999
CHORUS_LOOP_MOST      equ  $74ea4b
CHORUS_GAIN_STEP      equ  $8000
FLANGER2_LOOP_LEAST   equ  $300000
FLANGER_LOOP_MOST     equ  $7c0000
EFFECT_RATE           equ  2
EFFECT_RATE_SHIFT     equ  11

chorus_words:
	FX_KERNEL	DSP_EFFECT_CHORUS_FLANGER_KERNEL,CHORUS_RING_WORDS
	FX_X_RING	CHORUS_CURSORS,0
	FX_Y_RING	CHORUS_CURSORS,CHORUS_RING_WORDS/2
	FX_END	DSP_EFFECT_BUFFER_INIT
flanger_words:
	FX_KERNEL	DSP_EFFECT_CHORUS_FLANGER_KERNEL,CHORUS_RING_WORDS
	FX_X_RING	CHORUS_CURSORS,0
	FX_Y_RING	CHORUS_CURSORS,CHORUS_RING_WORDS/2
	FX_X	CHORUS_GAIN,DSP_THREE_QUARTERS
	FX_END	DSP_EFFECT_BUFFER_INIT

effect_set_low_cut:
	; What the kernel takes out of its input goes by it.
	FX_CODE
	bsr.w	fx_low_cut
	moveq	#FX_CUT_PLACE,d4
	bra.w	fx_y
effect_set_speed:
	FX_Y_CURVE	EFFECT_RATE,EFFECT_RATE_SHIFT
	FX_END	0

chorus_set_sweep:
	; Depth or Delay
	FX_CODE
	moveq	#0,d3
	move.w	FX_ROW_PARA_2(a1),d3
	bra.b	chorus_sweep_centre
flanger2_set_sweep:
	; Depth, which is full at 0, or Delay
	FX_CODE
	moveq	#CONTROL_7BIT_MAX,d3
	sub.w	FX_ROW_PARA_4(a1),d3
chorus_sweep_centre:
	; Delay moves the middle by up to 96 words.
	moveq	#FX_ROW_PARA_5,d0
	bsr.w	fx_signed_setting
	move.l	#CHORUS_RING_MIDDLE,d2
	add.l	d0,d2
	asr.l	#1,d0
	add.l	d0,d2
	bra.b	chorus_send_sweep
flanger1_set_sweep:
	; The second setting is how far the sweep goes and moves its middle along, so
	; it starts at one word.
	FX_CODE
	moveq	#0,d3
	move.w	FX_ROW_PARA_2(a1),d3
	move.l	#CHORUS_RING_LAST,d0
	sub.l	d3,d0
	moveq	#1,d2
	add.w	d3,d2
	add.w	FX_ROW_PARA_5(a1),d2
	cmp.l	d0,d2
	bls.b	chorus_send_sweep
	move.l	d0,d2
chorus_send_sweep:
	moveq	#-1,d0
	add.l	d2,d0
	cmp.l	d0,d3
	bls.b	chorus_sweep_starts
	move.l	d0,d3
chorus_sweep_starts:
	move.l	#CHORUS_RING_LAST,d0
	sub.l	d2,d0
	cmp.l	d0,d3
	bls.b	chorus_sweep_known
	move.l	d0,d3
chorus_sweep_known:
	moveq	#CHORUS_CENTRE,d4
	bsr.w	fx_x
	move.l	d3,d2
	lsl.l	#2,d2
	moveq	#CHORUS_DEPTH,d4
	bra.w	fx_x

chorus_set_mix:
	FX_X_LINE	CHORUS_WET,0,$8000
	FX_Y_LINE	CHORUS_DRY,DSP_ONE,-$8000
	FX_END	0
chorus_set_feedback:
	FX_CODE
	moveq	#FX_ROW_PARA_4,d0
	bsr.w	fx_signed_setting
	move.l	#CHORUS_LOOP_START,d2
	move.l	#CHORUS_LOOP_MOST,d3
	bsr.w	fx_travel
	move.l	#DSP_ONE,d3
	mulu.w	#CHORUS_GAIN_STEP,d0
	sub.l	d0,d3
	moveq	#CHORUS_LOOP,d4
	bsr.w	fx_x
	move.l	d3,d2
	moveq	#CHORUS_GAIN,d4
	bra.w	fx_x

flanger1_set_mix:
	FX_CODE
	bsr.b	flanger1_set_wet
flanger1_set_regen:
	FX_CODE
	moveq	#0,d2
	move.w	FX_ROW_PARA_3(a1),d2
	moveq	#14,d0
	lsl.l	d0,d2
	addi.l	#DSP_FIVE_EIGHTHS,d2
	moveq	#FX_ROW_PARA_4,d0
	bsr.w	fx_signed_setting
	move.l	#FLANGER_LOOP_MOST,d3
	bsr.w	fx_travel
	moveq	#CHORUS_LOOP,d4
	bra.w	fx_x
flanger1_set_wet:
	FX_CODE
	moveq	#0,d3
	move.w	FX_ROW_PARA_3(a1),d3
	moveq	#15,d0
	lsl.l	d0,d3
	move.l	#DSP_ONE,d2
	sub.l	d3,d2
flanger_send_wet:
	moveq	#CHORUS_DRY,d4
	bsr.w	fx_y
	move.l	d3,d2
	tst.w	FX_ROW_PARA_6(a1)
	beq.b	flanger_wet_known
	neg.l	d2
flanger_wet_known:
	moveq	#CHORUS_WET,d4
	bra.w	fx_x
flanger2_set_feedback:
	FX_X_LINE	CHORUS_LOOP,FLANGER2_LOOP_LEAST,$8000
	FX_END	0
flanger2_set_mix:
	FX_CODE
	moveq	#0,d3
	move.w	FX_ROW_PARA_3(a1),d3
	moveq	#15,d0
	lsl.l	d0,d3
	move.l	#DSP_ONE,d2
	sub.l	d3,d2
	sub.l	d3,d2
	bra.b	flanger_send_wet

; ---- AutoWah ----
WAH_DECAY             equ  1
WAH_CUTOFF            equ  2
WAH_SENSE             equ  2
WAH_GLIDE             equ  3
WAH_DAMPING           equ  5
WAH_OUTPUT            equ  8
WAH_GLIDE_START       equ  $00a3d7
WAH_GLIDE_SUM         equ  $7ffffe
WAH_DECAY_START       equ  $0020c5

wah_words:
	FX_END	DSP_EFFECT_AUTO_WAH
wah_lowpass_set_mix:
	; 127 is the filter alone, 0 the dry sound
	FX_Y_LINE	WAH_OUTPUT,FX_MIX_LEAST,-FX_MIX_STEP
	FX_Y_LINE	FX_DRY_PLACE,FX_MIX_STEP*CONTROL_7BIT_MAX,-FX_MIX_STEP
	FX_END	0
wah_bandpass_set_mix:
	FX_X_LINE	WAH_OUTPUT,FX_MIX_LEAST,-FX_MIX_STEP
	FX_Y_LINE	FX_DRY_PLACE,FX_MIX_STEP*CONTROL_7BIT_MAX,-FX_MIX_STEP
	FX_END	0
wah_set_sense:
	FX_Y_LINE	WAH_SENSE,0,$10000
	FX_END	0
wah_set_cutoff:
	FX_X_LINE	WAH_CUTOFF,0,$10000
	FX_END	0
wah_set_resonance:
	FX_CODE
	moveq	#1,d0
	bsr.w	fx_curve
	neg.l	d2
	addi.l	#DSP_ONE,d2
	moveq	#WAH_DAMPING,d4
	bra.w	fx_x
wah_set_attack:
	FX_CODE
	moveq	#FX_ROW_PARA_5,d0
	bsr.w	fx_signed_setting
	move.l	#WAH_GLIDE_START,d2
	bsr.w	fx_rate
	move.l	#WAH_GLIDE_SUM,d3
	sub.l	d2,d3
	moveq	#WAH_GLIDE,d4
	bsr.w	fx_x
	move.l	d3,d2
	bra.w	fx_y
wah_set_decay:
	FX_CODE
	moveq	#FX_ROW_PARA_6,d0
	bsr.w	fx_signed_setting
	move.l	#WAH_DECAY_START,d2
	bsr.w	fx_rate
	neg.l	d2
	addi.l	#DSP_ONE,d2
	moveq	#WAH_DECAY,d4
	bra.w	fx_y

; ---- Overdrive ----
; The eight coefficients of the two filters stand in the group's buffer.
OVERDRIVE_TONE        equ  1
OVERDRIVE_DRIVE       equ  3
OVERDRIVE_FILTER      equ  5
OVERDRIVE_INPUT       equ  5
OVERDRIVE_COEFFICIENTS equ 4
OVERDRIVE_DRY         equ  6
OVERDRIVE_STATE       equ  7
OVERDRIVE_LEVEL       equ  14
OVERDRIVE_NO_FILTER   equ  $ffffff
OVERDRIVE_FILTERS     equ  4
OVERDRIVE_FILTER_LONGS equ 7
OVERDRIVE_TONE_START  equ  $199999
OVERDRIVE_TONE_SUM    equ  $7ffffe
OVERDRIVE_TONE_MOST   equ  $7ffffe
OVERDRIVE_TONE_LEAST  equ  $051eb8
OVERDRIVE_DIVIDEND    equ  $7f00000
OVERDRIVE_DIVISOR     equ  30

overdrive_words:
	FX_Y_RING	OVERDRIVE_COEFFICIENTS,0
	FX_X	OVERDRIVE_FILTER,OVERDRIVE_NO_FILTER
	FX_END	DSP_EFFECT_OVERDRIVE
overdrive_set_drive:
	; Drive or Gain, which has 16 steps
	FX_CODE
	moveq	#0,d5
	move.w	FX_ROW_PARA_1(a1),d5
	move.l	d5,d2
	swap	d2
	move.w	#WORD_MASK,d2
	moveq	#OVERDRIVE_DRIVE,d4
	bsr.w	fx_x
	moveq	#OVERDRIVE_DIVISOR,d0
	add.w	d0,d5
	move.l	#OVERDRIVE_DIVIDEND,d2
	divu.l	d5,d2
	moveq	#0,d0
	move.w	FX_ROW_PARA_2(a1),d0
	lsr.w	#3,d0
	mulu.l	d0,d2
	lsr.l	#4,d2
	bra.w	fx_y
overdrive_set_filter:
	; Amp Type: a new filter is loaded while the output is off, with its state at
	; 0.
	FX_CODE
	lsr.w	#3,d5
	moveq	#OVERDRIVE_FILTER,d1
	add.l	a4,d1
	moveq	#MIDI_DSP_MEMORY_FLAG_X,d0
	jsr	ui_dsp_memory_read.l
	cmpi.w	#OVERDRIVE_FILTERS,d5
	blo.b	overdrive_filter_known
	cmpi.l	#OVERDRIVE_NO_FILTER,d0
	bne.w	overdrive_filter_loaded
	moveq	#0,d5
overdrive_filter_known:
	cmp.l	d0,d5
	beq.w	overdrive_filter_loaded
	moveq	#0,d2
	moveq	#OVERDRIVE_LEVEL,d4
	bsr.w	fx_y
	move.l	d5,d2
	moveq	#OVERDRIVE_FILTER,d4
	bsr.w	fx_x
	moveq	#OVERDRIVE_STATE+3,d4
overdrive_clear_state:
	moveq	#0,d2
	bsr.w	fx_x
	subq.w	#1,d4
	cmpi.w	#OVERDRIVE_STATE,d4
	bhs.b	overdrive_clear_state
	mulu.w	#4*OVERDRIVE_FILTER_LONGS,d5
	lea	overdrive_filter_words(pc,d5.w),a3
	move.l	(a3)+,d2
	moveq	#OVERDRIVE_INPUT,d4
	bsr.w	fx_y
	bsr.w	fx_ring
	moveq	#OVERDRIVE_FILTER_LONGS-2,d4
overdrive_send_coefficient:
	move.l	(a3)+,d2
	move.l	d3,d1
	addq.l	#1,d3
	moveq	#MIDI_DSP_MEMORY_FLAG_Y,d0
	jsr	ui_dsp_memory_write.l
	dbra	d4,overdrive_send_coefficient
overdrive_set_level:
	; Level and Mix, which stand at 127 for 0
	FX_CODE
	moveq	#CONTROL_7BIT_MAX,d2
	sub.w	FX_ROW_PARA_6(a1),d2
	moveq	#CONTROL_7BIT_MAX,d0
	sub.w	FX_ROW_PARA_4(a1),d0
	mulu.w	d0,d2
	move.l	#DSP_ONE,d0
	mulu.l	d0,d1:d2
	divu.l	#CONTROL_7BIT_MAX*CONTROL_7BIT_MAX,d1:d2
	moveq	#OVERDRIVE_LEVEL,d4
	bsr.w	fx_y
	move.l	#FX_MIX_STEP,d2
	moveq	#0,d0
	move.w	FX_ROW_PARA_4(a1),d0
	mulu.l	d0,d2
	moveq	#OVERDRIVE_DRY,d4
	bra.w	fx_y
overdrive_filter_loaded:
	rts
overdrive_set_tone:
	FX_CODE
	moveq	#FX_ROW_PARA_5,d0
	bsr.w	fx_signed_setting
	move.l	#OVERDRIVE_TONE_START,d2
	move.l	#OVERDRIVE_TONE_MOST,d3
	tst.l	d0
	bpl.b	overdrive_tone_way
	neg.l	d0
	move.l	#OVERDRIVE_TONE_LEAST,d3
overdrive_tone_way:
	bsr.w	fx_way
	move.l	#OVERDRIVE_TONE_SUM,d3
	sub.l	d2,d3
	moveq	#OVERDRIVE_TONE,d4
	bsr.w	fx_x
	move.l	d3,d2
	bra.w	fx_y
overdrive_filter_words:
	dc.l	$1fffff,0,0,0,0,0,0
	dc.l	$03eab3,$c072b1,$7f8a09,$400000,$800000,$cd70a4,$6ab9f5
	dc.l	$051eb8,$c00d1c,$7ff2e4,$400000,$800000,$ca3d71,$6b851e
	dc.l	$067a0f,$ee147b,$1e147a,0,0,$d9999a,$566666

; ---- Amp Mod ----
AMP_MOD_SPREAD        equ  1
AMP_MOD_SHAPE         equ  1
AMP_MOD_DEPTH         equ  3
AMP_MOD_DRY           equ  3
AMP_MOD_FOLLOW        equ  4
AMP_MOD_SHAPE_SINE    equ  $080000
AMP_MOD_SHAPE_SQUARE  equ  465
AMP_MOD_FOLLOW_STEP   equ  256
amp_mod_words:
	FX_END	DSP_AMP_MODULATION_KERNEL
amp_mod_set_shape:
	FX_CODE
	mulu.w	d5,d5
	mulu.l	#AMP_MOD_SHAPE_SQUARE,d5
	move.l	#AMP_MOD_SHAPE_SINE,d2
	add.l	d5,d2
	moveq	#AMP_MOD_SHAPE,d4
	bra.w	fx_y
amp_mod_set_follow:
	FX_X_LINE	AMP_MOD_FOLLOW,0,AMP_MOD_FOLLOW_STEP
	FX_END	0
amp_mod_set_spread:
	FX_X_LINE	AMP_MOD_SPREAD,0,$10000
	FX_END	0
amp_mod_set_mix:
	FX_X_LINE	AMP_MOD_DEPTH,0,$10000
	FX_Y_LINE	AMP_MOD_DRY,DSP_ONE,-$10000
	FX_END	0

; ---- The Delays ----
DELAY_CURSOR          equ  1
PAN_DELAY_CURSOR      equ  1
PAN_DELAY_DAMPING     equ  2
DELAY_LENGTH          equ  2
DELAY_OFFSET          equ  2
DELAY_SPREAD_PARTS    equ  192
PAN_DELAY_OFFSET      equ  9
PAN_DELAY_RATIO_PARTS equ  96
DELAY_GLIDE           equ  3
DELAY_LOOP            equ  5
DELAY_WET             equ  5
DELAY_DRY             equ  6
DELAY_DAMPING         equ  9
PAN_DELAY_WET         equ  6
PAN_DELAY_DRY         equ  7
DELAY_GLIDE_WORD      equ  $001a37
DELAY_GLIDE_REST      equ  $7fe5c8
DELAY_LOOP_STEP       equ  $c000
MOD_DELAY_REST        equ  1
MOD_DELAY_LENGTH      equ  2
MOD_DELAY_GLIDE       equ  2
MOD_DELAY_RATE        equ  3
MOD_DELAY_DEPTH       equ  9
MOD_DELAY_CURSOR      equ  5
MOD_DELAY_GAIN        equ  5
MOD_DELAY_LOOP        equ  6
MOD_DELAY_WET         equ  7
MOD_DELAY_DRY         equ  7
MOD_DELAY_DAMPING     equ  8
MOD_DELAY_WET_START   equ  $250000
MOD_DELAY_GAIN_STEP   equ  $8000
MOD_DELAY_RATE_SHIFT  equ  12
MOD_DELAY_DEPTH_SHIFT equ  8

delay_words:
	FX_KERNEL	DSP_EFFECT_DELAY_KERNEL,FX_RING_WORDS
	FX_Y_RING	DELAY_CURSOR,0
	FX_X	DELAY_GLIDE,DELAY_GLIDE_WORD
	FX_Y	DELAY_GLIDE,DELAY_GLIDE_REST
	FX_END	DSP_EFFECT_BUFFER_INIT
pan_delay_words:
	FX_KERNEL	DSP_EFFECT_PAN_DELAY_KERNEL,FX_RING_WORDS
	FX_X_RING	PAN_DELAY_CURSOR,0
	FX_X	DELAY_GLIDE,DELAY_GLIDE_WORD
	FX_Y	DELAY_GLIDE,DELAY_GLIDE_REST
	FX_END	DSP_EFFECT_BUFFER_INIT
mod_delay_words:
	FX_KERNEL	DSP_EFFECT_MOD_DELAY_KERNEL,FX_RING_WORDS
	FX_X	MOD_DELAY_REST,DELAY_GLIDE_REST
	FX_Y	MOD_DELAY_GLIDE,DELAY_GLIDE_WORD
	FX_X_RING	MOD_DELAY_CURSOR,0
	FX_END	DSP_EFFECT_BUFFER_INIT

delay_set_time:
	; Time, or Spread, which is a part of it
	FX_CODE
	move.w	FX_ROW_PARA_1(a1),d5
	bsr.b	delay_curve
	move.l	d2,d3
	bsr.b	delay_send_time
	mulu.w	FX_ROW_PARA_6(a1),d3
	divu.w	#DELAY_SPREAD_PARTS,d3
	moveq	#0,d2
	sub.w	d3,d2
	moveq	#DELAY_OFFSET,d4
	bra.b	delay_send_offset
pan_delay_set_time:
	; Time or Ratio
	FX_CODE
	move.w	FX_ROW_PARA_1(a1),d5
	bsr.b	delay_curve
	move.l	d2,d3
	add.l	d2,d2
	bsr.b	delay_send_time
	moveq	#FX_ROW_PARA_6,d0
	bsr.w	fx_signed_setting
	muls.w	d0,d3
	divs.w	#PAN_DELAY_RATIO_PARTS,d3
	move.w	d3,d2
	moveq	#PAN_DELAY_OFFSET,d4
delay_send_offset:
	ext.l	d2
	bra.w	fx_x
delay_send_time:
	lsl.l	#4,d2
	moveq	#DELAY_LENGTH,d4
	bra.w	fx_y
delay_curve:
	moveq	#0,d2
	lea	MIDI_DELAY_CURVE_TABLE.l,a0
	move.w	(a0,d5.w*2),d2
	rts
delay_set_feedback:
	FX_X_LINE	DELAY_LOOP,0,DELAY_LOOP_STEP
	FX_END	0
delay_set_damping:
	FX_X_LINE	DELAY_DAMPING,0,EFFECT_DAMPING_STEP
	FX_END	0
pan_delay_set_damping:
	FX_X_LINE	PAN_DELAY_DAMPING,0,EFFECT_DAMPING_STEP
	FX_END	0
mod_delay_set_damping:
	FX_X_LINE	MOD_DELAY_DAMPING,0,EFFECT_DAMPING_STEP
	FX_END	0
delay_set_mix:
	FX_Y_LINE	DELAY_WET,0,$10000
	FX_X_LINE	DELAY_DRY,DSP_ONE,-$10000
	FX_END	0
pan_delay_set_mix:
	FX_X_LINE	PAN_DELAY_WET,0,$10000
	FX_Y_LINE	PAN_DELAY_WET,0,$10000
	FX_X_LINE	PAN_DELAY_DRY,DSP_ONE,-$10000
	FX_END	0

mod_delay_set_time:
	; Time or Depth, which is a part of the Time
	FX_CODE
	move.w	FX_ROW_PARA_1(a1),d5
	bsr.w	delay_curve
	add.l	d2,d2
	move.l	d2,d3
	moveq	#MOD_DELAY_LENGTH,d4
	bsr.w	fx_x
	mulu.w	FX_ROW_PARA_3(a1),d3
	lsr.l	#MOD_DELAY_DEPTH_SHIFT,d3
	move.l	d3,d2
	moveq	#MOD_DELAY_DEPTH,d4
	bra.w	fx_x
mod_delay_set_speed:
	FX_Y_CURVE	MOD_DELAY_RATE,MOD_DELAY_RATE_SHIFT
	FX_END	0
mod_delay_set_mix:
	; Below 0 the echoes fade out; above it the dry sound does, and they come to
	; its level.
	FX_CODE
	moveq	#FX_ROW_PARA_4,d0
	bsr.w	fx_signed_setting
	move.l	#MOD_DELAY_WET_START,d2
	move.l	#DSP_FIVE_EIGHTHS,d3
	move.l	d3,d5
	tst.l	d0
	bmi.b	mod_delay_less
	addq.l	#1,d0
	cmpi.w	#1,d0
	bne.b	mod_delay_more
	moveq	#0,d0
mod_delay_more:
	bsr.w	fx_way
	exg	d2,d5
	moveq	#0,d3
	bsr.w	fx_way
	bra.b	mod_delay_send_mix
mod_delay_less:
	neg.l	d0
	moveq	#0,d3
	bsr.w	fx_way
	exg	d2,d5
mod_delay_send_mix:
	moveq	#MOD_DELAY_DRY,d4
	bsr.w	fx_y
	move.l	d5,d2
	bra.w	fx_x
mod_delay_set_feedback:
	FX_X_LINE	MOD_DELAY_LOOP,0,DELAY_LOOP_STEP
	FX_Y_LINE	MOD_DELAY_GAIN,DSP_ONE,-MOD_DELAY_GAIN_STEP
	FX_END	0

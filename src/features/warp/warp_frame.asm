; Warp's words of a voice frame (p34-p41), its last: each oscillator's mode
; and three parameters of its amount.

warp_frame:
	lea	warp_frame_osc2(pc),a0
	move.b	SOUND_WARP1_MODE(a4),d0
	beq.b	warp_osc_off
	move.l	FRAME_SUM_W1_WARP(a4),d1
	moveq	#0,d4
	bra.b	warp_osc
warp_frame_osc2:
	lea	voice_frame_end(pc),a0
	moveq	#0,d0
	move.b	SOUND_WARP2_MODE(a4),d0
	beq.b	warp_osc_off
	move.l	FRAME_SUM_W2_WARP(a4),d1
	moveq	#WARP_DSP_OSC2,d4
warp_osc:
	cmpi.w	#WARP_MODE_QUANTIZE,d0
	bhi.w	to_warp_more
	swap	d1
	cmpi.w	#WARP_AMOUNT_MAX,d1
	bhi.b	warp_osc_amount_end
warp_osc_amount:
	move.w	warp_osc_modes(pc,d0.w*2),d0
	jmp	warp_osc_modes(pc,d0.w)
warp_osc_modes:
	dc.w	warp_osc_off-warp_osc_modes
	dc.w	warp_osc_bend_plus-warp_osc_modes
	dc.w	warp_osc_bend_minus-warp_osc_modes
	dc.w	warp_osc_bend_plus_minus-warp_osc_modes
	dc.w	warp_osc_pwm-warp_osc_modes
	dc.w	warp_osc_asym_plus-warp_osc_modes
	dc.w	warp_osc_asym_minus-warp_osc_modes
	dc.w	warp_osc_asym_plus_minus-warp_osc_modes
	dc.w	to_warp_mirror-warp_osc_modes
	dc.w	to_warp_quantize-warp_osc_modes
	if	*-warp_osc_modes<>2*(WARP_MODE_QUANTIZE+1)
	error	"warp_osc_modes needs one entry a mode up to Quantize"
	endif
warp_osc_off:
	moveq	#WARP_DSP_OFF,d1
	if	WARP_DSP_OFF<>0
	error	"warp_osc_off sends WARP_DSP_OFF and its parameters as zeros"
	endif
	move.l	d1,(a6)
	move.l	d1,(a6)
	move.l	d1,(a6)
	nop
	move.l	d1,(a6)
	jmp	(a0)
warp_osc_amount_end:
	; D1.w past 0..WARP_AMOUNT_MAX -> that end.
	tst.w	d1
	spl	d1
	andi.w	#WARP_AMOUNT_MAX,d1
	bra.b	warp_osc_amount
warp_osc_bend_plus_minus:
	subi.w	#WARP_AMOUNT_CENTER,d1
	move.l	#WARP_BEND_K_BASE,d2
	bra.b	warp_osc_bend
warp_osc_bend_minus:
	neg.w	d1
warp_osc_bend_plus:
	move.l	#WARP_BEND_K_BASE_SIDED,d2
warp_osc_bend:
	moveq	#WARP_DSP_BEND,d3
	add.w	d1,d1
	add.w	d1,d1
	move.l	d2,d0
	sub.w	d1,d0
	add.w	d1,d2
	moveq	#WARP_BEND_K_SHIFT,d1
	move.l	d3,(a6)
	lsl.l	d1,d2
	bra.b	warp_osc_ratio
warp_osc_pwm:
	moveq	#WARP_DSP_PWM,d0
	move.l	d0,(a6)
	moveq	#WARP_PWM_AMOUNT_MAX,d0
	cmp.w	d0,d1
	bls.b	warp_osc_pwm_width
	move.w	d0,d1
warp_osc_pwm_width:
	move.l	#WARP_PWM_WIDTH_ONE,d0
	sub.w	d1,d0
	move.l	#WARP_PWM_NUMERATOR,d2
warp_osc_ratio:
	divu.l	d0,d2
	moveq	#0,d1
	move.l	d2,(a6)
	move.l	d1,(a6)
	move.l	d1,(a6)
	jmp	(a0)
warp_osc_asym_plus:
	muls.w	#-WARP_ASYM_KNEE_STEP_SIDED,d1
	bra.b	warp_osc_asym
warp_osc_asym_minus:
	muls.w	#WARP_ASYM_KNEE_STEP_SIDED,d1
	bra.b	warp_osc_asym
warp_osc_asym_plus_minus:
	subi.w	#WARP_AMOUNT_CENTER,d1
	muls.w	#-(WARP_ASYM_KNEE_STEP>>2),d1
	lsl.l	#2,d1
warp_osc_asym:
	moveq	#WARP_DSP_ASYM,d3
	addi.l	#WARP_HALF_TURN,d1
	move.l	#WARP_TURN,d0
	sub.l	d1,d0
	moveq	#WARP_ASYM_KNEE_SHIFT,d2
	move.l	d3,(a6)
	lsr.l	d2,d0
	move.l	d1,(a6)
	lsr.l	d2,d1
	move.l	#WARP_ASYM_NUMERATOR,d2
	move.l	d2,d3
	divu.l	d1,d2
	divu.l	d0,d3
	move.l	d2,(a6)
	move.l	d3,(a6)
	jmp	(a0)

warp_osc_more:
	cmp.l	a1,d1
	bls.b	warp_osc_depth
	tst.l	d1
	spl	d1
	extb.l	d1
	and.l	#FRAME_Q16_LEVEL_MAX,d1
warp_osc_depth:
	move.l	d1,d2
	lsr.l	#WARP_DEPTH_SHIFT,d2
	add.l	d2,d1
	lsr.l	#WARP_DEPTH_SHIFT,d2
	add.l	d2,d1
	subi.w	#WARP_MODE_AM,d0
	bcc.b	warp_osc_gains
	lsr.l	#23-16,d1
	move.w	d1,d2
	mulu.w	d2,d2
	swap	d2
	addq.w	#WARP_MODE_AM-WARP_MODE_SYNC,d0
	bne.b	warp_osc_index
	mulu.w	d2,d1
	swap	d1
	mulu.w	#WARP_SYNC_STEP,d1
	lsr.l	#8,d1
	lsr.l	#WARP_SYNC_STEP_SHIFT-8,d1
	addi.l	#WARP_SYNC_ONE,d1
	moveq	#WARP_DSP_SYNC,d3
	bra.b	warp_osc_waits
warp_osc_index:
	moveq	#WARP_DSP_FM,d3
	subq.w	#WARP_MODE_FM-WARP_MODE_SYNC,d0
	beq.b	warp_osc_fm
	moveq	#WARP_DSP_FM_NOISE,d3
warp_osc_fm:
	move.w	d2,d1
	mulu.w	d2,d1
	lsr.l	#8,d1
	lsr.l	#32-22-8,d1
warp_osc_waits:
	eor.b	d4,d3
	moveq	#-1,d2
warp_osc_more_words:
	move.l	d3,(a6)
	move.l	d1,(a6)
	move.l	d2,(a6)
	nop
	move.l	d2,(a6)
	jmp	(a0)
warp_osc_gains:
	moveq	#WARP_DSP_OFF,d3
	moveq	#0,d2
	subq.w	#WARP_MODE_RM-WARP_MODE_AM,d0
	bcs.b	warp_osc_more_words
	beq.b	warp_osc_rm
	moveq	#0,d1
warp_osc_rm:
	move.l	d1,d2
	bra.b	warp_osc_more_words

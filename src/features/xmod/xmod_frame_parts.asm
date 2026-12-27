frame_ring_am:
	tst.b	BOARD1_FLAG.w
	bne.w	frame_ring_mix
	move.l	FRAME_SUM_FM_AMOUNT(a4),d0
	cmp.l	a1,d0
	bhi.b	frame_ring_am_depth_end
frame_ring_am_depth:
	move.l	d0,d1
	move.l	FRAME_SUM_MIX_WAVE1(a4),d0
	cmp.l	a1,d0
	bhi.b	frame_ring_am_wave1_end
frame_ring_am_wave1:
	lsr.l	#Q16_TO_Q8_SHIFT,d1
	lsr.l	#Q16_TO_Q8_SHIFT,d0
	mulu.w	d0,d1
	lsr.l	#XMOD_AM_SCALE_SHIFT,d1
	bra.w	frame_ring_mix_level
frame_ring_am_depth_end:
	tst.l	d0
	bmi.b	frame_ring_am_depth_none
	move.l	a1,d0
	bra.b	frame_ring_am_depth
frame_ring_am_depth_none:
	moveq	#0,d0
	bra.b	frame_ring_am_depth
frame_ring_am_wave1_end:
	tst.l	d0
	bmi.b	frame_ring_am_wave1_none
	move.l	a1,d0
	bra.b	frame_ring_am_wave1
frame_ring_am_wave1_none:
	moveq	#0,d0
	bra.b	frame_ring_am_wave1

xmod_frame_amount_end:
	tst.l	d0
	bmi.b	xmod_frame_amount_none
	move.l	a1,d0
	bra.w	xmod_frame_amount
xmod_frame_amount_none:
	moveq	#0,d0
	bra.w	xmod_frame_amount
xmod_frame_other:
	bcs.b	xmod_frame_pm_am
	subq.b	#XMOD_MODE_PM12-XMOD_MODE_FM12,d1
	bne.b	xmod_frame_past
	move.l	d0,d2
	neg.l	d2
	ori.w	#XMOD_DIR_OSC1_TO_OSC2,d2
	bra.w	xmod_frame_words
xmod_frame_pm_am:
	addq.b	#XMOD_MODE_FM12-XMOD_MODE_PM,d1
	bne.b	xmod_frame_am
	move.l	d0,d2
	neg.l	d2
	andi.w	#~XMOD_DIR_OSC1_TO_OSC2,d2
	bra.w	xmod_frame_words
xmod_frame_am:
	moveq	#0,d0
	bra.w	xmod_frame_words
xmod_frame_past:
	bra.w	xmod_frame_fm

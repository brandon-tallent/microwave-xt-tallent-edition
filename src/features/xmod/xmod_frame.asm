; X-Mod's words of a voice frame (p27-p29), after the Amp's, whose last (p26)
; it sends.

xmod_frame:
	move.l	d0,(a6)
	move.l	FRAME_SUM_FM_AMOUNT(a4),d0
	cmp.l	a1,d0
	bhi.w	xmod_frame_amount_end
xmod_frame_amount:
	tst.b	BOARD1_FLAG.w
	bne.w	to_xmod_board1
	moveq	#0,d2
	move.b	SOUND_XMOD_MODE(a4),d1
	beq.b	xmod_frame_fm
	subq.b	#XMOD_MODE_FM12,d1
	bne.w	xmod_frame_other
	moveq	#XMOD_DIR_OSC1_TO_OSC2,d2
xmod_frame_fm:
	lsr.l	#Q16_TO_Q8_SHIFT,d0
	move.w	d0,d1
	mulu.w	d0,d0
	swap	d0
	mulu.w	d1,d0
	lsr.l	#8,d0
xmod_frame_words:
	move.l	d0,(a6)
	move.l	SOUND_MIX_NOISE(a4),d0
	clr.w	d0
	move.l	d0,(a6)
	move.l	d2,(a6)

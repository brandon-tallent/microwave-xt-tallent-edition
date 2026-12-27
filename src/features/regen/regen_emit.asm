regen_frame_starts:
	; p31..p33: the DSP falls from full, by a first step of its own.
	addq.l	#REGEN_DSP_START,d6
	move.l	d6,(a6)
	move.l	d5,d1
	lsl.l	#REGEN_PEAK_RANGE_SHIFT,d1
	mulu.l	d1,d2:d0
	move.l	d2,(a6)
	; the first step: a sample's mean over the first turn
	jsr	regen_fall_bend.l
	jsr	regen_law.l
	moveq	#0,d0
	move.b	REGEN_SENT+REGEN_AMP(a3),d0
	bsr.b	regen_rate_dsp
	mulu.l	#REGEN_TURN_SAMPLES,d0
	moveq	#REGEN_FRAME_SHIFT,d1
	lsr.l	d1,d0
	jsr	regen_way.l
	not.w	d0
	mulu.w	d5,d0
	swap	d0
	mulu.w	#REGEN_TURN_RECIPROCAL,d0
	lsr.l	#REGEN_TURN_SHIFT,d0
	neg.l	d0
	move.l	d0,(a6)
	moveq	#0,d0
	jmp	regen_frame_done.l

regen_rate_dsp:
	move.w	(REGEN_RATE_RAM.w,d0.w*2),d0
	bne.b	regen_rate_dsp_done
	move.l	#REGEN_RATE_MAX,d0
regen_rate_dsp_done:
	rts

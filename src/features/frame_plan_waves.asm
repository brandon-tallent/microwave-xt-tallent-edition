plan_waves:
	move.b	SOUND_WAVE1_KEYTRACK(a4),d0
	bsr.b	plan_wave_keytrack
	move.w	d0,PLAN_WAVE1_KEYTRACK(a4)
	tst.b	SOUND_WAVE2_LINK(a4)
	bne.b	plan_waves_linked
	move.b	SOUND_WAVE2_KEYTRACK(a4),d0
	bsr.b	plan_wave_keytrack
plan_waves_linked:
	move.w	d0,PLAN_WAVE2_KEYTRACK(a4)
	moveq	#0,d2
	move.b	SOUND_WAVE1_START_WAVE(a4),d2
	move.b	SOUND_WAVE1_FINE(a4),d0
	bsr.b	plan_wave_base
	movea.l	d2,a2
	moveq	#(FRAME_SUM_WAVE1_START-FRAME_SUMS)/4,d3
	jsr	plan_base.l
	moveq	#0,d2
	move.b	SOUND_WAVE2_START_WAVE(a4),d2
	move.b	SOUND_WAVE2_FINE(a4),d0
	bsr.b	plan_wave_base
	move.l	d2,d0
	sub.l	a2,d0
	move.l	d0,PLAN_WAVE2_LINKED(a4)
	moveq	#(FRAME_SUM_WAVE2_START-FRAME_SUMS)/4,d3
	jmp	plan_base.l
plan_wave_keytrack:
	subi.b	#KEYTRACK_CENTRE,d0
	ext.w	d0
	lsl.w	#WAVE_START_KEYTRACK_PRODUCT_SHIFT,d0
	rts
plan_wave_base:
	swap	d2
	move.b	SOUND_INTERP(a4),d1
	subq.b	#INTERP_E352,d1
	cmpi.b	#INTERP_LAST-INTERP_E352,d1
	bhi.b	plan_wave_base_halves
	jsr	morph_fine.l
	mulu.w	#MORPH_FINE_SCALE,d0
	add.l	d0,d2
plan_wave_base_halves:
	add.l	d2,d2
	rts

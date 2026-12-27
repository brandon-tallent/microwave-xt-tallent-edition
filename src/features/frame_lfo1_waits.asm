frame_lfo1_waits:
	; The Delay runs: no LFO1 yet.
	addi.w	#LFO_DELAY_FRAME,VOICE_LFO1_DELAY_COUNTER(a3)
	moveq	#0,d0
	move.w	d0,SOUND_LFO1_PHASE_CACHE(a4)
frame_lfo1_still:
	moveq	#LFO_STILL_INCREMENT,d4
	jmp	frame_lfo1_out.l
frame_lfo1_follows:
	move.w	SOUND_LFO1_PHASE_CACHE(a4),VOICE_LFO1_PHASE_STATE(a3)
	move.w	SOUND_SHARED_LFO1_OUTPUT(a4),d1
	tst.b	SOUND_SHARED_MODULATORS_UPDATED(a4)
	bne.b	frame_lfo1_shared
	move.w	d1,VOICE_LFO1_OUTPUT(a3)
	andi.w	#BYTE_MASK,d0
	jmp	frame_lfo1_free.l
frame_lfo1_shared:
	move.w	d1,d0
	bra.b	frame_lfo1_still

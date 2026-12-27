frame_lfo2_coupled:
	; On LFO1's phase, Phase further.
	bsr.b	frame_lfo2_coupled_phase
	jmp	frame_lfo2_phase.l
frame_lfo2_uneven_coupled:
	bsr.b	frame_lfo2_coupled_phase
	jmp	frame_lfo2_uneven_phase.w
frame_lfo2_coupled_phase:
	move.w	d4,d1
	moveq	#0,d3
	move.b	SOUND_LFO2_PHASE(a4),d3
	add.w	d3,d3
	lsl.w	#8,d3
	add.w	VOICE_LFO1_PHASE_STATE(a3),d3
	rts
frame_lfo2_follows:
	move.w	SOUND_LFO2_PHASE_CACHE(a4),VOICE_LFO2_PHASE_STATE(a3)
	move.w	SOUND_SHARED_LFO2_OUTPUT(a4),VOICE_LFO2_OUTPUT(a3)
	tst.b	SOUND_SHARED_MODULATORS_UPDATED(a4)
	bne.b	frame_lfo2_shared
	andi.w	#BYTE_MASK,d0
	jmp	frame_lfo2_free.l
frame_lfo2_shared:
	jmp	frame_lfos_done.l
frame_lfo2_clock_waits:
	clr.w	SOUND_LFO2_PHASE_CACHE(a4)
frame_lfo2_waits:
	addi.w	#LFO_DELAY_FRAME,VOICE_LFO2_DELAY_COUNTER(a3)
	moveq	#0,d0
	bra.b	frame_lfo2_holds
frame_lfo2_sample_hold:
	move.w	VOICE_LFO2_OUTPUT(a3),d0
	move.w	d3,d2
	sub.w	d1,d2
	eor.w	d2,d3
	bpl.b	frame_lfo2_holds
	tst.b	SOUND_LFO2_RATE(a4)
	beq.b	frame_lfo2_holds
	mulu.w	#SYNTH_PRNG_MULTIPLIER,d5
	addi.w	#SYNTH_PRNG_INCREMENT_LOW,d5
	move.w	d5,d0
frame_lfo2_holds:
	jmp	frame_lfo2_out.l

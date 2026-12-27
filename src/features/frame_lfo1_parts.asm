frame_lfo1_sample_hold:
	; A new value when the phase changes sign, unless the Rate is 0.
	move.w	VOICE_LFO1_OUTPUT(a3),d0
	move.w	d3,d2
	sub.w	d4,d2
	eor.w	d2,d3
	bpl.b	frame_lfo1_holds
	tst.b	SOUND_LFO1_RATE(a4)
	beq.b	frame_lfo1_holds
	mulu.w	#SYNTH_PRNG_MULTIPLIER,d5
	addi.w	#SYNTH_PRNG_INCREMENT_LOW,d5
	move.w	d5,d0
frame_lfo1_holds:
	jmp	frame_lfo1_out.l

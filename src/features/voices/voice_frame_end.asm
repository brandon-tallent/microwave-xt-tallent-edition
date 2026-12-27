; The end of every voice frame.

voice_frame_end:
	; After a frame's last word.
	tst.b	VOICE_FRAME_TAIL(a3)
	bne.w	to_frame_more
voice_frame_stop:
	; What the next frame starts from, which gives the DSP the time to take the
	; last word: the Mod #1..#4 Amount sums and the shift of the gains' ramp.
	movem.l	FRAME_SUM_SLOT_AMOUNTS(a4),d0-d3
	movem.l	d0-d3,VOICE_SLOT_AMOUNTS(a3)
	move.b	#AMP_RAMP_SHIFT_DEFAULT,VOICE_AMP_RAMP_SHIFT(a3)
voice_frame_stop_wait:
	tst.b	FRAME_PORT_CVR(a6)
	bmi.b	voice_frame_stop_wait
	move.b	#FRAME_DSP_COMMAND_STOP,FRAME_PORT_CVR(a6)
	rts

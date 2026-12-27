frame_amp_level_back:
	move.w	REGEN_LAST+REGEN_AMP(a3),VOICE_AMP_ENVELOPE(a3)
	rts

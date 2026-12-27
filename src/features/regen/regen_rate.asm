; Regen envelopes: the rate of a Decay or Release time
; (features/region_modpages.asm).

regen_rate:
	cmpi.w	#REGEN_RATE_COUNT,d0
	bhs.b	regen_rate_long
	move.w	regen_rates(pc,d0.w*2),d7
	rts
regen_rate_long:
	move.w	(ENV_TIME_COEFFICIENT_CURVE.l,d0.w*2),d7
	movea.w	d7,a0
	mulu.w	d7,d7
	clr.w	d7
	swap	d7
	add.w	a0,d7
	addq.w	#1,d7
	lsr.w	#1,d7
	rts
regen_rates:
	; time 0, past a word, is over at once (REGEN_RATE_MAX for the DSP)
	dc.w	0,40647,30000,24044,20010,17025,14693,12817,11268
	dc.w	9970,8861,7905,7077,6353,5718,5155,4654,4212
	dc.w	3815,3458,3141,2853
regen_rates_end:
	if	regen_rates_end-regen_rates<>REGEN_RATE_COUNT*2
	error	"regen_rates must hold REGEN_RATE_COUNT words"
	endif

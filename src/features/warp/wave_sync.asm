frame_wave_sync:
	bclr	#FRAME_WAVES_SYNC_BIT,d0
	sub.l	d5,d0
	clr.b	d0
	cmp.l	a1,d1
	bls.b	frame_wave_sync_amount
	tst.l	d1
	bmi.b	frame_wave_sync_done
	move.l	a1,d1
frame_wave_sync_amount:
	lsr.l	#8,d1
	lsr.l	#Q16_TO_WARP_SYNC_PITCH_SHIFT-8,d1
	tblu.w	(warp_sync_pitches,pc),d1
	add.w	d1,d6
	bcc.b	frame_wave_sync_done
	moveq	#-1,d6
frame_wave_sync_done:
	rts
warp_sync_pitches:
	dc.w	0,131,953,2629,4749,6905,8917,10742,12386
	if	*-warp_sync_pitches<>2*(128/16+1)
	error	"warp_sync_pitches needs one word for each 16 of the amount, and its end"
	endif

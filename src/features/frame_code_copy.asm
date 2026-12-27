frame_code_to_ram:
	lea	frame_code_low_image.l,a0
	lea	FRAME_CODE_LOW.w,a1
	move.w	#FRAME_CODE_LOW_BYTES/2-1,d0
	bsr.b	frame_code_copy
	lea	FRAME_CODE.l,a1
	move.w	#FRAME_CODE_BYTES/2-1,d0
	bsr.b	frame_code_copy
	lea	FRAME_CODE_CLOCK.w,a1
	moveq	#FRAME_CODE_CLOCK_BYTES/2-1,d0
	pea	frame_plans_none.l
frame_code_copy:
	move.w	(a0)+,(a1)+
	dbra	d0,frame_code_copy
	rts

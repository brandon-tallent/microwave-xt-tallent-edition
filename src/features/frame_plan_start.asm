frame_plans_none:
	lea	(SOUND_POOL_BASE+PLAN_BYTES).l,a0
	lea	FRAME_WORKS.l,a1
	moveq	#-1,d1
	moveq	#SOUND_POOL_SLOT_LAST,d0
frame_plans_none_sound:
	move.l	a1,PLAN_WORK-PLAN_BYTES(a0)
	move.l	d1,PLAN_GENERATION-PLAN_BYTES(a0)
	move.b	d1,SOUND_F1_KEYTRACK(a0)
	move.b	d1,SOUND_WAVE2_LINK(a0)
	move.l	d1,PLAN_GLOBALS-PLAN_BYTES(a0)
	move.w	d1,WORK_MODULATION(a1)
	move.w	d1,WORK_CURVE_TABLES(a1)
	move.w	d1,WORK_CURVE_TABLES+REGEN_TABLE_BYTES(a1)
	move.w	d1,WORK_CURVE_TABLES+2*REGEN_TABLE_BYTES(a1)
	lea	SOUND_RECORD_STRIDE(a0),a0
	lea	FRAME_WORK_BYTES(a1),a1
	dbra	d0,frame_plans_none_sound

	move.l	d7,-(sp)
	lea	REGEN_RATE_RAM.w,a1
	moveq	#0,d0
frame_start_rate:
	jsr	regen_rate.l
	move.w	d7,(a1)+
	addq.w	#1,d0
	cmpi.w	#CONTROL_7BIT_MAX,d0
	bls.b	frame_start_rate
	move.l	(sp)+,d7
	jmp	pitch_steps_to_ram.l

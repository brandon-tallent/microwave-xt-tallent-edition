regen_fall_release:
	moveq	#0,d6
	move.w	REGEN_FIELD_RELEASE*4(a5),d0
	bra.b	regen_fall_time
regen_fall_floor_clamp:
	tst.l	d6
	spl	d6
	extb.l	d6
	and.l	d7,d6
	bra.b	regen_fall_floor
regen_fall_time_clamp:
	tst.w	d0
	spl	d0
	and.w	d7,d0
	bra.b	regen_fall_moves

regen_fall:
	tst.b	d0
	bne.b	regen_fall_release
	move.l	REGEN_FIELD_SUSTAIN*4(a5),d6
	cmp.l	d7,d6
	bhi.b	regen_fall_floor_clamp
regen_fall_floor:
	lsr.l	#Q16_TO_Q8_SHIFT,d6
	move.w	REGEN_FIELD_DECAY*4(a5),d0
	cmp.w	d6,d5
	bls.b	regen_fall_at_floor
regen_fall_time:
	cmp.w	d7,d0
	bhi.b	regen_fall_time_clamp
regen_fall_moves:
	cmp.w	REGEN_KEY(a2),d6
	bne.b	regen_fall_new_stage
	cmp.w	REGEN_LAST(a2),d5
	bne.b	regen_fall_enter
	move.w	#ENV_FULL,d5
	sub.w	d6,d5
	move.w	REGEN_PART(a2),d1
	move.w	PLAN_FALL+REGEN_STAGE_FLIP(a4),d3
	movea.l	PLAN_FALL+REGEN_STAGE_TABLE(a4),a0
regen_fall_step:
	move.w	(REGEN_RATE_RAM.w,d0.w*2),d2
	beq.b	regen_fall_ends
	add.w	d2,d1
	bcs.b	regen_fall_ends
	move.w	d1,REGEN_PART(a2)
	eor.w	d3,d1
	REGEN_TABLE_PLACE d1
	tblu.w	(a0),d1
	not.w	d3
	eor.w	d3,d1
	mulu.w	d5,d1
	swap	d1
	add.w	d1,d6
regen_fall_ends:
	move.w	d6,d5
	move.w	d5,REGEN_LAST(a2)
	move.w	d5,REGEN_LEVEL(a2)
	rts
regen_fall_at_floor:
	cmp.w	REGEN_KEY(a2),d6
	bne.b	regen_fall_new_floor
	move.w	d6,d5
	move.w	d5,REGEN_LEVEL(a2)
	moveq	#-1,d1
	rts
regen_fall_new_floor:
	; Another stage or floor starts where it ends; the DSP's words need making
	; again.
	move.w	d6,REGEN_KEY(a2)
	move.b	d7,REGEN_MAKE(a2)
	cmp.w	d7,d0
	bls.b	regen_fall_ends
	tst.w	d0
	spl	d0
	and.w	d7,d0
	bra.b	regen_fall_ends
regen_fall_new_stage:
	; Another stage, or a floor that moves: the level goes on from where it is in
	; it.
	move.w	d6,REGEN_KEY(a2)
	move.b	d7,REGEN_MAKE(a2)
regen_fall_enter:
	lea	PLAN_FALL(a4),a0
	move.w	(a0)+,d3
	move.w	d5,d2
	sub.w	d6,d2
	swap	d2
	clr.w	d2
	move.w	#ENV_FULL,d5
	sub.w	d6,d5
	divu.w	d5,d2
	bvs.b	regen_fall_enter_part
	not.w	d2
regen_fall_enter_part:
	eor.w	d3,d2
	move.w	(a0)+,d1
	beq.b	regen_fall_enter_straight
	mulu.w	d1,d2
	moveq	#0,d1
	swap	d2
	move.w	d2,d1
	andi.w	#REGEN_EXP_FRACTION,d1
	tblu.w	(regen_exp_table).l,d1
	clr.b	d2
	rol.w	#4,d2
	lsl.l	d2,d1
	subi.l	#REGEN_POWER_ONE,d1
	moveq	#0,d2
	divu.l	(a0)+,d1:d2
	swap	d2
	eor.w	d3,d2
	move.w	d2,d1
	movea.l	(a0),a0
	bra.w	regen_fall_step
regen_fall_enter_straight:
	eor.w	d3,d2
	move.w	d2,d1
	movea.l	REGEN_STAGE_TABLE-REGEN_STAGE_RANGE(a0),a0
	bra.w	regen_fall_step

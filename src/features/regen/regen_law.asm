; Regen envelopes: the law (features/region_modpages.asm).

regen_law:
	cmp.w	REGEN_LAW_BEND.w,d0
	beq.b	regen_law_done
	move.w	d0,REGEN_LAW_BEND.w
	bpl.b	regen_law_magnitude
	neg.w	d0
regen_law_magnitude:
	mulu.w	#REGEN_K_OCTAVES_STEP,d0
	move.l	d0,d1
	lsr.l	#4,d1
	move.w	d1,REGEN_LAW_OCTAVES.w
	moveq	#0,d1
	move.w	d0,d1
	lsr.w	#4,d1
	tblu.w	regen_exp_table(pc),d1
	move.w	d1,REGEN_LAW_POWER.w
	clr.w	d0
	swap	d0
	lsl.l	d0,d1
	subi.l	#REGEN_POWER_ONE,d1
	move.l	d1,REGEN_LAW_RANGE.w
	neg.w	d0
	addi.w	#REGEN_OCTAVES_LAST,d0
	move.w	d0,REGEN_LAW_SHIFT.w
regen_law_done:
	rts

regen_way:
	tst.w	REGEN_LAW_BEND.w
	beq.b	regen_way_mirror
	bpl.b	regen_shape
	not.w	d0
	bsr.b	regen_shape
regen_way_mirror:
	not.w	d0
	rts

regen_shape:
	move.w	d0,d1
	mulu.w	REGEN_LAW_POWER.w,d1
	move.w	REGEN_LAW_SHIFT.w,d2
	lsr.l	d2,d1
	swap	d0
	clr.w	d0
	swap	d0
	lsl.l	#REGEN_SUM_BITS-16,d0
	sub.l	d0,d1
	addi.l	#1<<REGEN_SUM_BITS,d1
	moveq	#REGEN_OCTAVES_LAST,d2
regen_shape_normalize:
	add.l	d1,d1
	dbcs	d2,regen_shape_normalize
	swap	d1
	lsr.w	#4,d1
	lea	regen_log_table.l,a0
	tblu.w	(a0),d1
	swap	d2
	move.w	d1,d2
	lsl.l	#8,d2
	lsl.l	#4,d2
	divu.w	REGEN_LAW_OCTAVES.w,d2
	bvc.b	regen_shape_part
	moveq	#-1,d2
regen_shape_part:
	move.w	d2,d0
	not.w	d0
	rts

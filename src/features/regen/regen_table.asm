; Regen envelopes: the table of one curve of a Sound.

regen_table:
	; The table of the bend D0.w at A1, unless it is there already.
	tst.w	d0
	bpl.b	regen_table_size
	neg.w	d0
regen_table_size:
	addq.w	#1,d0
	bclr	#0,d0
	cmp.w	(a1)+,d0
	bne.b	regen_table_other
	lea	REGEN_TABLE_BYTES-REGEN_TABLE_WORDS(a1),a1
	rts
regen_table_other:
	moveq	#0,d5
	move.w	d0,-REGEN_TABLE_WORDS(a1)
	beq.b	regen_table_first
	jsr	regen_law.l
	move.w	REGEN_LAW_SHIFT.w,d0
	move.w	REGEN_LAW_POWER.w,d5
regen_table_first:
	moveq	#0,d3
	moveq	#0,d4
	moveq	#32-REGEN_SUM_BITS,d6
	move.l	#2<<REGEN_SUM_BITS,d7
regen_table_part:
	move.l	d4,d2
	move.w	d5,d1
	beq.b	regen_table_store
	mulu.w	d4,d1
	lsr.l	d0,d1
	lsl.l	#REGEN_SUM_BITS-16,d2
	sub.l	d2,d1
	addi.l	#1<<REGEN_SUM_BITS,d1
regen_table_octave:
	cmp.l	d7,d1
	bcs.b	regen_table_fraction
	add.l	d7,d7
	subq.w	#1,d6
	addi.l	#REGEN_LOG_ONE,d3
	bra.b	regen_table_octave
regen_table_fraction:
	lsl.l	d6,d1
	swap	d1
	lsr.w	#4,d1
	tblu.w	(regen_log_table).l,d1
	moveq	#0,d2
	move.w	d1,d2
	swap	d2
	lsr.l	#4,d2
	add.l	d3,d2
	divu.w	REGEN_LAW_OCTAVES.w,d2
	bvc.b	regen_table_store
	moveq	#-1,d2
regen_table_store:
	move.w	d2,(a1)+
	cmpi.w	#REGEN_TABLE_FINE_END,d4
	bcs.b	regen_table_fine
	addi.w	#REGEN_TABLE_STEP-REGEN_TABLE_FINE_STEP,d4
regen_table_fine:
	addi.w	#REGEN_TABLE_FINE_STEP,d4
	bcc.b	regen_table_part
	move.w	#-1,(a1)+
	rts

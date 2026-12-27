; Regen envelopes: what the two curves of a Sound make of its stages
; (features/region_modpages.asm).

regen_curves:
	move.w	d0,PLAN_CURVES(a4)
	lea	WORK_CURVE_TABLES(a5),a1
	bsr.w	regen_rise_bend
	jsr	regen_table.l
	bsr.w	regen_fall_bend
	jsr	regen_table.l
	bsr.w	regen_segment_fall_bend
	jsr	regen_table.l
	lea	PLAN_RISE(a4),a0
	lea	WORK_CURVE_TABLES+REGEN_TABLE_WORDS(a5),a1
	moveq	#-1,d3
	bsr.b	regen_rise_bend
	bsr.b	regen_stage_record
	moveq	#0,d3
	bsr.w	regen_fall_bend
	lea	REGEN_TABLE_BYTES(a1),a1
	bsr.b	regen_stage_record
	move.l	#REGEN_PEAK_LINEAR,d0
	move.w	d2,d1
	beq.b	regen_curves_peak
	bpl.b	regen_curves_peak_size
	neg.w	d1
regen_curves_peak_size:
	mulu.w	#REGEN_PEAK_DIVISOR,d1
	move.l	REGEN_LAW_RANGE.w,d0
	lsl.l	#REGEN_PEAK_BITS-15,d0
	divu.l	d1,d0
regen_curves_peak:
	move.l	d0,(a0)+
	moveq	#-1,d3
	bsr.b	regen_rise_bend
	lea	-REGEN_TABLE_BYTES(a1),a1
	bsr.b	regen_segment_record
	moveq	#0,d3
	bsr.b	regen_segment_fall_bend
	lea	2*REGEN_TABLE_BYTES(a1),a1
regen_segment_record:
	bsr.b	regen_flip
	lsr.w	#1,d1
	move.w	d1,(a0)+
	move.l	a1,d1
	tst.w	d0
	bne.b	regen_segment_record_table
	moveq	#0,d1
regen_segment_record_table:
	move.l	d1,(a0)+
	rts
regen_stage_record:
	; The same of an Attack or a fall.
	move.w	d0,d2
	jsr	regen_law.l
	move.w	d2,d0
	bsr.b	regen_flip
	move.w	d1,(a0)+
	move.w	REGEN_LAW_OCTAVES.w,(a0)+
	move.l	REGEN_LAW_RANGE.w,(a0)+
	move.l	a1,(a0)+
	rts
regen_flip:
	move.w	d0,d1
	add.w	d1,d1
	subx.w	d1,d1
	eor.w	d3,d1
	rts

regen_rise_bend:
	move.b	SOUND_ATTACK_CURVE(a4),d0
	bra.b	regen_straight_bend
regen_segment_fall_bend:
	; that of a falling segment
	move.b	SOUND_DECAY_CURVE(a4),d0
regen_straight_bend:
	; the bend of a stage that is straight in v2.33: twice the curve D0.b
	add.b	d0,d0
	ext.w	d0
	rts
regen_fall_bend:
	bsr.b	regen_segment_fall_bend
	ble.b	regen_fall_bend_stock
	lsr.w	#1,d0
regen_fall_bend_stock:
	addi.w	#REGEN_FALL_STOCK,d0
	bpl.b	regen_fall_bend_done
	add.w	d0,d0
regen_fall_bend_done:
	rts

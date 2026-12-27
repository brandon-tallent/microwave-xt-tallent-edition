; Hall and Room in the effect groups that a new Sound leaves behind.
tank_new_sound:
	movem.l	d3-d4,-(sp)
	move.w	d2,d4
	jsr	apply_effect_type.l
	moveq	#UI_EFFECT_GROUP_COUNT-1,d3
tank_left_group:
	cmp.w	d4,d3
	beq.b	tank_left_next
	lea	MIDI_RAM_EFFECT_TYPES.w,a0
	move.w	d3,d1
	add.w	d1,d1
	move.w	EFFECT_TYPE_CACHE_ENTRY_OFFSET(a0,d1.w),d0
	subi.w	#EFFECT_TYPE_HALL,d0
	cmpi.w	#EFFECT_TYPE_ROOM-EFFECT_TYPE_HALL,d0
	bhi.b	tank_left_next
	mulu.w	#MIDI_EFFECT_PARAMETER_CACHE_STRIDE/2,d1
	cmpi.w	#TANK_FEEDBACK_LEFT,MIDI_RAM_EFFECT_PARAMETER_CACHE-MIDI_RAM_EFFECT_TYPES+FX_ROW_PARA_2(a0,d1.w)
	bls.b	tank_left_next
	move.l	#(TANK_FEEDBACK_LEFT-TANK_FEEDBACK_LOOP)*TANK_GAIN_STEP>>TANK_GAIN_SHIFT,d2
	move.w	d3,d1
	lsl.w	#MIDI_DSP_GROUP_STRIDE_SHIFT,d1
	addi.w	#MIDI_DSP_GROUP_RECORD_BASE_0+TANK_GAIN,d1
	ext.l	d1
	moveq	#MIDI_DSP_MEMORY_FLAG_Y,d0
	jsr	ui_dsp_memory_write.l
tank_left_next:
	dbra	d3,tank_left_group
	movem.l	(sp)+,d3-d4
	rts

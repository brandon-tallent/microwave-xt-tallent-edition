fx_cc_store:
	move.l	d2,-(sp)
	move.b	MIDI_DISPATCH_PACKET_DATA_2_OFFSET(a5),d2
	bsr.b	fx_cc_place
	move.b	d2,(a0,a3.l)
	move.l	(sp)+,d2
	rts

fx_cc_number:
	move.b	d4,d2
	movea.l	a2,a3
	movea.l	a1,a0
	bsr.b	fx_cc_place
	move.b	d2,d4
	lea	preset_table_parameter_cc_numbers.l,a0
	move.b	(a0,a1.l),d2
	rts

fx_cc_value:
	move.b	(a0,a3.l),d2
	bsr.b	fx_cc_place
	move.b	d2,d0
	andi.b	#MIDI_DATA_MASK,d0
	rts

fx_cc_place:
	movem.l	d0-d1/a0,-(sp)
	moveq	#EFFECT_PARAM_4,d1
	cmpa.w	#SOUND_FX_PARAMETER_4,a0
	beq.b	fx_cc_place_setting
	moveq	#EFFECT_PARAM_5,d1
	cmpa.w	#SOUND_FX_PARAMETER_5,a0
	beq.b	fx_cc_place_setting
	moveq	#EFFECT_PARAM_6,d1
	cmpa.w	#SOUND_FX_PARAMETER_6,a0
	bne.b	fx_cc_place_done
fx_cc_place_setting:
	moveq	#0,d0
	move.b	SOUND_EFFECT_TYPE(a3),d0
	beq.b	fx_cc_place_done
	jsr	fx_row.l
	move.b	FX_ROW_FORMATS-EFFECT_PARAM_1(a0,d1.w),d0
	cmpi.b	#FX_SWITCH,d0
	beq.b	fx_cc_place_switch
	andi.b	#CONTROL_7BIT_MAX,d0
	eor.b	d0,d2
	bra.b	fx_cc_place_done
fx_cc_place_switch:
	tst.b	d2
	beq.b	fx_cc_place_done
	moveq	#1,d2
fx_cc_place_done:
	movem.l	(sp)+,d0-d1/a0
	rts

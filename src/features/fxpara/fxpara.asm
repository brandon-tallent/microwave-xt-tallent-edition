fxpara_group:
	move.w	SOUND_OUTPUT_BUS_SELECTOR(a4),d5
	subi.w	#MIDI_DSP_GROUP_RECORD_BASE_0,d5
	lsr.w	#MIDI_DSP_GROUP_STRIDE_SHIFT,d5
	cmpi.w	#UI_EFFECT_GROUP_COUNT-1,d5
	rts

fxpara_note:
	; A3's voice starts a note of A4's Sound: it takes the Sound's effect group
	; from the voice that had it.
	bsr.b	fxpara_group
	bhi.b	fxpara_note_done
	lea	FXPARA_VOICES.w,a0
	adda.w	d5,a0
	moveq	#0,d0
	move.b	(a0),d0
	mulu.w	#VOICE_RECORD_STRIDE,d0
	lea	VOICE_TABLE_BASE+VOICE_FRAME_TAIL.w,a1
	bclr	d5,(a1,d0.l)
	bset	d5,VOICE_FRAME_TAIL(a3)
	move.b	VOICE_PHYSICAL_VOICE_INDEX(a3),(a0)
fxpara_note_done:
	rts

fxpara_frame_done:
	; After a frame whose voice has an effect group or starts a note: the
	; settings, if its Sound still plays through a group the voice has.
	bsr.b	fxpara_group
	bhi.w	fxpara_none
	btst	d5,VOICE_FRAME_TAIL(a3)
	beq.b	fxpara_none
	lea	MIDI_RAM_EFFECT_TYPES.w,a0
	move.w	(a0,d5.w*2),d0
	beq.b	fxpara_none
	movem.l	d4/a2,-(sp)
	jsr	fx_row.l
	movea.l	a0,a2
	moveq	#FXPARA_SETTINGS,d3
fxpara_setting:
	cmpi.w	#EFFECT_PARAM_3,d3
	bne.b	fxpara_value
	lea	MIDI_RAM_EFFECT_TYPES.w,a0
	cmpi.w	#EFFECT_TYPE_OVERDRIVE,(a0,d5.w*2)
	beq.b	fxpara_next
fxpara_value:
	moveq	#CONTROL_7BIT_MAX,d4
	and.b	FX_ROW_FORMATS-EFFECT_PARAM_1(a2,d3.w),d4
	moveq	#0,d0
	move.b	fxpara_sound_bytes-EFFECT_PARAM_1(pc,d3.w),d0
	move.b	(a4,d0.w),d0
	eor.w	d4,d0
	swap	d0
	add.l	(FRAME_SUM_FX_PARA_1-4*EFFECT_PARAM_1,a4,d3.w*4),d0
	bpl.b	fxpara_value_whole
	moveq	#0,d0
fxpara_value_whole:
	swap	d0
	ext.l	d0
	moveq	#CONTROL_7BIT_MAX,d1
	cmp.l	d1,d0
	bls.b	fxpara_value_known
	move.l	d1,d0
fxpara_value_known:
	eor.w	d4,d0
	move.w	d5,d1
	mulu.w	#MIDI_EFFECT_PARAMETER_CACHE_STRIDE/2,d1
	add.w	d3,d1
	lea	FXPARA_SENT.w,a0
	cmp.w	(a0,d1.w*2),d0
	beq.b	fxpara_next
	move.l	d0,d2
	move.w	d3,d1
	move.w	d5,d0
	jsr	MIDI_EFFECT_UPDATE_DISPATCH.l
fxpara_next:
	subq.w	#1,d3
	bne.b	fxpara_setting
	movem.l	(sp)+,d4/a2
fxpara_none:
	rts

fxpara_sound_bytes:
	; The Sound bytes of EFFECT_PARAM_1..6.
	dc.b	SOUND_FX_PARAMETER_1,SOUND_FX_PARAMETER_2,SOUND_FX_PARAMETER_3
	dc.b	SOUND_FX_PARAMETER_4,SOUND_FX_PARAMETER_5,SOUND_FX_PARAMETER_6

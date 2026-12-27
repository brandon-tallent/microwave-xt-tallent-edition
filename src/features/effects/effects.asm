; The settings of the effects on the way to the DSP.

MIDI_EFFECT_UPDATE_DISPATCH:
	movem.l	d3-d6/a2-a5,-(sp)
	move.w	d0,d6
	cmpi.w	#UI_EFFECT_GROUP_COUNT-1,d6
	bhi.b	fx_update_done
	moveq	#0,d5
	move.w	d2,d5
	lsl.w	#MIDI_DSP_GROUP_STRIDE_SHIFT,d0
	lea	MIDI_DSP_GROUP_RECORD_BASE_0.w,a4
	adda.w	d0,a4
	lea	MIDI_RAM_EFFECT_TYPES.w,a2
	lea	(a2,d6.w*2),a2
	move.w	d6,d0
	mulu.w	#MIDI_EFFECT_PARAMETER_CACHE_STRIDE,d0
	lea	MIDI_RAM_EFFECT_PARAMETER_CACHE.w,a1
	adda.w	d0,a1
	tst.w	d1
	beq.b	fx_set_type
	cmpi.w	#EFFECT_OUTPUT_BUS,d1
	beq.b	fx_set_bus
	move.w	d5,FX_ROW_PARA_1-2*EFFECT_PARAM_1(a1,d1.w*2)
	bsr.w	fx_send
fx_update_done:
	movem.l	(sp)+,d3-d6/a2-a5
	rts
fx_set_bus:
	tst.w	(a2)
	beq.b	fx_update_done
	move.l	d5,d2
	moveq	#MIDI_DSP_GROUP_OUTPUT_BUS_OFFSET,d4
	bsr.w	fx_x
	bra.b	fx_update_done

fx_set_type:
	; A type that the group has already goes on as it is, with what is in its
	; ring.
	tst.w	d5
	beq.b	fx_new_type
	cmp.w	(a2),d5
	beq.b	fx_update_done
fx_new_type:
	move.w	d5,(a2)
	move.l	#DSP_EFFECT_OFF,d2
	bsr.b	fx_install
	move.w	(a2),d0
	beq.b	fx_update_done
	bsr.w	fx_clear_record
	bsr.w	fx_ring
	move.w	(a2),d0
	bsr.b	fx_row
	lea	fx_rows(pc),a3
	adda.w	(a0),a3
	bsr.b	fx_send_words
	move.l	d2,-(sp)
	moveq	#EFFECT_PARAM_1,d1
fx_new_type_setting:
	move.l	d1,-(sp)
	moveq	#0,d5
	move.w	FX_ROW_PARA_1-2*EFFECT_PARAM_1(a1,d1.w*2),d5
	bsr.b	fx_send
	move.l	(sp)+,d1
	addq.w	#1,d1
	cmpi.w	#EFFECT_PARAM_6,d1
	bls.b	fx_new_type_setting
	move.l	(sp)+,d2
	pea	fx_update_done(pc)
	; Falls through and returns there.

fx_install:
	moveq	#MIDI_DSP_GROUP_CONTINUATION_0-MIDI_DSP_GROUP_RECORD_BASE_0,d4
	bra.w	fx_y

fx_row:
	bsr.b	fx_row_number
	mulu.w	#FX_ROW_BYTES,d0
	lea	fx_rows(pc),a0
	adda.w	d0,a0
	rts
fx_row_number:
	subq.w	#EFFECT_TYPE_CHORUS,d0
	cmpi.w	#FX_TYPE_LAST-EFFECT_TYPE_CHORUS,d0
	bls.b	fx_row_known
	subi.w	#EFFECT_TYPE_DELAY-FX_TYPE_LAST-1,d0
fx_row_known:
	rts

fx_send:
	; Setting D1.w of the group has the value D5.l, as stored: sends the words of
	; its list, if the group has an effect.
	move.w	(a2),d0
	beq.b	fx_sent
	bsr.b	fx_row
	move.b	FX_ROW_FORMATS-EFFECT_PARAM_1(a0,d1.w),d0
	andi.b	#CONTROL_7BIT_MAX,d0
	eor.b	d0,d5
	lea	fx_rows(pc),a3
	adda.w	FX_ROW_LISTS-2*EFFECT_PARAM_1(a0,d1.w*2),a3
	; Falls through.

fx_send_words:
	tst.b	(a3)
	bmi.b	fx_send_code
	move.l	(a3)+,d2
	rol.l	#8,d2
	moveq	#0,d4
	move.b	d2,d4
	clr.b	d2
	asr.l	#8,d2
	tst.w	d4
	beq.b	fx_sent
	btst	#FX_PLACE_SETTING_BIT,d4
	beq.b	fx_send_constant
	btst	#FX_PLACE_RING_BIT,d4
	bne.b	fx_send_curve
	move.l	(a3)+,d0
	muls.l	d5,d0
	add.l	d0,d2
	bra.b	fx_send_value
fx_send_curve:
	move.l	d2,d0
	bsr.b	fx_curve
	bra.b	fx_send_value
fx_send_constant:
	btst	#FX_PLACE_RING_BIT,d4
	beq.b	fx_send_value
	add.l	d3,d2
fx_send_value:
	btst	#FX_PLACE_Y_BIT,d4
	bne.b	fx_send_y
	bsr.b	fx_x
	bra.b	fx_send_words
fx_send_y:
	bsr.b	fx_y
	bra.b	fx_send_words
fx_send_code:
	jmp	(a3)
fx_sent:
	rts

fx_curve:
	lea	FILTER1_CUTOFF_COEFFICIENT_CURVE.l,a0
	move.l	(a0,d5.l*4),d2
	lsr.l	d0,d2
	rts

fx_low_cut:
	move.l	d5,d2
	beq.b	fx_sent
	mulu.w	#FX_LOW_CUT_SPAN,d5
	lsr.l	#7,d5
	addi.w	#FX_LOW_CUT_FIRST,d5
	moveq	#FX_LOW_CUT_SHIFT,d0
	bra.b	fx_curve

fx_mix_input:
	; Mix, setting 3 of a type whose kernel adds the whole dry sound.
	move.l	d2,d3
	bsr.w	fx_mix_setting
	tst.l	d0
	bpl.b	fx_mix_dry
	moveq	#FX_CENTER,d1
	add.l	d0,d1
	mulu.l	d1,d3
	lsr.l	#6,d3
	moveq	#0,d0
fx_mix_dry:
	move.l	#-FX_DRY_STEP,d2
	muls.l	d0,d2
	moveq	#FX_DRY_PLACE,d4
	bsr.b	fx_y
	move.l	d3,d2
	rts

fx_x:
	; D2 to X:+D4 of the record, the low four bits of D4.
	moveq	#MIDI_DSP_MEMORY_FLAG_X,d0
	bra.b	fx_write
fx_y:
	moveq	#MIDI_DSP_MEMORY_FLAG_Y,d0
fx_write:
	move.l	d4,d1
	bmi.b	fx_write_there
	andi.w	#FX_PLACE_MASK,d1
fx_write_there:
	add.l	a4,d1
	jmp	ui_dsp_memory_write.l

fx_clear_record:
	moveq	#FX_RECORD_SPARE,d4
	moveq	#0,d2
	bsr.b	fx_y
	moveq	#FX_RECORD_LAST,d4
fx_clear_place:
	moveq	#0,d2
	bsr.b	fx_x
	moveq	#0,d2
	bsr.b	fx_y
	subq.w	#1,d4
	bne.b	fx_clear_place
	rts

fx_ring:
	moveq	#0,d3
	move.w	d6,d3
	cmpi.w	#MIDI_DSP_VARIANT_XT,PLATFORM_DSP_VARIANT.w
	bne.b	fx_ring_internal
	moveq	#MIDI_DSP_GROUP_DELAY_BUFFER_SHIFT,d0
	lsl.l	d0,d3
	addi.l	#MIDI_DSP_GROUP_DELAY_BUFFER_0,d3
	rts
fx_ring_internal:
	moveq	#MIDI_DSP_GROUP_BUFFER_SHIFT,d0
	lsl.l	d0,d3
	addi.l	#MIDI_DSP_GROUP_BUFFER_0,d3
	rts

; ---- For the lists with code ----

fx_length:
	move.l	d2,d3
	moveq	#FX_SAMPLE_BITS,d0
	lsr.l	d0,d2
	bsr.b	fx_x
	andi.l	#FX_SAMPLE-1,d3
	move.l	d3,d2
	moveq	#FX_DSP_FRACTION_BITS-FX_SAMPLE_BITS,d0
	lsl.l	d0,d2
	bra.b	fx_y

fx_mix_setting:
	moveq	#-FX_CENTER,d0
	add.w	FX_ROW_PARA_3(a1),d0
	ext.l	d0
	rts
fx_signed_setting:
	move.w	(a1,d0.w),d0
	add.b	d0,d0
	asr.b	#1,d0
	ext.w	d0
	ext.l	d0
	rts

fx_travel:
	tst.l	d0
	bpl.b	fx_way
	neg.l	d3
	neg.l	d0
fx_way:
	sub.l	d2,d3
	muls.l	d0,d3
	asr.l	#6,d3
	add.l	d3,d2
	rts

fx_rate:
	move.l	d2,d3
	moveq	#FX_RATE_OCTAVE*FX_OCTAVE,d5
	sub.l	d0,d5
	bsr.b	fx_semitone
	move.w	d1,d5
	mulu.l	d3,d1:d2
	divu.l	#FX_PERIOD_FIRST,d1:d2
	subq.w	#FX_RATE_OCTAVE,d5
	bmi.b	fx_rate_slower
	lsl.l	d5,d2
	rts
fx_rate_slower:
	neg.w	d5
	lsr.l	d5,d2
	rts

fx_gain:
	move.l	#FX_GAIN_FULL,d2
	mulu.w	d5,d5
	move.l	d5,d0
	mulu.w	d0,d0
	lsr.l	#8,d0
	sub.l	d0,d2
	lsr.l	#1,d0
	sub.l	d0,d2
	mulu.w	#FX_GAIN_SQUARE,d5
	sub.l	d5,d2
	rts

fx_period:
	bsr.b	fx_semitone
	lsl.l	d1,d2
	rts

fx_semitone:
	move.l	d5,d0
	divu.w	#FX_OCTAVE,d0
	move.w	d0,d1
	swap	d0
	moveq	#0,d2
	move.w	fx_periods(pc,d0.w*2),d2
	rts
fx_periods:
	dc.w	FX_PERIOD_FIRST,21967,23273,24657,26123,27676,29322,31066,32913,34870,36944,39141

; ---- The types ----
fx_rows:
	FX_ROW	chorus_words,effect_set_speed,chorus_set_sweep,chorus_set_mix,chorus_set_feedback,chorus_set_sweep,effect_set_low_cut
	FX_FORMATS	FX_PLAIN,FX_PLAIN,FX_PLAIN,FX_SIGNED,FX_SIGNED,FX_PLAIN
	FX_ROW	flanger_words,effect_set_speed,flanger1_set_sweep,flanger1_set_mix,flanger1_set_regen,flanger1_set_sweep,flanger1_set_wet
	FX_FORMATS	FX_PLAIN,FX_PLAIN,FX_PLAIN,FX_SIGNED,FX_PLAIN,FX_SWITCH
	FX_ROW	flanger_words,effect_set_speed,flanger2_set_feedback,flanger2_set_mix,flanger2_set_sweep,flanger2_set_sweep,flanger2_set_mix
	FX_FORMATS	FX_PLAIN,FX_PLAIN,FX_PLAIN,FX_REVERSED,FX_SIGNED,FX_SWITCH
	FX_ROW	wah_words,wah_set_sense,wah_set_cutoff,wah_set_resonance,wah_lowpass_set_mix,wah_set_attack,wah_set_decay
	FX_FORMATS	FX_PLAIN,FX_PLAIN,FX_PLAIN,FX_BLEND,FX_SIGNED,FX_SIGNED
	FX_ROW	wah_words,wah_set_sense,wah_set_cutoff,wah_set_resonance,wah_bandpass_set_mix,wah_set_attack,wah_set_decay
	FX_FORMATS	FX_PLAIN,FX_PLAIN,FX_PLAIN,FX_BLEND,FX_SIGNED,FX_SIGNED
	FX_ROW	overdrive_words,overdrive_set_drive,overdrive_set_drive,overdrive_set_filter,overdrive_set_level,overdrive_set_tone,overdrive_set_level
	FX_FORMATS	FX_PLAIN,FX_PLAIN,FX_PLAIN,FX_BLEND,FX_SIGNED,FX_REVERSED
	FX_ROW	amp_mod_words,effect_set_speed,amp_mod_set_spread,amp_mod_set_mix,amp_mod_set_shape,amp_mod_set_follow,effect_set_low_cut
	FX_FORMATS	FX_PLAIN,FX_PLAIN,FX_PLAIN,FX_PLAIN,FX_PLAIN,FX_PLAIN
	FX_ROW	spiral_words,spiral_set_time,spiral_set_loop,spiral_set_loop,spiral_set_loop,spiral_set_damping,spiral_set_spread
	FX_FORMATS	FX_PLAIN,FX_PLAIN,FX_PLAIN,FX_SIGNED,FX_PLAIN,FX_PLAIN
	FX_ROW	crystal_words,crystal_set_time,crystal_set_feedback,crystal_set_feedback,crystal_set_pitch,crystal_set_damping,crystal_set_window
	FX_FORMATS	FX_PLAIN,FX_PLAIN,FX_PLAIN,FX_SIGNED,FX_PLAIN,FX_SIGNED
	FX_ROW	growl_words,growl_set_time,growl_set_feedback,growl_set_mix,growl_set_depth,growl_set_damping,growl_set_tone
	FX_FORMATS	FX_PLAIN,FX_PLAIN,FX_PLAIN,FX_PLAIN,FX_PLAIN,FX_SIGNED
	FX_ROW	tank_words,tank_set_size,hall_set_echoes,hall_set_mix,hall_set_echoes,tank_set_size,tank_set_size
	FX_FORMATS	FX_PLAIN,FX_PLAIN,FX_PLAIN,FX_PLAIN,FX_SIGNED,FX_PLAIN
	FX_ROW	room_words,room_set_size,room_set_echoes,hall_set_mix,room_set_chorus,room_set_size,room_set_size
	FX_FORMATS	FX_PLAIN,FX_PLAIN,FX_PLAIN,FX_PLAIN,FX_SIGNED,FX_PLAIN
	if	*-fx_rows<>(FX_TYPE_LAST-EFFECT_TYPE_CHORUS+1)*FX_ROW_BYTES
	error	"a row for each type from Chorus to Room"
	endif
	FX_ROW	delay_words,delay_set_time,delay_set_feedback,delay_set_mix,delay_set_damping,effect_set_low_cut,delay_set_time
	FX_FORMATS	FX_PLAIN,FX_PLAIN,FX_PLAIN,FX_PLAIN,FX_PLAIN,FX_PLAIN
	FX_ROW	pan_delay_words,pan_delay_set_time,delay_set_feedback,pan_delay_set_mix,pan_delay_set_damping,effect_set_low_cut,pan_delay_set_time
	FX_FORMATS	FX_PLAIN,FX_PLAIN,FX_PLAIN,FX_PLAIN,FX_PLAIN,FX_SIGNED
	FX_ROW	mod_delay_words,mod_delay_set_time,mod_delay_set_speed,mod_delay_set_time,mod_delay_set_mix,mod_delay_set_feedback,mod_delay_set_damping
	FX_FORMATS	FX_PLAIN,FX_PLAIN,FX_PLAIN,FX_MIX,FX_PLAIN,FX_PLAIN
	if	*-fx_rows<>FX_ROW_COUNT*FX_ROW_BYTES
	error	"a row for each type"
	endif

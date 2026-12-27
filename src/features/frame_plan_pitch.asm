plan_pitch:
	lea	PLAN_OSC1(a4),a1
	lea	SOUND_OSC1_OCTAVE(a4),a0
	move.b	SOUND_OSC1_MODE(a4),d1
	lsl.w	#PLAN_OSC_SHIFT,d1
	cmpi.w	#OSC1_SKIP_PITCH_MOD_MODE<<PLAN_OSC_SHIFT,d1
	seq	d1
	bsr.b	plan_osc
	lea	SOUND_OSC2_OCTAVE(a4),a0
	moveq	#0,d1
	tst.b	SOUND_OSC2_SYNC(a4)
	sne	d1
	bsr.b	plan_osc
	move.b	SOUND_OSC1_BEND_RANGE(a4),d0
	bsr.b	plan_bend
	move.b	SOUND_OSC2_BEND_RANGE(a4),d0
	bsr.b	plan_bend
	tst.b	SOUND_OSC2_LINK(a4)
	beq.b	plan_pitch_keytracks
	move.w	#PLAN_BEND_LINKED,PLAN_OSC2_BEND(a4)
plan_pitch_keytracks:
	moveq	#0,d0
	move.b	SOUND_OSC1_KEYTRACK(a4),d0
	move.w	(OSC_KEYTRACK_COEFFICIENT_TABLE.l,d0.w*2),(a1)+
	move.b	SOUND_OSC2_KEYTRACK(a4),d0
	move.w	(OSC_KEYTRACK_COEFFICIENT_TABLE.l,d0.w*2),(a1)+
	rts
plan_osc:
	move.b	(a0)+,d0
	add.b	(a0)+,d0
	lsl.w	#OSC_PITCH_WORD_SHIFT,d0
	move.b	(a0)+,d0
	add.b	d0,d0
	add.w	SOUND_PITCH_BIAS_WORD_OFFSET(a4),d0
	swap	d0
	move.w	d1,d0
	move.l	d0,(a1)+
	rts
plan_bend:
	cmpi.b	#MPE_MODE_ZONE_BEND,MPE_MODE.w
	beq.b	plan_bend_global
	cmpi.b	#HARMONIC_BEND_MODE,d0
	bls.b	plan_bend_range
plan_bend_global:
	move.b	GLOBAL_BEND_RANGE.w,d0
plan_bend_range:
	cmpi.b	#HARMONIC_BEND_MODE,d0
	bcs.b	plan_bend_semitones
	moveq	#PLAN_BEND_HARMONIC/2,d0
plan_bend_semitones:
	ext.w	d0
	add.w	d0,d0
	move.w	d0,(a1)+
	rts

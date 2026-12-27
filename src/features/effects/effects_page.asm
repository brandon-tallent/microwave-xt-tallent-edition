; The two Effect pages.

fx_name:
	subq.w	#FX_TYPE_FIRST,d0
	cmpi.w	#FX_TYPE_COUNT,d0
	blo.b	fx_name_ours
	subi.w	#UI_EFFECT_DELAY_SELECTOR_BIAS-FX_TYPE_FIRST,d0
	bpl.b	fx_name_stock
	moveq	#0,d0
fx_name_stock:
	andi.w	#15,d0
	rts
fx_name_ours:
	addq.l	#4,sp
	move.l	a0,d1
	lea	fx_names(pc),a1
	jmp	UI_FORMAT_FIXED_NAME_COPY.l

fx_edited_type:
	jsr	ui_get_edited_sound.l
	movea.l	d0,a0
	moveq	#0,d0
	move.b	SOUND_EFFECT_TYPE(a0),d0
	moveq	#-EFFECT_TYPE_CHORUS,d1
	add.w	d0,d1
	cmpi.w	#UI_EFFECT_TYPE_INDEX_LAST_NORMAL-EFFECT_TYPE_CHORUS,d1
	bls.b	fx_edited_type_plays
	cmpi.w	#MIDI_DSP_VARIANT_XT,PLATFORM_DSP_VARIANT.w
	bne.b	fx_edited_type_known
	cmpi.w	#FX_TYPE_LAST-EFFECT_TYPE_CHORUS,d1
	bls.b	fx_edited_type_plays
	subi.w	#EFFECT_TYPE_DELAY-EFFECT_TYPE_CHORUS,d1
	cmpi.w	#UI_EFFECT_TYPE_LAST-EFFECT_TYPE_DELAY,d1
	bhi.b	fx_edited_type_known
fx_edited_type_plays:
	cmp.w	d1,d1
fx_edited_type_known:
	rts

fx_page:
	bsr.b	fx_edited_type
	bne.b	fx_page_none
	bsr.w	fx_on_page_2
	beq.b	fx_page_done
	lea	ui_effect_page_descriptor_delay.l,a0
	move.w	d0,d1
	subq.w	#FX_TYPE_FIRST,d1
	cmpi.w	#FX_TYPE_COUNT-1,d1
	bls.b	fx_page_known
	lea	ui_effect_type_page_selector_table.l,a0
	move.b	(a0,d0.w),d0
	mulu.w	#UI_PAGE_DESCRIPTOR_STRIDE,d0
	lea	UI_ROM_EFFECT_PAGE_DESCRIPTOR_TABLE.l,a0
	adda.w	d0,a0
	bra.b	fx_page_known
fx_page_none:
	bsr.w	fx_on_page_2
	lea	UI_ROM_FALLBACK_EFFECT_PAGE_DESCRIPTOR.l,a0
	bne.b	fx_page_known
	lea	fx_page_2_none.l,a0
fx_page_known:
	move.l	a0,UI_ACTIVE_PAGE_DESCRIPTOR.l
	bra.b	fx_page_captions
fx_page_done:
	move.l	#fx_page_2,UI_ACTIVE_PAGE_DESCRIPTOR.l
	; Falls through.

fx_page_captions:
	; Writes the captions of the active page, those of an Effect page by the
	; type.
	movea.l	UI_ACTIVE_PAGE_DESCRIPTOR.l,a0
	move.l	#PLATFORM_DISPLAY_BUFFER,d1
	move.l	(a0),d0
	jsr	platform_copy_until_zero.l
	movea.l	UI_ACTIVE_PAGE_DESCRIPTOR.l,a0
	btst.b	#UI_PAGE_DESCRIPTOR_EFFECT_PAGE_BIT,UI_PAGE_DESCRIPTOR_FLAGS_OFFSET(a0)
	beq.b	fx_captions_done
	bsr.w	fx_edited_type
	bne.b	fx_captions_done
	bsr.b	fx_on_page_2
	bne.b	fx_captions_page_1
	bsr.w	fx_row_number
	bra.b	fx_captions_row
fx_captions_page_1:
	subq.w	#FX_TYPE_FIRST,d0
	cmpi.w	#FX_TYPE_COUNT-1,d0
	bhi.b	fx_captions_done
	addi.w	#FX_ROW_COUNT,d0
fx_captions_row:
	mulu.w	#EFFECT_PARAM_3,d0
	lea	fx_captions(pc),a1
	adda.w	d0,a1
	lea	PLATFORM_DISPLAY_BUFFER+FX_CAPTION_STRIDE.w,a0
	move.l	a2,-(sp)
	moveq	#EFFECT_PARAM_3-1,d1
fx_captions_word:
	moveq	#0,d0
	move.b	(a1)+,d0
	lea	fx_caption_words(pc),a2
	adda.w	d0,a2
	move.l	(a2)+,(a0)+
	move.l	(a2)+,(a0)+
	move.b	(a2),(a0)+
	addq.l	#1,a0
	dbra	d1,fx_captions_word
	movea.l	(sp)+,a2
fx_captions_done:
	rts

fx_on_page_2:
	; EQ if the active page is [Effect 2].
	movea.l	UI_ACTIVE_PAGE_DESCRIPTOR.l,a0
	cmpi.l	#fx_page_2_title,UI_PAGE_DESCRIPTOR_SECONDARY_LABEL_POINTER_OFFSET(a0)
	rts

fx_dial:
	movem.l	d5-d7,-(sp)
	movea.w	d2,a4
	adda.l	a2,a4
	moveq	#0,d0
	move.b	SOUND_EFFECT_TYPE(a2),d0
	move.w	d5,d2
	mulu.w	#FX_CAPTION_STRIDE,d2
	addi.l	#UI_RAM_DISPLAY_PARAMETER_ROW_BASE,d2
	bsr.b	fx_on_page_2
	beq.b	fx_dial_page_2
	lea	ui_effect_type_page_selector_table.l,a0
	moveq	#0,d1
	move.b	(a0,d0.w),d1
	lsl.w	#2,d1
	add.w	d5,d1
	lea	UI_EFFECT_PAGE_FORMATTER_TABLE.l,a0
	move.b	(a0,d1.w),d1
	moveq	#FX_PLAIN,d6
	bra.b	fx_dial_known
fx_dial_page_2:
	addq.w	#EFFECT_PARAM_3,d5
	bsr.w	fx_row
	move.b	FX_ROW_FORMATS-EFFECT_PARAM_1(a0,d5.w),d6
	bmi.b	fx_dial_named
	moveq	#FX_SHOW_SIGNED,d1
	cmpi.b	#FX_SIGNED,d6
	beq.b	fx_dial_known
	moveq	#FX_SHOW_PLAIN,d1
fx_dial_known:
	moveq	#CONTROL_7BIT_MAX,d7
	bra.b	fx_dial_turn
fx_dial_named:
	moveq	#FX_SHOW_MIX,d1
	andi.b	#CONTROL_7BIT_MAX,d6
	bne.b	fx_dial_known
	moveq	#FX_SHOW_SWITCH,d1
	moveq	#1,d7
fx_dial_turn:
	moveq	#0,d3
	move.b	(a4),d3
	eor.b	d6,d3
	add.w	d4,d3
	bpl.b	fx_dial_limit
	moveq	#0,d3
fx_dial_limit:
	cmp.w	d7,d3
	ble.b	fx_dial_place
	move.w	d7,d3
fx_dial_place:
	move.w	d3,d0
	eor.b	d6,d3
	move.b	d3,(a4)
	ori.b	#SOUND_STATUS_EDITED_MASK,SOUND_STATUS_FLAGS(a2)
	jsr	ui_dispatch_display_parameter.l
	; The group: in Multi mode the Instrument's, the first three, else the one of
	; the Sound.
	move.w	UI_SELECTED_SLOT_INDEX.l,d0
	tst.w	MULTI_MODE_FLAG.l
	bne.b	fx_dial_send
	move.w	SOUND_SELECTOR_WORD(a2),d0
	ext.l	d0
	divs.w	#UI_EFFECT_GROUP_COUNT,d0
	swap	d0
fx_dial_send:
	move.w	d3,d2
	move.w	d5,d1
	bsr.w	MIDI_EFFECT_UPDATE_DISPATCH
	movem.l	(sp)+,d5-d7
	rts

fx_parameter_changed:
	cmpi.w	#SOUND_FX_PARAMETER_4-SOUND_EFFECT_TYPE,d1
	beq.b	fx_parameter_changed_effect
	addi.w	#SOUND_EFFECT_TYPE-SOUND_FX_PARAMETER_5,d1
	cmpi.w	#SOUND_FX_PARAMETER_6-SOUND_FX_PARAMETER_5,d1
	bls.b	fx_parameter_changed_effect
	jmp	ui_sound_parameter_changed_return.l
fx_parameter_changed_effect:
	jmp	ui_sound_parameter_changed_effect.l

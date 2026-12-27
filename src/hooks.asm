; Tallent Edition for the Waldorf Microwave II/XT/XTk, built against OS v2.33.

	cpu	68332
	supmode	on
	page	0

	include	"stock_abi.inc"
	include	"features/constants.inc"
	include	"edition.inc"

UI_PARAMETER_RECORD macro cap,rsv,minv,maxv,stepv,modev,fmtv
        dc.l    cap
        dc.b    rsv,minv,maxv,stepv,modev,fmtv
        endm
UI_PAGE_DESCRIPTOR macro cap,tit,s0,s1,s2,s3,cb,byte16,byte17
        dc.l    cap,tit
        dc.b    s0,s1,s2,s3
        dc.l    cb
        dc.b    byte16,byte17
        endm
DSP_HOST_WORD	macro	wordvalue
	dc.b	(((wordvalue>>16)&DSP_HOST_LANE_MASK)!DSP_HOST_XOR_BYTE_0),(((wordvalue>>8)&DSP_HOST_LANE_MASK)!DSP_HOST_XOR_BYTE_1),((wordvalue&DSP_HOST_LANE_MASK)!DSP_HOST_XOR_BYTE_2)
	endm

; ---- platform_update_parameter_delta ----
	org	$1005fa
	beq.w	platform_update_parameter_delta_xtk

; ---- platform_update_parameter_delta ----
	org	$100602
	bls.b	platform_delta_index_ok

; ---- platform_delta_return_zero ----
	org	platform_delta_return_zero
	moveq	#0,d0

; ---- platform_delta_return ----
	org	platform_delta_return
	rts

; ---- platform_delta_index_ok ----
	org	platform_delta_index_ok
	lea	PLATFORM_PANEL_DELTA_MAP.w,a0
	lea	(0,a0,d0.w),a0
	move.w	d0,d1
	move.b	(a0),d0
	sub.b	d0,(a0)
	tst.b	d0
	bne.b	platform_delta_nonzero
	cmp.b	PLATFORM_PANEL_DELTA_LAST_INDEX.w,d1
	bne.b	platform_delta_return
	move.b	PLATFORM_PANEL_DELTA_HOLD_COUNT.w,d1
	move.l	PLATFORM_PANEL_DELTA_ACCUMULATOR.w,d0
	lsl.l	#8,d0
	move.l	d0,PLATFORM_PANEL_DELTA_ACCUMULATOR.w
	moveq	#0,d0
	subq.b	#1,d1
	bmi.b	platform_delta_return
	move.b	d1,PLATFORM_PANEL_DELTA_HOLD_COUNT.w
	rts

; ---- platform_delta_nonzero ----
	org	platform_delta_nonzero
	cmp.b	PLATFORM_PANEL_DELTA_LAST_INDEX.w,d1
	bne.b	platform_delta_no_accumulate
	tst.b	PLATFORM_PANEL_DELTA_HOLD_COUNT.w
	beq.b	platform_delta_reset
	move.b	#PLATFORM_PANEL_DELTA_HOLD_READS,PLATFORM_PANEL_DELTA_HOLD_COUNT.w
	move.b	PLATFORM_PANEL_DELTA_PREVIOUS.w,d1
	eor.b	d0,d1
	tst.b	d1
	bpl.b	platform_delta_same_sign
	neg.b	d0

; ---- platform_delta_same_sign ----
	org	platform_delta_same_sign
	move.l	PLATFORM_PANEL_DELTA_ACCUMULATOR.w,d1
	lsl.l	#8,d1
	move.b	d0,d1
	move.l	d1,PLATFORM_PANEL_DELTA_ACCUMULATOR.w
	asr.w	#8,d1
	add.b	d1,d0
	swap	d1
	add.b	d1,d0
	asr.w	#8,d1
	add.b	d1,d0
	ext.w	d0
	rts

; ---- platform_delta_no_accumulate ----
	org	platform_delta_no_accumulate
	move.b	d1,PLATFORM_PANEL_DELTA_LAST_INDEX.w

; ---- platform_delta_reset ----
	org	platform_delta_reset
	clr.l	PLATFORM_PANEL_DELTA_ACCUMULATOR.w
	move.b	d0,PLATFORM_PANEL_DELTA_PREVIOUS.w
	move.b	#PLATFORM_PANEL_DELTA_HOLD_READS,PLATFORM_PANEL_DELTA_HOLD_COUNT.w
	ext.w	d0
	rts

; ---- platform_update_parameter_delta_xtk ----
	org	platform_update_parameter_delta_xtk
	; With the XTk model tag the alternate accumulator is used.
	cmpi.w	#PLATFORM_PANEL_DELTA_MAP_LAST_INDEX,d0
	bls.b	platform_knob_index_ok

; ---- platform_knob_return_zero ----
	org	platform_knob_return_zero
	moveq	#0,d0
	rts

; ---- platform_knob_index_ok ----
	org	platform_knob_index_ok
	lea	PLATFORM_PANEL_DELTA_MAP.w,a0
	lea	(0,a0,d0.w),a0
	move.b	(a0),d1
	ext.w	d1
	beq.b	platform_knob_empty
	sub.b	d1,(a0)
	cmp.b	PLATFORM_PANEL_KNOB_LAST_INDEX.w,d0
	bne.b	platform_knob_new
	add.w	PLATFORM_PANEL_KNOB_ACCUMULATOR.w,d1
	move.w	d1,PLATFORM_PANEL_KNOB_ACCUMULATOR.w
	move.b	#PLATFORM_PANEL_KNOB_HOLD_READS,PLATFORM_PANEL_KNOB_HOLD_COUNT.w
	move.w	d1,d0
	rts

; ---- platform_knob_new ----
	org	platform_knob_new
	clr.w	PLATFORM_PANEL_KNOB_ACCUMULATOR.w
	move.b	d0,PLATFORM_PANEL_KNOB_LAST_INDEX.w
	move.b	#PLATFORM_PANEL_KNOB_HOLD_READS,PLATFORM_PANEL_KNOB_HOLD_COUNT.w
	move.w	d1,d0
	rts

; ---- platform_knob_empty ----
	org	platform_knob_empty
	cmp.b	PLATFORM_PANEL_KNOB_LAST_INDEX.w,d0
	bne.b	platform_knob_return_zero
	subq.b	#1,PLATFORM_PANEL_KNOB_HOLD_COUNT.w
	smi	PLATFORM_PANEL_KNOB_LAST_INDEX.w
	bra.b	platform_knob_return_zero

; ---- platform_panel_deltas ----
	org	platform_panel_deltas
	lea	PLATFORM_PANEL_DELTA_MAP+PLATFORM_PANEL_DELTA_MAP_LAST_INDEX.w,a0
	moveq	#PLATFORM_PANEL_DELTA_MAP_LAST_INDEX/4-1,d1
	moveq	#0,d0
	move.b	(a0),d0

; ---- platform_panel_deltas_loop ----
	org	platform_panel_deltas_loop
	or.l	-(a0),d0
	dbf	d1,platform_panel_deltas_loop
	rts

; ---- platform_controls_to_read ----
	org	platform_controls_to_read
	tst.l	d3
	bne.b	platform_controls_all
	moveq	#0,d0
	move.b	PLATFORM_PANEL_DELTA_LAST_INDEX.w,d0
	cmpi.w	#PLATFORM_MODEL_XTK_TAG,PLATFORM_MODEL_TAG.w
	bne.b	platform_controls_last
	move.b	PLATFORM_PANEL_KNOB_LAST_INDEX.w,d0

; ---- platform_controls_last ----
	org	platform_controls_last
	cmp.w	d0,d5
	bgt.b	platform_controls_done
	cmp.w	a3,d0
	bgt.b	platform_controls_done
	move.w	d0,d5
	movea.w	d0,a3

; ---- platform_controls_all ----
	org	platform_controls_all
	cmp.w	a3,d5

; ---- platform_xt_panel_isr ----
	org	platform_xt_panel_isr
	movem.l	d0-d4/a0-a3,-(a7)

; ---- platform_xt_panel_isr ----
	org	$100c4e
	addq.w	#1,PLATFORM_TIMER_TICK_COUNT.w
	tst.w	PLATFORM_MIDI_ACTIVITY_WATCHDOG.w
	beq.b	platform_xt_panel_isr_watchdog_idle
	addq.w	#1,PLATFORM_MIDI_ACTIVITY_WATCHDOG.w

; ---- platform_xt_panel_isr_watchdog_idle ----
	org	platform_xt_panel_isr_watchdog_idle
; v2.33 filled the frame with the next slice of the display here, the LEDs and
; the contrast in the sixth: 274 bytes.
	include	"features/panel/panel_frame.asm"
	if	*>EDITION_REGION_PANEL_FRAME_END
	error	"The panel frame overflows its space"
	endif
	if	*<EDITION_REGION_PANEL_FRAME_END
	dc.w	[(EDITION_REGION_PANEL_FRAME_END-*)/2]CPU32_NOP_OPCODE
	endif
; The panel's frame is sent (the QSPI's interrupt, the same level as compare
; 1): read its answer, and send the next frame if the text needs one.

; ---- platform_xt_panel_sent_isr ----
	org	platform_xt_panel_sent_isr
	movem.l	d0-d4/a0-a3,-(a7)
	andi.b	#PANEL_QSPI_SPSR_CLEAR_SPIF,PANEL_QSPI_SPSR.w
	move.w	PLATFORM_TIMER_TICK_COUNT.w,PANEL_ANSWER_TICK.w

; ---- platform_xt_panel_isr_read_input ----
	org	platform_xt_panel_isr_read_input
	lea	PLATFORM_QSPI_RECEIVE_WORD2,a2
	lea	PLATFORM_PANEL_DELTA_MAP.w,a1
	lea	platform_panel_group_offset_table(pc),a0
	move.w	(a2)+,d0
	subi.w	#PLATFORM_PANEL_GROUP_CODE_BASE,d0
	bmi.b	platform_xt_panel_isr_first_group_invalid
	cmpi.w	#PLATFORM_PANEL_GROUP_INDEX_LAST,d0
	bls.b	platform_xt_panel_isr_first_group_valid

; ---- platform_xt_panel_isr_first_group_invalid ----
	org	platform_xt_panel_isr_first_group_invalid
	bra.w	platform_xt_panel_isr_restore

; ---- platform_xt_panel_isr_first_group_valid ----
	org	platform_xt_panel_isr_first_group_valid
	move.b	(a0,d0.w),d0
	adda.w	d0,a1
	lea	PLATFORM_PANEL_DELTA_HISTORY_FIRST.w,a3
	moveq	#3,d2
	cmp.w	PLATFORM_PANEL_FIRST_GROUP_STATE.w,d0
	beq.b	platform_xt_panel_isr_first_group_deltas
	move.w	d0,PLATFORM_PANEL_FIRST_GROUP_STATE.w
	moveq	#0,d0
	move.l	d0,(a3)
	move.l	d0,PLATFORM_DISPLAY_DELTA_HISTORY_SECOND_OFFSET(a3)
	move.l	d0,PLATFORM_DISPLAY_DELTA_HISTORY_THIRD_OFFSET(a3)
	move.l	d0,PLATFORM_PANEL_DELTA_HISTORY_FOURTH_OFFSET(a3)

; ---- platform_xt_panel_isr_first_group_deltas ----
	org	platform_xt_panel_isr_first_group_deltas
	move.w	(a2)+,d0
	add.b	d0,(a1)+
	dbf	d2,platform_xt_panel_isr_first_group_deltas
	lea	PLATFORM_PANEL_DELTA_HISTORY_GROUP_SIZE(a3),a3
	lea	PLATFORM_PANEL_DELTA_MAP.w,a1
	move.w	(a2)+,d0
	subi.w	#PLATFORM_PANEL_GROUP_CODE_BASE,d0
	bmi.b	platform_xt_panel_isr_second_group_invalid
	cmpi.w	#PLATFORM_PANEL_GROUP_INDEX_LAST,d0
	bls.b	platform_xt_panel_isr_second_group_valid

; ---- platform_xt_panel_isr_second_group_invalid ----
	org	platform_xt_panel_isr_second_group_invalid
	moveq	#0,d0

; ---- platform_xt_panel_isr_second_group_valid ----
	org	platform_xt_panel_isr_second_group_valid
	move.b	(a0,d0.w),d0
	adda.w	d0,a1
	lea	PLATFORM_PANEL_DELTA_HISTORY_SECOND.w,a3
	moveq	#3,d2
	cmp.w	PLATFORM_PANEL_SECOND_GROUP_STATE.w,d0
	beq.b	platform_xt_panel_isr_second_group_deltas
	move.w	d0,PLATFORM_PANEL_SECOND_GROUP_STATE.w
	moveq	#0,d0
	move.l	d0,(a3)
	move.l	d0,PLATFORM_DISPLAY_DELTA_HISTORY_SECOND_OFFSET(a3)
	move.l	d0,PLATFORM_DISPLAY_DELTA_HISTORY_THIRD_OFFSET(a3)
	move.l	d0,PLATFORM_PANEL_DELTA_HISTORY_FOURTH_OFFSET(a3)

; ---- platform_xt_panel_isr_second_group_deltas ----
	org	platform_xt_panel_isr_second_group_deltas
	move.w	(a2)+,d0
	add.b	d0,(a1)+
	dbf	d2,platform_xt_panel_isr_second_group_deltas
	lea	PLATFORM_PANEL_DELTA_HISTORY_GROUP_SIZE(a3),a3

; ---- platform_xt_panel_isr_second_group_deltas ----
	org	$100e04
	move.w	(a2)+,d1
	move.b	d0,PLATFORM_PANEL_SCAN_FLAGS_FIRST.w
	move.b	d1,PLATFORM_PANEL_SCAN_FLAGS_SECOND.w
	not.w	d0
	not.w	d1
	andi.w	#PLATFORM_PANEL_ISR_SCAN_BUTTON_MASK,d0
	andi.w	#PLATFORM_PANEL_ISR_ABORT_MASK,d1
	add.w	d1,d1
	or.w	d1,d0
	move.b	d0,PLATFORM_PANEL_SCAN_STATE.w
	move.w	(a2),d2

; ---- platform_xt_panel_isr_store_dial ----
	org	platform_xt_panel_isr_store_dial
	move.b	d2,PLATFORM_PANEL_DIAL_VALUE.w

; ---- platform_xt_panel_isr_restore ----
	org	platform_xt_panel_isr_restore
	tst.b	PANEL_MORE.w
	beq.b	platform_xt_panel_sent_isr_done
	jsr	panel_frame_more.l

; ---- platform_xt_panel_sent_isr_done ----
	org	platform_xt_panel_sent_isr_done
	movem.l	(a7)+,d0-d4/a0-a3

; ---- platform_clear_display ----
	org	platform_clear_display
	; D0-D1/A0 are scratch; fill exactly $50 bytes at PLATFORM_DISPLAY_BUFFER
	; with spaces.
	move.b	#PANEL_HOLD_FRAMES,PANEL_HOLD.w
	lea	PLATFORM_DISPLAY_BUFFER,a0
	move.l	#'    ',d0
	moveq	#PLATFORM_DISPLAY_CLEAR_LAST_LONG,d1

; ---- platform_clear_display_loop ----
	org	$101086
	dbf	d1,platform_clear_display_loop

; ---- platform_interpolate_pitch_increment ----
	org	platform_interpolate_pitch_increment
	lea	PITCH_STEPS.l,a0

; ---- ui_global_parameter_label_velocity_curve ----
	org	ui_global_parameter_label_velocity_curve
	dc.b	"FX Lock  ",0

; ---- ui_global_parameter_metadata_table ----
	org	$102c0e
	UI_PARAMETER_RECORD	ui_global_parameter_label_velocity_curve,ui_metadata_domain_global_parameter,0,1,1,1,4

; ---- ui_global_parameter_record_30 ----
	org	ui_global_parameter_record_30
	; Global 30 is MPE Mode: off, on, or on with every Sound at the Global Bend
	; Range (Zone bend).
	UI_PARAMETER_RECORD	mpe_parameter_name,ui_metadata_domain_global_parameter,0,MPE_MODE_LAST,1,1,MPE_MODE_FORMAT

; ---- ui_modulation_page_descriptor_table ----
	org	ui_modulation_page_descriptor_table
	include	"features/region_modpages.asm"
	if	*>EDITION_REGION_MODPAGES_END
	error	"The Modulation-page region overflows"
	endif
	if	*<EDITION_REGION_MODPAGES_END
	dc.b	[EDITION_REGION_MODPAGES_END-*]$ff
	endif

; ---- fx_lock_page_labels ----
	org	fx_lock_page_labels
	dc.b	" FX Lock",0

; ---- fx_lock_page_title ----
	org	fx_lock_page_title
	dc.b	"[FX Lock]",0
	dc.b	[19]ROM_ALIGNMENT_FILL_BYTE

; ---- ui_global_page_descriptor_table ----
	org	ui_global_page_descriptor_table
; Thirteen 18-byte Global page descriptors, one more than in v2.33.
ui_global_page_descriptor_00_midi_1:
	UI_PAGE_DESCRIPTOR	ui_global_caption_channel_prgchange_bendrange_device_id,ui_global_title_midi_1,4,5,7,6,ui_install_global_parameter_callbacks,0,$01

; ---- ui_global_page_descriptor_01_midi_2 ----
	org	ui_global_page_descriptor_01_midi_2
	UI_PAGE_DESCRIPTOR	ui_global_caption_parameter_control_send_receive,ui_global_title_midi_2,0,0,26,27,ui_install_global_parameter_callbacks,0,$00

; ---- ui_global_page_descriptor_02_midi_3 ----
	org	ui_global_page_descriptor_02_midi_3
	UI_PAGE_DESCRIPTOR	ui_global_caption_arpeggiator_send_clock_notes,ui_global_title_midi_3,0,0,25,24,ui_install_global_parameter_callbacks,0,$00

; ---- mpe_global_page_descriptor ----
	org	mpe_global_page_descriptor
	UI_PAGE_DESCRIPTOR	mpe_page_labels,mpe_page_title,30,0,0,0,ui_install_global_parameter_callbacks,0,$00

; ---- fx_lock_page_descriptor ----
	org	fx_lock_page_descriptor
	UI_PAGE_DESCRIPTOR	fx_lock_page_labels,fx_lock_page_title,FX_LOCK_NUMBER,0,0,0,ui_install_global_parameter_callbacks,0,$00

; ---- ui_global_page_descriptor_04_controls ----
	org	ui_global_page_descriptor_04_controls
	UI_PAGE_DESCRIPTOR	ui_page_caption_control_w_control_x_control_y_control_z,ui_page_title_controls,8,9,10,11,ui_install_global_parameter_callbacks,0,$01

; ---- ui_global_page_descriptor_05_volume ----
	org	ui_global_page_descriptor_05_volume
	UI_PAGE_DESCRIPTOR	ui_global_caption_main_volume,ui_page_title_volume,12,0,0,0,ui_render_main_volume_caption,0,$01

; ---- ui_global_page_descriptor_06_tune ----
	org	ui_global_page_descriptor_06_tune
	UI_PAGE_DESCRIPTOR	ui_global_caption_master_tuning_transpose,ui_page_title_tune,16,0,15,0,ui_install_global_parameter_callbacks,0,$01

; ---- ui_global_page_descriptor_07_keyboard ----
	org	ui_global_page_descriptor_07_keyboard
	UI_PAGE_DESCRIPTOR	ui_global_caption_kb_send_vel_curve_r_vel_c_prs_curve,ui_global_title_keyboard,29,19,20,21,ui_install_global_parameter_callbacks,0,$09

; ---- ui_global_page_descriptor_08_local_control ----
	org	ui_global_page_descriptor_08_local_control
	UI_PAGE_DESCRIPTOR	ui_global_caption_local_control,ui_global_title_local_control,22,0,0,0,ui_install_global_parameter_callbacks,0,$09

; ---- ui_global_page_descriptor_09_sustain_pedal ----
	org	ui_global_page_descriptor_09_sustain_pedal
	UI_PAGE_DESCRIPTOR	ui_global_caption_pedal_type,ui_global_title_sustain_pedal,31,0,0,0,ui_install_global_parameter_callbacks,0,$08

; ---- ui_global_page_descriptor_10_system ----
	org	ui_global_page_descriptor_10_system
	UI_PAGE_DESCRIPTOR	ui_global_caption_display_timeout_contrast,ui_global_title_system,17,0,18,0,ui_install_global_parameter_callbacks,0,$00

; ---- ui_global_page_descriptor_11_version ----
	org	ui_global_page_descriptor_11_version
	UI_PAGE_DESCRIPTOR	FIRMWARE_VERSION_STRING,ui_parameter_alias_empty,0,0,0,0,ui_render_board_caption,0,$01

; ---- ui_menu_page_counts ----
	org	ui_menu_page_counts
	; Five word counts clamp each menu bank.
	dc.w	EDITION_OSC_PAGE_COUNT,EDITION_FILTER_PAGE_COUNT,EDITION_MOD_PAGE_COUNT,15,EDITION_GLOBAL_PAGE_COUNT

; ---- ui_edit_parameter_read_selector ----
	org	ui_edit_parameter_read_selector
	jsr	edition_dial_select.l

; ---- ui_edit_parameter_read_selector ----
	org	$104a0c
	jsr	morph_dial_step.l

; ---- diag_led_cursor_scan_codes ----
	org	diag_led_cursor_scan_codes
	include	"features/region_panel.asm"
	if	*>EDITION_REGION_PANEL_END
	error	"The panel-test region overflows"
	endif
	if	*<EDITION_REGION_PANEL_END
	dc.b	[EDITION_REGION_PANEL_END-*]$ff
	endif

; ---- ui_install_expanded_voices ----
	org	ui_install_expanded_voices
	; v2.33: cmpi.w
	; #PLATFORM_DSP_BOARD_CONFIG_THREE_DSPS,PLATFORM_DSP_BOARD_CONFIG.l
	jsr	board1_start.l
	nop

; ---- ui_init_active_page_descriptor ----
	org	ui_init_active_page_descriptor
	; Boot opens the Osc bank's first page.
	move.l	#edition_osc_pages, UI_ACTIVE_PAGE_DESCRIPTOR.l

; ---- ui_invalidate_slot_loaded_wavetables ----
	org	$105bb4
	jsr	mod_dest_order_a2.l
	lea.l	ui_mod_dest_order_inverse_map.l, a1

; ---- ui_build_mod_dest_order_inverse_map ----
	org	$105bcc
	cmpi.w	#UI_MOD_DEST_ORDER_LAST, d3

; ---- ui_build_play_parameter_order_inverse_map ----
	org	$105bf2
	jsr	dsp_kernels_load.l

; ---- ui_test_startup_front_panel_diagnostics ----
	org	$105dd6
	nop
	nop

; ---- ui_steal_voice_clear_fields ----
	org	ui_steal_voice_clear_fields
	; v2.33: clr.w VOICE_PITCH_CORRECTION(a2), clr.w VOICE_CROSSFADE_OFFSET(a2),
	; clr.w VOICE_SUSTAIN_STATE(a2)
	if	VOICE_PITCH_CORRECTION<>VOICE_CROSSFADE_OFFSET+2
	error	"ui_steal_voice clears the offsets of a stacked voice as a long"
	endif
	clr.l	VOICE_CROSSFADE_OFFSET(a2)
	clr.w	VOICE_SUSTAIN_STATE(a2)
	clr.w	VOICE_GENERATION(a2)

; ---- ui_arp_clock_service_demo ----
	org	ui_arp_clock_service_demo
	; v2.33: jsr UI_DEMO_ADVANCE.l (the demo player; its space is edition code)
	jsr	edition_demo_gone.l

; ---- ui_service_refresh_voices ----
	org	$1064ec
	beq.w	ui_service_idle

; ---- ui_service_publish_tick_snapshot ----
	org	ui_service_publish_tick_snapshot
	; Runs once per new timer tick.
	jsr	osc2_table_service.l
	nop

; ---- ui_service_refresh_voice_groups ----
	org	ui_service_refresh_voice_groups
	; v2.33: cmpi.w #VOICE_EXPANDED_COUNT,VOICE_COUNT.l
	jmp	voices_refresh.l
; v2.33's loop over these 30 voices, three at a time, was here: 140 bytes.
	include	"features/frame_plan_start.asm"
	include	"features/frame_lfo1_parts.asm"
	include	"features/waves/waves_idle.asm"

; ---- ui_service_refresh_configured_voice ----
	org	$106624
	jsr	voice_frame_refresh.l

; ---- ui_service_demo_check_exit ----
	org	$1066fe
	jsr	edition_demo_gone.l

; ---- ui_service_update_lcd_contrast ----
	org	ui_service_update_lcd_contrast
	jsr	panel_input_start.l
	moveq	#ui_service_lcd_contrast_max,d6
	sub.b	d0,d6
	move.b	d6,PLATFORM_PANEL_SECOND_OUTPUT_DATA.w
	jsr	platform_panel_deltas.l
	move.l	d0,d3
	tst.w	PLATFORM_MODEL_TAG.w
	beq.w	ui_service_dispatch_callbacks

; ---- ui_service_update_lcd_contrast ----
	org	$106764
	movea.w	#PLATFORM_PANEL_DELTA_MAP_LAST_INDEX,a3
	jsr	platform_controls_to_read.l
	bgt.b	ui_service_dials_done

; ---- ui_service_scan_panel_controls ----
	org	ui_service_scan_panel_controls
	move.w	d5,d0
	jsr	platform_update_parameter_delta.l
	move.w	d0,d4
	beq.b	ui_service_next_panel_control
	move.w	d5,d1
	jsr	ui_edit_panel_dial_parameter(pc)

; ---- ui_service_next_panel_control ----
	org	ui_service_next_panel_control
	addq.w	#1,d5
	cmp.w	a3,d5
	ble.b	ui_service_scan_panel_controls

; ---- ui_service_dials_done ----
	org	ui_service_dials_done
	move.b	PLATFORM_PANEL_SCAN_FLAGS_FIRST.w,d0
	andi.b	#UI_SERVICE_FLAG_BUTTON_PAIR_MASK,d0
	move.b	d0,d5
	cmp.b	ui_encoder_high_status_shadow.w,d0
	beq.b	ui_service_check_sync_button
	tst.b	d5
	bge.b	ui_service_check_glide_button
	tst.b	ui_encoder_high_status_shadow.w

; ---- ui_service_check_glide_button ----
	org	$1067ac
	beq.b	ui_service_store_flag_button_state
	btst.b	#UI_SERVICE_GLIDE_BUTTON_BIT,ui_encoder_high_status_shadow.w
	bne.b	ui_service_store_flag_button_state
	moveq	#1,d0
	jsr	ui_toggle_glide_enabled(pc)

; ---- ui_service_store_flag_button_state ----
	org	ui_service_store_flag_button_state
	move.b	d5,ui_encoder_high_status_shadow.w

; ---- ui_service_check_sync_button ----
	org	ui_service_check_sync_button
	move.b	PLATFORM_PANEL_SCAN_FLAGS_SECOND.w,d0
	andi.b	#UI_SERVICE_SYNC_BUTTON_MASK,d0
	move.w	d0,d5
	andi.w	#UI_SERVICE_SYNC_BUTTON_MASK,d5
	cmp.b	ui_o2_sync_button_shadow.w,d0
	beq.b	ui_service_write_input_gain
	tst.w	d5
	beq.b	ui_service_store_sync_button_state
	moveq	#1,d0
	jsr	ui_toggle_o2_sync(pc)

; ---- ui_service_store_sync_button_state ----
	org	ui_service_store_sync_button_state
	move.b	d5,ui_o2_sync_button_shadow.w

; ---- ui_service_write_input_gain ----
	org	ui_service_write_input_gain
	move.b	GLOBAL_INPUT_GAIN.w,d0
	lsl.b	#6,d0
	move.b	d0,PLATFORM_SIM_PORTF1.w

; ---- ui_service_dispatch_callbacks ----
	org	ui_service_dispatch_callbacks
	; Five callback slots (0..4) are polled with the same panel-tick helper.
	clr.w	d5
	lea	UI_PARAMETER_CALLBACK_0.w,a2
	movea.w	#ui_service_last_callback,a3
	jsr	platform_controls_to_read.l
	bgt.w	ui_service_callbacks_done

; ---- ui_service_invoke_callback_slot ----
	org	$1069ac
	jsr	sound_chosen.l
	nop

; ---- ui_service_next_callback ----
	org	$1069b6
	cmp.w	a3,d5
	ble.w	ui_service_callback_loop
	nop

; ---- ui_service_periodic_callback ----
	org	ui_service_periodic_callback
	jsr	panel_input_end.l
	nop

; ---- ui_service_exit ----
	org	$106cd8
	addq.w	#8,sp
	bsr.w	panel_text_ready
	rts

; ---- ui_refresh_display_copy_caption ----
	org	ui_refresh_display_copy_caption
	jsr	fx_page_captions.l
	nop
	nop
	nop
	nop
	nop
	nop
	nop

; ---- ui_update_playback_menu_sound_caption ----
	org	$1073fc
	tst.b	SELECTED_SOUND_INDEX_LSB.w
	bge.b	ui_update_playback_menu_store_bank_letter
	move.b	#'B',d0

; ---- ui_update_playback_menu_store_bank_letter ----
	org	ui_update_playback_menu_store_bank_letter
	move.b	d0,ui_display_sound_bank_letter.w
	bsr.w	panel_text_ready

; ---- ui_update_playback_menu_part_number ----
	org	ui_update_playback_menu_part_number
	move.b	UI_SELECTED_SLOT_INDEX_LSB.w,d5
	addi.b	#ui_part_number_ascii_bias,d5
	move.b	d5,UI_SELECTED_SLOT_DISPLAY_BYTE.w
	bsr.w	panel_text_ready

; ---- ui_update_playback_menu_start_demo ----
	org	ui_update_playback_menu_start_demo
	; v2.33: jsr UI_DEMO_START.l (the demo song; its space is now edition code)
	nop
	nop
	nop

; ---- sync_arp_fields_and_effect_type ----
	org	$107630
	jsr	tank_new_sound.l

; ---- ui_sound_parameter_changed ----
	org	$107788
	move.l	#plan_check,PLAN_ENTRY(a2)
	cmpi.w	#SOUND_OSC2_SYNC,d1
	beq.w	ui_sound_parameter_changed_refresh_leds
	cmpi.w	#SOUND_GLIDE_ENABLED,d1
	beq.w	ui_sound_parameter_changed_refresh_leds
	cmpi.w	#SOUND_WAVETABLE,d1
	beq.w	ui_sound_parameter_changed_wave
	subi.w	#ui_menu_arp_parameter_first_index,d1
	cmpi.w	#ui_menu_arp_parameter_last_delta,d1
	bls.w	ui_sound_parameter_changed_arp
	addi.w	#ui_menu_arp_parameter_first_index-SOUND_EFFECT_TYPE,d1
	cmpi.w	#ui_sound_parameter_changed_effect_last,d1
	bls.b	ui_sound_parameter_changed_in_range
	jmp	fx_parameter_changed.l

; ---- ui_sound_parameter_changed_in_range ----
	org	ui_sound_parameter_changed_in_range
	move.w	#ui_sound_parameter_changed_effect_mask,d0
	btst	d1,d0
	bne.w	ui_sound_parameter_changed_effect

; ---- ui_sound_parameter_changed_nothing ----
	org	ui_sound_parameter_changed_nothing
	movea.l	(sp)+,a2
	rts

; ---- edition_region_parameter ----
	org	edition_region_parameter
	include	"features/region_parameter.asm"
	if	*>EDITION_REGION_PARAMETER_END
	error	"The parameter region overflows"
	endif
	if	*<EDITION_REGION_PARAMETER_END
	dc.b	[EDITION_REGION_PARAMETER_END-*]$ff
	endif

; ---- ui_update_menu_parameter_read_value ----
	org	$1079a6
	jsr	regen_page_step.l

; ---- ui_dispatch_display_parameter_select ----
	org	ui_dispatch_display_parameter_select
	jmp	edition_display_dispatch.l
	nop

; ---- ui_update_page_state_check_multi_page_flags ----
	org	$108052
	bra.b	ui_update_page_state_skip_unavailable_page

; ---- ui_update_page_state_check_multi_page_flags_fill ----
	org	ui_update_page_state_check_multi_page_flags_fill
	dc.b	[UI_EFFECT_PAGE_SKIP_BYTES]ROM_ALIGNMENT_FILL_BYTE

; ---- ui_get_edited_sound ----
	org	$1081f6
	jsr	fx_lock_select.l

; ---- ui_get_edited_sound_sound_mode ----
	org	$108206
	jsr	fx_lock_select.l

; ---- ui_get_multi_part_sound ----
	org	$10825a
	jsr	fx_lock_select.l

; ---- ui_filter1_extra_delta_check_type ----
	org	$108660
	cmpi.l	#edition_filter_page_filter1_2, UI_ACTIVE_PAGE_DESCRIPTOR.l

; ---- ui_mod_dest_add_order_delta ----
	org	$1087aa
	lea.l	ui_mod_dest_order_inverse_map.l, a0

; ---- ui_mod_dest_clamp_upper ----
	org	ui_mod_dest_clamp_upper

	cmpi.w	#UI_MOD_DEST_ORDER_LAST, d3

; ---- ui_mod_dest_clamp_upper ----
	org	$1087c4
	moveq	#UI_MOD_DEST_ORDER_LAST, d3

; ---- ui_mod_dest_store_index_render ----
	org	$1087c8
	jsr	mod_dest_order_a0.l

; ---- ui_filter1_desc_select ----
	org	$108824
	move.l	#edition_filter_page_filter1_2, UI_ACTIVE_PAGE_DESCRIPTOR.l

; ---- ui_install_effect_page ----
	org	ui_install_effect_page
	; Effect page entry: points callback slots 0..3 at ui_effect_param_delta,
	; selects the descriptor for the Sound's EffectType, and copies the row-1
	; separators to row 2.

	jsr	platform_clear_display.l
	move.l	#ui_effect_param_delta, UI_PARAMETER_CALLBACK_0.l
	move.l	#ui_effect_param_delta, UI_PARAMETER_CALLBACK_1.l
	move.l	#ui_effect_param_delta, UI_PARAMETER_CALLBACK_2.l
	move.l	#ui_effect_param_delta, UI_PARAMETER_CALLBACK_3.l
	jsr	fx_page.l
	move.b	UI_RAM_ROW1_SEPARATOR_0.l, UI_RAM_ROW2_SEPARATOR_0.l
	move.b	UI_RAM_ROW1_SEPARATOR_1.l, UI_RAM_ROW2_SEPARATOR_1.l
	move.b	UI_RAM_ROW1_SEPARATOR_2.l, UI_RAM_ROW2_SEPARATOR_2.l
	rts
	dc.b	[UI_INSTALL_EFFECT_PAGE_BYTES-(*-ui_install_effect_page)]ROM_ALIGNMENT_FILL_BYTE

; ---- ui_amp_bus_dispatch_output ----
	org	$108a04
	moveq	#EFFECT_OUTPUT_BUS, d1

; ---- ui_effect_param_add_delta ----
	org	ui_effect_param_add_delta

	jsr	fx_dial.l
	tst.w	d4
	beq.w	ui_effect_param_restore_callback
	clr.w	d0
	move.b	UI_PAGE_DESCRIPTOR_PARAMETER_SLOT_0_OFFSET(a3, d5.w), d0
	bsr.b	ui_effect_param_send
	bra.w	ui_effect_param_restore_callback

; ---- ui_effect_param_apply_and_send ----
	org	ui_effect_param_apply_and_send
	; A new type, D0-D2 as for apply_effect_type.
	jsr	apply_effect_type.l
	moveq	#SOUND_EFFECT_TYPE, d0

; ---- ui_effect_param_send ----
	org	ui_effect_param_send
	; Parameter Send for the parameter D0.w of the Sound A2.
	tst.b	GLOBAL_PARAMETER_SEND.l
	beq.b	ui_effect_param_send_done
	move.l	a2, d1
	jmp	platform_send_parameter_change.l

; ---- ui_effect_param_send_done ----
	org	ui_effect_param_send_done
	rts
	dc.b	[UI_EFFECT_PARAM_ADD_DELTA_BYTES-(*-ui_effect_param_add_delta)]ROM_ALIGNMENT_FILL_BYTE

; ---- ui_effect_param_effect_type_limit ----
	org	$108b4e
	moveq	#UI_EFFECT_TYPE_INDEX_LAST_EXPANSION, d2

; ---- ui_effect_param_apply_effect_type ----
	org	$108bee
	jsr	ui_effect_param_apply_and_send.l

; ---- apply_effect_type_clear_unused ----
	org	apply_effect_type_clear_unused

	moveq	#UI_EFFECT_TYPE_BASE_RANGE_LAST, d0
	sub.w	d3, d0
	cmpi.w	#UI_EFFECT_TYPE_UNUSED_LAST_OFFSET, d0

; ---- apply_effect_type_nonzero ----
	org	$108cf6
	moveq	#EFFECT_OUTPUT_BUS, d1

; ---- ui_effect_write_fields ----
	org	ui_effect_write_fields
	; Sends EffectType, D2, then the six settings of the Sound at D1 through
	; MIDI_EFFECT_UPDATE_DISPATCH.

	movem.l	d3-d4/a3, -(sp)

; ---- ui_effect_write_fields ----
	org	$108d12
	jsr	MIDI_EFFECT_UPDATE_DISPATCH.l
	moveq	#EFFECT_PARAM_1, d4

; ---- ui_effect_write_field ----
	org	ui_effect_write_field

	moveq	#0, d0
	lea.l	fxpara_sound_bytes-EFFECT_PARAM_1.l, a0
	move.b	(a0, d4.w), d0
	moveq	#0, d2
	move.b	(a3, d0.w), d2
	move.w	d4, d1

; ---- ui_effect_write_field ----
	org	$108d30
	jsr	MIDI_EFFECT_UPDATE_DISPATCH.l
	addq.w	#1, d4
	cmpi.w	#EFFECT_PARAM_6, d4
	bls.b	ui_effect_write_field
	movem.l	(sp)+, d3-d4/a3

; ---- ui_install_control_source_callbacks ----
	org	ui_install_control_source_callbacks
	include	"features/regen/regen_log_table.asm"
	if	*<>EDITION_REGION_CALLBACKS_END
	error	"The logarithm table must fill the callback region"
	endif

; ---- dispatch_parameter_page ----
	org	$10a118
	jsr	morph_dispatch_selector.l

; ---- randomize_sound_record_byte_loop ----
	org	$10a232
	jsr	synth_random_value.l

; ---- randomize_sound_record_osc1_detune ----
	org	randomize_sound_record_osc1_detune
	lea.l	synth_random_value.l, a2

; ---- midi_dispatch_status_switch ----
	org	midi_dispatch_status_switch
	; D4 is a $f0-masked status class.
	jsr	mpe_dispatch_gate.l

; ---- midi_pitch_bend_full_scale ----
	org	midi_pitch_bend_full_scale
	jsr	mpe_bend_decode.l
	nop
	nop
	nop

; ---- midi_pitch_bend_voice_scan_start ----
	org	midi_pitch_bend_voice_scan_start
	jsr	mpe_bend_apply.l
	nop

; ---- midi_channel_pressure ----
	org	midi_channel_pressure
	; Channel Pressure uses packet byte 1 as the 7-bit pressure value.
	jsr	mpe_pressure_apply.l

; ---- midi_control_change ----
	org	midi_control_change
	; Control W..Z: when the controller number matches one of the four assigned
	; controller numbers, store value<<8 in that control's channel table and in
	; the matching modulation-source slot of every voice on this channel.
	jsr	mpe_control_change.l

; ---- midi_control_change_update_active_sound ----
	org	$10ac3a
	jsr	fx_cc_store.l

; ---- midi_control_change_apply_part ----
	org	$10aca4
	jsr	fx_cc_store.l

; ---- midi_control_change_pan_voice_scan ----
	org	$10b09a
	jsr	sound_pan_control.l

; ---- midi_system_message_mw1_sound_dump ----
	org	$10b186
	bra.b	midi_dispatch_epilogue
	include	"features/region_message.asm"
	if	*>EDITION_REGION_MESSAGE_END
	error	"The Microwave I message region overflows"
	endif
	if	*<EDITION_REGION_MESSAGE_END
	dc.b	[EDITION_REGION_MESSAGE_END-*]$ff
	endif

; ---- sound_parameter_page_map ----
	org	sound_parameter_page_map
	; Osc bank pages from 4 on are one later than v2.33's ([X-Mod] at 4), from 8
	; on three later ([Wave2 3] at 9, [Warp] at 10) and from [Mix] on four later
	; ([Interp] at 12); see EDITION_OSC_PAGE_COUNT.
	dc.w	11,0,0,0,$ffff,1,0,1
	; v2.33: dc.w $ffff,$ffff,$ffff,$ffff,2,2,2,$ffff $08 (X-Mod) is on [X-Mod],
	; page 4
	dc.w	4,$ffff,$ffff,$ffff,2,2,2,$ffff
	; v2.33: dc.w 3,3,2,3,$ffff,$ffff,$ffff,$ffff $14/$15/$17 (warps) are on
	; [Warp], page 10
	dc.w	3,3,2,3,10,10,$ffff,10
	; v2.33: dc.w $ffff,4,4,4,5,5,5,5
	dc.w	$ffff,5,5,5,6,6,6,6
	; v2.33: dc.w $ffff,$ffff,$ffff,$ffff,6,6,7,7 $20 (W2 warp mode) is on
	; [Warp]; $23 (Wave2 table) on [Wave2 3], page 9
	dc.w	10,$ffff,$ffff,9,7,7,8,8
	; v2.33: dc.w 7,7,6,$ffff,$ffff,$ffff,$ffff,9 [Mix] is page 13, after
	; [Interp] (12)
	dc.w	8,8,7,$ffff,$ffff,$ffff,$ffff,13
	; v2.33: dc.w 9,9,9,$ffff,$ffff,8,8,8
	dc.w	13,13,13,$ffff,261,11,11,11
	; v2.33: dc.w $ffff,$ffff,10,10,10,10,256,256 v2.33 maps the Play Access
	; bytes $3a..$3d to [Mix 2], one page before [Play Access]; kept $38 (Interp)
	; is on [Interp], page 12
	dc.w	12,$ffff,14,14,14,14,256,256
	dc.w	256,256,257,257,$ffff,$ffff,$ffff,261
	dc.w	261,258,258,258,260,259,$ffff,259
	dc.w	259,260,259,260,262,262,260,263
	; $5b (Attack Curve) is on [Envelopes], Modulation page 2
	dc.w	263,263,263,514,266,266,266,266
	dc.w	267,267,267,267,268,268,$ffff,$ffff
	dc.w	$ffff,$ffff,$ffff,$ffff,265,265,265,$ffff
	; $76 (Decay Curve) is on [Envelopes]
	dc.w	265,512,512,512,512,264,514,513
	dc.w	513,513,513,264,$ffff,515,515,515
	dc.w	515,516,516,516,516,517,517,517
	dc.w	517,518,518,518,518,264,519,519
	dc.w	519,520,520,520,$ffff,521,521,521
	dc.w	521,522,522,522,522,264,$ffff,523
	dc.w	523,523,523,524,524,$ffff,525,525
	dc.w	525,525,526,526,526,$ffff,531,531
	dc.w	527,527,527,527,528,528,528,528
	dc.w	529,529,529,529,530,530,530,530
	dc.w	532,532,532,533,533,533,534,534
	dc.w	534,535,535,535,536,536,536,537
	dc.w	537,537,538,538,538,539,539,539
	dc.w	540,540,540,541,541,541,542,542
	dc.w	542,543,543,543,544,544,544,545
	dc.w	545,545,546,546,546,547,547,547

; ---- single_parameter_metadata_xmod_mode ----
	org	single_parameter_metadata_xmod_mode
	; $08, the X-Mod mode.
	dc.l	xmod_parameter_name
	dc.b	0,0,XMOD_MODE_LAST,1,1,XMOD_FORMAT

; ---- single_parameter_metadata_warp1_amount ----
	org	single_parameter_metadata_warp1_amount
	; $14, the W1 warp amount.
	dc.l	warp_amount_parameter_name
	dc.b	0,0,127,1,0,WARP1_AMOUNT_FORMAT

; ---- single_parameter_metadata_warp1_mode ----
	org	single_parameter_metadata_warp1_mode
	; $15, the W1 warp mode.
	dc.l	warp1_parameter_name
	dc.b	0,0,WARP_MODE_LAST,1,1,WARP_FORMAT

; ---- single_parameter_metadata_warp2_amount ----
	org	single_parameter_metadata_warp2_amount
	; $17, the W2 warp amount.
	dc.l	warp_amount_parameter_name
	dc.b	0,0,127,1,0,WARP2_AMOUNT_FORMAT

; ---- single_parameter_metadata_warp2_amount ----
	org	$10bb1c
	dc.b	0,0,63,1,0,WAVE1_POSITION_FORMAT

; ---- single_parameter_metadata_warp2_mode ----
	org	single_parameter_metadata_warp2_mode
	; $20, the W2 warp mode.
	dc.l	warp2_parameter_name
	dc.b	0,0,WARP_MODE_LAST,1,1,WARP_FORMAT

; ---- single_parameter_metadata_wave2_table ----
	org	single_parameter_metadata_wave2_table
	dc.l	osc2_table_parameter_name
	dc.b	0,0,OSC2_TABLE_CODE_MAX,1,0,OSC2_TABLE_FORMAT

; ---- single_parameter_metadata_wave2_table ----
	org	$10bb80
	dc.b	0,0,63,1,0,WAVE2_POSITION_FORMAT

; ---- single_parameter_metadata_wave2_table ----
	org	$10bc1c
	dc.l	fx_para_4_name

; ---- single_parameter_metadata_wave2_table ----
	org	$10bc2a
	dc.b	0,0,ALIASING_LAST,1,1,ALIASING_FORMAT

; ---- single_parameter_metadata_wave2_table ----
	org	$10bc44
	dc.l	morph_parameter_name
	dc.b	0,0,INTERP_LAST,1,1,INTERP_FORMAT

; ---- single_parameter_metadata_wave2_table ----
	org	$10bcda
	dc.l	fx_para_5_name

; ---- single_parameter_metadata_wave2_table ----
	org	$10bce4
	dc.l	fx_para_6_name

; ---- single_parameter_metadata_wave2_table ----
	org	$10bda2
	dc.l	regen_attack_name
	dc.b	0,0,ENV_CURVE_LAST,1,0,ENV_CURVE_FORMAT

; ---- single_parameter_metadata_wave2_table ----
	org	$10beb0
	dc.l	regen_decay_name
	dc.b	0,0,ENV_CURVE_LAST,1,0,ENV_CURVE_FORMAT

; ---- single_parameter_metadata_wave2_table ----
	org	$10c0e0
	UI_PARAMETER_RECORD	ui_parameter_descriptor_caption_delay_source,0,0,MOD_SOURCE_SPREAD,1,1,10

; ---- single_parameter_metadata_wave2_table ----
	org	$10c0f4
	UI_PARAMETER_RECORD	ui_parameter_descriptor_caption_c1_source,0,0,MOD_SOURCE_SPREAD,1,1,10

	UI_PARAMETER_RECORD	ui_parameter_descriptor_caption_c1_source_2,0,0,MOD_SOURCE_SPREAD,1,1,10

; ---- single_parameter_metadata_wave2_table ----
	org	$10c11c
	UI_PARAMETER_RECORD	ui_parameter_descriptor_caption_c2_source,0,0,MOD_SOURCE_SPREAD,1,1,10

	UI_PARAMETER_RECORD	ui_parameter_descriptor_caption_c2_source_2,0,0,MOD_SOURCE_SPREAD,1,1,10

; ---- single_parameter_metadata_wave2_table ----
	org	$10c144
	UI_PARAMETER_RECORD	ui_parameter_descriptor_caption_c3_source,0,0,MOD_SOURCE_SPREAD,1,1,10

	UI_PARAMETER_RECORD	ui_parameter_descriptor_caption_c3_source_2,0,0,MOD_SOURCE_SPREAD,1,1,10

; ---- single_parameter_metadata_wave2_table ----
	org	$10c16c
	UI_PARAMETER_RECORD	ui_parameter_descriptor_caption_c4_source,0,0,MOD_SOURCE_SPREAD,1,1,10

	UI_PARAMETER_RECORD	ui_parameter_descriptor_caption_c4_source_2,0,0,MOD_SOURCE_SPREAD,1,1,10

; ---- single_parameter_metadata_wave2_table ----
	org	$10c194
	UI_PARAMETER_RECORD	ui_parameter_descriptor_caption_m1_source,0,0,MOD_SOURCE_SPREAD,1,1,10

; ---- single_parameter_metadata_wave2_table ----
	org	$10c1a8
	UI_PARAMETER_RECORD	ui_parameter_descriptor_caption_m1_destination,0,0,MOD_DEST_LAST,1,1,11

	UI_PARAMETER_RECORD	ui_parameter_descriptor_caption_m2_source,0,0,MOD_SOURCE_SPREAD,1,1,10

; ---- single_parameter_metadata_wave2_table ----
	org	$10c1c6
	UI_PARAMETER_RECORD	ui_parameter_descriptor_caption_m2_destination,0,0,MOD_DEST_LAST,1,1,11

	UI_PARAMETER_RECORD	ui_parameter_descriptor_caption_m3_source,0,0,MOD_SOURCE_SPREAD,1,1,10

; ---- single_parameter_metadata_wave2_table ----
	org	$10c1e4
	UI_PARAMETER_RECORD	ui_parameter_descriptor_caption_m3_destination,0,0,MOD_DEST_LAST,1,1,11

	UI_PARAMETER_RECORD	ui_parameter_descriptor_caption_m4_source,0,0,MOD_SOURCE_SPREAD,1,1,10

; ---- single_parameter_metadata_wave2_table ----
	org	$10c202
	UI_PARAMETER_RECORD	ui_parameter_descriptor_caption_m4_destination,0,0,MOD_DEST_LAST,1,1,11

	UI_PARAMETER_RECORD	ui_parameter_descriptor_caption_m5_source,0,0,MOD_SOURCE_SPREAD,1,1,10

; ---- single_parameter_metadata_wave2_table ----
	org	$10c220
	UI_PARAMETER_RECORD	ui_parameter_descriptor_caption_m5_destination,0,0,MOD_DEST_LAST,1,1,11

	UI_PARAMETER_RECORD	ui_parameter_descriptor_caption_m6_source,0,0,MOD_SOURCE_SPREAD,1,1,10

; ---- single_parameter_metadata_wave2_table ----
	org	$10c23e
	UI_PARAMETER_RECORD	ui_parameter_descriptor_caption_m6_destination,0,0,MOD_DEST_LAST,1,1,11

	UI_PARAMETER_RECORD	ui_parameter_descriptor_caption_m7_source,0,0,MOD_SOURCE_SPREAD,1,1,10

; ---- single_parameter_metadata_wave2_table ----
	org	$10c25c
	UI_PARAMETER_RECORD	ui_parameter_descriptor_caption_m7_destination,0,0,MOD_DEST_LAST,1,1,11

	UI_PARAMETER_RECORD	ui_parameter_descriptor_caption_m8_source,0,0,MOD_SOURCE_SPREAD,1,1,10

; ---- single_parameter_metadata_wave2_table ----
	org	$10c27a
	UI_PARAMETER_RECORD	ui_parameter_descriptor_caption_m8_destination,0,0,MOD_DEST_LAST,1,1,11

	UI_PARAMETER_RECORD	ui_parameter_descriptor_caption_m9_source,0,0,MOD_SOURCE_SPREAD,1,1,10

; ---- single_parameter_metadata_wave2_table ----
	org	$10c298
	UI_PARAMETER_RECORD	ui_parameter_descriptor_caption_m9_destination,0,0,MOD_DEST_LAST,1,1,11

	UI_PARAMETER_RECORD	ui_parameter_descriptor_caption_m10_source,0,0,MOD_SOURCE_SPREAD,1,1,10

; ---- single_parameter_metadata_wave2_table ----
	org	$10c2b6
	UI_PARAMETER_RECORD	ui_parameter_descriptor_caption_m10_destination,0,0,MOD_DEST_LAST,1,1,11

	UI_PARAMETER_RECORD	ui_parameter_descriptor_caption_m11_source,0,0,MOD_SOURCE_SPREAD,1,1,10

; ---- single_parameter_metadata_wave2_table ----
	org	$10c2d4
	UI_PARAMETER_RECORD	ui_parameter_descriptor_caption_m11_destination,0,0,MOD_DEST_LAST,1,1,11

	UI_PARAMETER_RECORD	ui_parameter_descriptor_caption_m12_source,0,0,MOD_SOURCE_SPREAD,1,1,10

; ---- single_parameter_metadata_wave2_table ----
	org	$10c2f2
	UI_PARAMETER_RECORD	ui_parameter_descriptor_caption_m12_destination,0,0,MOD_DEST_LAST,1,1,11

	UI_PARAMETER_RECORD	ui_parameter_descriptor_caption_m13_source,0,0,MOD_SOURCE_SPREAD,1,1,10

; ---- single_parameter_metadata_wave2_table ----
	org	$10c310
	UI_PARAMETER_RECORD	ui_parameter_descriptor_caption_m13_destination,0,0,MOD_DEST_LAST,1,1,11

	UI_PARAMETER_RECORD	ui_parameter_descriptor_caption_m14_source,0,0,MOD_SOURCE_SPREAD,1,1,10

; ---- single_parameter_metadata_wave2_table ----
	org	$10c32e
	UI_PARAMETER_RECORD	ui_parameter_descriptor_caption_m14_destination,0,0,MOD_DEST_LAST,1,1,11

	UI_PARAMETER_RECORD	ui_parameter_descriptor_caption_m15_source,0,0,MOD_SOURCE_SPREAD,1,1,10

; ---- single_parameter_metadata_wave2_table ----
	org	$10c34c
	UI_PARAMETER_RECORD	ui_parameter_descriptor_caption_m15_destination,0,0,MOD_DEST_LAST,1,1,11

	UI_PARAMETER_RECORD	ui_parameter_descriptor_caption_m16_source,0,0,MOD_SOURCE_SPREAD,1,1,10

; ---- single_parameter_metadata_wave2_table ----
	org	$10c36a
	UI_PARAMETER_RECORD	ui_parameter_descriptor_caption_m16_destination,0,0,MOD_DEST_LAST,1,1,11

; ---- ui_page_group_descriptor_tables ----
	org	ui_page_group_descriptor_tables
	; Every page lookup goes through this table and ui_menu_page_counts.
	dc.l	edition_osc_pages
	; v2.33: dc.l ui_filter_arp_page_descriptor_table
	dc.l	edition_filter_pages
	; v2.33: dc.l ui_modulation_page_descriptor_table
	dc.l	edition_mod_pages

; ---- ui_page_group_descriptor_tables ----
	org	$10c664
	dc.l	ui_global_page_descriptor_table

; ---- ui_effect_type_menu_index_table ----
	org	$10c74c
	dc.b	11,12,13,14,15,0,0,0

; ---- ui_menu_index_effect_type_table ----
	org	$10c777
	dc.b	8,9,10,11,12

; ---- VOICE_ALLOCATOR ----
	org	$10c9f8
	beq.w	voice_single_mode
	clr.b	PLAN_SPREAD_NEXT(a4)
	cmpi.w	#1,d0
	beq.w	voice_pair_mode
	nop

; ---- voice_pair_refresh_dsp ----
	org	$10ce1e
	jsr	spread_pair.l

; ---- voice_lifecycle_allocate ----
	org	voice_lifecycle_allocate
	jmp	mpe_note_on.l
	nop

; ---- voice_lifecycle_release_matching_compare ----
	org	voice_lifecycle_release_matching_compare
	jmp	mpe_note_off_compare.l
	nop
	nop

; ---- UI_FORMAT_MOD_DESTINATION_NAME ----
	org	UI_FORMAT_MOD_DESTINATION_NAME
	; v2.33: lea.l UI_MODULATION_DESTINATION_NAMES.l,a1
	jsr	mod_dest_names.l

; ---- UI_FORMAT_MOD_SOURCE_NAME ----
	org	UI_FORMAT_MOD_SOURCE_NAME
	jsr	mod_source_names.l

; ---- UI_FORMAT_EFFECT_NAME_DELAY_RANGE ----
	org	UI_FORMAT_EFFECT_NAME_DELAY_RANGE
	jsr	fx_name.l
	nop

; ---- SYNTH_FILL_MISSING_FIXED_ROWS ----
	org	SYNTH_FILL_MISSING_FIXED_ROWS
	include	"features/regen/regen_exp_table.asm"
	if	*<>EDITION_REGION_ROWS_END
	error	"The exponential table must fill the fixed-row region"
	endif

; ---- SYNTH_UPLOAD_SLOT_WAVETABLE ----
	org	SYNTH_UPLOAD_SLOT_WAVETABLE
	move.l	4(sp),d1
	jsr	waves_start.l
	movem.l	(sp)+,d0/d1/d2/d3/d4/d5/d6/d7/a0/a1/a2/a3/a4/a5/a6
	rts
	if	*>EDITION_REGION_TAIL_END
	error	"The end of the wavetable load overflows its space"
	endif
	if	*<EDITION_REGION_TAIL_END
	dc.b	[EDITION_REGION_TAIL_END-*]$ff
	endif

; ---- SYNTH_FILL_NEXT_MISSING_ROW ----
	org	SYNTH_FILL_NEXT_MISSING_ROW
	movea.l	a4,a1
	moveq	#SYNTH_WAVE_STATE_SCAN_END-1,d5

; ---- SYNTH_FILL_NEXT_MISSING_ROW_SCAN ----
	org	SYNTH_FILL_NEXT_MISSING_ROW_SCAN
	tst.b	(a1)+
	dbeq	d5,SYNTH_FILL_NEXT_MISSING_ROW_SCAN
	beq.b	SYNTH_FILL_NEXT_MISSING_ROW_GAP_START
	ori	#1,ccr
	rts

; ---- SYNTH_FILL_NEXT_MISSING_ROW_GAP_START ----
	org	SYNTH_FILL_NEXT_MISSING_ROW_GAP_START
	move.l	a1,d6
	sub.l	a4,d6
	move.w	d6,d5
	subq.w	#2,d6
	bra.b	SYNTH_FILL_NEXT_MISSING_ROW_GAP_TEST

; ---- SYNTH_FILL_NEXT_MISSING_ROW_GAP_SCAN ----
	org	SYNTH_FILL_NEXT_MISSING_ROW_GAP_SCAN
	addq.w	#1,d5

; ---- SYNTH_FILL_NEXT_MISSING_ROW_GAP_TEST ----
	org	SYNTH_FILL_NEXT_MISSING_ROW_GAP_TEST
	tst.b	0(a4,d5.w*1)
	beq.b	SYNTH_FILL_NEXT_MISSING_ROW_GAP_SCAN
	move.w	d5,d4
	add.w	d6,d4
	lsr.w	#1,d4
	st	0(a4,d4.w*1)
	lea	SYNTH_RAM_WAVE_TABLE_BASE.w,a2
	lsl.w	#6,d4
	lsl.w	#6,d5
	lsl.w	#6,d6
	lea	0(a2,d4.w*1),a3
	lea	0(a2,d5.w*1),a1
	lea	0(a2,d6.w*1),a2
	move.l	#SYNTH_AVERAGE_MASK,d6
	moveq	#SYNTH_WAVE_ROW_SIZE/4-1,d3

; ---- SYNTH_FILL_NEXT_MISSING_ROW_AVERAGE ----
	org	SYNTH_FILL_NEXT_MISSING_ROW_AVERAGE
	move.l	(a1)+,d0
	move.l	(a2)+,d1
	move.l	d0,d5
	and.l	d1,d0
	eor.l	d5,d1
	and.l	d6,d1
	lsr.l	#1,d1
	add.l	d1,d0
	move.l	d0,(a3)+
	dbf	d3,SYNTH_FILL_NEXT_MISSING_ROW_AVERAGE

; ---- SYNTH_RESOLVE_WAVETABLE ----
	org	SYNTH_RESOLVE_WAVETABLE
	bsr.w	SYNTH_SELECT_WAVETABLE_KNOWN

; ---- SYNTH_SELECT_WAVETABLE ----
	org	SYNTH_SELECT_WAVETABLE
	bra.w	SYNTH_SELECT_WAVETABLE_NEW
	nop

; ---- SYNTH_SELECT_WAVETABLE_NEW ----
	org	SYNTH_SELECT_WAVETABLE_NEW
	jsr	waves_give_way.l

; ---- SYNTH_SELECT_WAVETABLE_KNOWN ----
	org	SYNTH_SELECT_WAVETABLE_KNOWN
	move.w	d0,-(sp)
	cmpi.w	#SYNTH_USER_WAVETABLE_FIRST,d0
	bra.w	SYNTH_SELECT_WAVETABLE_SOURCE
	dc.b	[8]$ff

; ---- SYNTH_UPLOAD_SEEDED_WAVES ----
	org	SYNTH_UPLOAD_SEEDED_WAVES
	include	"features/region_seeded.asm"
	if	*>EDITION_REGION_SEEDED_END
	error	"The seeded-wave region overflows"
	endif
	if	*<EDITION_REGION_SEEDED_END
	dc.b	[EDITION_REGION_SEEDED_END-*]$ff
	endif

; ---- SYNTH_WAVE_FRAME_LOOKUP ----
	org	SYNTH_WAVE_FRAME_LOOKUP
	include	"features/region_lookup.asm"
	if	*>EDITION_REGION_LOOKUP_END
	error	"The wave-lookup region overflows"
	endif
	if	*<EDITION_REGION_LOOKUP_END
	dc.b	[EDITION_REGION_LOOKUP_END-*]$ff
	endif

; ---- pitch_steps_to_ram ----
	org	pitch_steps_to_ram
	; Start-up, from frame_plans_none.
	lea	PITCH_STEPS_END.l,a1
	move.l	#PITCH_STEP_LAST,-(a1)
	moveq	#PITCH_SEED_FRACTION_BITS-1,d0
	moveq	#0,d2

; ---- pitch_steps_octave ----
	org	pitch_steps_octave
	addq.w	#1,d0
	lea	pitch_seeds_end(pc),a0

; ---- pitch_steps_next ----
	org	pitch_steps_next
	move.l	-(a0),d1
	beq.b	pitch_steps_octave
	lsr.l	d0,d1
	addx.l	d2,d1
	move.l	d1,-(a1)
	cmpa.l	#PITCH_STEPS,a1
	bne.b	pitch_steps_next
	moveq	#1,d1
	move.l	d1,(a1)
	rts
	dc.l	0

; ---- pitch_seeds ----
	org	pitch_seeds
	dc.l	$4381fa80,$47859d80,$4bc65d80,$5047d980
	dc.l	$550ded80,$5a1cac80,$5f786880,$6525b580
	dc.l	$6b296d80,$7188b480,$7848fb80,$7f700780

; ---- pitch_seeds_end ----
	org	pitch_seeds_end
	bsr.b	synth_random_step
	move.l	d2,d0
	rts

; ---- synth_random_step ----
	org	synth_random_step
	; Advance the shared PRNG seed (LCG); only the seed's low word is multiplied.
	move.l	SYNTH_RAM_RANDOM_SEED.l,d2
	mulu.w	#SYNTH_PRNG_MULTIPLIER,d2
	addi.l	#SYNTH_PRNG_INCREMENT,d2
	move.l	d2,SYNTH_RAM_RANDOM_SEED.l
	rts

; ---- plan_check ----
	org	plan_check
	movea.l	PLAN_WORK(a4),a5
	move.l	#PITCH_ORIGIN,d2
	add.l	GLOBAL_TUNING_PITCH_DELTA.w,d2
	moveq	#(FRAME_SUM_PITCH-FRAME_SUMS)/4,d3
	bsr.w	plan_base
	moveq	#0,d6
	movea.l	a4,a0
	lea	PLAN_BYTES(a4),a1
	move.l	#plan_makers,d5
	sub.l	a1,d5
	moveq	#PLAN_SOUND_LONGS-1,d0
	bsr.w	plan_compare
	lea	SOUND_PITCH_BIAS_WORD_OFFSET(a4),a0
	moveq	#PLAN_PART_LONGS-1,d0
	bsr.w	plan_compare
	lea	WORK_BYTES(a5),a1
	move.l	#plan_work_makers,d5
	sub.l	a1,d5
	lea	SOUND_ENVELOPES(a4),a0
	moveq	#WORK_ENVELOPE_LONGS-1,d0
	bsr.w	plan_compare
	lea	SOUND_LFOS(a4),a0
	moveq	#WORK_LFO_LONGS-1,d0
	bsr.b	plan_compare
	moveq	#SOUND_MODULATION_BYTES/4-1,d0

; ---- plan_check_modulation ----
	org	plan_check_modulation
	cmpm.l	(a0)+,(a1)+
	dbne	d0,plan_check_modulation
	bne.b	plan_check_matrix
	tst.b	d6
	bpl.b	plan_check_levels

; ---- plan_check_matrix ----
	org	plan_check_matrix
	bsr.w	plan_matrix
	bsr.w	plan_modifiers

; ---- plan_check_levels ----
	org	plan_check_levels
	move.w	OSC2_TABLE_OWN_MASK.w,d0
	swap	d0
	move.b	GLOBAL_BEND_RANGE.w,d0
	lsl.w	#8,d0
	move.b	MPE_MODE.w,d0
	cmp.l	PLAN_GLOBALS(a4),d0
	beq.b	plan_check_parts
	move.l	d0,PLAN_GLOBALS(a4)
	ori.b	#PLAN_FOR_PITCH|PLAN_FOR_VOICE,d6

; ---- plan_check_parts ----
	org	plan_check_parts
	lsr.b	#1,d6
	bcc.b	plan_check_waves
	bsr.w	plan_levels

; ---- plan_check_waves ----
	org	plan_check_waves
	lsr.b	#1,d6
	bcc.b	plan_check_voice
	bsr.w	plan_waves

; ---- plan_check_voice ----
	org	plan_check_voice
	lsr.b	#1,d6
	bcc.b	plan_check_pitch
	addq.w	#2,PLAN_GENERATION(a4)

; ---- plan_check_pitch ----
	org	plan_check_pitch
	lsr.b	#1,d6
	bcc.b	plan_check_curves
	jsr	plan_pitch.l

; ---- plan_check_curves ----
	org	plan_check_curves
	move.b	SOUND_ATTACK_CURVE(a4),d0
	lsl.w	#8,d0
	move.b	SOUND_DECAY_CURVE(a4),d0
	cmp.w	PLAN_CURVES(a4),d0
	beq.b	plan_checked
	jsr	regen_curves.l

; ---- plan_checked ----
	org	plan_checked
	lea	WORK_MATRIX(a5),a0
	move.l	a0,PLAN_ENTRY(a4)
	jmp	voice_frame_matrix.w

; ---- plan_compare ----
	org	plan_compare
	; D0.w + 1 longs of the Sound at A0 with the plan's at A1, which it brings up
	; to date.
	cmpm.l	(a0)+,(a1)+
	dbne	d0,plan_compare
	beq.b	plan_compared
	subq.w	#4,a0
	subq.w	#4,a1
	moveq	#4-1,d1

; ---- plan_compare_byte ----
	org	plan_compare_byte
	moveq	#0,d2
	move.b	(a0)+,d2
	moveq	#0,d3
	move.b	(a1,d5.l),d3
	cmp.b	(a1)+,d2
	beq.b	plan_compare_next
	move.b	d2,-1(a1)
	cmpi.b	#PLAN_NOTHING,d3
	bcc.b	plan_compare_group
	swap	d2
	bsr.w	plan_base
	bra.b	plan_compare_next

; ---- plan_compare_group ----
	org	plan_compare_group
	or.b	d3,d6

; ---- plan_compare_next ----
	org	plan_compare_next
	dbra	d1,plan_compare_byte
	dbra	d0,plan_compare

; ---- plan_compared ----
	org	plan_compared
	rts

; ---- plan_matrix ----
	org	plan_matrix
	lea	SOUND_MODULATION(a4),a0
	lea	WORK_MODULATION(a5),a1
	moveq	#SOUND_MODULATION_BYTES/4-1,d0

; ---- plan_matrix_bytes ----
	org	plan_matrix_bytes
	move.l	(a0)+,(a1)+
	dbra	d0,plan_matrix_bytes
	; The bases go back to their sums.
	lea	FRAME_SUMS(a4),a0
	movea.l	a5,a2
	moveq	#FRAME_SUM_COUNT-1,d1

; ---- plan_matrix_base ----
	org	plan_matrix_base
	moveq	#0,d0
	move.b	(a2)+,d0
	beq.b	plan_matrix_base_there
	clr.b	-1(a2)
	move.l	(WORK_MATRIX_BASES,a5,d0.w*2),(a0)

; ---- plan_matrix_base_there ----
	org	plan_matrix_base_there
	addq.w	#4,a0
	dbra	d1,plan_matrix_base
	lea	WORK_MODULATION+SOUND_MOD_SLOT1_RECORD_BASE-SOUND_MODULATION(a5),a0
	moveq	#0,d3

; ---- plan_matrix_slot ----
	org	plan_matrix_slot
	bsr.w	plan_source
	moveq	#0,d1
	move.b	(a0)+,d1
	moveq	#0,d2
	move.b	(a0)+,d2
	lsl.w	#2,d2
	cmpi.w	#4*(FRAME_SUM_COUNT-1),d2
	bhi.b	plan_matrix_next
	tst.w	d0
	beq.b	plan_matrix_next
	move.l	matrix_code_source(pc),d4
	add.w	d0,d4
	cmpi.w	#4*MOD_PRIMARY_SLOTS,d3
	bcs.w	plan_matrix_primary
	move.w	(MOD_SLOT_AMOUNT_GAIN_CURVE.l,d1.w*2),d1
	beq.b	plan_matrix_next
	move.l	d4,(a1)+
	bsr.b	plan_matrix_gain

; ---- plan_matrix_sum ----
	org	plan_matrix_sum
	move.w	d2,d0
	lsr.w	#2,d0
	lea	WORK_PLACES(a5,d0.w),a2
	move.l	matrix_code_add(pc),d4
	tst.b	(a2)
	bne.b	plan_matrix_sum_store
	move.w	#CPU32_ADD_LONG_D1,(a1)+
	move.l	a1,d0
	sub.l	a5,d0
	subi.w	#WORK_MATRIX_BASES,d0
	lsr.w	#1,d0
	move.b	d0,(a2)
	move.l	(FRAME_SUMS,a4,d2.w),(a1)+
	move.l	matrix_code_store(pc),d4

; ---- plan_matrix_sum_store ----
	org	plan_matrix_sum_store
	add.w	d2,d4
	move.l	d4,(a1)+

; ---- plan_matrix_next ----
	org	plan_matrix_next
	addq.w	#4,d3
	cmpi.w	#4*MOD_SLOT_COUNT,d3
	bcs.b	plan_matrix_slot
	tst.b	SOUND_WAVE2_LINK(a4)
	beq.b	plan_matrix_end
	lea	matrix_code_linked(pc),a2
	moveq	#(frame_plan_octaves-matrix_code_linked)/2-1,d4
	bsr.w	plan_matrix_copy

; ---- plan_matrix_end ----
	org	plan_matrix_end
	move.l	#frame_envelopes,d0

; ---- plan_code_end ----
	org	plan_code_end
	; Ends the code at A1 with a branch to D0.
	move.w	#CPU32_BRANCH_WORD,(a1)+
	sub.l	a1,d0
	move.w	d0,(a1)+
	rts

; ---- plan_matrix_gain ----
	org	plan_matrix_gain
	move.w	matrix_code_extend(pc),(a1)+
	moveq	#MOD_GAIN_SHIFT+1,d5
	tst.w	d1
	bpl.b	plan_matrix_gain_halve
	neg.w	d1
	move.w	matrix_code_negate(pc),(a1)+

; ---- plan_matrix_gain_halve ----
	org	plan_matrix_gain_halve
	subq.w	#1,d5
	lsr.w	#1,d1
	bcc.b	plan_matrix_gain_halve
	beq.b	plan_matrix_gain_shift
	cmpi.w	#(matrix_code_highest-matrix_code_factors)/8,d1
	bls.b	plan_matrix_gain_factor
	moveq	#(matrix_code_highest-matrix_code_factors)/8+1,d1
	moveq	#0,d5

; ---- plan_matrix_gain_factor ----
	org	plan_matrix_gain_factor
	move.w	matrix_code_copy(pc),(a1)+
	lea	(matrix_code_factors-8,pc,d1.w*8),a2
	moveq	#4-1,d4

; ---- plan_matrix_gain_sums ----
	org	plan_matrix_gain_sums
	move.w	(a2)+,d0
	beq.b	plan_matrix_gain_shift
	move.w	d0,(a1)+
	dbra	d4,plan_matrix_gain_sums

; ---- plan_matrix_gain_shift ----
	org	plan_matrix_gain_shift
	move.w	matrix_code_down(pc),d0
	tst.w	d5
	beq.b	plan_matrix_gain_done
	bpl.b	plan_matrix_gain_count
	neg.w	d5
	move.w	matrix_code_up(pc),d0

; ---- plan_matrix_gain_count ----
	org	plan_matrix_gain_count
	andi.w	#CPU32_SHIFT_COUNT_MASK,d5
	ror.w	#16-CPU32_SHIFT_COUNT_BIT,d5
	or.w	d5,d0
	move.w	d0,(a1)+

; ---- plan_matrix_gain_done ----
	org	plan_matrix_gain_done
	rts

; ---- plan_matrix_primary ----
	org	plan_matrix_primary
	move.l	d4,(a1)+
	lea	matrix_code_amount(pc),a2
	move.w	(a2)+,d4
	move.b	d1,d4
	move.w	d4,(a1)+
	move.l	(a2)+,d4
	add.w	d3,d4
	move.l	d4,(a1)+
	moveq	#(matrix_code_amount_ready-matrix_code_amount)/2-3-1,d4
	bsr.b	plan_matrix_copy
	moveq	#(matrix_code_noise-matrix_code_amount_ready)/2-1,d4
	tst.w	d3
	bne.b	plan_matrix_primary_gain
	cmpi.w	#FRAME_SUM_MIX_NOISE-FRAME_SUMS,d2
	bne.b	plan_matrix_primary_gain
	lea	matrix_code_noise(pc),a2
	moveq	#(matrix_code_store-matrix_code_noise)/2-1,d4

; ---- plan_matrix_primary_gain ----
	org	plan_matrix_primary_gain
	pea	plan_matrix_sum(pc)

; ---- plan_matrix_copy ----
	org	plan_matrix_copy
	move.w	(a2)+,(a1)+
	dbra	d4,plan_matrix_copy
	rts

; ---- matrix_code_source ----
	org	matrix_code_source
	move.w	VOICE_MODULATION_SOURCE_VALUES(a3),d1

; ---- matrix_code_extend ----
	org	matrix_code_extend
	ext.l	d1

; ---- matrix_code_negate ----
	org	matrix_code_negate
	neg.l	d1

; ---- matrix_code_down ----
	org	matrix_code_down
	asr.l	#8,d1

; ---- matrix_code_up ----
	org	matrix_code_up
	lsl.l	#8,d1

; ---- matrix_code_copy ----
	org	matrix_code_copy
	move.l	d1,d0

; ---- matrix_code_factors ----
	org	matrix_code_factors
	; Then up to four words to the odd number times D1.
	add.l	d1,d1
	add.l	d0,d1
	dc.w	0,0
	add.l	d1,d1
	add.l	d1,d1
	add.l	d0,d1
	dc.w	0
	lsl.l	#3,d1
	sub.l	d0,d1
	dc.w	0,0
	lsl.l	#3,d1
	add.l	d0,d1
	dc.w	0,0
	add.l	d1,d1
	add.l	d1,d0
	lsl.l	#2,d1
	add.l	d0,d1
	lsl.l	#2,d1
	add.l	d1,d0
	add.l	d1,d1
	add.l	d0,d1
	lsl.l	#4,d1
	sub.l	d0,d1
	dc.w	0,0

; ---- matrix_code_highest ----
	org	matrix_code_highest
	neg.l	d0
	asr.l	#MOD_GAIN_SHIFT,d0
	lsl.l	#15-MOD_GAIN_SHIFT,d1
	add.l	d0,d1

; ---- matrix_code_amount ----
	org	matrix_code_amount
	moveq	#0,d0
	add.w	VOICE_SLOT_AMOUNTS(a3),d0
	cmp.w	d7,d0
	bls.b	matrix_code_amount_ready
	tst.w	d0
	spl	d0
	and.w	d7,d0

; ---- matrix_code_amount_ready ----
	org	matrix_code_amount_ready
	muls.w	(a2,d0.w*2),d1
	asr.l	#8,d1
	add.l	d1,d1

; ---- matrix_code_noise ----
	org	matrix_code_noise
	; Slot 1 on Noise Mix: with a gain it replaces the noise of the Filter 1
	; type.
	move.w	(a2,d0.w*2),d2
	beq.b	matrix_code_noise_stays
	clr.w	VOICE_NOISE_LEVEL(a3)

; ---- matrix_code_noise_stays ----
	org	matrix_code_noise_stays
	muls.w	d2,d1
	asr.l	#8,d1
	add.l	d1,d1

; ---- matrix_code_store ----
	org	matrix_code_store
	move.l	d1,FRAME_SUMS(a4)

; ---- matrix_code_add ----
	org	matrix_code_add
	add.l	d1,FRAME_SUMS(a4)

; ---- matrix_code_linked ----
	org	matrix_code_linked
	; At the end, for a linked Wave2: the sum of Startwave 1 with a base of its
	; own.
	move.l	FRAME_SUM_WAVE1_START(a4),d1
	add.l	PLAN_WAVE2_LINKED(a4),d1
	move.l	d1,FRAME_SUM_WAVE2_START(a4)

; ---- frame_plan_octaves ----
	org	frame_plan_octaves
	include	"features/frame_wave_octaves.asm"

; ---- frame_plan_end ----
	org	frame_plan_end
	dc.b	[LFO_SINE_ADDRESS-*]$ff

; ---- voice_frame_select ----
	org	$110fe2
	lea	FRAME_VOICE_DSP_MAP_TABLE.w,a0
	move.w	(a0,d0.w*2),d1
	moveq	#FRAME_DSP_PORT_INDEX_MASK,d0
	and.w	d1,d0
	lea	PLATFORM_DSP_CHANNEL_PORT_TABLE.w,a0
	movea.l	(a0,d0.w*4),a6
	addq.w	#HDI08_DATA_OFFSET,a6
	lsr.w	#FRAME_VOICE_DSP_MAP_ROW_SHIFT,d1
	move.w	d1,dsp_voice_row_index.w
	mulu.w	#FRAME_DSP_FRAME_SELECTOR_STRIDE,d1
	addi.l	#FRAME_DSP_FRAME_REFRESH_SELECTOR_BASE,d1
	move.l	d1,FRAME_ROW_SELECTOR.w
	rts
	dc.b	[FRAME_STATE_UPDATE_ADDRESS-*]$ff

; ---- FRAME_VOICE_DSP_STATE_UPDATE ----
	org	$11101c
	moveq	#MIDI_STATUS_CLASS_MASK-256,d0
	and.b	(a2),d0
	cmpi.b	#MIDI_STATUS_NOTE_OFF,d0
	bne.b	voice_note_on
	moveq	#ENV_STAGE_RELEASE,d2
	move.b	d2,VOICE_AMP_ENV_STAGE(a3)
	move.b	d2,VOICE_FILTER_ENV_STAGE(a3)
	move.b	d2,VOICE_WAVE_ENV_STAGE(a3)
	move.b	d2,VOICE_FREE_ENV_STAGE(a3)
	move.b	VOICE_EVENT_VELOCITY(a2),VOICE_NOTE_OFF_VELOCITY(a3)
	; Mark the event word with the update sentinel.
	move.w	#VOICE_UPDATE_SENTINEL,VOICE_EVENT_WORD(a3)
	bra.w	voice_note_done

; ---- voice_note_on ----
	org	voice_note_on
	; The physical voice index, the selector byte, the CC7 gain and the glide's
	; pitch outlive the last note, and an LFO without a Delay runs on.
	moveq	#0,d1
	move.b	d1,VOICE_AMP_LEVEL_BYTE(a3)
	move.l	d1,VOICE_NOTE(a3)
	move.b	d1,VOICE_FREE_ENV_SEGMENT(a3)
	move.l	d1,VOICE_WAVE_ENV_START_LEVEL(a3)
	move.w	d1,VOICE_FREE_ENV_PHASE(a3)
	move.w	#FREE_ENV_BIPOLAR_CENTER_LEVEL,VOICE_FREE_ENV_START_LEVEL(a3)
	tst.b	SOUND_LFO1_DELAY(a4)
	beq.b	voice_note_lfo1_runs
	move.w	d1,VOICE_LFO1_PHASE_STATE(a3)

; ---- voice_note_lfo1_runs ----
	org	voice_note_lfo1_runs
	tst.b	SOUND_LFO2_DELAY(a4)
	beq.b	voice_note_lfo2_runs
	move.w	d1,VOICE_LFO2_PHASE_STATE(a3)

; ---- voice_note_lfo2_runs ----
	org	voice_note_lfo2_runs
	move.w	d1,VOICE_EVENT_WORD(a3)
	move.l	a4,VOICE_SOUND_PTR(a3)
	move.w	#FRAME_SIGNED_WORD_MAX,VOICE_MOD_SOURCE_MAXIMUM(a3)
	move.w	d1,VOICE_FILTER_ENVELOPE(a3)
	move.w	d1,VOICE_AMP_ENVELOPE(a3)
	move.w	d1,VOICE_WAVE_ENVELOPE(a3)
	move.w	d1,VOICE_FREE_ENVELOPE(a3)
	lea	VOICE_NOTE_CLEAR_BASE(a3),a0
	move.l	#VOICE_NOTE_CLEAR_BYTES,d1
	move.l	a0,d0
	jsr	platform_zero_long_blocks.l
	move.w	#VOICE_CONTROL_DELAY_RING,VOICE_CONTROL_DELAY_PLACE(a3)

	; The first frame takes the rest of what is the same for the whole note
	; (frame_voice_new).
	clr.w	VOICE_GENERATION(a3)
	move.l	#AMP_GAIN_ORIGIN+AMP_RAMP_SHIFT_DEFAULT,VOICE_AMP_GAIN_ORIGIN(a3)
	moveq	#0,d0
	move.b	VOICE_PHYSICAL_VOICE_INDEX(a3),d0
	move.w	(PHYSICAL_VOICE_PITCH_CORRECTION_TABLE.l,d0.w*2),VOICE_DRIFT(a3)
	jsr	spread_note.l

	; Set all four envelope stages to Attack, then store event byte 0's low
	; nibble as the MIDI channel.
	moveq	#ENV_STAGE_ATTACK,d2
	move.b	d2,VOICE_AMP_ENV_STAGE(a3)
	move.b	d2,VOICE_FILTER_ENV_STAGE(a3)
	move.b	d2,VOICE_WAVE_ENV_STAGE(a3)
	move.b	d2,VOICE_FREE_ENV_STAGE(a3)
	moveq	#MIDI_CHANNEL_MASK,d0
	and.b	(a2)+,d0
	move.b	d0,VOICE_MIDI_CHANNEL(a3)

	; A sample-and-hold LFO with a zero rate byte starts from a random step.
	tst.b	SOUND_LFO1_RATE(a4)
	bne.b	voice_note_lfo1_ready
	cmpi.b	#LFO_SHAPE_SAMPLE_HOLD,SOUND_LFO1_SHAPE(a4)
	bne.b	voice_note_lfo1_ready
	bsr.w	synth_random_step
	move.w	d2,VOICE_LFO1_OUTPUT(a3)
	move.w	d2,SOUND_SHARED_LFO1_OUTPUT(a4)

; ---- voice_note_lfo1_ready ----
	org	voice_note_lfo1_ready
	tst.b	SOUND_LFO2_RATE(a4)
	bne.b	voice_note_lfo2_ready
	cmpi.b	#LFO_SHAPE_SAMPLE_HOLD,SOUND_LFO2_SHAPE(a4)
	bne.b	voice_note_lfo2_ready
	bsr.w	synth_random_step
	move.w	d2,VOICE_LFO2_OUTPUT(a3)
	move.w	d2,SOUND_SHARED_LFO2_OUTPUT(a4)

; ---- voice_note_lfo2_ready ----
	org	voice_note_lfo2_ready

	move.b	FRAME_EVT_NOTE_ON_VELOCITY(a2),d1
	lsl.w	#FRAME_WORD_SHIFT,d1
	move.w	d1,VOICE_NOTE_ON_VELOCITY_Q8(a3)

	; The note's first frame: FRAME_DSP_SELECTOR_STATE_INIT_BIT of its selector
	; asks the DSP to initialize the voice, and VOICE_FRAME_TAIL_NOTE_BIT adds
	; the start phases (voice_frame_more).
	bsr.w	voice_frame_select
	tst.b	VOICES_PASS.w
	bne.b	voice_note_plan
	move.l	#plan_check,PLAN_ENTRY(a4)

; ---- voice_note_plan ----
	org	voice_note_plan
	bset	#FRAME_DSP_SELECTOR_STATE_INIT_BIT-8,FRAME_ROW_SELECTOR+2.w
	move.l	#DSP_ADD_Y1_B_A_Y1_WORD,d0
	btst	#DSP_ROW_PARITY_BIT,dsp_voice_row_index_low.w
	bne.b	voice_note_row
	move.w	#DSP_ADD_Y1_A_B_Y1_LOW_WORD,d0

; ---- voice_note_row ----
	org	voice_note_row
	move.l	d0,VOICE_MIXER_ADD(a3)
	jsr	fxpara_note.l
	bset	#VOICE_FRAME_TAIL_NOTE_BIT,VOICE_FRAME_TAIL(a3)
	jsr	voice_frame.w

; ---- voice_note_done ----
	org	voice_note_done
	movem.l	(sp)+,d2-d7/a2-a6
	rts

; ---- voice_frame_more ----
	org	voice_frame_more
	bpl.b	voice_frame_effects
	bclr	#VOICE_FRAME_TAIL_NOTE_BIT,VOICE_FRAME_TAIL(a3)
	moveq	#0,d0
	move.b	SOUND_WAVE1_START_PHASE(a4),d0
	bsr.b	voice_frame_start_phase
	moveq	#0,d0
	move.b	SOUND_WAVE2_START_PHASE(a4),d0
	bsr.b	voice_frame_start_phase

; ---- voice_frame_effects ----
	org	voice_frame_effects
	; Tallent Edition: the frame ends, then FX Para 1-6 go to the voice's group
	; (features/fxpara)
	jsr	voice_frame_stop.l
	jmp	fxpara_frame_done.l

; ---- voice_frame_start_phase ----
	org	voice_frame_start_phase
	swap	d0
	bne.b	voice_frame_start_phase_emit
	moveq	#OPTIONAL_PHASE_WORD_DEFAULT,d0

; ---- voice_frame_start_phase_emit ----
	org	voice_frame_start_phase_emit
	move.l	d0,(a6)
	rts

; ---- voice_frame_busy ----
	org	voice_frame_busy
	lea	-HDI08_DATA_OFFSET(a6),a0
	moveq	#PLATFORM_DSP_STATUS_POLL_STEP,d0
	jsr	platform_dsp_channel_wait_hf2_count.l
	jmp	voice_frame_matrix.w
	dc.b	[FRAME_REFRESH_ADDRESS-*]$ff

; ---- FRAME_VOICE_DSP_REFRESH_PHYSICAL_VOICE_INDEX ----
	org	FRAME_VOICE_DSP_REFRESH_PHYSICAL_VOICE_INDEX
	movea.l	d0,a0
	clr.w	VOICE_GENERATION(a0)
	tst.b	VOICES_PASS.w
	bne.b	voice_frame_refresh
	movea.l	VOICE_SOUND_PTR(a0),a0
	move.l	#plan_check,PLAN_ENTRY(a0)

; ---- voice_frame_refresh ----
	org	voice_frame_refresh
	movem.l	d2-d7/a2-a6,-(sp)
	movea.l	d0,a3
	move.b	d1,VOICE_PHYSICAL_VOICE_INDEX(a3)
	bsr.w	voice_frame_select
	jsr	voice_frame.w
	movem.l	(sp)+,d2-d7/a2-a6
	rts

; ---- frame_code_low_image ----
	org	frame_code_low_image
	phase	FRAME_CODE_LOW
; The start of a voice frame: the DSP's receive cursor, then the modulation
; matrix of the Sound.

voice_frame:
	btst	#HDI08_ISR_HF2_BIT,FRAME_PORT_ISR(a6)
	beq.b	to_frame_busy
voice_frame_command:
	tst.b	FRAME_PORT_CVR(a6)
	bmi.b	voice_frame_command
	move.b	#DSP_HOST_COMMAND_RESET_CURSOR,FRAME_PORT_CVR(a6)
voice_frame_matrix:
	movea.l	VOICE_SOUND_PTR(a3),a4
	move.l	#CONTROL_7BIT_PAIR,d7
	movea.l	PLAN_ENTRY(a4),a0
	lea	MOD_SLOT_AMOUNT_GAIN_CURVE.l,a2
	jmp	(a0)
to_frame_busy:
	jmp	voice_frame_busy.l

frame_lfo1_uneven:
	cmpi.w	#BYTE_MASK,d0
	bhi.w	frame_lfo1_synced
	swap	d0
	cmp.b	VOICE_LFO1_DELAY_COUNTER(a3),d0
	bhi.w	to_lfo1_waits
	mulu.w	#SYNTH_PRNG_MULTIPLIER,d5
	addi.w	#SYNTH_PRNG_INCREMENT_LOW,d5
	moveq	#0,d4
	move.b	SOUND_LFO1_HUMANIZE(a4),d4
	muls.w	d5,d4
	add.l	FRAME_SUM_LFO1_RATE(a4),d4
	cmp.l	d6,d4
	bls.b	frame_lfo1_uneven_rate
	tst.l	d4
	spl	d4
	extb.l	d4
	and.l	d6,d4
frame_lfo1_uneven_rate:
	lsr.l	#LFO_RATE_FRACTION_SHIFT,d4
	tblu.w	(LFO_RATE_MODIFIER_TIME_CURVE).l,d4
	move.w	VOICE_LFO1_PHASE_STATE(a3),d3
	add.w	d4,d3
	move.w	d3,VOICE_LFO1_PHASE_STATE(a3)
	move.w	d3,SOUND_LFO1_PHASE_CACHE(a4)
	swap	d0
frame_lfo1_bend:
	add.w	d0,d0
	beq.b	frame_lfo1_bend_least
frame_lfo1_bend_by:
	move.w	d0,d2
	lsl.w	#8,d2
	cmp.w	d2,d3
	bcc.b	frame_lfo1_bend_above
	move.l	#SYNTH_RATIO_HALF_SCALE,d1
	divu.w	d0,d1
	mulu.w	d1,d3
	swap	d0
	lsr.l	#8,d3
	bra.w	frame_lfo1_wave
frame_lfo1_bend_above:
	moveq	#0,d1
	move.w	d3,d1
	sub.w	d2,d1
	lsl.l	#8,d1
	neg.w	d2
	divu.w	d2,d1
	swap	d0
	lsl.w	#7,d1
	addi.w	#SYNTH_RATIO_HALF_SCALE,d1
	move.w	d1,d3
	bra.w	frame_lfo1_wave
frame_lfo1_bend_least:
	addq.w	#2,d0
	bra.b	frame_lfo1_bend_by

frame_lfo2_uneven:
	cmpi.w	#BYTE_MASK,d0
	bhi.w	frame_lfo2_synced
	swap	d0
	cmp.b	VOICE_LFO2_DELAY_COUNTER(a3),d0
	bhi.w	to_lfo2_waits
	tst.b	SOUND_LFO2_PHASE(a4)
	bne.x	frame_lfo2_uneven_coupled
	mulu.w	#SYNTH_PRNG_MULTIPLIER,d5
	addi.w	#SYNTH_PRNG_INCREMENT_LOW,d5
	muls.w	d5,d1
	add.l	FRAME_SUM_LFO2_RATE(a4),d1
	cmp.l	d6,d1
	bls.b	frame_lfo2_uneven_rate
	tst.l	d1
	spl	d1
	extb.l	d1
	and.l	d6,d1
frame_lfo2_uneven_rate:
	lsr.l	#LFO_RATE_FRACTION_SHIFT,d1
	tblu.w	(LFO_RATE_MODIFIER_TIME_CURVE).l,d1
	move.w	VOICE_LFO2_PHASE_STATE(a3),d3
	add.w	d1,d3
	move.w	d3,VOICE_LFO2_PHASE_STATE(a3)
frame_lfo2_uneven_phase:
	move.w	d3,SOUND_LFO2_PHASE_CACHE(a4)
	swap	d0
frame_lfo2_bend:
	add.w	d0,d0
	beq.b	frame_lfo2_bend_least
frame_lfo2_bend_by:
	move.w	d0,d2
	lsl.w	#8,d2
	cmp.w	d2,d3
	bcc.b	frame_lfo2_bend_above
	move.l	#SYNTH_RATIO_HALF_SCALE,d4
	divu.w	d0,d4
	mulu.w	d4,d3
	lsr.l	#8,d3
	bra.w	frame_lfo2_wave
frame_lfo2_bend_above:
	moveq	#0,d4
	move.w	d3,d4
	sub.w	d2,d4
	lsl.l	#8,d4
	neg.w	d2
	divu.w	d2,d4
	lsl.w	#7,d4
	addi.w	#SYNTH_RATIO_HALF_SCALE,d4
	move.w	d4,d3
	bra.w	frame_lfo2_wave
frame_lfo2_bend_least:
	addq.w	#2,d0
	bra.b	frame_lfo2_bend_by
	include	"features/regen/regen_fall.asm"
frame_glide:
	moveq	#0,d2
	move.b	SOUND_GLIDE_TIME(a4),d2
	move.w	(ENV_TIME_COEFFICIENT_CURVE.l,d2.w*2),d2
	move.w	VOICE_GLIDE_CURRENT(a3),d1
	move.b	SOUND_GLIDE_MODE(a4),d3
	bne.b	frame_glide_linear
	; Exponential: the Time's part of half the way.
	sub.w	d1,d0
	asr.w	#1,d0
	muls.w	d2,d0
	add.l	d0,d0
	swap	d0
	add.w	d1,d0
	bra.b	frame_glide_store
frame_glide_linear:
	lsr.w	#GLIDE_RESPONSE_SHIFT,d2
	addq.w	#GLIDE_RATE_BIAS,d2
	subq.b	#GLIDE_MODE_LINEAR,d3
	bne.b	frame_glide_past_modes
	cmp.w	d1,d0
	blt.b	frame_glide_down
	add.w	d2,d1
frame_glide_up:
	cmp.w	d0,d1
	bge.b	frame_glide_store
	move.w	d1,d0
	bra.b	frame_glide_store
frame_glide_past_modes:
	; Only a controller stores a Glide Mode past the two: v2.33 rises from that
	; number.
	moveq	#0,d1
	move.b	d3,d1
	add.w	d2,d1
	bra.b	frame_glide_up
frame_glide_down:
	sub.w	d2,d1
	cmp.w	d0,d1
	bls.b	frame_glide_store
	move.w	d1,d0
frame_glide_store:
	move.w	d0,VOICE_GLIDE_CURRENT(a3)
	btst	#GLIDE_TYPE_GLISSANDO_BIT,SOUND_GLIDE_TYPE(a4)
	beq.w	frame_pitch
	; Glissando: whole semitones, with the note's fine part.
	addi.w	#GLISSANDO_ROUNDING_BIAS,d0
	andi.w	#GLISSANDO_SEMITONE_MASK,d0
	move.w	VOICE_NOTE_PITCH_BASE(a3),d1
	andi.w	#GLISSANDO_PRESERVE_FINE_MASK,d1
	or.w	d1,d0
	bra.w	frame_pitch

frame_modifier_ramp:
	; Starts at 0 with a Source 1 above 0, then rises by the step to full scale.
	tst.w	d0
	ble.b	frame_modifier_ramp_runs
	moveq	#MODIFIER_RAMP_OPENED_BIT_MASK,d0
	and.w	MODIFIER_STATE_FROM_OUTPUT(a5),d0
	bne.b	frame_modifier_ramp_runs
	move.w	#MODIFIER_RAMP_OPEN_STATE,MODIFIER_STATE_FROM_OUTPUT(a5)
	rts
frame_modifier_ramp_runs:
	move.w	(a5),d0
	andi.w	#MODIFIER_RAMP_RUNNING_BIT_MASK,MODIFIER_STATE_FROM_OUTPUT(a5)
	beq.b	frame_modifier_ramp_done
	add.w	d3,d0
	bpl.b	frame_modifier_ramp_done
	move.w	#FRAME_SIGNED_WORD_MAX,d0
	clr.w	MODIFIER_STATE_FROM_OUTPUT(a5)
frame_modifier_ramp_done:
	rts

frame_modifier_lag:
	; One step from the last result towards Source 1, or Source 1 when the step
	; does not get past it.
	move.w	(a5),d2
	cmp.w	d2,d0
	bhi.b	frame_modifier_lag_up
	sub.w	d3,d2
	bvs.b	frame_modifier_lag_done
	cmp.w	d2,d0
	bls.b	frame_modifier_lag_done
frame_modifier_lag_step:
	move.w	d2,d0
	rts
frame_modifier_lag_up:
	add.w	d3,d2
	bvs.b	frame_modifier_lag_done
	cmp.w	d0,d2
	bls.b	frame_modifier_lag_step
frame_modifier_lag_done:
	rts
FRAME_CODE_LOW_BYTES  equ  *-FRAME_CODE_LOW
	if	*>FRAME_CODE_LOW_END
	error	"The voice frame's code overflows its low piece of RAM"
	endif
	dephase

; ---- frame_code_image ----
	org	frame_code_image
	phase	FRAME_CODE
; The four envelopes of a voice frame, after its modulation matrix: the Amp
; and the Filter envelope, then the segments of the Wave and the Free
; envelope.

frame_envelopes:
	move.l	PLAN_GENERATION(a4),d4
	move.l	FRAME_ROW_SELECTOR.w,(a6)
	cmp.l	VOICE_GENERATION(a3),d4
	bne.w	to_voice_new
frame_curves_ready:
	moveq	#FRAME_ENV_STAGE_DISPATCH_MASK,d0
	and.b	(a3),d0
	if	VOICE_AMP_ENV_STAGE<>0
	error	"frame_curves_ready reads the Amp stage at the start of the voice"
	endif
	move.w	VOICE_AMP_ENVELOPE(a3),d5
	subq.b	#ENV_STAGE_DECAY,d0
	tst.b	d4
	beq.w	to_amp_stock
	lea	FRAME_SUM_AMP_ENV_ATTACK(a4),a5
	lea	REGEN_AMP(a3),a2
	tst.b	d0
	bgt.w	to_amp_rises
	tst.w	d5
	beq.w	to_amp_silent
frame_amp_falls:
	bsr.w	regen_fall
	bmi.b	frame_amp_commit
	; The DSP's words hold while the floor, the time and the curve do
	; (regen_frame).
	cmp.b	REGEN_SENT(a2),d0
	beq.b	frame_amp_commit
	move.b	d0,REGEN_SENT(a2)
	move.b	d7,REGEN_MAKE(a2)
	moveq	#0,d1
	move.w	(REGEN_RATE_RAM.w,d0.w*2),d1
	bne.b	frame_amp_fall_rate
	move.l	#REGEN_RATE_MAX,d1
frame_amp_fall_rate:
	mulu.l	PLAN_FALL_PEAK(a4),d1
	move.l	d1,VOICE_FALL_STEEPEST(a3)
frame_amp_commit:
	; The level byte the allocator compares; bit 7 is off while the pedal holds
	; the voice.
	lsr.w	#ENV_LEVEL_WORD_SHIFT,d5
	tst.w	VOICE_SUSTAIN_STATE(a3)
	bne.b	frame_amp_level_byte
	addi.b	#AMP_LEVEL_BYTE_CENTER_NEG,d5
frame_amp_level_byte:
	move.b	d5,VOICE_AMP_LEVEL_BYTE(a3)

frame_filter_env:
	tst.b	SOUND_F1_ENV_TRIGGER(a4)
	bne.w	to_filter_env_shared
frame_filter_env_own:
	moveq	#FRAME_ENV_STAGE_DISPATCH_MASK,d0
	and.b	VOICE_FILTER_ENV_STAGE(a3),d0
	move.w	VOICE_FILTER_ENVELOPE(a3),d5
	subq.b	#ENV_STAGE_DECAY,d0
	tst.b	d4
	beq.w	to_filter_stock
	lea	FRAME_SUM_FILTER_ENV_ATTACK(a4),a5
	movea.l	a3,a2
	tst.b	d0
	bgt.w	to_filter_rises
	tst.w	d5
	bne.b	frame_filter_falls
	tst.b	d0
	bne.b	frame_filter_env_commit
frame_filter_falls:
	bsr.w	regen_fall
frame_filter_env_commit:
	move.w	d5,SOUND_SHARED_FILTER_ENV_OUTPUT(a4)

frame_wave_env:
	tst.b	SOUND_WAVE_ENV_TRIGGER(a4)
	bne.w	to_wave_env_shared
frame_wave_env_own:
	moveq	#0,d0
	move.b	VOICE_WAVE_ENV_SEGMENT(a3),d0
	lea	SOUND_WAVE_ENV_TIME1(a4,d0.w*2),a0
	move.b	(a0)+,d0
	add.w	FRAME_SUM_WAVE_ENV_TIME(a4),d0
	cmp.w	d7,d0
	bhi.w	frame_wave_env_time_clamp
frame_wave_env_time:
	move.w	(ENV_TIME_COEFFICIENT_CURVE.l,d0.w*2),d2
	add.w	VOICE_WAVE_ENV_PHASE(a3),d2
	move.w	d2,SOUND_SHARED_WAVE_ENV_PHASE(a4)
	move.w	d2,VOICE_WAVE_ENV_PHASE(a3)
	bmi.w	to_wave_env_segment_ends
	; The level where D2.w, 0..$7fff, of the segment has passed, a level byte
	; over eight more bits.
	move.w	VOICE_WAVE_ENV_START_LEVEL(a3),d1
	move.w	(a0),d0
	clr.b	d0
	sub.w	d1,d0
	beq.b	frame_wave_env_level
	lea	PLAN_SEGMENT_RISE(a4),a2
	bpl.b	frame_wave_env_record
	addq.w	#PLAN_SEGMENT_FALL-PLAN_SEGMENT_RISE,a2
frame_wave_env_record:
	move.w	(a2)+,d3
	move.l	(a2),d5
	beq.b	frame_wave_env_way
	movea.l	d5,a2
	eor.w	d3,d2
	add.w	d2,d2
	REGEN_TABLE_PLACE d2
	tblu.w	(a2),d2
	lsr.w	#1,d2
	eor.w	d3,d2
frame_wave_env_way:
	muls.w	d2,d0
	add.l	d0,d0
	swap	d0
frame_wave_env_level:
	add.w	d1,d0
	move.w	FRAME_SUM_WAVE_ENV_LEVEL(a4),d1
	beq.b	frame_wave_env_store
	; The matrix's part: times FRAME_MODULATION_GAIN_CENTER and the sum over
	; that, within a signed word.
	addi.w	#FRAME_MODULATION_GAIN_CENTER,d1
	muls.w	d1,d0
	asr.l	#ENV_CURVE_INTERP_SHIFT,d0
	move.w	d0,d1
	ext.l	d1
	cmp.l	d0,d1
	beq.b	frame_wave_env_store
	tst.l	d0
	spl	d0
	ext.w	d0
	eori.w	#FRAME_SIGNED_WORD_MIN,d0
frame_wave_env_store:
	move.w	d0,SOUND_SHARED_WAVE_ENV_OUTPUT(a4)
	move.w	d0,VOICE_WAVE_ENVELOPE(a3)

frame_free_env:
	tst.b	SOUND_FREE_ENV_TRIGGER(a4)
	bne.w	to_free_env_shared
frame_free_env_own:
	moveq	#0,d1
	move.b	VOICE_FREE_ENV_SEGMENT(a3),d1
	cmpi.b	#FREE_ENV_RELEASE_SEGMENT,d1
	blt.b	frame_free_env_rate
	cmpi.b	#ENV_STAGE_RELEASE,VOICE_FREE_ENV_STAGE(a3)
	bhi.w	frame_lfo1
frame_free_env_rate:
	lea	SOUND_FREE_ENV_TIME1(a4,d1.w*2),a0
	moveq	#0,d2
	move.b	(a0)+,d2
	add.w	FRAME_SUM_FREE_ENV_TIME(a4),d2
	cmp.w	d7,d2
	bhi.w	frame_free_env_time_clamp
frame_free_env_time:
	; The time's step is (128 - time) squared.
	sub.w	d7,d2
	subq.w	#1,d2
	muls.w	d2,d2
	add.w	VOICE_FREE_ENV_PHASE(a3),d2
	move.w	d2,VOICE_FREE_ENV_PHASE(a3)
	bmi.w	to_free_env_segment_ends
	; The level where D2.w, 0..$7fff, of the segment has passed: 512 a step of
	; its level bytes.
	moveq	#0,d1
	move.b	VOICE_FREE_ENV_START_LEVEL(a3),d1
	moveq	#0,d0
	move.b	(a0),d0
	sub.w	d1,d0
	beq.b	frame_free_env_level
	lea	PLAN_SEGMENT_RISE(a4),a2
	bpl.b	frame_free_env_record
	addq.w	#PLAN_SEGMENT_FALL-PLAN_SEGMENT_RISE,a2
frame_free_env_record:
	move.w	(a2)+,d3
	move.l	(a2),d5
	beq.b	frame_free_env_way
	movea.l	d5,a2
	eor.w	d3,d2
	add.w	d2,d2
	REGEN_TABLE_PLACE d2
	tblu.w	(a2),d2
	lsr.w	#1,d2
	eor.w	d3,d2
frame_free_env_way:
	muls.w	d2,d0
	asr.l	#ENV_CURVE_INTERP_SHIFT-1,d0
frame_free_env_level:
	lsl.w	#ENV_LEVEL_WORD_SHIFT,d1
	add.w	d1,d1
	add.w	d1,d0
	subi.w	#FRAME_SIGNED_WORD_MIN,d0
	move.w	FRAME_SUM_FREE_ENV_LEVEL(a4),d1
	beq.b	frame_free_env_store
	; The matrix's part: times FRAME_MODULATION_GAIN_CENTER and the sum over
	; that, within a signed word.
	addi.w	#FRAME_MODULATION_GAIN_CENTER,d1
	muls.w	d1,d0
	asr.l	#ENV_CURVE_INTERP_SHIFT,d0
	move.w	d0,d1
	ext.l	d1
	cmp.l	d0,d1
	beq.b	frame_free_env_store
	tst.l	d0
	spl	d0
	ext.w	d0
	eori.w	#FRAME_SIGNED_WORD_MIN,d0
frame_free_env_store:
	move.w	d0,VOICE_FREE_ENVELOPE(a3)
	move.w	d0,SOUND_SHARED_FREE_ENV_OUTPUT(a4)
; LFO1 and LFO2 of a voice frame: each moves its phase by its rate and leaves
; the wave there as a modulation source.

frame_lfo1:
	move.l	#LFO_RATE_SUM_MAX,d6
	move.w	SYNTH_RANDOM_SEED_LOW.w,d5
	move.l	SOUND_LFO1_SHAPE(a4),d0
frame_lfo1_free:
	cmpi.w	#LFO_SYMMETRY_CENTRE,d0
	bne.w	frame_lfo1_uneven
	swap	d0
	cmp.b	VOICE_LFO1_DELAY_COUNTER(a3),d0
	bhi.w	to_lfo1_waits
	; The rate is the Sound's, the matrix's and up to Humanize to either side.
	mulu.w	#SYNTH_PRNG_MULTIPLIER,d5
	addi.w	#SYNTH_PRNG_INCREMENT_LOW,d5
	moveq	#0,d4
	move.b	SOUND_LFO1_HUMANIZE(a4),d4
	muls.w	d5,d4
	add.l	FRAME_SUM_LFO1_RATE(a4),d4
	cmp.l	d6,d4
	bhi.w	frame_lfo1_rate_clamp
frame_lfo1_rate:
	lsr.l	#LFO_RATE_FRACTION_SHIFT,d4
	tblu.w	(LFO_RATE_MODIFIER_TIME_CURVE).l,d4
	move.w	VOICE_LFO1_PHASE_STATE(a3),d3
	add.w	d4,d3
	move.w	d3,VOICE_LFO1_PHASE_STATE(a3)
	move.w	d3,SOUND_LFO1_PHASE_CACHE(a4)
frame_lfo1_wave:
	lsr.w	#8,d0
	andi.w	#LFO_WAVE_OPERATOR_MASK,d0
	move.w	frame_lfo1_waves(pc,d0.w*2),d0
	jmp	frame_lfo1_waves(pc,d0.w)
frame_lfo1_waves:
	dc.w	frame_lfo1_sine-frame_lfo1_waves
	dc.w	frame_lfo1_triangle-frame_lfo1_waves
	dc.w	frame_lfo1_square-frame_lfo1_waves
	dc.w	frame_lfo1_saw-frame_lfo1_waves
	dc.w	frame_lfo1_random-frame_lfo1_waves
	dc.w	to_lfo1_sample_hold-frame_lfo1_waves
	dc.w	frame_lfo1_saw-frame_lfo1_waves
	dc.w	frame_lfo1_saw-frame_lfo1_waves

frame_lfo1_random:
	; A triangle whose phase moves by a random part of the step instead, up to
	; eight steps to either side.
	mulu.w	#SYNTH_PRNG_MULTIPLIER,d5
	addi.w	#SYNTH_PRNG_INCREMENT_LOW,d5
	move.w	d5,d2
	muls.w	d4,d2
	swap	d2
	lsl.w	#LFO_RANDOM_STEP_SHIFT,d2
	move.w	SOUND_LFO1_PHASE_CACHE(a4),d3
	sub.w	d2,d3
	move.w	d3,VOICE_LFO1_PHASE_STATE(a3)
frame_lfo1_triangle:
	addi.w	#LFO_TRIANGLE_PHASE_OFFSET,d3
	add.w	d3,d3
	subx.w	d0,d0
	eor.w	d3,d0
	eori.w	#FRAME_SIGNED_WORD_MIN,d0
	bra.b	frame_lfo1_out
frame_lfo1_square:
	add.w	d3,d3
	subx.w	d0,d0
	eori.w	#FRAME_SIGNED_WORD_MAX,d0
	bra.b	frame_lfo1_out
frame_lfo1_saw:
	move.w	d3,d0
	bra.b	frame_lfo1_out
frame_lfo1_sine:
	; 1024 points and the 64 steps between two of them.
	moveq	#0,d0
	move.b	d3,d0
	lsl.b	#LFO_SINE_FRACTION_SHIFT,d0
	lsr.w	#LFO_SINE_INDEX_SHIFT,d3
	tbls.w	(LFO_SINE_TABLE.l,d3.w*2),d0
frame_lfo1_out:
	move.w	d0,SOUND_SHARED_LFO1_OUTPUT(a4)
	move.w	d0,VOICE_LFO1_OUTPUT(a3)
	move.w	VOICE_MODWHEEL_CACHE(a3),d1
	muls.w	d0,d1
	muls.w	VOICE_AFTERTOUCH(a3),d0
	add.l	d1,d1
	add.l	d0,d0
	swap	d0
	move.w	d0,d1
	move.l	d1,VOICE_LFO1_MODWHEEL_OUTPUT(a3)

frame_lfo2:
	move.l	SOUND_LFO2_DELAY(a4),d0
	moveq	#0,d1
	move.b	d0,d1
	lsr.l	#8,d0
frame_lfo2_free:
	cmpi.w	#LFO_SYMMETRY_CENTRE,d0
	bne.w	frame_lfo2_uneven
	swap	d0
	cmp.b	VOICE_LFO2_DELAY_COUNTER(a3),d0
	bhi.w	to_lfo2_waits
	tst.b	SOUND_LFO2_PHASE(a4)
	bne.w	to_lfo2_coupled
	mulu.w	#SYNTH_PRNG_MULTIPLIER,d5
	addi.w	#SYNTH_PRNG_INCREMENT_LOW,d5
	muls.w	d5,d1
	add.l	FRAME_SUM_LFO2_RATE(a4),d1
	cmp.l	d6,d1
	bhi.w	frame_lfo2_rate_clamp
frame_lfo2_rate:
	lsr.l	#LFO_RATE_FRACTION_SHIFT,d1
	tblu.w	(LFO_RATE_MODIFIER_TIME_CURVE).l,d1
	move.w	VOICE_LFO2_PHASE_STATE(a3),d3
	add.w	d1,d3
	move.w	d3,VOICE_LFO2_PHASE_STATE(a3)
frame_lfo2_phase:
	move.w	d3,SOUND_LFO2_PHASE_CACHE(a4)
frame_lfo2_wave:
	moveq	#LFO_WAVE_OPERATOR_MASK,d0
	and.b	SOUND_LFO2_SHAPE(a4),d0
	move.w	frame_lfo2_waves(pc,d0.w*2),d0
	jmp	frame_lfo2_waves(pc,d0.w)
frame_lfo2_waves:
	dc.w	frame_lfo2_sine-frame_lfo2_waves
	dc.w	frame_lfo2_triangle-frame_lfo2_waves
	dc.w	frame_lfo2_square-frame_lfo2_waves
	dc.w	frame_lfo2_saw-frame_lfo2_waves
	dc.w	frame_lfo2_random-frame_lfo2_waves
	dc.w	to_lfo2_sample_hold-frame_lfo2_waves
	dc.w	frame_lfo2_saw-frame_lfo2_waves
	dc.w	frame_lfo2_saw-frame_lfo2_waves

	; The waves of LFO1 for LFO2.
frame_lfo2_random:
	mulu.w	#SYNTH_PRNG_MULTIPLIER,d5
	addi.w	#SYNTH_PRNG_INCREMENT_LOW,d5
	muls.w	d5,d1
	swap	d1
	lsl.w	#LFO_RANDOM_STEP_SHIFT,d1
	move.w	SOUND_LFO2_PHASE_CACHE(a4),d3
	sub.w	d1,d3
	move.w	d3,VOICE_LFO2_PHASE_STATE(a3)
frame_lfo2_triangle:
	addi.w	#LFO_TRIANGLE_PHASE_OFFSET,d3
	add.w	d3,d3
	subx.w	d0,d0
	eor.w	d3,d0
	eori.w	#FRAME_SIGNED_WORD_MIN,d0
	bra.b	frame_lfo2_out
frame_lfo2_square:
	add.w	d3,d3
	subx.w	d0,d0
	eori.w	#FRAME_SIGNED_WORD_MAX,d0
	bra.b	frame_lfo2_out
frame_lfo2_saw:
	move.w	d3,d0
	bra.b	frame_lfo2_out
frame_lfo2_sine:
	moveq	#0,d0
	move.b	d3,d0
	lsl.b	#LFO_SINE_FRACTION_SHIFT,d0
	lsr.w	#LFO_SINE_INDEX_SHIFT,d3
	tbls.w	(LFO_SINE_TABLE.l,d3.w*2),d0
frame_lfo2_out:
	move.w	d0,SOUND_SHARED_LFO2_OUTPUT(a4)
	move.w	d0,VOICE_LFO2_OUTPUT(a3)
frame_lfos_done:
	move.w	d5,SYNTH_RANDOM_SEED_LOW.w
; Glide, then the pitch of both oscillators (p1).

frame_modifiers:
	st	SOUND_SHARED_MODULATORS_UPDATED(a4)
	movea.l	PLAN_WORK(a4),a0
	jmp	WORK_MODIFIERS(a0)
frame_modifiers_done:
	move.w	VOICE_NOTE_PITCH_BASE(a3),d0
	tst.b	SOUND_GLIDE_ENABLED(a4)
	bne.w	frame_glide
frame_pitch:
	move.w	d0,VOICE_KEY_FOLLOW(a3)
	move.w	d0,d4
	movea.l	#PITCH_WORD_MAX,a2

	move.w	PLAN_OSC1_BEND(a4),d1
	bmi.w	frame_osc1_harmonic
	muls.w	VOICE_PITCH_BEND(a3),d1
frame_osc1_bent:
	move.w	PLAN_OSC1_KEYTRACK(a4),d0
	muls.w	d4,d0
	asr.l	#OSC_KEYTRACK_PRODUCT_SHIFT,d0
	add.l	d0,d1
	add.l	FRAME_SUM_OSC1_PITCH(a4),d1
	movea.l	d1,a5
	move.l	VOICE_PITCH_OFFSET(a3),d3
	move.l	PLAN_OSC1(a4),d0
	add.l	d3,d0
	lsr.l	#PLAN_OSC_SHIFT,d0
	bcs.w	frame_osc1_unmodulated
	move.l	FRAME_SUM_PITCH(a4),d5
	add.l	d5,d0
	add.l	d1,d0
frame_osc1_pitch:
	cmp.l	a2,d0
	bhi.w	frame_osc1_pitch_end
frame_osc1_pitch_word:
	lsr.l	#PITCH_FRACTION_SHIFT,d0
	move.w	d0,d6
	tblu.l	(PITCH_STEPS).l,d0
	move.l	d0,d1

	move.w	PLAN_OSC2_BEND(a4),d2
	bmi.w	frame_osc2_other
	muls.w	VOICE_PITCH_BEND(a3),d2
frame_osc2_bent:
	move.w	PLAN_OSC2_KEYTRACK(a4),d0
	muls.w	d4,d0
	asr.l	#OSC_KEYTRACK_PRODUCT_SHIFT,d0
	add.l	d0,d2
	add.l	FRAME_SUM_OSC2_PITCH(a4),d2
frame_osc2_follows:
	move.l	PLAN_OSC2(a4),d0
	add.l	d3,d0
	move.l	d1,(a6)
	lsr.l	#PLAN_OSC_SHIFT,d0
	bcs.w	frame_osc2_synced
	add.l	d5,d0
	add.l	d2,d0
	cmp.l	a2,d0
	bhi.w	frame_osc2_pitch_end
frame_osc2_pitch_word:
	lsr.l	#PITCH_FRACTION_SHIFT,d0
	movea.w	d0,a5
	tblu.l	(PITCH_STEPS).l,d0
	movea.l	d0,a2
	moveq	#OSC2_NO_SYNC_RATIO,d7
frame_osc2_ratio_done:
	moveq	#0,d3
	movea.l	d7,a0
; Wave1's read (p2-p5) and level (p6).

frame_wave1:
	movea.l	#FRAME_Q16_LEVEL_MAX,a1
	; The modulation of Startwave 1, in half waves: the Wave envelope by its
	; depth, and Keytrack.
	move.w	VOICE_WAVE1_DEPTH(a3),d1
	muls.w	VOICE_WAVE_ENVELOPE(a3),d1
	move.w	PLAN_WAVE1_KEYTRACK(a4),d0
	muls.w	d4,d0
	move.l	VOICE_WAVE1_READS(a3),d5
	add.l	d5,d5
	bcs.b	frame_wave1_blend

	; XT: a whole wave, the modulation rounded; its read follows the pitch.
	swap	d1
	swap	d0
	add.w	d1,d0
	add.w	FRAME_SUM_WAVE1_START(a4),d0
	addq.w	#WAVE1_INDEX_ROUND_BIAS,d0
	asr.w	#1,d0
	ext.l	d0
	cmpi.w	#WAVE_LIMITED_LAST,d0
	bcc.w	frame_wave1_index_end
frame_wave1_index:
	lsl.w	#WAVE_INDEX_WORD_SHIFT,d0
frame_wave1_place:
	move.l	a1,d7
	if	WAVE_EDGE_WHOLE_CYCLE<>FRAME_Q16_LEVEL_MAX
	error	"D7 needs a wave edge of its own"
	endif
	cmpi.w	#WAVE_COEFF_BASE_SWITCH_PITCH,d6
	bhi.w	frame_wave1_octaves
	cmpi.w	#WAVE_LOWEST_PITCH,d6
	bcc.b	frame_wave1_cycle
	bra.w	frame_wave1_lowest

frame_wave1_blend:
	; Tallent Edition: Interp E352 or Honda (features/morph).
	add.l	d0,d1
	add.l	FRAME_SUM_WAVE1_START(a4),d1
	asr.l	#MORPH_HALF_WAVE_SHIFT,d1
	move.l	d1,d7
	lsl.l	#MORPH_FRACTION_SHIFT,d7
	bset	#MORPH_EDGE_BIT,d7
	swap	d1
	moveq	#0,d0
	move.w	d1,d0
	cmpi.w	#WAVE_LIMITED_LAST,d0
	bcc.w	frame_wave1_blend_end
frame_wave1_blend_index:
	; MORPH_EASE when the position stands still, or did until this frame: the DSP
	; eases toward a step and follows a movement closely.
	rol.l	#8,d1
	andi.w	#MORPH_TRACE_MASK,d1
	move.w	VOICE_MORPH_STATE+MORPH_STATE_WAVE1(a3),d2
	eor.w	d1,d2
	subq.w	#MORPH_STILL+1,d2
	moveq	#0,d3
	addx.w	d3,d1
	move.w	d1,VOICE_MORPH_STATE+MORPH_STATE_WAVE1(a3)
	lsl.w	#WAVE_INDEX_WORD_SHIFT,d0
	or.w	d1,d2
	andi.w	#MORPH_EASE,d2
	or.w	d2,d7

frame_wave1_cycle:
	; The whole cycle through the linear coefficients.
	moveq	#WAVE_HALF_CYCLE,d2
	move.w	#WAVE_X_COEFF_BASE_LOWER,d3
frame_wave1_read:
	add.l	d5,d0
	bmi.w	frame_wave1_read_other
	move.l	d2,(a6)
	move.l	d0,(a6)
	moveq	#TIME_QUANT_SEED_MASK,d1
	move.l	d3,(a6)
frame_wave1_mix:
	move.l	d1,(a6)
	move.l	FRAME_SUM_MIX_WAVE1(a4),d0
	cmp.l	a1,d0
	bhi.w	frame_wave1_mix_end
frame_wave1_mix_level:
	lsr.l	#MIX_GAIN_SHIFT,d0
	move.l	d0,(a6)
; Osc2's Sync ratio, Wave1's edge, the Noise level and Osc2's step (p7-p10),
; then Wave2's read (p11-p14).

frame_osc2:
	move.l	a0,(a6)
	moveq	#0,d2
	move.w	VOICE_NOISE_LEVEL(a3),d2
	add.l	FRAME_SUM_MIX_NOISE(a4),d2
	cmp.l	a1,d2
	bhi.w	frame_noise_mix_end
frame_noise_mix_level:
	move.l	d7,(a6)
	lsr.l	#MIX_NOISE_LEVEL_SHIFT,d2
	move.w	a5,d6

	move.w	VOICE_WAVE2_DEPTH(a3),d1
	muls.w	VOICE_WAVE_ENVELOPE(a3),d1
	move.w	PLAN_WAVE2_KEYTRACK(a4),d0
	muls.w	d4,d0
	move.l	VOICE_WAVE2_READS(a3),d5
	add.l	d5,d5
	bcs.b	frame_wave2_blend

	; XT: a whole wave, the modulation truncated.
	move.l	d2,(a6)
	swap	d1
	move.l	a2,(a6)
	swap	d0
	add.w	d1,d0
	add.w	FRAME_SUM_WAVE2_START(a4),d0
	asr.w	#1,d0
	ext.l	d0
	cmpi.w	#WAVE_LIMITED_LAST,d0
	bcc.w	frame_wave2_index_end
frame_wave2_index:
	lsl.w	#WAVE_INDEX_WORD_SHIFT,d0
frame_wave2_place:
	move.l	a1,d7
	cmpi.w	#WAVE_COEFF_BASE_SWITCH_PITCH,d6
	bhi.w	frame_wave2_octaves
	cmpi.w	#WAVE_LOWEST_PITCH,d6
	bcc.b	frame_wave2_cycle
	bra.w	frame_wave2_lowest

frame_wave2_blend:
	add.l	d0,d1
	add.l	FRAME_SUM_WAVE2_START(a4),d1
	move.l	d2,(a6)
	asr.l	#MORPH_HALF_WAVE_SHIFT,d1
	move.l	d1,d7
	move.l	a2,(a6)
	lsl.l	#MORPH_FRACTION_SHIFT,d7
	bset	#MORPH_EDGE_BIT,d7
	swap	d1
	moveq	#0,d0
	move.w	d1,d0
	cmpi.w	#WAVE_LIMITED_LAST,d0
	bcc.w	frame_wave2_blend_end
frame_wave2_blend_index:
	rol.l	#8,d1
	andi.w	#MORPH_TRACE_MASK,d1
	move.w	VOICE_MORPH_STATE+MORPH_STATE_WAVE2(a3),d2
	eor.w	d1,d2
	subq.w	#MORPH_STILL+1,d2
	moveq	#0,d3
	addx.w	d3,d1
	move.w	d1,VOICE_MORPH_STATE+MORPH_STATE_WAVE2(a3)
	lsl.w	#WAVE_INDEX_WORD_SHIFT,d0
	or.w	d1,d2
	andi.w	#MORPH_EASE,d2
	or.w	d2,d7

frame_wave2_cycle:
	moveq	#WAVE_HALF_CYCLE,d2
	move.w	#WAVE_X_COEFF_BASE_LOWER,d3
frame_wave2_read:
	add.l	d5,d0
	bmi.w	frame_wave2_read_other
	move.l	d2,(a6)
	move.l	d0,(a6)
	moveq	#TIME_QUANT_SEED_MASK,d1
	move.l	d3,(a6)
; The levels of Wave2 and the Ringmod, Wave2's edge, and Filter 2 (p15-p18).

FRAME_OUTPUT_MIX:
	move.l	d1,(a6)
	move.l	FRAME_SUM_MIX_WAVE2(a4),d0
	cmp.l	a1,d0
	bhi.w	frame_wave2_mix_end
frame_wave2_mix_level:
	lsr.l	#MIX_GAIN_SHIFT,d0
	move.l	d0,(a6)
	move.l	FRAME_SUM_MIX_RINGMOD(a4),d1
	cmpi.b	#XMOD_MODE_AM,SOUND_XMOD_MODE(a4)
	beq.w	frame_ring_am
frame_ring_mix:
	cmp.l	a1,d1
	bhi.w	frame_ring_mix_end
frame_ring_mix_level:
	lsr.l	#MIX_GAIN_SHIFT,d1

	; Filter 2: Cutoff with Keytrack and the destination.
	move.l	d1,(a6)
	move.w	PLAN_F2_KEYTRACK(a4),d0
	muls.w	d4,d0
	move.l	d7,(a6)
	add.l	FRAME_SUM_F2_CUTOFF(a4),d0
	tst.b	SOUND_F2_TYPE(a4)
	bne.w	frame_filter2_high_pass
	cmp.l	a1,d0
	bhi.w	frame_filter2_end
frame_filter2_low_pass:
	lsr.l	#Q16_TO_Q8_SHIFT,d0
	mulu.w	d0,d0
	move.l	#FILTER2_LP_COEFFICIENT_BASE,d1
	sub.l	d0,d1
	lsr.l	#F2_OUTPUT_RESPONSE_SHIFT,d1
frame_filter2_word:

frame_filter1:
	; The cutoff: Cutoff with the Filter envelope by its depth, Keytrack, the
	; destination and the offset of the voice.
	move.w	VOICE_FILTER1_DEPTH(a3),d0
	muls.w	VOICE_FILTER_ENVELOPE(a3),d0
	move.l	d1,(a6)
	asr.l	#F1_ENV_PRODUCT_SHIFT,d0
	move.w	PLAN_F1_KEYTRACK(a4),d1
	muls.w	d4,d1
	add.l	d1,d0
	add.l	FRAME_SUM_F1_CUTOFF(a4),d0
	asr.l	#Q16_TO_Q8_SHIFT,d0
	movea.w	VOICE_PITCH_CORRECTION(a3),a0
	add.l	a0,d0
	cmpi.l	#F1_CUTOFF_INDEX_MAX,d0
	bhi.w	frame_filter1_cutoff_end
frame_filter1_cutoff:
	move.w	d0,d3
	tblu.l	(FILTER1_CUTOFF_COEFFICIENT_CURVE).l,d0
	moveq	#0,d1
	move.b	SOUND_F1_TYPE(a4),d1
	cmpi.w	#F1_TYPE_BAND_STOP,d1
	bhi.w	to_filter1_type_past
	lea	(filter1_types.l,d1.w*8),a0
	move.l	(a0)+,d5
	bmi.w	frame_filter1_own
frame_filter1_level:
	move.l	FRAME_SUM_F1_RESONANCE(a4),d2
	cmp.l	a1,d2
	bhi.w	frame_filter1_resonance_end
frame_filter1_resonance:
	move.l	d0,(a6)
	lsr.l	#Q16_TO_Q8_SHIFT,d2
	cmpi.w	#F1_LEVEL_CORRECTION_LOWEST,d2
	bcc.w	frame_filter1_resonance_high
frame_filter1_resonance_level:
	mulu.w	#F1_LEVEL_CORRECTION_SCALE,d2
	swap	d2
	moveq	#0,d3
	move.w	#F1_RESONANCE_NONE,d0
	sub.w	d2,d0
	bpl.b	frame_filter1_no_noise
	moveq	#CONTROL_7BIT_MAX,d3
frame_filter1_no_noise:
	move.w	d3,VOICE_NOISE_LEVEL(a3)
	lsl.l	#8,d0
frame_filter1_words:

	; The level: Volume with Keytrack and the destination, by the velocity, the
	; envelope, and the volumes of the Sound and the channel.
	move.l	d0,(a6)
	move.w	PLAN_AMP_KEYTRACK(a4),d0
	muls.w	d4,d0
	add.l	FRAME_SUM_VOLUME(a4),d0
	cmp.l	a1,d0
	bhi.w	frame_amp_volume_end
frame_amp_volume:
	move.l	d5,(a6)
	lsr.l	#Q16_TO_Q8_SHIFT,d0
	move.l	VOICE_AMP_VELOCITY(a3),d1
	beq.b	frame_amp_level
	bmi.w	frame_amp_velocity_less
	mulu.w	d1,d0
	swap	d0
frame_amp_level:
	; Tallent Edition: while the DSP runs the Amp envelope's falls, a gain stands
	; for the envelope (features/regen).
	move.w	VOICE_REGEN_GAIN(a3),d1
	bne.b	frame_amp_gain
	move.w	VOICE_AMP_ENVELOPE(a3),d1
frame_amp_gain:
	mulu.w	d1,d0
	add.l	d0,d0
	swap	d0
	mulu.w	SOUND_VOLUME_WORD_OFFSET(a4),d0
	add.l	d0,d0
	swap	d0
	mulu.w	VOICE_CHANNEL_VOLUME_GAIN(a3),d0
	add.l	d0,d0
	swap	d0

	; Pan: its destination, with that of the Multi, the offset of the voice and
	; Keytrack.
	move.l	VOICE_CROSSFADE_OFFSET(a3),d1
	clr.w	d1
	move.w	PLAN_PAN_KEYTRACK(a4),d2
	muls.w	d4,d2
	add.l	d2,d1
	add.l	FRAME_SUM_PAN(a4),d1
	move.l	PLAN_BUS(a4),d6
	bmi.w	frame_pan_mode
frame_pan_modulated:
	cmp.l	a1,d1
	bhi.w	frame_pan_end
frame_pan_place:
	lsr.l	#Q16_TO_Q8_SHIFT,d1
	move.w	d1,d2
	eori.w	#PAN_COMPLEMENT_MASK,d2
	move.w	d1,d3
	cmp.w	d2,d1
	bls.b	frame_pan_shorter
	move.w	d2,d3
frame_pan_shorter:
	lsr.w	#1,d3
	add.w	d3,d1
	add.w	d3,d2
	mulu.w	d0,d1
	mulu.w	d2,d0
	move.l	(a0),(a6)
	lsr.l	#AMP_GAIN_PRODUCT_SHIFT,d0
	move.l	VOICE_AMP_GAIN_ORIGIN(a3),d3
	clr.b	d0
	or.l	d3,d0
	move.l	d0,(a6)
	lsr.l	#AMP_GAIN_PRODUCT_SHIFT,d1
	clr.b	d1
	or.l	d3,d1
	move.l	d6,(a6)
	move.l	VOICE_MIXER_ADD(a3),d0
	move.l	d1,(a6)
	include	"features/xmod/xmod_frame.asm"
	include	"features/regen/regen_frame.asm"
	include	"features/warp/warp_frame.asm"
	include	"features/voices/voice_frame_end.asm"
; LFO1 of a voice frame with Sync Clock: its phase is the count of the MIDI
; clock's ticks times what its Rate asks for, and an offset for its wave.

frame_lfo1_synced:
	move.w	d0,d2
	lsr.w	#8,d2
	subq.w	#LFO_SYNC_CLOCK,d2
	bne.x	frame_lfo1_follows
	swap	d0
	cmp.b	VOICE_LFO1_DELAY_COUNTER(a3),d0
	bhi.w	to_lfo1_waits
	move.w	FRAME_SUM_LFO1_RATE(a4),d1
	cmp.w	d7,d1
	bhi.b	frame_lfo1_clock_clamp
frame_lfo1_clock_rate:
	andi.w	#LFO_RATE_INDEX_MASK,d1
	move.l	(LFO_CLOCK_RATE_PAIRS.l,d1.w),d1
	movea.l	LFO_CLOCK_TICKS_POINTER.w,a0
	move.w	(a0),d3
	move.w	d1,d2
	swap	d1
	mulu.w	d1,d3
	lsr.l	d2,d3
	moveq	#LFO_WAVE_OPERATOR_MASK,d1
	and.b	SOUND_LFO1_SHAPE(a4),d1
	add.w	(lfo1_clock_offsets.l,d1.w*2),d3
	move.w	d3,d4
	sub.w	VOICE_LFO1_PHASE_STATE(a3),d4
	move.w	d3,VOICE_LFO1_PHASE_STATE(a3)
	move.w	d3,SOUND_LFO1_PHASE_CACHE(a4)
	swap	d0
	andi.w	#BYTE_MASK,d0
	cmpi.w	#LFO_SYMMETRY_CENTRE,d0
	bne.w	frame_lfo1_bend
	swap	d0
	bra.w	frame_lfo1_wave
frame_lfo1_clock_clamp:
	tst.w	d1
	spl	d1
	and.w	d7,d1
	bra.b	frame_lfo1_clock_rate

; ---- Envelope Times and LFO Rates past their ends with their modulation, to that end ----
frame_wave_env_time_clamp:
	tst.w	d0
	spl	d0
	and.w	d7,d0
	bra.w	frame_wave_env_time
frame_free_env_time_clamp:
	tst.w	d2
	spl	d2
	and.w	d7,d2
	bra.w	frame_free_env_time
frame_lfo1_rate_clamp:
	tst.l	d4
	spl	d4
	extb.l	d4
	and.l	d6,d4
	bra.w	frame_lfo1_rate
frame_lfo2_rate_clamp:
	tst.l	d1
	spl	d1
	extb.l	d1
	and.l	d6,d1
	bra.w	frame_lfo2_rate

; ---- Harmonic Pitch Bend: along the harmonic series ----
frame_osc1_harmonic:
	moveq	#0,d1
	move.b	VOICE_PITCH_BEND(a3),d1
	asr.b	#BEND_CACHE_INDEX_SHIFT,d1
	addi.b	#BEND_CACHE_CENTER_INDEX,d1
	move.w	(FRAME_HARMONIC_BEND_OFFSET_TABLE.l,d1.w*2),d1
	ext.l	d1
	lsl.l	#PITCH_FRACTION_SHIFT,d1
	bra.w	frame_osc1_bent
frame_osc2_other:
	addq.w	#-PLAN_BEND_LINKED,d2
	beq.b	frame_osc2_linked
	moveq	#0,d2
	move.b	VOICE_PITCH_BEND(a3),d2
	asr.b	#BEND_CACHE_INDEX_SHIFT,d2
	addi.b	#BEND_CACHE_CENTER_INDEX,d2
	move.w	(FRAME_HARMONIC_BEND_OFFSET_TABLE.l,d2.w*2),d2
	ext.l	d2
	lsl.l	#PITCH_FRACTION_SHIFT,d2
	bra.w	frame_osc2_bent
frame_osc2_linked:
	move.l	a5,d2
	bra.w	frame_osc2_follows

; ---- Ends of the pitch ----
frame_osc1_unmodulated:
	; This Osc1 Mode leaves the Pitch destination out.
	move.l	FRAME_SUM_PITCH(a4),d5
	add.l	d1,d0
	addi.l	#PITCH_ORIGIN,d0
	add.l	GLOBAL_TUNING_PITCH_DELTA.w,d0
	bra.w	frame_osc1_pitch
; Past 0..PITCH_WORD_MAX (A2) -> that end.
frame_osc1_pitch_end:
	tst.l	d0
	bmi.b	frame_osc1_pitch_lowest
	move.l	a2,d0
	bra.w	frame_osc1_pitch_word
frame_osc1_pitch_lowest:
	moveq	#0,d0
	bra.w	frame_osc1_pitch_word
frame_osc2_pitch_end:
	tst.l	d0
	bmi.b	frame_osc2_pitch_lowest
	move.l	a2,d0
	bra.w	frame_osc2_pitch_word
frame_osc2_pitch_lowest:
	moveq	#0,d0
	bra.w	frame_osc2_pitch_word
frame_osc2_synced:
	; Osc2 Sync: its pitch as without, then the ratio of its step, D0, and that
	; of Osc1, D1, halved together as often as the divisor needs to fit a word.
	add.l	d5,d0
	add.l	d2,d0
	cmp.l	a2,d0
	bhi.b	frame_osc2_synced_end
frame_osc2_synced_word:
	lsr.l	#PITCH_FRACTION_SHIFT,d0
	movea.w	d0,a5
	tblu.l	(PITCH_STEPS).l,d0
	movea.l	d0,a2
	move.l	d0,d7
	lsl.l	#PITCH_FRACTION_SHIFT,d7
	move.l	#OSC2_RATIO_WORD_MASK,d5
	cmp.l	d5,d1
	bls.b	frame_osc2_ratio_divide
	move.l	d1,d0
	swap	d0
	move.b	(osc2_ratio_halvings.l,d0.w),d0
	lsr.l	d0,d1
	lsr.l	d0,d7
frame_osc2_ratio_divide:
	divu.w	d1,d7
	and.l	d5,d7
	bra.w	frame_osc2_ratio_done
frame_osc2_synced_end:
	tst.l	d0
	bmi.b	frame_osc2_synced_lowest
	move.l	a2,d0
	bra.b	frame_osc2_synced_word
frame_osc2_synced_lowest:
	moveq	#0,d0
	bra.b	frame_osc2_synced_word

; ---- Waves past either end of the table, or in its last three ----
frame_wave1_index_end:
	tst.w	d0
	bmi.b	frame_wave1_index_first
	tst.b	SOUND_WAVE1_LIMIT(a4)
	bne.b	frame_wave1_index_limited
	cmpi.w	#WAVE_LAST,d0
	bls.w	frame_wave1_index
	moveq	#WAVE_LAST,d0
	bra.w	frame_wave1_index
frame_wave1_index_limited:
	moveq	#WAVE_LIMITED_LAST,d0
	bra.w	frame_wave1_index
frame_wave1_index_first:
	moveq	#0,d0
	bra.w	frame_wave1_index
frame_wave2_index_end:
	tst.w	d0
	bmi.b	frame_wave2_index_first
	tst.b	SOUND_WAVE2_LIMIT(a4)
	bne.b	frame_wave2_index_limited
	cmpi.w	#WAVE_LAST,d0
	bls.w	frame_wave2_index
	moveq	#WAVE_LAST,d0
	bra.w	frame_wave2_index
frame_wave2_index_limited:
	moveq	#WAVE_LIMITED_LAST,d0
	bra.w	frame_wave2_index
frame_wave2_index_first:
	moveq	#0,d0
	bra.w	frame_wave2_index
	; The same, and no blend from the last wave or below the first.
frame_wave1_blend_end:
	tst.w	d0
	bmi.b	frame_wave1_blend_first
	tst.b	SOUND_WAVE1_LIMIT(a4)
	bne.b	frame_wave1_blend_limited
	cmpi.w	#WAVE_LAST,d0
	blt.w	frame_wave1_blend_index
	moveq	#WAVE_LAST,d0
frame_wave1_blend_none:
	move.l	#MORPH_EDGE_BIAS,d7
	bra.w	frame_wave1_blend_index
frame_wave1_blend_limited:
	moveq	#WAVE_LIMITED_LAST,d0
	bra.b	frame_wave1_blend_none
frame_wave1_blend_first:
	moveq	#0,d0
	bra.b	frame_wave1_blend_none
frame_wave2_blend_end:
	tst.w	d0
	bmi.b	frame_wave2_blend_first
	tst.b	SOUND_WAVE2_LIMIT(a4)
	bne.b	frame_wave2_blend_limited
	cmpi.w	#WAVE_LAST,d0
	blt.w	frame_wave2_blend_index
	moveq	#WAVE_LAST,d0
frame_wave2_blend_none:
	move.l	#MORPH_EDGE_BIAS,d7
	bra.w	frame_wave2_blend_index
frame_wave2_blend_limited:
	moveq	#WAVE_LIMITED_LAST,d0
	bra.b	frame_wave2_blend_none
frame_wave2_blend_first:
	moveq	#0,d0
	bra.b	frame_wave2_blend_none

; ---- The read of a whole wave above WAVE_COEFF_BASE_SWITCH_PITCH, or at the lowest pitches ----
; Each octave takes a wave copy of half the length, as many as Aliasing
; allows, and the rest of the pitch chooses the lowpass coefficients.
frame_wave1_octaves:
	move.w	d6,d3
	lsr.w	#8,d3
	move.w	(wave_octaves_base.l,d3.w*2),d3
	bmi.b	frame_wave1_octave_starts
frame_wave1_octave:
	moveq	#0,d1
	move.b	d3,d1
	move.b	SOUND_ALIASING(a4),d2
	add.b	d1,d2
	cmpi.b	#WAVE_MAX_OCTAVE_REDUCTIONS,d2
	bhi.b	frame_wave1_octaves_fewer
frame_wave1_octaves_words:
	move.b	#WAVE_X_COEFF_BASE_UPPER&BYTE_MASK,d3
	move.l	(wave_octave_words.l,d1.w*4),d7
	moveq	#0,d2
	move.b	d7,d2
	lsr.w	#8,d7
	move.b	d7,d0
	clr.w	d7
	bra.w	frame_wave1_read
frame_wave1_octave_starts:
	; The very start of an octave is still the end of the one before.
	andi.w	#WORD_MASK-WAVE_OCTAVE_STARTS,d3
	tst.b	d6
	bne.b	frame_wave1_octave
	addi.w	#WAVE_OCTAVE_LAST_BANK-1,d3
	bra.b	frame_wave1_octave
frame_wave1_octaves_fewer:
	move.w	#WAVE_X_COEFF_BASE_UPPER+WAVE_OCTAVE_LAST_BANK,d3
	addq.b	#WAVE_MAX_OCTAVE_REDUCTIONS,d1
	sub.b	d2,d1
	bcc.b	frame_wave1_octaves_words
	bra.w	frame_wave1_cycle
frame_wave2_octaves:
	move.w	d6,d3
	lsr.w	#8,d3
	move.w	(wave_octaves_base.l,d3.w*2),d3
	bmi.b	frame_wave2_octave_starts
frame_wave2_octave:
	moveq	#0,d1
	move.b	d3,d1
	move.b	SOUND_ALIASING(a4),d2
	add.b	d1,d2
	cmpi.b	#WAVE_MAX_OCTAVE_REDUCTIONS,d2
	bhi.b	frame_wave2_octaves_fewer
frame_wave2_octaves_words:
	move.b	#WAVE_X_COEFF_BASE_UPPER&BYTE_MASK,d3
	move.l	(wave_octave_words.l,d1.w*4),d7
	moveq	#0,d2
	move.b	d7,d2
	lsr.w	#8,d7
	move.b	d7,d0
	clr.w	d7
	bra.w	frame_wave2_read
frame_wave2_octave_starts:
	; The very start of an octave is still the end of the one before.
	andi.w	#WORD_MASK-WAVE_OCTAVE_STARTS,d3
	tst.b	d6
	bne.b	frame_wave2_octave
	addi.w	#WAVE_OCTAVE_LAST_BANK-1,d3
	bra.b	frame_wave2_octave
frame_wave2_octaves_fewer:
	move.w	#WAVE_X_COEFF_BASE_UPPER+WAVE_OCTAVE_LAST_BANK,d3
	addq.b	#WAVE_MAX_OCTAVE_REDUCTIONS,d1
	sub.b	d2,d1
	bcc.b	frame_wave2_octaves_words
	bra.w	frame_wave2_cycle
frame_wave1_lowest:
	; v2.33 reads the lowest pitches through the third lowpass bank.
	cmpi.b	#ALIASING_STOCK_LAST,SOUND_ALIASING(a4)
	bhi.w	frame_wave1_cycle
	move.w	#WAVE_X_COEFF_BASE_LOWEST,d3
	moveq	#WAVE_HALF_CYCLE,d2
	bra.w	frame_wave1_read
frame_wave2_lowest:
	; v2.33 reads the lowest pitches through the third lowpass bank.
	cmpi.b	#ALIASING_STOCK_LAST,SOUND_ALIASING(a4)
	bhi.w	frame_wave2_cycle
	move.w	#WAVE_X_COEFF_BASE_LOWEST,d3
	moveq	#WAVE_HALF_CYCLE,d2
	bra.w	frame_wave2_read

; ---- A read with the warp Sync, Time Quant or a fixed coefficient row, or while a wavetable is on its way ----
; Sync runs through the wave faster than the pitch says: the read is chosen
; again, for the pitch of these runs.
frame_wave1_read_other:
	tst.b	WAVES_PENDING.w
	beq.b	frame_wave1_waves_there
	jsr	waves_need.l
frame_wave1_waves_there:
	bclr	#FRAME_WAVES_SYNC_BIT,d5
	beq.b	frame_wave1_read_known
	move.l	FRAME_SUM_W1_WARP(a4),d1
	jsr	frame_wave_sync.l
	bra.w	frame_wave1_place
frame_wave1_read_known:
	move.l	d2,(a6)
	moveq	#TIME_QUANT_SEED_MASK,d1
	move.b	SOUND_TIME_QUANT(a4),d2
	beq.b	frame_wave1_read_row
	cmpi.w	#TIME_QUANT_PITCH_LIMIT,d6
	bhi.b	frame_wave1_read_row
	bset	#PHASE_WRAP_RESET_BIT_INDEX,d0
	lsl.b	d2,d1
	extb.l	d1
frame_wave1_read_row:
	btst	#FRAME_WAVES_ROW_BIT,d0
	beq.b	frame_wave1_read_send
	move.l	#HONDA_RAW_MASK,d1
frame_wave1_read_send:
	move.l	d0,(a6)
	move.l	d3,(a6)
	bra.w	frame_wave1_mix
frame_wave2_read_other:
	bclr	#FRAME_WAVES_SYNC_BIT,d5
	beq.b	frame_wave2_read_known
	move.l	FRAME_SUM_W2_WARP(a4),d1
	jsr	frame_wave_sync.l
	bra.w	frame_wave2_place
frame_wave2_read_known:
	move.l	d2,(a6)
	moveq	#TIME_QUANT_SEED_MASK,d1
	move.b	SOUND_TIME_QUANT(a4),d2
	beq.b	frame_wave2_read_row
	cmpi.w	#TIME_QUANT_PITCH_LIMIT,d6
	bhi.b	frame_wave2_read_row
	bset	#PHASE_WRAP_RESET_BIT_INDEX,d0
	lsl.b	d2,d1
	extb.l	d1
frame_wave2_read_row:
	btst	#FRAME_WAVES_ROW_BIT,d0
	beq.b	frame_wave2_read_send
	move.l	#HONDA_RAW_MASK,d1
frame_wave2_read_send:
	move.l	d0,(a6)
	move.l	d3,(a6)
	bra.w	FRAME_OUTPUT_MIX

; ---- Levels past 0..FRAME_Q16_LEVEL_MAX (A1) -> that end ----
frame_wave1_mix_end:
	tst.l	d0
	bmi.b	frame_wave1_mix_none
	move.l	a1,d0
	bra.w	frame_wave1_mix_level
frame_wave1_mix_none:
	moveq	#0,d0
	bra.w	frame_wave1_mix_level
frame_noise_mix_end:
	tst.l	d2
	bmi.b	frame_noise_mix_none
	move.l	a1,d2
	bra.w	frame_noise_mix_level
frame_noise_mix_none:
	moveq	#0,d2
	bra.w	frame_noise_mix_level

; ---- Wave2 and the Ringmod: past 0..FRAME_Q16_LEVEL_MAX (A1) -> that end ----
frame_wave2_mix_end:
	tst.l	d0
	bmi.b	frame_wave2_mix_none
	move.l	a1,d0
	bra.w	frame_wave2_mix_level
frame_wave2_mix_none:
	moveq	#0,d0
	bra.w	frame_wave2_mix_level
frame_ring_mix_end:
	tst.l	d1
	bmi.b	frame_ring_mix_none
	move.l	a1,d1
	bra.w	frame_ring_mix_level
frame_ring_mix_none:
	moveq	#0,d1
	bra.w	frame_ring_mix_level

; ---- Filter 2 ----
frame_filter2_end:
	tst.l	d0
	bmi.b	frame_filter2_lowest
	move.l	a1,d0
	bra.w	frame_filter2_low_pass
frame_filter2_lowest:
	move.l	#F2_RESPONSE_NEGATIVE_LIMIT,d1
	bra.w	frame_filter2_word
frame_filter2_high_pass:
	; The whole part of the cutoff.
	swap	d0
	tst.w	d0
	bpl.b	frame_filter2_high_pass_above
	moveq	#0,d0
frame_filter2_high_pass_above:
	cmpi.b	#CONTROL_7BIT_MAX,d0
	bls.b	frame_filter2_high_pass_slope
	moveq	#CONTROL_7BIT_MAX,d0
frame_filter2_high_pass_slope:
	move.b	d0,d1
	ext.w	d1
	add.w	d1,d1
	muls.w	#FRAME_F2_LINEAR_RESPONSE_SLOPE,d1
	bra.w	frame_filter2_word

; ---- Filter 1 ----
frame_filter1_cutoff_end:
	tst.l	d0
	bmi.b	frame_filter1_cutoff_lowest
	move.l	#F1_CUTOFF_INDEX_MAX,d0
	bra.w	frame_filter1_cutoff
frame_filter1_cutoff_lowest:
	moveq	#0,d0
	bra.w	frame_filter1_cutoff
frame_filter1_resonance_end:
	tst.l	d2
	bmi.b	frame_filter1_resonance_none
	move.l	a1,d2
	bra.w	frame_filter1_resonance
frame_filter1_resonance_none:
	moveq	#0,d2
	bra.w	frame_filter1_resonance
frame_filter1_resonance_high:
	; From F1_LEVEL_CORRECTION_LOWEST on, less as the cutoff (D3) opens, but not
	; below that.
	subi.w	#F1_LEVEL_CORRECTION_CUTOFF,d3
	bls.w	frame_filter1_resonance_level
	move.w	d2,d0
	subi.w	#F1_LEVEL_CORRECTION_LOWEST,d0
	mulu.w	d0,d3
	lsr.l	#8,d3
	lsr.l	#F1_LEVEL_CORRECTION_SHIFT-8,d3
	sub.w	d3,d2
	cmpi.w	#F1_LEVEL_CORRECTION_LOWEST,d2
	bcc.w	frame_filter1_resonance_level
	move.w	#F1_LEVEL_CORRECTION_LOWEST,d2
	bra.w	frame_filter1_resonance_level
frame_filter1_own:
	cmpi.w	#F1_TYPE_WAVESHAPER,d1
	beq.x	frame_filter1_waveshaper
	move.l	#FRAME_OUTPUT_23BIT_MAX,d6
	cmp.l	d6,d0
	bls.b	frame_filter1_own_cutoff
	move.l	d6,d0
frame_filter1_own_cutoff:
	move.l	d0,(a6)
	move.l	FRAME_SUM_F1_RESONANCE(a4),d0
	cmp.l	a1,d0
	bhi.b	frame_filter1_own_resonance_end
frame_filter1_own_resonance:
	lsr.l	#Q16_TO_Q8_SHIFT,d0
	mulu.w	#F1_RESONANCE_LEVEL_SCALE,d0
	moveq	#0,d1
	move.l	d6,d2
	sub.l	d0,d2
	bpl.b	frame_filter1_own_no_noise
	moveq	#CONTROL_7BIT_MAX,d1
frame_filter1_own_no_noise:
	move.w	d1,VOICE_NOISE_LEVEL(a3)
	move.l	FRAME_SUM_F1_EXTRA(a4),d0
	jmp	frame_filter1_own(pc,d5.w)
frame_filter1_own_resonance_end:
	; Up to 23 bits for the FM-Filter and S&H, up to FRAME_Q16_LEVEL_MAX for the
	; others.
	subq.w	#F1_TYPE_FM_FILTER,d1
	cmpi.w	#F1_TYPE_SAMPLE_HOLD_L12-F1_TYPE_FM_FILTER,d1
	bhi.b	frame_filter1_own_resonance_level
	cmp.l	d6,d0
	bls.b	frame_filter1_own_resonance
	bsr.w	frame_filter1_extra_end
	bra.b	frame_filter1_own_resonance
frame_filter1_own_resonance_level:
	tst.l	d0
	bmi.b	frame_filter1_own_resonance_none
	move.l	a1,d0
	bra.b	frame_filter1_own_resonance
frame_filter1_own_resonance_none:
	moveq	#0,d0
	bra.b	frame_filter1_own_resonance
frame_filter1_own_words:
	move.l	d0,d5
	move.l	d2,d0
	bra.w	frame_filter1_words
frame_filter1_sample_hold:
	cmp.l	a1,d0
	bls.b	frame_filter1_sample_hold_extra
	tst.l	d0
	spl	d0
	extb.l	d0
	and.l	#FRAME_Q16_LEVEL_MAX,d0
frame_filter1_sample_hold_extra:
	lea	filter1_sample_hold_code(pc),a0
	lsr.l	#Q16_TO_Q8_SHIFT,d0
	tblu.l	(FILTER1_SAMPLE_HOLD_CURVE).l,d0
	bra.b	frame_filter1_own_words
frame_filter1_band_stop:
	; Extra goes up to what the cutoff leaves.
	eori.w	#CUTOFF_INDEX_COMPLEMENT_BASE,d3
	lsl.l	#8,d3
	move.l	d3,d6
	cmp.l	d6,d0
	bls.b	frame_filter1_band_stop_extra
	bsr.b	frame_filter1_extra_end
frame_filter1_band_stop_extra:
	lsr.l	#Q16_TO_Q8_SHIFT,d0
	tblu.l	(filter1_curve_table_band_stop_base).l,d0
	bra.b	frame_filter1_own_words
frame_filter1_extra_end:
	; D0.l past 0..D6 -> that end.
	tst.l	d0
	bmi.b	frame_filter1_extra_none
	move.l	d6,d0
	rts
frame_filter1_extra_none:
	moveq	#0,d0
	rts
filter1_sample_hold_code:
	dc.l	F1_FRAME_TAG_SAMPLE_HOLD

; ---- The Amp ----
frame_amp_volume_end:
	tst.l	d0
	bmi.b	frame_amp_volume_none
	move.l	a1,d0
	bra.w	frame_amp_volume
frame_amp_volume_none:
	moveq	#0,d0
	bra.w	frame_amp_volume
frame_amp_velocity_less:
	add.w	d1,d0
	bpl.w	frame_amp_level
	moveq	#0,d0
	bra.w	frame_amp_level
frame_pan_mode:
	; A Pan Mod of its own: 1 is Off, which leaves Keytrack and the matrix out,
	; the others turn them round.
	moveq	#0,d2
	move.b	SOUND_PAN(a4),d2
	add.w	SOUND_PAN_BIAS_OFFSET(a4),d2
	add.w	VOICE_CROSSFADE_OFFSET(a3),d2
	swap	d2
	cmpi.w	#1,SOUND_PAN_MOD_MODE_WORD_OFFSET(a4)
	beq.b	frame_pan_mode_off
	add.l	d2,d2
	sub.l	d1,d2
frame_pan_mode_off:
	move.l	d2,d1
	bra.w	frame_pan_modulated
frame_pan_end:
	; D1 below 0, or above FRAME_Q16_LEVEL_MAX, where it goes on to 23 bits.
	tst.l	d1
	bmi.b	frame_pan_lowest
	cmpi.l	#FRAME_OUTPUT_23BIT_MAX,d1
	bls.w	frame_pan_place
	move.l	#FRAME_OUTPUT_23BIT_MAX,d1
	bra.w	frame_pan_place
frame_pan_lowest:
	moveq	#0,d1
	bra.w	frame_pan_place
	include	"features/xmod/xmod_frame_parts.asm"

to_voice_new:
	jmp	frame_voice_new.l
to_amp_stock:
	jmp	frame_amp_stock.l
to_amp_rises:
	jmp	frame_amp_rises.l
to_amp_silent:
	jmp	frame_amp_silent.l
to_filter_env_shared:
	jmp	frame_filter_env_shared.l
to_filter_stock:
	jmp	frame_filter_stock.l
to_filter_rises:
	jmp	frame_filter_rises.l
to_wave_env_shared:
	jmp	frame_wave_env_shared.l
to_wave_env_segment_ends:
	jmp	frame_wave_env_segment_ends.l
to_free_env_shared:
	jmp	frame_free_env_shared.l
to_free_env_segment_ends:
	jmp	frame_free_env_segment_ends.l
to_lfo1_waits:
	jmp	frame_lfo1_waits.l
to_lfo1_sample_hold:
	jmp	frame_lfo1_sample_hold.l
to_lfo2_waits:
	jmp	frame_lfo2_waits.l
to_lfo2_coupled:
	jmp	frame_lfo2_coupled.l
to_lfo2_sample_hold:
	jmp	frame_lfo2_sample_hold.l
to_filter1_type_past:
	jmp	frame_filter1_type_past.l
to_filter1_dual:
	jmp	frame_filter1_dual.l
to_filter1_fm:
	jmp	frame_filter1_fm.l
to_xmod_board1:
	jmp	xmod_frame_board1.l
to_regen_frame_starts:
	jmp	regen_frame_starts.l
to_warp_mirror:
	jmp	warp_osc_mirror.l
to_warp_quantize:
	jmp	warp_osc_quantize.l
to_warp_more:
	jmp	warp_osc_more.l
to_frame_more:
	jmp	voice_frame_more.l
FRAME_CODE_BYTES  equ  *-FRAME_CODE
	if	*>FRAME_CODE_END
	error	"The voice frame's code overflows its RAM"
	endif
	dephase

; ---- frame_code_clock_image ----
	org	frame_code_clock_image
	phase	FRAME_CODE_CLOCK

frame_lfo2_synced:
	move.w	d0,d2
	lsr.w	#8,d2
	subq.w	#LFO_SYNC_CLOCK,d2
	bne.x	frame_lfo2_follows
	swap	d0
	cmp.b	VOICE_LFO2_DELAY_COUNTER(a3),d0
	bhi.x	frame_lfo2_clock_waits
	move.w	FRAME_SUM_LFO2_RATE(a4),d1
	cmp.w	d7,d1
	bhi.b	frame_lfo2_clock_clamp
frame_lfo2_clock_rate:
	andi.w	#LFO_RATE_INDEX_MASK,d1
	move.l	(LFO_CLOCK_RATE_PAIRS.l,d1.w),d1
	movea.l	LFO_CLOCK_TICKS_POINTER.w,a0
	move.w	(a0),d3
	move.w	d1,d2
	swap	d1
	mulu.w	d1,d3
	lsr.l	d2,d3
	moveq	#LFO_WAVE_OPERATOR_MASK,d1
	and.b	SOUND_LFO1_SHAPE(a4),d1
	add.w	(lfo2_clock_offsets.l,d1.w*2),d3
	move.w	d3,d1
	sub.w	VOICE_LFO2_PHASE_STATE(a3),d1
	move.w	d3,VOICE_LFO2_PHASE_STATE(a3)
	move.w	d3,SOUND_LFO2_PHASE_CACHE(a4)
	swap	d0
	andi.w	#BYTE_MASK,d0
	cmpi.w	#LFO_SYMMETRY_CENTRE,d0
	bne.w	frame_lfo2_bend
	jmp	frame_lfo2_wave.l
frame_lfo2_clock_clamp:
	tst.w	d1
	spl	d1
	and.w	d7,d1
	bra.b	frame_lfo2_clock_rate
FRAME_CODE_CLOCK_BYTES  equ  *-FRAME_CODE_CLOCK
	if	*>FRAME_CODE_CLOCK_END
	error	"The voice frame's LFO2 clock overflow their RAM"
	endif
	dephase

; ---- frame_voice_new ----
	org	frame_voice_new
	cmp.b	VOICE_CURVES+1(a3),d4
	beq.b	frame_voice_curves
	; Another Decay Curve has the DSP's words for the Amp made again; with none
	; its envelope goes on in the CPU's frames.
	move.b	#REGEN_SENT_NONE,REGEN_SENT+REGEN_AMP(a3)
	tst.b	d4
	bne.b	frame_voice_curves
	clr.w	VOICE_REGEN_GAIN(a3)

; ---- frame_voice_curves ----
	org	frame_voice_curves
	move.l	d4,VOICE_GENERATION(a3)

	; The depths of the Wave envelope for both waves; a linked Wave2 moves as
	; Wave1.
	move.w	SOUND_WAVE1_ENV_AMOUNT(a4),d1
	bsr.w	frame_voice_wave_depth
	move.w	d1,VOICE_WAVE1_DEPTH(a3)
	tst.b	SOUND_WAVE2_LINK(a4)
	bne.b	frame_voice_wave2_depth
	move.w	SOUND_WAVE2_ENV_AMOUNT(a4),d1
	bsr.w	frame_voice_wave_depth

; ---- frame_voice_wave2_depth ----
	org	frame_voice_wave2_depth
	move.w	d1,VOICE_WAVE2_DEPTH(a3)

	; That of the Filter envelope: 256 (Env Amount - 64) + 2 (Env Vel Amount -
	; 64) velocity.
	move.w	SOUND_F1_ENV_AMOUNT(a4),d0
	moveq	#BIPOLAR_CONTROL_CENTER_NEG,d2
	add.b	d0,d2
	ext.w	d2
	muls.w	VOICE_NOTE_ON_VELOCITY_Q8(a3),d2
	add.l	d2,d2
	asr.l	#Q16_TO_Q8_SHIFT,d2
	clr.b	d0
	addi.w	#BIPOLAR_CONTROL_CENTER_NEG<<8,d0
	add.w	d2,d0
	move.w	d0,VOICE_FILTER1_DEPTH(a3)

	; What the velocity makes of the level.
	moveq	#BIPOLAR_CONTROL_CENTER_NEG,d2
	add.b	SOUND_AMP_VELOCITY(a4),d2
	ext.w	d2
	moveq	#0,d1
	move.b	VOICE_NOTE_ON_VELOCITY_Q8(a3),d1
	tst.w	d2
	bmi.b	frame_voice_velocity_below
	subi.w	#AMP_VELOCITY_RESPONSE_ORIGIN,d1
	muls.w	d2,d1
	lsl.w	#3,d1
	andi.l	#WORD_MASK,d1
	bra.b	frame_voice_velocity

; ---- frame_voice_velocity_below ----
	org	frame_voice_velocity_below
	muls.w	d2,d1
	lsl.l	#2,d1

; ---- frame_voice_velocity ----
	org	frame_voice_velocity
	move.l	d1,VOICE_AMP_VELOCITY(a3)

	; The offset of its pitch.
	move.w	VOICE_PITCH_CORRECTION(a3),d0
	tst.b	SOUND_ACCURACY(a4)
	bne.b	frame_voice_accurate
	add.w	VOICE_DRIFT(a3),d0

; ---- frame_voice_accurate ----
	org	frame_voice_accurate
	move.w	d0,VOICE_PITCH_OFFSET(a3)

	; D5 of the waves: the middle of the first wave in the block of the part's
	; wavetable at its place in p3, and what sets the reads apart.
	moveq	#VOICE_SELECTOR_PACK_BIAS,d0
	add.b	VOICE_RECORD_SELECTOR_LOW(a3),d0

; ---- frame_voice_accurate ----
	org	$1124f4
	lsr.l	#WAVE_SELECTOR_WORD_SHIFT,d0
	move.b	#WAVE_HALF_CYCLE,d0
	move.b	SOUND_INTERP(a4),d2
	move.b	SOUND_TIME_QUANT(a4),d1
	or.b	WAVES_PENDING.w,d1
	beq.b	frame_voice_aliasing
	bset	#FRAME_WAVES_OTHER_BIT,d0

; ---- frame_voice_aliasing ----
	org	frame_voice_aliasing
	cmpi.b	#ALIASING_HONDA_RAW,SOUND_ALIASING(a4)
	beq.b	frame_voice_row
	cmpi.b	#INTERP_HONDA,d2
	bne.b	frame_voice_reads

; ---- frame_voice_row ----
	org	frame_voice_row
	ori.l	#(1<<FRAME_WAVES_OTHER_BIT)|(1<<FRAME_WAVES_ROW_BIT),d0

; ---- frame_voice_reads ----
	org	frame_voice_reads
	lsr.l	#1,d0
	subq.b	#INTERP_E352,d2
	cmpi.b	#INTERP_LAST-INTERP_E352,d2
	bhi.b	frame_voice_wave1
	bset	#VOICE_WAVES_BLEND_BIT,d0

; ---- frame_voice_wave1 ----
	org	frame_voice_wave1
	move.b	SOUND_WARP1_MODE(a4),d2
	bsr.b	frame_voice_sync
	move.l	d1,VOICE_WAVE1_READS(a3)
	; Wave2 from the partner block when Osc2 has its own table
	; (features/osc2_table).
	move.b	VOICE_RECORD_SELECTOR_LOW(a3),d1
	btst	d1,OSC2_TABLE_OWN_MASK.w
	beq.b	frame_voice_wave2
	bchg	#FRAME_WAVES_PARTNER_BIT-1,d0

; ---- frame_voice_wave2 ----
	org	frame_voice_wave2
	move.b	SOUND_WARP2_MODE(a4),d2
	bsr.b	frame_voice_sync
	move.l	d1,VOICE_WAVE2_READS(a3)

	; The ADD of the voice's row goes through the DSP's limiter or, with Clipping
	; at Overflow, wraps.
	bset	#DSP_MIXER_RAW_ACCUMULATOR_BIT-8,VOICE_MIXER_ADD+2(a3)
	tst.b	SOUND_CLIPPING(a4)
	beq.b	frame_voice_ready
	bclr	#DSP_MIXER_RAW_ACCUMULATOR_BIT-8,VOICE_MIXER_ADD+2(a3)

; ---- frame_voice_ready ----
	org	frame_voice_ready
	jmp	frame_curves_ready.l

; ---- frame_voice_sync ----
	org	frame_voice_sync
	move.l	d0,d1
	bmi.b	frame_voice_sync_known
	subi.b	#WARP_MODE_SYNC,d2
	bne.b	frame_voice_sync_known
	tst.b	PLATFORM_DSP_BOARD_CONFIG_BYTE.w
	beq.b	frame_voice_sync_known
	ori.l	#((1<<FRAME_WAVES_OTHER_BIT)|(1<<FRAME_WAVES_SYNC_BIT))>>1,d1

; ---- frame_voice_sync_known ----
	org	frame_voice_sync_known
	rts

; ---- frame_voice_wave_depth ----
	org	frame_voice_wave_depth
	moveq	#BIPOLAR_CONTROL_CENTER_NEG,d0
	add.b	d1,d0
	ext.w	d0
	muls.w	VOICE_NOTE_ON_VELOCITY_Q8(a3),d0
	lsl.l	#WAVE_START_VELOCITY_PRODUCT_SHIFT,d0
	swap	d0
	lsr.w	#8,d1
	addi.w	#BIPOLAR_CONTROL_CENTER_NEG,d1
	add.w	d1,d1
	add.w	d0,d1
	add.w	d1,d1
	rts

; ---- plan_base ----
	org	plan_base
	moveq	#0,d4
	move.b	WORK_PLACES(a5,d3.w),d4
	beq.b	plan_base_sum
	move.l	d2,(WORK_MATRIX_BASES,a5,d4.w*2)
	rts

; ---- plan_base_sum ----
	org	plan_base_sum
	move.l	d2,(FRAME_SUMS,a4,d3.w*4)

; ---- plan_source ----
	org	plan_source
	moveq	#0,d0
	move.b	(a0)+,d0
	cmpi.b	#MOD_SOURCE_LAST,d0
	bls.b	plan_source_known
	cmpi.b	#MOD_SOURCE_SPREAD,d0
	beq.b	plan_source_spread
	moveq	#0,d0

; ---- plan_source_spread ----
	org	plan_source_spread
	moveq	#(VOICE_SPREAD-VOICE_MODULATION_SOURCE_VALUES)/2,d0

; ---- plan_source_known ----
	org	plan_source_known
	add.w	d0,d0
	rts

; ---- plan_modifiers ----
	org	plan_modifiers
	lea	SOUND_MOD_DELAY_SOURCE(a4),a0
	lea	WORK_MODIFIERS(a5),a1
	lea	modifier_delay(pc),a2
	moveq	#(modifier_delay_end-modifier_delay)/2-1,d4
	bsr.w	plan_matrix_copy
	bsr.b	plan_source
	add.w	d0,WORK_MODIFIERS+modifier_delay_source+2-modifier_delay(a5)
	move.b	(a0)+,d0
	add.b	d0,d0
	add.b	d0,WORK_MODIFIERS+modifier_delay_time+3-modifier_delay(a5)
	moveq	#MODIFIER_LAST_INDEX,d3

; ---- plan_modifier ----
	org	plan_modifier
	bsr.b	plan_source
	move.w	d0,d1
	bsr.b	plan_source
	moveq	#MOD_OPERATOR_KIND_MASK,d2
	and.b	(a0)+,d2
	moveq	#0,d5
	move.b	(a0)+,d5
	move.w	d0,d4
	or.w	d1,d4
	bne.b	plan_modifier_type
	cmpi.w	#1,d2
	bhi.b	plan_modifier_type
	move.l	modifier_code_full(pc),(a1)+
	bra.b	plan_modifier_next

; ---- plan_modifier_type ----
	org	plan_modifier_type
	move.l	modifier_code_source(pc),d4
	add.w	d1,d4
	move.l	d4,(a1)+
	lea	(modifier_types,pc,d2.w*4),a2
	moveq	#0,d4
	move.b	(a2)+,d4
	jsr	modifier_numbers(pc,d4.w)
	move.b	(a2)+,d0
	ext.w	d0
	move.b	(a2)+,d4
	moveq	#0,d1
	move.b	(a2),d1
	lea	(modifier_codes,pc,d1.w*2),a2
	bsr.w	plan_matrix_copy
	add.w	d5,(a1,d0.w)
	move.w	modifier_code_store(pc),(a1)+

; ---- plan_modifier_next ----
	org	plan_modifier_next
	dbra	d3,plan_modifier
	move.l	#frame_modifiers_done,d0
	bra.w	plan_code_end

; ---- modifier_numbers ----
	org	modifier_numbers
modifier_number_source:
	move.w	d0,d5
	rts

; ---- modifier_number_step ----
	org	modifier_number_step
	move.w	(LFO_RATE_MODIFIER_TIME_CURVE.l,d5.w*2),d5
	rts

; ---- modifier_number_limit ----
	org	modifier_number_limit
	add.w	d5,d5

; ---- modifier_number_level ----
	org	modifier_number_level
	lsl.w	#8,d5
	rts

; ---- modifier_number_filter ----
	org	modifier_number_filter
	neg.w	d5
	rts

; ---- modifier_number_none ----
	org	modifier_number_none
	moveq	#0,d5
	rts

; ---- modifier_types ----
	org	modifier_types
	dc.b	modifier_number_source-modifier_numbers,-12,(modifier_add_end-modifier_add)/2-1,(modifier_add-modifier_codes)/2
	dc.b	modifier_number_source-modifier_numbers,-12,(modifier_subtract_end-modifier_subtract)/2-1,(modifier_subtract-modifier_codes)/2
	dc.b	modifier_number_source-modifier_numbers,-6,(modifier_multiply_end-modifier_multiply)/2-1,(modifier_multiply-modifier_codes)/2
	dc.b	modifier_number_source-modifier_numbers,-8,(modifier_divide_end-modifier_divide)/2-1,(modifier_divide-modifier_codes)/2
	dc.b	modifier_number_source-modifier_numbers,-4,(modifier_xor_end-modifier_xor)/2-1,(modifier_xor-modifier_codes)/2
	dc.b	modifier_number_source-modifier_numbers,-2,(modifier_or_end-modifier_or)/2-1,(modifier_or-modifier_codes)/2
	dc.b	modifier_number_source-modifier_numbers,-2,(modifier_and_end-modifier_and)/2-1,(modifier_and-modifier_codes)/2
	dc.b	modifier_number_step-modifier_numbers,-8,(modifier_sample_hold_end-modifier_sample_hold)/2-1,(modifier_sample_hold-modifier_codes)/2
	dc.b	modifier_number_step-modifier_numbers,-6,(modifier_ramp_end-modifier_ramp)/2-1,(modifier_ramp-modifier_codes)/2
	dc.b	modifier_number_level-modifier_numbers,-8,(modifier_switch_end-modifier_switch)/2-1,(modifier_switch-modifier_codes)/2
	dc.b	modifier_number_none-modifier_numbers,-2,(modifier_abs_end-modifier_abs)/2-1,(modifier_abs-modifier_codes)/2
	dc.b	modifier_number_limit-modifier_numbers,-2,(modifier_min_end-modifier_min)/2-1,(modifier_min-modifier_codes)/2
	dc.b	modifier_number_limit-modifier_numbers,-2,(modifier_max_end-modifier_max)/2-1,(modifier_max-modifier_codes)/2
	dc.b	modifier_number_step-modifier_numbers,-6,(modifier_lag_end-modifier_lag)/2-1,(modifier_lag-modifier_codes)/2
	dc.b	modifier_number_filter-modifier_numbers,-10,(modifier_filter_end-modifier_filter)/2-1,(modifier_filter-modifier_codes)/2
	dc.b	modifier_number_none-modifier_numbers,-2,(modifier_differential_end-modifier_differential)/2-1,(modifier_differential-modifier_codes)/2

; ---- modifier_delay ----
	org	modifier_delay
	; Control Delay: a ring of its Source's values, a frame each, read Time
	; frames back.
	move.w	VOICE_CONTROL_DELAY_PLACE(a3),d2
	lea	VOICE_MODIFIER_1(a3),a5

; ---- modifier_delay_source ----
	org	modifier_delay_source
	move.w	VOICE_MODULATION_SOURCE_VALUES(a3),(a3,d2.w)
	move.w	d2,d0

; ---- modifier_delay_time ----
	org	modifier_delay_time
	subi.b	#0,d0
	move.w	(a3,d0.w),VOICE_CONTROL_DELAY(a3)
	addq.b	#CONTROL_DELAY_SAMPLE_BYTES,d2
	move.w	d2,VOICE_CONTROL_DELAY_PLACE(a3)

; ---- modifier_delay_end ----
	org	modifier_delay_end

; A Modifier: its Source 1 to D0.w and the flags, the code of its Type, which
; leaves the result there, and the store.
modifier_code_source:
	move.w	VOICE_MODULATION_SOURCE_VALUES(a3),d0

; ---- modifier_code_store ----
	org	modifier_code_store
	move.w	d0,(a5)+

; ---- modifier_code_full ----
	org	modifier_code_full
	move.w	#FRAME_SIGNED_WORD_MAX,(a5)+

; ---- modifier_codes ----
	org	modifier_codes
modifier_add:
	; A sum from 0 to full scale is full scale, one past it stays as the word it
	; is and one past the lowest word is that.
	add.w	VOICE_MODULATION_SOURCE_VALUES(a3),d0
	bmi.b	modifier_add_end
	svs	d0
	ext.w	d0
	eori.w	#FRAME_SIGNED_WORD_MAX,d0

; ---- modifier_add_end ----
	org	modifier_add_end
modifier_subtract:
	sub.w	VOICE_MODULATION_SOURCE_VALUES(a3),d0
	bmi.b	modifier_subtract_end
	svs	d0
	ext.w	d0
	eori.w	#FRAME_SIGNED_WORD_MAX,d0

; ---- modifier_subtract_end ----
	org	modifier_subtract_end
modifier_multiply:
	muls.w	VOICE_MODULATION_SOURCE_VALUES(a3),d0
	add.l	d0,d0
	swap	d0

; ---- modifier_multiply_end ----
	org	modifier_multiply_end
modifier_divide:
	; 256 times Source 1 by Source 2, whose lowest bit is always 1.
	moveq	#MODIFIER_DIVISOR_GUARD,d2
	or.w	VOICE_MODULATION_SOURCE_VALUES(a3),d2
	ext.l	d0
	lsl.l	#8,d0
	divs.w	d2,d0

; ---- modifier_divide_end ----
	org	modifier_divide_end
modifier_xor:
	move.w	VOICE_MODULATION_SOURCE_VALUES(a3),d2
	eor.w	d2,d0

; ---- modifier_xor_end ----
	org	modifier_xor_end
modifier_or:
	or.w	VOICE_MODULATION_SOURCE_VALUES(a3),d0

; ---- modifier_or_end ----
	org	modifier_or_end
modifier_and:
	and.w	VOICE_MODULATION_SOURCE_VALUES(a3),d0

; ---- modifier_and_end ----
	org	modifier_and_end
modifier_sample_hold:
	; Source 1 each time the Parameter's step carries the state past a word.
	addi.w	#0,MODIFIER_STATE_FROM_OUTPUT(a5)
	bcs.b	modifier_sample_hold_end
	move.w	(a5),d0

; ---- modifier_sample_hold_end ----
	org	modifier_sample_hold_end
modifier_ramp:
	move.w	#0,d3
	jsr	frame_modifier_ramp.w

; ---- modifier_ramp_end ----
	org	modifier_ramp_end
modifier_switch:
	; Full scale while the high byte of Source 1 is not below the Parameter.
	cmpi.w	#0,d0
	sge	d0
	ext.w	d0
	lsr.w	#1,d0

; ---- modifier_switch_end ----
	org	modifier_switch_end
modifier_abs:
	bpl.b	modifier_abs_end
	not.w	d0

; ---- modifier_abs_end ----
	org	modifier_abs_end
modifier_min:
	; Min and Max compare the low byte of Source 1 with the 0 the Parameter's
	; word ends in.
	tst.b	d0
	bne.b	modifier_min_end
	move.w	#0,d0

; ---- modifier_min_end ----
	org	modifier_min_end
modifier_max:
	tst.b	d0
	beq.b	modifier_max_end
	move.w	#0,d0

; ---- modifier_max_end ----
	org	modifier_max_end
modifier_lag:
	move.w	#0,d3
	jsr	frame_modifier_lag.w

; ---- modifier_lag_end ----
	org	modifier_lag_end
modifier_filter:
	asr.w	#1,d0
	move.w	(a5),d3
	asr.w	#1,d3
	sub.w	d3,d0
	muls.w	#MODIFIER_FILTER_COMPLEMENT,d0
	moveq	#MODIFIER_FILTER_ROUND_BIAS,d3
	add.l	d3,d0
	asr.l	#MODIFIER_FILTER_SHIFT,d0
	add.w	(a5),d0

; ---- modifier_filter_end ----
	org	modifier_filter_end
modifier_differential:
	; Source 1 less what it was in the last frame.
	move.w	d0,d3
	sub.w	MODIFIER_STATE_FROM_OUTPUT(a5),d0
	move.w	d3,MODIFIER_STATE_FROM_OUTPUT(a5)

; ---- modifier_differential_end ----
	org	modifier_differential_end

; ---- What several bytes make together ----
plan_levels:
	; The Keytracks of the filters, the Amp and the Pan, the Pan and the output
	; bus.
	lea	PLAN_F1_KEYTRACK(a4),a0
	move.b	SOUND_F1_KEYTRACK(a4),d0
	bsr.b	plan_keytrack
	move.b	SOUND_F2_KEYTRACK(a4),d0
	bsr.b	plan_keytrack
	move.b	SOUND_AMP_KEYTRACK(a4),d0
	bsr.b	plan_keytrack
	move.b	SOUND_PAN_KEYTRACK(a4),d0
	bsr.b	plan_keytrack
	moveq	#0,d2
	move.b	SOUND_PAN(a4),d2
	add.w	SOUND_PAN_BIAS_OFFSET(a4),d2
	swap	d2
	moveq	#(FRAME_SUM_PAN-FRAME_SUMS)/4,d3
	bsr.w	plan_base
	moveq	#0,d0
	move.w	SOUND_OUTPUT_BUS_SELECTOR(a4),d0
	bne.b	plan_levels_bus
	moveq	#VOICE_BUS_DRY,d0

; ---- plan_levels_bus ----
	org	plan_levels_bus
	tst.w	SOUND_PAN_MOD_MODE_WORD_OFFSET(a4)
	beq.b	plan_levels_pan
	bset	#PLAN_BUS_PAN_MOD_BIT,d0

; ---- plan_levels_pan ----
	org	plan_levels_pan
	move.l	d0,PLAN_BUS(a4)
	rts

; ---- plan_keytrack ----
	org	plan_keytrack
	subi.b	#KEYTRACK_CENTRE,d0
	ext.w	d0
	lsl.w	#KEYTRACK_PRODUCT_SHIFT,d0
	move.w	d0,(a0)+
	rts
	dc.b	[FRAME_TABLES_ADDRESS-*]$ff

; ---- filter1_types ----
	org	$112816
	dc.l	F1_TYPE_OWN_CODE,F1_TYPE_WAVESHAPER_FRAME_CODE
	dc.l	F1_TYPE_OWN_CODE+to_filter1_dual-frame_filter1_own,F1_TYPE_DUAL_LP_BP_FRAME_CODE
	dc.l	F1_TYPE_OWN_CODE+to_filter1_fm-frame_filter1_own,F1_TYPE_FM_FILTER_FRAME_CODE
	dc.l	F1_TYPE_OWN_CODE+frame_filter1_sample_hold-frame_filter1_own,F1_TYPE_SAMPLE_HOLD_LP_FRAME_CODE

; ---- filter1_types ----
	org	$112846
	dc.l	F1_TYPE_OWN_CODE+frame_filter1_band_stop-frame_filter1_own,F1_TYPE_BAND_STOP_FRAME_CODE

; ---- storage_copy_record ----
	org	$112bdc
	movea.l	d2,a3
	cmpi.w	#synth_flash_record_type_last,d0
	ble.b	storage_copy_record_valid_type
	moveq	#storage_status_unsupported_record_type,d0
	bra.w	storage_copy_record_restore_registers

; ---- storage_copy_record_valid_type ----
	org	storage_copy_record_valid_type
	; D5 is the packed record length.
	movea.w	d0,a1
	lsl.w	#8,d0
	move.w	d0,d4
	move.b	d1,d4
	move.w	#storage_delta_type_flag<<8,d3
	add.w	d4,d3
	lea.l	storage_record_length_table(pc),a0
	move.w	(a0,a1.l*2),d5
	lea.l	storage_record_base_table(pc),a0
	move.w	d5,d0
	muls.w	d1,d0
	andi.l	#STORAGE_RECORD_OFFSET_LOW_WORD_MASK,d0
	add.l	(a0,a1.l*4),d0
	movea.l	d0,a1
	movea.l	a3,a0
	move.w	d5,d0
	bra.b	storage_copy_record_copy_base_next

; ---- storage_copy_record_copy_base_bytes ----
	org	storage_copy_record_copy_base_bytes
	; Seed the destination with the flash-bank record before overlaying directory
	; entries.
	move.b	(a1)+,(a0)+

; ---- storage_copy_record_copy_base_next ----
	org	storage_copy_record_copy_base_next
	dbra	d0,storage_copy_record_copy_base_bytes
	lea.l	FLASH_RECORD_DIRECTORY.l,a2
	moveq	#0,d1

; ---- storage_copy_record_inspect_record ----
	org	storage_copy_record_inspect_record
	move.l	(a2,d1.w*2),d0
	swap	d0
	lsr.w	#1,d0
	bcs.b	storage_copy_record_success
	cmp.w	d1,d0
	bls.b	storage_copy_record_success
	cmpi.w	#synth_flash_directory_max_offset/2,d0
	bhi.b	storage_copy_record_success
	move.w	d0,d2
	swap	d0
	cmp.w	d4,d0
	beq.b	storage_copy_record_complete
	cmp.w	d3,d0
	beq.b	storage_copy_record_delta

; ---- storage_copy_record_advance_record ----
	org	storage_copy_record_advance_record
	move.w	d2,d1
	bra.b	storage_copy_record_inspect_record

; ---- storage_copy_record_complete ----
	org	storage_copy_record_complete
	; Copy a complete record's payload over the factory seed.
	lea.l	storage_complete_record_payload_offset(a2,d1.w*2),a1
	movea.l	a3,a0
	move.w	d5,d0
	cmpi.w	#synth_flash_record_type_last<<8,d4
	bcs.b	storage_copy_record_copy_record_next
	move.w	d2,d0
	sub.w	d1,d0
	add.w	d0,d0
	subq.w	#synth_flash_directory_header_bytes,d0
	bra.b	storage_copy_record_copy_record_next

; ---- storage_copy_record_copy_record_bytes ----
	org	storage_copy_record_copy_record_bytes
	move.b	(a1)+,(a0)+

; ---- storage_copy_record_copy_record_next ----
	org	storage_copy_record_copy_record_next
	dbra	d0,storage_copy_record_copy_record_bytes
	bra.b	storage_copy_record_advance_record

; ---- storage_copy_record_delta ----
	org	storage_copy_record_delta
	; Delta types are logical type + 8 and carry count/index/value pairs.
	lea.l	storage_delta_pair_count_offset(a2,d1.w*2),a1
	move.w	(a1)+,d0
	moveq	#0,d6
	bra.b	storage_copy_record_delta_next

; ---- storage_copy_record_apply_delta_pair ----
	org	storage_copy_record_apply_delta_pair
	move.b	(a1)+,d6
	move.b	(a1)+,(a3,d6.l)

; ---- storage_copy_record_delta_next ----
	org	storage_copy_record_delta_next
	dbra	d0,storage_copy_record_apply_delta_pair
	bra.b	storage_copy_record_advance_record

; ---- storage_copy_record_success ----
	org	storage_copy_record_success
	; No matching overlay still returns the flash-bank record.
	clr.w	d0

; ---- storage_copy_record_restore_registers ----
	org	storage_copy_record_restore_registers
	movem.l	(a7)+,d3-d6/a2-a3
	rts
	if	*>EDITION_REGION_COPY_RECORD_END
	error	"The copy of a flash record overflows its space"
	endif
	if	*<EDITION_REGION_COPY_RECORD_END
	dc.b	[EDITION_REGION_COPY_RECORD_END-*]$ff
	endif

; ---- storage_decode_packed_record_mark_sound ----
	org	storage_decode_packed_record_mark_sound
	; v2.33 merged bits 4..6 of $5b into $52 here.
	move.b	#synth_sound_format_version_current,(a2)
	bra.b	storage_decode_packed_record_normalize_mi_enabled
	dc.b	[STORAGE_DECODE_MERGE_SPARE]$ff

; ---- storage_encode_packed_record ----
	org	$113230
	move.b	#synth_sound_format_version_current,(a0)
	bra.b	storage_encode_packed_record_prepare_encoder
	dc.b	[STORAGE_ENCODE_MERGE_SPARE]$ff

; ---- storage_commit_edited_records_scan_sound_record ----
	org	$113444
	cmp.w	STORAGE_SOUND_RECORD_IDENTIFIER_OFFSET(a0),d6
	bne.b	storage_commit_edited_records_next_sound_slot
	jsr	fx_lock_store.l
	beq.b	storage_commit_edited_records_next_sound_slot

; ---- edition_region_status ----
	org	edition_region_status
	include	"features/region_status.asm"
	if	*>EDITION_REGION_STATUS_END
	error	"The Sound-status region overflows"
	endif
	if	*<EDITION_REGION_STATUS_END
	dc.b	[EDITION_REGION_STATUS_END-*]$ff
	endif

; ---- platform_select_or_initialize_sound.save_edited_to_mirror ----
	org	$114108
	; v2.33: btst #SOUND_STATUS_EDITED_BIT,SOUND_STATUS_FLAGS(a3)
	jsr	sound_slot_changes.l

; ---- platform_select_or_initialize_sound ----
	org	$11426c
	jsr	sound_pool_changes.l

; ---- storage_record_base_table_unused ----
	org	storage_record_base_table_unused
	include	"features/frame_level_back.asm"
	if	*>EDITION_REGION_RECORD_BASE_END
	error	"The unused record-base region overflows"
	endif
	if	*<EDITION_REGION_RECORD_BASE_END
	dc.b	[EDITION_REGION_RECORD_BASE_END-*]$ff
	endif

; ---- platform_upload_wavetable_to_dsp ----
	org	platform_upload_wavetable_to_dsp
	include	"features/waves/wave_upload.asm"
	include	"features/region_waves.asm"
	if	*>EDITION_REGION_WAVES_END
	error	"The wave region overflows"
	endif
	if	*<EDITION_REGION_WAVES_END
	dc.b	[EDITION_REGION_WAVES_END-*]$ff
	endif

; ---- platform_render_wave_table_ramp ----
	org	platform_render_wave_table_ramp
	include	"features/region_ramp.asm"
	if	*>EDITION_REGION_RAMP_END
	error	"The ramp-wavetable region overflows"
	endif
	if	*<EDITION_REGION_RAMP_END
	dc.b	[EDITION_REGION_RAMP_END-*]$ff
	endif

; ---- platform_upload_fixed_shape_waves ----
	org	platform_upload_fixed_shape_waves
	include	"features/region_shapes.asm"
	if	*>EDITION_REGION_SHAPES_END
	error	"The fixed-shape region overflows"
	endif
	if	*<EDITION_REGION_SHAPES_END
	dc.b	[EDITION_REGION_SHAPES_END-*]$ff
	endif

; ---- storage_packed_field_widths_20 ----
	org	storage_packed_field_widths_20
	; $22 (no reader) gives its 7 bits to $23, the Wave2 table, so stored Sounds
	; read their old $22 bits as $23: zero in every Sound but one.
	dc.b	6,7,0,7,6,7,7,7,7,1,1,6,7,7,0,7

; ---- edition_region_mw1 ----
	org	edition_region_mw1
	include	"features/region_mw1.asm"
	if	*>EDITION_REGION_MW1_END
	error	"The MW1-converter region overflows"
	endif
	if	*<EDITION_REGION_MW1_END
	dc.b	[EDITION_REGION_MW1_END-*]$ff
	endif

; ---- preset_table_parameter_cc_numbers_4 ----
	org	preset_table_parameter_cc_numbers_4
	; v2.33: dc.b 0,36,37,13,0,0,0,0,38,39,40,0,41,42,43,44
	dc.b	0,36,37,13,XMOD_CC,0,0,WAVE1_FINE_CC,38,39,40,0,41,42,43,44

; ---- preset_table_parameter_cc_numbers_20 ----
	org	preset_table_parameter_cc_numbers_20
	dc.b	WARP1_AMOUNT_CC,WARP1_MODE_CC,0,WARP2_AMOUNT_CC,0,70,71,72,73,74,75,76,WARP2_MODE_CC,0,0,OSC2_TABLE_CC

; ---- preset_table_parameter_cc_numbers_36 ----
	org	preset_table_parameter_cc_numbers_36
	; v2.33: dc.b 77,78,79,80,81,82,83,0,0,0,0,45,46,47,48,0
	dc.b	77,78,79,80,81,82,83,0,0,0,WAVE2_FINE_CC,45,46,47,48,0

; ---- preset_table_parameter_cc_numbers_52 ----
	org	preset_table_parameter_cc_numbers_52
	; v2.33: dc.b 0,0,0,0,0,0,0,0,0,0,50,56,54,51,52,53
	dc.b	FX_PARA_4_CC,0,0,0,0,0,0,0,0,0,50,56,54,51,52,53
	dc.b	0,0,0,FX_PARA_5_CC,FX_PARA_6_CC,60,61,62,0,57,0,58,55,FX_PARA_1_CC,12,FX_PARA_2_CC
	; v2.33: dc.b 10,0,0,65,22,23,5,0,102,105,104,103,107,106,108,109
	dc.b	10,0,FX_PARA_3_CC,65,22,23,5,0,102,105,104,103,107,106,108,109

; ---- edition_region_dump ----
	org	edition_region_dump
	include	"features/region_dump.asm"
	if	*>EDITION_REGION_DUMP_END
	error	"The record-dump region overflows"
	endif
	if	*<EDITION_REGION_DUMP_END
	dc.b	[EDITION_REGION_DUMP_END-*]$ff
	endif

; ---- preset_sysex_info_front_panel_test ----
	org	$1170f2
	nop
	nop
	nop

; ---- parameter_send_emit_active_cc ----
	org	parameter_send_emit_active_cc
	jsr	fx_cc_number.l
	tst.b	d2

; ---- parameter_send_emit_cc_or_sysex ----
	org	parameter_send_emit_cc_or_sysex
	jsr	fx_cc_number.l
	tst.b	d2

; ---- parameter_send_refresh_active_entry ----
	org	$117274
	jsr	fx_cc_value.l
	nop

; ---- MIDI_ARP_STEP_RANDOM_NOTE ----
	org	MIDI_ARP_STEP_RANDOM_NOTE
	lea.l	synth_random_value.l, a2

; ---- MIDI_CC_SOUND_PARAMETER_MAP ----
	org	MIDI_CC_SOUND_PARAMETER_MAP
	; v2.33: dc.b 0,0,0,0,0,90,0,0,0,0,84,0,82,7,113,114
	dc.b	0,0,0,SOUND_XMOD_MODE,0,90,0,0,SOUND_WAVE1_FINE,SOUND_WAVE2_FINE,84,0,82,7,113,114

; ---- midi_cc_sound_parameter_map_48 ----
	org	midi_cc_sound_parameter_map_48
	; v2.33: dc.b 50,0,62,65,66,67,64,80,63,77,79,0,73,74,75,0
	dc.b	50,SOUND_WARP1_MODE,62,65,66,67,64,80,63,77,79,SOUND_WARP1_AMOUNT,73,74,75,SOUND_WARP2_MODE
	; v2.33: dc.b 0,87,0,0,0,0,25,26,27,28,29,30,31,36,37,38
	dc.b	0,87,SOUND_FX_PARAMETER_1,SOUND_FX_PARAMETER_2,SOUND_FX_PARAMETER_3,SOUND_FX_PARAMETER_4,25,26,27,28,29,30,31,36,37,38

; ---- midi_cc_sound_parameter_map_80 ----
	org	midi_cc_sound_parameter_map_80
	; v2.33: dc.b 39,40,41,42,0,149,150,151,152,153,154,155,156,157,193,196
	dc.b	39,40,41,42,SOUND_WAVE2_TABLE,149,150,151,152,153,154,155,156,157,193,196
	; v2.33: dc.b 0,0,0,0,0,0,92,95,94,93,97,96,98,99,100,101
	dc.b	SOUND_FX_PARAMETER_5,SOUND_FX_PARAMETER_6,0,0,0,0,92,95,94,93,97,96,98,99,100,101

; ---- midi_cc_sound_parameter_map_112 ----
	org	midi_cc_sound_parameter_map_112
	; v2.33: dc.b 162,163,164,169,170,171,172,0,0,0,0,0,0,0,0,0
	dc.b	162,163,164,169,170,171,172,SOUND_WARP2_AMOUNT,0,0,0,0,0,0,0,0

; ---- UI_DEMO_INITIAL_EVENTS ----
	org	UI_DEMO_INITIAL_EVENTS
	include	"features/region_demo.asm"
	if	*>EDITION_REGION_DEMO_END
	error	"The demo-song region overflows"
	endif
	if	*<EDITION_REGION_DEMO_END
	dc.b	[EDITION_REGION_DEMO_END-*]$ff
	endif

; ---- FIRMWARE_VERSION_STRING ----
	org	FIRMWARE_VERSION_STRING
	; Row 2 names the edition after column 13; the Version page writes its board
	; caption ("Board #3+VEX") over columns 1..12.
	dc.b	" Waldorf Microwave 2   Version 2.33     ","              ",EDITION_TEXT,0

; ---- MIDI_SET_PANEL_OUTPUT_BIT ----
	org	MIDI_SET_PANEL_OUTPUT_BIT
	include	"features/region_output.asm"
	if	*>EDITION_REGION_OUTPUT_END
	error	"The panel-output region overflows"
	endif
	if	*<EDITION_REGION_OUTPUT_END
	dc.b	[EDITION_REGION_OUTPUT_END-*]$ff
	endif

; ---- midi_wait_input_event ----
	org	midi_wait_input_event
	include	"features/region_wait.asm"
	if	*>EDITION_REGION_WAIT_END
	error	"The input-wait region overflows"
	endif
	if	*<EDITION_REGION_WAIT_END
	dc.b	[EDITION_REGION_WAIT_END-*]$ff
	endif

; ---- edition_region_engine ----
	org	edition_region_engine
	include	"features/region_engine.asm"
	if	*>EDITION_REGION_ENGINE_END
	error	"The effect region overflows"
	endif
	if	*<EDITION_REGION_ENGINE_END
	dc.b	[EDITION_REGION_ENGINE_END-*]$ff
	endif

; ---- DSP program, boot_helper ----
	org	$11b694
	dc.b	$f2,$41,$ea

; ---- DSP program, boot_helper ----
	org	$11b69a
	dc.b	$f2,$41,$ea

; ---- DSP program, boot_helper ----
	org	$11b6be
	dc.b	$fe,$48,$19

; ---- edition_region_segment0 ----
	org	edition_region_segment0
	include	"features/region_segment0.asm"
	if	*>EDITION_REGION_SEGMENT0_END
	error	"The region in coefficient segment 0 overflows"
	endif
	if	*<EDITION_REGION_SEGMENT0_END
	dc.b	[EDITION_REGION_SEGMENT0_END-*]$ff
	endif

; ---- edition_region_segment1 ----
	org	edition_region_segment1
	include	"features/region_segment1.asm"
	if	*>EDITION_REGION_SEGMENT1_END
	error	"The region in coefficient segment 1 overflows"
	endif
	if	*<EDITION_REGION_SEGMENT1_END
	dc.b	[EDITION_REGION_SEGMENT1_END-*]$ff
	endif

; ---- edition_region_segment2 ----
	org	edition_region_segment2
	include	"features/region_segment2.asm"
	if	*>EDITION_REGION_SEGMENT2_END
	error	"The region in coefficient segment 2 overflows"
	endif
	if	*<EDITION_REGION_SEGMENT2_END
	dc.b	[EDITION_REGION_SEGMENT2_END-*]$ff
	endif

; ---- edition_region_segment3_low ----
	org	edition_region_segment3_low
	dc.b	[EDITION_REGION_SEGMENT3_LOW_END-*]$ff

; ---- DSP_HOST_STREAM_CONTINUATION ----
	org	DSP_HOST_STREAM_CONTINUATION
; Encoded common-stream groups begin at the continuation ROM base.
DSP_INIT_X_BULK:
edition_region_segment3:
	include	"features/region_segment3.asm"
	if	*>EDITION_REGION_SEGMENT3_END
	error	"The region in coefficient segment 3 overflows"
	endif
	if	*<EDITION_REGION_SEGMENT3_END
	dc.b	[EDITION_REGION_SEGMENT3_END-*]$ff
	endif

; ---- edition_region_segment4 ----
	org	edition_region_segment4
	include	"features/region_segment4.asm"
	if	*>EDITION_REGION_SEGMENT4_END
	error	"The region in coefficient segment 4 overflows"
	endif
	if	*<EDITION_REGION_SEGMENT4_END
	dc.b	[EDITION_REGION_SEGMENT4_END-*]$ff
	endif

; ---- DSP program, common_data ----
	org	$11c5f4
	dc.b	$f2,$43,$84

; ---- DSP program, common_data ----
	org	$11c60f
	dc.b	$f2,$42,$65

; ---- DSP program, common_data ----
	org	$11c61e
	dc.b	$f2,$42,$46,$9d,$bf,$0d

; ---- DSP program, common_data ----
	org	$11c627
	dc.b	$f2,$42,$b9,$f2,$43,$ce

; ---- DSP program, common_data ----
	org	$11c648
	dc.b	$f2,$40,$c9

; ---- DSP_INIT_VOICE_STATE_XY ----
	org	$11c651
	DSP_HOST_WORD	22
	DSP_HOST_WORD	DSP_INIT_VOICE_STATE_XY_DEST

; ---- DSP program, common_data ----
	org	$11c657
	dc.b	$f2,$43,$2c,$f2,$42,$b9,$f2,$42,$39,$f1,$42,$39
	dc.b	$f2,$c2,$b9,$f2,$42,$39,$f2,$42,$46,$0d,$bd,$c6
	dc.b	$f2,$42,$79,$f2,$42,$c1,$f2,$c2,$b9,$f2,$42,$b9
	dc.b	$f2,$c2,$79,$f2,$41,$39,$f2,$42,$46,$f2,$42,$c1
	dc.b	$f2,$42,$79,$f3,$42,$39,$f2,$42,$39,$f2,$41,$39
	dc.b	$f2,$c2,$79,$f3,$42,$39

; ---- DSP_INIT_CODE_SLOTS ----
	org	DSP_INIT_CODE_SLOTS
	; DSP HDI08 record: Y-memory write, length 305 words, destination $000400.
	DSP_HOST_WORD	DSP_HOST_CMD_Y_WRITE
	DSP_HOST_WORD	305
	DSP_HOST_WORD	DSP_INIT_CODE_Y_DEST

; ---- edition_region_slots ----
	org	edition_region_slots
	include	"features/region_slots.asm"
	if	*>EDITION_REGION_SLOTS_END
	error	"The region in the voice slots overflows"
	endif
	if	*<EDITION_REGION_SLOTS_END
	dc.b	[EDITION_REGION_SLOTS_END-*]$ff
	endif

; ---- DSP_INIT_OUTPUT_FILTER_WEIGHTS ----
	org	$11ca38
	DSP_HOST_WORD	2
	DSP_HOST_WORD	DSP_INIT_OUTPUT_FILTER_WEIGHTS_DEST

; ---- DSP program, common_data ----
	org	$11ca3e
	dc.b	$f1,$43,$5c,$88,$a3,$71

; ---- DSP_INIT_CODE_QUEUE ----
	org	DSP_INIT_CODE_QUEUE
	; DSP HDI08 record: Y-memory write, length 60 words, destination $000400.
	DSP_HOST_WORD	DSP_HOST_CMD_Y_WRITE
	DSP_HOST_WORD	60
	DSP_HOST_WORD	DSP_INIT_CODE_Y_DEST
	dc.b	$ff

; ---- edition_region_queue ----
	org	edition_region_queue
	include	"features/region_queue.asm"
	if	*>EDITION_REGION_QUEUE_END
	error	"The region in the voice queue overflows"
	endif
	if	*<EDITION_REGION_QUEUE_END
	dc.b	[EDITION_REGION_QUEUE_END-*]$ff
	endif

; ---- DSP_INIT_EFFECT_GROUP1_XY ----
	org	DSP_INIT_EFFECT_GROUP1_XY
	; DSP HDI08 record: interleaved X/Y write, length 6 words, destination
	; $0001bc.
	DSP_HOST_WORD	DSP_HOST_CMD_XY_WRITE
	DSP_HOST_WORD	6
	DSP_HOST_WORD	DSP_INIT_EFFECT_GROUP1_XY_DEST

; ---- DSP program, common_data ----
	org	$11cb0d
	dc.b	$f2,$41,$cb,$f2,$42,$39

; ---- DSP program, common_data ----
	org	$11cb19
	dc.b	$f2,$40,$39

; ---- DSP_INIT_EFFECT_GROUP2_XY ----
	org	DSP_INIT_EFFECT_GROUP2_XY
	; DSP HDI08 record: interleaved X/Y write, length 6 words, destination
	; $0001cc.
	DSP_HOST_WORD	DSP_HOST_CMD_XY_WRITE
	DSP_HOST_WORD	6
	DSP_HOST_WORD	DSP_INIT_EFFECT_GROUP2_XY_DEST

; ---- DSP program, common_data ----
	org	$11cb25
	dc.b	$f2,$42,$18,$f2,$41,$cb

; ---- DSP program, common_data ----
	org	$11cb31
	dc.b	$f2,$42,$39,$f2,$46,$39

; ---- DSP_INIT_EFFECT_GROUP3_XY ----
	org	DSP_INIT_EFFECT_GROUP3_XY
	; DSP HDI08 record: interleaved X/Y write, length 6 words, destination
	; $0001dc.
	DSP_HOST_WORD	DSP_HOST_CMD_XY_WRITE
	DSP_HOST_WORD	6
	DSP_HOST_WORD	DSP_INIT_EFFECT_GROUP3_XY_DEST

; ---- DSP program, common_data ----
	org	$11cb40
	dc.b	$f2,$42,$18,$f2,$41,$cb,$f2,$42,$39,$f2,$42,$39
	dc.b	$f2,$42,$39,$f2,$44,$39

; ---- DSP_INIT_EFFECT_FINAL_XY ----
	org	DSP_INIT_EFFECT_FINAL_XY
	; DSP HDI08 record: interleaved X/Y write, length 2 words, destination
	; $0001ec.
	DSP_HOST_WORD	DSP_HOST_CMD_XY_WRITE
	DSP_HOST_WORD	2
	DSP_HOST_WORD	DSP_INIT_EFFECT_FINAL_XY_DEST

; ---- DSP program, common_data ----
	org	$11cb5b
	dc.b	$f2,$42,$18,$f2,$40,$7a

; ---- DSP_P_RESET_VECTOR ----
	org	DSP_P_RESET_VECTOR
	; DSP HDI08 record: P-memory write, length 2 words, destination $000000.
	DSP_HOST_WORD	DSP_HOST_CMD_P_WRITE
	DSP_HOST_WORD	2
	DSP_HOST_WORD	DSP_P_RESET_VECTOR_DEST

; ---- DSP program, vectors ----
	org	DSP_P_RESET_VECTOR_PAYLOAD
	dc.b	$f8,$b2,$b9,$f2,$45,$3c

; ---- DSP_P_HDI08_RXTX_VECTORS ----
	org	DSP_P_HDI08_RXTX_VECTORS
	; DSP HDI08 record: P-memory write, length 4 words, destination $000060.
	DSP_HOST_WORD	DSP_HOST_CMD_P_WRITE
	DSP_HOST_WORD	4
	DSP_HOST_WORD	DSP_P_HDI08_RXTX_VECTORS_DEST

; ---- DSP program, vectors ----
	org	DSP_P_HDI08_RXTX_VECTORS_PAYLOAD
	dc.b	$fa,$1c,$ff,$f2,$42,$39,$fa,$94,$3e,$f2,$42,$39

; ---- DSP_P_HDI08_TRANSMIT_DISPATCH ----
	org	DSP_P_HDI08_TRANSMIT_DISPATCH
	; DSP HDI08 record: P-memory write, length 17 words, destination $000080.
	DSP_HOST_WORD	DSP_HOST_CMD_P_WRITE
	DSP_HOST_WORD	17
	DSP_HOST_WORD	DSP_P_HDI08_TRANSMIT_DISPATCH_DEST

; ---- DSP program, vectors ----
	org	$11cb8e
	dc.b	$d1,$94,$39,$f8,$c0,$3a,$d1,$94,$39,$8c,$49,$39
	dc.b	$fa,$94,$3e,$f2,$42,$39,$fa,$b2,$be,$f2,$42,$2b
	dc.b	$f9,$b2,$b9,$f2,$41,$d0,$fa,$9c,$be,$f2,$42,$39
	dc.b	$fa,$9c,$fe,$f2,$42,$39,$fa,$9c,$7e,$f2,$42,$39
	dc.b	$fa,$94,$3e

; ---- DSP_P_HDI08_ENABLE_HOST_PORT ----
	org	DSP_P_HDI08_ENABLE_HOST_PORT
	; DSP HDI08 record: P-memory write, length 4 words, destination $000092.
	DSP_HOST_WORD	DSP_HOST_CMD_P_WRITE
	DSP_HOST_WORD	4
	DSP_HOST_WORD	DSP_P_HDI08_ENABLE_HOST_PORT_DEST

; ---- DSP program, vectors ----
	org	$11cbca
	dc.b	$fa,$b6,$bb,$f2,$42,$34,$f9,$b2,$b9,$f2,$41,$f4

; ---- DSP_P_HOST_REPORT_VOICE_CMD ----
	org	DSP_P_HOST_REPORT_VOICE_CMD
	; DSP HDI08 record: P-memory write, length 26 words, destination $00009a.
	DSP_HOST_WORD	DSP_HOST_CMD_P_WRITE
	DSP_HOST_WORD	26
	DSP_HOST_WORD	DSP_P_HOST_REPORT_VOICE_CMD_DEST

; ---- DSP program, vectors ----
	org	$11cbdf
	dc.b	$fa,$32,$84,$0d,$bd,$fe,$fa,$b2,$fe,$f2,$42,$14
	dc.b	$f9,$b2,$b9,$f2,$44,$8d,$f9,$b2,$b9,$f2,$41,$6e
	dc.b	$f9,$b2,$b9,$f2,$41,$67,$f9,$b2,$b9,$f2,$41,$5c
	dc.b	$f9,$b2,$b9,$f2,$41,$55,$f9,$b2,$b9,$f2,$41,$4a
	dc.b	$f9,$b2,$b9,$f2,$41,$43,$f9,$b2,$b9,$f2,$41,$b8
	dc.b	$f9,$b2,$b9,$f2,$41,$b1,$f9,$b2,$b9,$f2,$41,$b6
	dc.b	$f9,$b2,$b9,$f2,$41,$af

; ---- DSP_P_DMA_STATUS_REPORT ----
	org	DSP_P_DMA_STATUS_REPORT
	; DSP HDI08 record: P-memory write, length 13 words, destination $0000c0.
	DSP_HOST_WORD	DSP_HOST_CMD_P_WRITE
	DSP_HOST_WORD	13
	DSP_HOST_WORD	DSP_P_DMA_STATUS_REPORT_DEST

; ---- DSP program, vectors ----
	org	$11cc36
	dc.b	$fa,$32,$96,$0d,$bd,$fe,$fa,$32,$92,$0d,$bd,$fe
	dc.b	$fa,$32,$9f,$0d,$bd,$fe,$fa,$32,$9a,$0d,$bd,$fe
	dc.b	$fa,$32,$a7,$0d,$bd,$fe,$fa,$b2,$fe,$f2,$42,$1b
	dc.b	$fa,$86,$3e

; ---- DSP_P_REPORT_R05_TAIL ----
	org	DSP_P_REPORT_R05_TAIL
	; DSP HDI08 record: P-memory write, length 2 words, destination $0000ce.
	DSP_HOST_WORD	DSP_HOST_CMD_P_WRITE
	DSP_HOST_WORD	2
	DSP_HOST_WORD	DSP_P_REPORT_R05_TAIL_DEST

; ---- DSP program, vectors ----
	org	$11cc66
	dc.b	$fa,$b2,$be,$f2,$42,$10

; ---- DSP_P_AUDIO_CORE ----
	org	$11cc6f
	DSP_HOST_WORD	765
	DSP_HOST_WORD	DSP_P_AUDIO_CORE_DEST

; ---- DSP program, audio_core ----
	org	$11cc75
	dc.b	$f9,$b2,$b9,$f2,$44,$c6,$cb,$40,$39,$c3,$34,$39
	dc.b	$f6,$23,$99,$f6,$26,$99,$d0,$77,$39,$d1,$7f,$39
	dc.b	$c0,$22,$39,$92,$9b,$39,$d1,$78,$39,$86,$b6,$39
	dc.b	$f2,$43,$39,$d1,$dd,$39,$23,$f8,$39,$b7,$a0,$70
	dc.b	$a4,$8f,$57,$f8,$a2,$92,$f8,$23,$ce,$f2,$48,$1f
	dc.b	$f8,$86,$4e,$f8,$87,$4e,$f8,$a2,$b9,$2f,$eb,$cb
	dc.b	$f7,$8b,$1d,$d3,$d6,$51,$fe,$5f,$29,$1f,$70,$4f
	dc.b	$2e,$eb,$49,$f7,$8b,$1e,$d3,$d2,$e3,$2a,$eb,$39
	dc.b	$d3,$f5,$79,$fe,$5f,$a8,$2b,$60,$67,$07,$da,$41
	dc.b	$07,$da,$c9,$07,$da,$cb,$07,$da,$cb,$07,$da,$cb
	dc.b	$07,$da,$cb,$07,$da,$cb,$37,$c2,$cb,$d3,$f1,$cb
	dc.b	$92,$9b,$39,$ac,$08,$39,$02,$b9,$39,$02,$b9,$e9
	dc.b	$02,$b9,$eb,$02,$b9,$eb,$02,$b9,$eb,$02,$b9,$eb
	dc.b	$02,$b9,$eb,$32,$a1,$eb,$23,$f8,$eb,$b7,$80,$70
	dc.b	$68,$8f,$57,$f8,$a2,$92,$fe,$43,$29,$2e,$eb,$cb
	dc.b	$f7,$8b,$1d,$d3,$d6,$51,$fe,$5f,$29,$1f,$70,$39
	dc.b	$2e,$eb,$6f,$bd,$8b,$49,$bc,$a3,$e3,$d3,$d2,$39
	dc.b	$d3,$f5,$39,$fe,$5f,$a8,$0b,$cb,$47,$26,$da,$61
	dc.b	$f7,$9f,$1e,$d3,$f1,$79,$13,$c2,$c1,$a4,$20,$f9
	dc.b	$bc,$a6,$e3,$06,$b9,$db,$ea,$8f,$d1,$e3,$8d,$ef
	dc.b	$12,$a1,$eb,$bd,$a5,$f3,$ac,$08,$e9,$92,$9b,$cb
	dc.b	$eb,$9f,$39,$d3,$87,$ff,$23,$f8,$cb,$b7,$80,$70
	dc.b	$68,$8f,$57,$f8,$a2,$92,$fe,$43,$29,$a5,$8b,$cb
	dc.b	$f7,$8b,$1d,$d3,$d6,$51,$a4,$8b,$39,$f7,$9b,$1e
	dc.b	$bc,$83,$fb,$2d,$40,$39,$bd,$a6,$39,$17,$87,$c3
	dc.b	$d3,$d5,$83,$fe,$5f,$b2,$2b,$eb,$39,$d3,$e4,$39
	dc.b	$06,$eb,$db,$fe,$5f,$28,$bd,$a3,$47,$d3,$d6,$61
	dc.b	$ac,$8d,$39,$bc,$a5,$39,$bc,$a0,$eb,$d3,$f2,$8b
	dc.b	$fe,$5f,$33,$2f,$eb,$39,$d3,$c4,$39,$bc,$8f,$d3
	dc.b	$fe,$5f,$a9,$d3,$f5,$4f,$07,$da,$69,$07,$da,$c1
	dc.b	$07,$da,$c3,$07,$da,$c3,$07,$da,$c3,$07,$da,$c3
	dc.b	$07,$da,$c3,$37,$c2,$c3,$d3,$d1,$c3,$92,$87,$39
	dc.b	$f2,$42,$39,$7d,$8f,$39,$07,$b9,$71,$07,$b9,$c9
	dc.b	$07,$b9,$cb,$07,$b9,$cb,$07,$b9,$cb,$07,$b9,$cb
	dc.b	$07,$b9,$cb,$37,$a1,$cb,$a5,$08,$cb,$23,$f8,$39
	dc.b	$b7,$80,$70,$68,$8f,$57,$f8,$a2,$92,$fe,$43,$29
	dc.b	$92,$b6,$39,$f2,$43,$d4,$97,$b6,$39,$f2,$41,$86
	dc.b	$91,$b6,$39,$f2,$43,$a5,$d7,$c2,$39,$93,$9a,$39
	dc.b	$bc,$9f,$50,$33,$f9,$39,$f4,$47,$b9,$f2,$43,$9c
	dc.b	$b1,$a3,$89,$a7,$20,$eb,$90,$9a,$49,$42,$f9,$5b
	dc.b	$02,$f9,$79,$bd,$a7,$39,$b1,$a0,$81,$a6,$23,$e3
	dc.b	$93,$9a,$41,$42,$f9,$53,$02,$f9,$71,$bd,$a7,$39
	dc.b	$a7,$20,$39,$f6,$26,$99,$f6,$25,$99,$cf,$49,$39
	dc.b	$b8,$eb,$39,$c0,$4a,$29,$fe,$5e,$3f,$c3,$56,$39
	dc.b	$c7,$3a,$39,$d3,$86,$39,$91,$b6,$39,$f2,$43,$4d
	dc.b	$c6,$22,$39,$c2,$42,$39,$a5,$98,$39,$27,$fb,$39
	dc.b	$06,$d9,$93,$d2,$42,$d9,$06,$d9,$83,$eb,$d8,$d3
	dc.b	$27,$fb,$83,$fe,$5f,$bc,$06,$d9,$9b,$ad,$1a,$d1
	dc.b	$06,$d9,$8b,$ed,$d8,$db,$27,$fb,$8b,$fe,$5f,$3d
	dc.b	$06,$d9,$93,$ac,$1a,$d9,$06,$d9,$83,$eb,$d8,$d3
	dc.b	$27,$fb,$83,$fe,$5f,$bc,$06,$d9,$9b,$ad,$1a,$d1
	dc.b	$06,$d9,$8b,$ed,$d8,$db,$27,$fb,$8b,$fe,$5f,$3d
	dc.b	$06,$d9,$93,$ac,$1a,$d9,$06,$d9,$83,$eb,$d8,$d3
	dc.b	$27,$fb,$83,$fe,$5f,$bc,$06,$d9,$9b,$ad,$1a,$d1
	dc.b	$06,$d9,$8b,$ed,$d8,$db,$27,$fb,$8b,$fe,$5f,$3d
	dc.b	$06,$d9,$93,$ac,$1a,$d9,$06,$d9,$83,$eb,$d8,$d3
	dc.b	$27,$fb,$83,$fe,$5f,$bc,$06,$d9,$9b,$ad,$1a,$d1
	dc.b	$06,$d9,$8b,$ed,$d8,$db,$27,$fb,$8b,$fe,$5f,$3d
	dc.b	$06,$d9,$93,$ac,$1a,$d9,$06,$d9,$83,$eb,$d8,$d3
	dc.b	$27,$fb,$83,$fe,$5f,$bc,$06,$d9,$9b,$ad,$1a,$d1
	dc.b	$06,$d9,$8b,$ed,$d8,$db,$27,$fb,$8b,$fe,$5f,$3d
	dc.b	$d2,$42,$93,$ac,$1a,$d9,$c0,$42,$39,$ac,$c2,$39
	dc.b	$fe,$43,$ce,$c2,$76,$39,$cf,$46,$39,$c7,$b1,$39
	dc.b	$c3,$b1,$39,$cb,$46,$39,$c1,$b0,$39,$c9,$41,$39
	dc.b	$c6,$b3,$39,$c5,$68,$39,$bd,$9f,$39,$ac,$98,$39
	dc.b	$fe,$4c,$a3,$b6,$b2,$39,$f2,$42,$d1,$f5,$32,$bd
	dc.b	$f2,$43,$cf,$c3,$be,$39,$c7,$bb,$39,$cb,$49,$39
	dc.b	$d1,$7f,$39,$d7,$c2,$39,$d5,$be,$22,$f4,$48,$b9
	dc.b	$f2,$40,$1e,$f1,$bb,$e7,$d2,$42,$4c,$fc,$60,$23
	dc.b	$a4,$a3,$39,$f1,$bb,$ad,$d6,$3d,$7d,$d2,$42,$59
	dc.b	$f1,$bb,$bc,$a4,$23,$7c,$fc,$d0,$23,$f1,$bb,$f6
	dc.b	$f1,$b7,$87,$d2,$42,$4c,$fc,$60,$1c,$ac,$a7,$39
	dc.b	$f0,$47,$cd,$d6,$3d,$7d,$d2,$42,$59,$f0,$47,$dc
	dc.b	$ac,$27,$7c,$fc,$d0,$1c,$f1,$b7,$96,$d2,$0b,$39
	dc.b	$d2,$0f,$39,$f2,$42,$39,$fe,$43,$cf,$ea,$e6,$71
	dc.b	$bd,$8f,$8b,$3d,$59,$8f,$03,$eb,$e3,$08,$06,$e7
	dc.b	$ad,$26,$39,$f2,$42,$39,$f2,$42,$39,$f2,$42,$39
	dc.b	$f2,$42,$39,$f2,$42,$39,$f2,$42,$39,$f2,$42,$39
	dc.b	$f2,$42,$39,$f2,$42,$39,$f2,$42,$39,$f2,$42,$39
	dc.b	$f2,$42,$39,$9a,$b2,$39,$f2,$43,$85,$93,$dc,$39
	dc.b	$95,$dc,$39,$f7,$fc,$1d,$f7,$fc,$1c,$cb,$4d,$39
	dc.b	$f8,$a2,$b9,$b0,$e7,$39,$b1,$e6,$50,$a4,$e4,$f7
	dc.b	$96,$dd,$ef,$ee,$8b,$70,$d3,$de,$c2,$b1,$e1,$0f
	dc.b	$d3,$a6,$60,$d3,$df,$41,$c5,$5d,$13,$b0,$67,$0a
	dc.b	$a5,$0e,$1b,$b7,$9e,$40,$b5,$86,$39,$d1,$fe,$41
	dc.b	$d3,$46,$68,$96,$1d,$f7,$b1,$e3,$93,$d2,$0e,$41
	dc.b	$b4,$9e,$69,$e5,$e6,$ef,$9e,$e4,$9b,$b0,$9b,$69
	dc.b	$bf,$a3,$c1,$e6,$e3,$93,$b0,$e5,$99,$ad,$1b,$db
	dc.b	$b5,$93,$41,$3a,$3b,$69,$f6,$27,$99,$b9,$63,$d9
	dc.b	$a5,$a6,$fb,$b1,$a5,$03,$a4,$23,$69,$ef,$a3,$c1
	dc.b	$d3,$84,$f3,$b1,$e2,$d9,$ad,$23,$41,$b1,$e3,$0b
	dc.b	$d3,$a6,$c1,$ac,$1d,$d9,$b1,$e0,$03,$91,$dc,$0b
	dc.b	$a5,$25,$91,$ac,$15,$03,$fa,$0c,$16,$c9,$52,$6a
	dc.b	$a5,$25,$4f,$fc,$e4,$b8,$fe,$44,$83,$b6,$b6,$39
	dc.b	$f2,$c2,$c6,$b6,$7c,$39,$b6,$b6,$39,$f2,$40,$39
	dc.b	$b6,$5d,$39,$b0,$e5,$39,$b0,$32,$39,$f2,$43,$c5
	dc.b	$f2,$42,$35,$f8,$8f,$3c,$f2,$40,$bb,$f8,$20,$2e
	dc.b	$f2,$42,$35,$f2,$42,$39,$f2,$42,$39,$f2,$42,$39
	dc.b	$f2,$42,$39,$f2,$42,$39,$f2,$42,$39,$f6,$26,$99
	dc.b	$97,$b6,$39,$f2,$41,$ea,$f6,$27,$99,$f6,$23,$99
	dc.b	$8a,$49,$39,$ac,$9f,$39,$b7,$b6,$39,$f2,$c2,$39
	dc.b	$d3,$92,$5c,$fc,$51,$7d,$d3,$da,$39,$f8,$8e,$75
	dc.b	$f3,$02,$fd,$f2,$43,$59,$fe,$5f,$19,$d3,$c6,$39
	dc.b	$b4,$b6,$39,$e7,$17,$6f,$d2,$42,$e9,$d3,$c6,$39
	dc.b	$fe,$5c,$d9,$d3,$db,$39,$a4,$b6,$39,$f2,$42,$4e
	dc.b	$b4,$b6,$39,$f2,$47,$b9,$d2,$42,$eb,$d3,$d3,$39
	dc.b	$a4,$b6,$39,$f2,$42,$59,$b4,$b6,$39,$f2,$43,$39
	dc.b	$d2,$42,$eb,$d3,$d0,$39,$a4,$b6,$39,$f2,$43,$84
	dc.b	$b4,$b6,$39,$f2,$41,$39,$d2,$42,$eb,$d3,$d2,$39
	dc.b	$a4,$b6,$39,$f2,$42,$cb,$b4,$b6,$39,$f2,$47,$b9
	dc.b	$d2,$42,$eb,$d3,$d5,$39,$80,$b6,$39,$f2,$43,$39
	dc.b	$f6,$08,$2a,$f9,$b2,$b9,$f2,$48,$1b,$b5,$b6,$39
	dc.b	$f2,$42,$c6,$be,$9f,$39,$f0,$e1,$8f,$f0,$40,$e7
	dc.b	$d2,$42,$6d,$f0,$e1,$9d,$ad,$9f,$79,$f0,$40,$f5
	dc.b	$f0,$4b,$f4,$d2,$42,$03,$f3,$03,$b5,$f0,$4b,$b4
	dc.b	$ab,$9f,$39,$f0,$41,$81,$fe,$59,$05,$f0,$41,$91
	dc.b	$f0,$53,$e1,$fe,$59,$05,$f0,$53,$f1,$f0,$41,$b0
	dc.b	$ac,$9f,$39,$be,$9f,$39,$f8,$8e,$7e,$d2,$cd,$7f
	dc.b	$f0,$53,$d5,$d2,$42,$47,$f0,$4b,$d4,$be,$9f,$39
	dc.b	$f0,$e1,$bd,$be,$9f,$39,$f0,$4b,$9d,$f8,$86,$0e
	dc.b	$f2,$40,$d9,$f8,$23,$5e,$f6,$47,$1c,$be,$9f,$39
	dc.b	$f0,$e1,$cf,$f0,$40,$a7,$d2,$42,$6d,$f0,$e1,$dd
	dc.b	$ad,$9f,$79,$f0,$40,$b5,$f0,$5b,$f4,$d2,$42,$03
	dc.b	$f3,$03,$b5,$f0,$5b,$b4,$ab,$9f,$39,$f0,$41,$c1
	dc.b	$fe,$59,$05,$f0,$41,$d1,$f0,$63,$e1,$fe,$59,$05
	dc.b	$f0,$63,$f1,$f0,$41,$f0,$ac,$9f,$39,$be,$9f,$39
	dc.b	$f8,$8e,$7e,$d2,$cd,$7f,$f0,$63,$95,$d2,$42,$47
	dc.b	$f0,$5b,$94,$be,$9f,$39,$f0,$11,$dd,$be,$9f,$39
	dc.b	$f0,$11,$9d,$be,$9f,$39,$f8,$86,$0e,$f2,$48,$1a
	dc.b	$dc,$c2,$39,$f1,$9f,$8f,$d2,$42,$30,$d2,$42,$7d
	dc.b	$d2,$42,$65,$f0,$63,$d5,$f0,$5b,$d4,$d1,$7e,$39
	dc.b	$ac,$9f,$39,$d6,$c2,$39,$f0,$55,$f7,$c6,$a4,$79
	dc.b	$bc,$9f,$39,$f0,$5d,$b7,$be,$9f,$39,$bc,$2e,$39
	dc.b	$f0,$55,$9d,$bd,$9f,$39,$be,$9f,$39,$f0,$e1,$e6
	dc.b	$d2,$ac,$74,$fc,$68,$1c,$f8,$86,$3e,$f2,$41,$1e
	dc.b	$f8,$86,$3c,$f2,$41,$1e,$f8,$86,$1f,$f2,$41,$18
	dc.b	$d5,$c2,$1a,$f0,$45,$b5,$fe,$41,$1e,$f3,$02,$f9
	dc.b	$f2,$42,$6d,$b7,$b6,$39,$f2,$42,$46,$d2,$42,$5f
	dc.b	$f0,$45,$b5,$f0,$45,$9e,$d7,$c2,$39,$f8,$9a,$35
	dc.b	$f2,$41,$16,$f0,$5d,$dc,$f0,$65,$9c,$f0,$6d,$bc
	dc.b	$f0,$65,$bc,$bd,$9f,$39,$be,$9f,$48,$f3,$3d,$bf
	dc.b	$f3,$03,$b9,$f0,$6d,$9d,$d3,$df,$39,$f0,$5d,$c7
	dc.b	$f0,$65,$8d,$ff,$46,$39,$f0,$5d,$d7,$f0,$65,$9d
	dc.b	$f0,$4d,$df,$bd,$9f,$39,$f0,$6d,$a7,$f0,$65,$ad
	dc.b	$ff,$46,$39,$f0,$6d,$b7,$f0,$65,$bd,$f0,$65,$ff
	dc.b	$bc,$9f,$39,$fe,$48,$1d,$d6,$bd,$39,$b7,$b6,$39
	dc.b	$f2,$c2,$39,$bc,$9f,$39,$d2,$8d,$68,$f4,$5e,$b9
	dc.b	$f2,$41,$69,$d2,$42,$7f,$fe,$5f,$a8,$ae,$1a,$77
	dc.b	$bc,$9f,$d9,$af,$1a,$60,$aa,$1a,$68,$d2,$42,$7f
	dc.b	$fa,$b6,$bb,$f2,$42,$34,$ae,$22,$39,$f2,$42,$35
	dc.b	$f2,$42,$39,$b6,$50,$39,$d6,$be,$39,$b6,$32,$39
	dc.b	$f2,$42,$c2,$be,$32,$39,$f2,$42,$cc,$fe,$41,$a4
	dc.b	$b6,$50,$39,$d6,$be,$39,$b6,$32,$39,$f2,$43,$3f
	dc.b	$be,$32,$39,$f2,$43,$39,$fe,$41,$a4,$b6,$50,$39
	dc.b	$d6,$be,$39,$b6,$32,$39,$f2,$43,$28,$be,$32,$39
	dc.b	$f2,$43,$32,$fe,$41,$a4,$b6,$50,$39,$d6,$be,$39
	dc.b	$b6,$32,$39,$f2,$43,$25,$be,$32,$39,$f2,$43,$2f
	dc.b	$fe,$41,$a4,$b6,$50,$39,$d6,$be,$39,$b6,$32,$39
	dc.b	$f2,$43,$1e,$be,$32,$39,$f2,$43,$18,$fe,$41,$a4
	dc.b	$b6,$50,$39,$d6,$be,$39,$b6,$32,$39,$f2,$43,$0b
	dc.b	$be,$32,$39,$f2,$43,$15,$fe,$41,$a4,$b6,$50,$39
	dc.b	$d6,$be,$39,$b6,$32,$39,$f2,$43,$04,$be,$32,$39
	dc.b	$f2,$43,$0e,$fe,$41,$a4,$b6,$50,$39,$d6,$be,$39
	dc.b	$b6,$32,$39,$f2,$43,$71,$be,$32,$39,$f2,$43,$7b
	dc.b	$fe,$41,$a4,$b6,$50,$39,$d6,$be,$39,$b6,$32,$39
	dc.b	$f2,$43,$6a,$be,$32,$39,$f2,$43,$74,$fe,$41,$a4
	dc.b	$b6,$50,$39,$d6,$be,$39,$b6,$32,$39,$f2,$43,$67
	dc.b	$be,$32,$39,$f2,$43,$61,$fe,$41,$a4,$b6,$b6,$39
	dc.b	$fe,$40,$3a,$f5,$32,$bd,$f2,$43,$cf,$b6,$d0,$39
	dc.b	$f2,$42,$3d,$b8,$b2,$39,$f2,$43,$ce,$c2,$b6,$25
	dc.b	$fe,$5e,$b6,$ca,$49,$29,$d1,$5b,$39,$a4,$32,$39
	dc.b	$f2,$43,$ce,$d1,$58,$39,$d1,$59,$39,$d1,$5f,$39
	dc.b	$d1,$5d,$39,$c3,$bb,$39,$c0,$b0,$39,$c6,$a4,$39
	dc.b	$c7,$b6,$39,$c5,$b4,$39,$b5,$b6,$39,$85,$48,$04
	dc.b	$b7,$b6,$39,$fa,$b7,$fa,$22,$a2,$39,$f3,$65,$b5
	dc.b	$be,$9e,$39,$f3,$64,$bb,$c1,$b5,$60,$f4,$48,$b9
	dc.b	$f2,$41,$f1,$be,$88,$03,$d3,$c6,$79,$f3,$64,$8c
	dc.b	$ea,$4b,$39,$61,$6a,$22,$22,$a2,$65,$f3,$65,$b5
	dc.b	$be,$9e,$12,$f3,$64,$bb,$af,$09,$60,$b6,$b6,$39
	dc.b	$f2,$41,$c6,$b6,$51,$39,$fe,$44,$a2,$b6,$50,$39
	dc.b	$be,$b2,$39,$f2,$41,$ec,$9c,$b2,$39,$f2,$41,$ea
	dc.b	$f8,$86,$18,$f2,$41,$e2,$f8,$86,$19,$f2,$41,$d9
	dc.b	$be,$b2,$39,$f2,$41,$ed,$f5,$24,$bd,$f8,$b2,$b9
	dc.b	$f2,$41,$da,$be,$b2,$39,$f2,$41,$ed,$be,$24,$39
	dc.b	$f8,$b2,$b9,$f2,$41,$da,$be,$b2,$39,$f2,$41,$ed
	dc.b	$b6,$24,$39,$8a,$49,$39,$b6,$d0,$39,$d1,$94,$39
	dc.b	$fa,$b6,$bb,$f2,$42,$34

; ---- DSP program, audio_core ----
	org	$11d536
	dc.b	$9c,$b2,$39,$f2,$41,$ea,$f2,$42,$39,$f8,$94,$09
	dc.b	$f2,$41,$d6,$f2,$42,$3d,$94,$b6,$39,$f0,$42,$39
	dc.b	$f2,$42,$3d,$b0,$8b,$2a,$91,$a3,$39,$ba,$25,$39
	dc.b	$9a,$9b,$39,$b8,$a1,$39,$d0,$75,$59,$d2,$42,$71
	dc.b	$b8,$21,$39,$f8,$a2,$b9

; ---- DSP_P_FILTER_CHAIN_PARTS ----
	org	DSP_P_FILTER_CHAIN_PARTS
	; DSP HDI08 record: P-memory write, length 94 words, destination $00051a.
	DSP_HOST_WORD	DSP_HOST_CMD_P_WRITE
	DSP_HOST_WORD	94
	DSP_HOST_WORD	DSP_P_FILTER_CHAIN_PARTS_DEST

; ---- DSP program, operators ----
	org	$11d575
	dc.b	$97,$ea,$39,$c1,$af,$39,$c3,$b1,$39,$c0,$42,$39
	dc.b	$9e,$9f,$39,$0e,$f9,$39,$07,$f9,$39,$cf,$46,$8d
	dc.b	$b6,$a6,$39,$c9,$41,$ef,$fe,$5f,$29,$c2,$76,$1a
	dc.b	$cb,$46,$39,$d3,$c4,$39,$07,$f9,$d3,$d3,$06,$9d
	dc.b	$ed,$d9,$cb,$07,$f9,$83,$fe,$5c,$40,$b5,$6a,$39
	dc.b	$ea,$9f,$39,$c7,$b1,$e5,$ac,$98,$24,$be,$c8,$39
	dc.b	$c5,$68,$11,$bd,$9f,$39,$e6,$e2,$71,$bc,$a2,$68
	dc.b	$a5,$19,$50,$ea,$e6,$61,$bd,$8f,$8b,$3d,$5a,$8f
	dc.b	$03,$eb,$e3,$08,$06,$e7,$ad,$26,$39,$93,$b6,$39
	dc.b	$f2,$4c,$b9,$ff,$47,$6e,$d1,$ac,$39,$f3,$1a,$b9
	dc.b	$c2,$a4,$39,$a6,$1a,$39,$93,$22,$39,$f4,$48,$b9
	dc.b	$f2,$47,$76,$96,$b6,$39,$f2,$47,$59,$cf,$5a,$39
	dc.b	$ff,$47,$6e,$d0,$16,$39,$d1,$bf,$39,$ff,$47,$6e
	dc.b	$f2,$42,$39,$f2,$42,$39,$f5,$a6,$bd,$96,$b6,$39
	dc.b	$f2,$40,$02,$cf,$40,$39,$ff,$47,$6e,$f5,$1b,$bd
	dc.b	$cf,$44,$39,$f4,$9f,$39,$f2,$47,$63,$f5,$9e,$bc
	dc.b	$f5,$1b,$bc,$f2,$42,$35,$f2,$42,$39,$f2,$42,$39
	dc.b	$f2,$42,$39,$f2,$42,$39,$fe,$5e,$3d,$7d,$c3,$39
	dc.b	$0a,$63,$49,$41,$ef,$3b,$35,$bb,$ef,$f3,$64,$93
	dc.b	$d2,$1b,$2d,$41,$bb,$ee,$d2,$09,$13,$eb,$e1,$13
	dc.b	$f3,$64,$be,$26,$f7,$39,$08,$61,$e7,$bd,$a7,$9b
	dc.b	$b7,$97,$25,$e0,$27,$e6,$ac,$99,$39,$ec,$c9,$49
	dc.b	$06,$f7,$d3,$64,$b7,$99,$9e,$a1,$db,$b6,$93,$39
	dc.b	$7c,$6f,$db,$a5,$93,$39

; ---- DSP_P_FILTER1_24DB_BP ----
	org	DSP_P_FILTER1_24DB_BP
	; DSP HDI08 record: P-memory write, length 24 words, destination $000578.
	DSP_HOST_WORD	DSP_HOST_CMD_P_WRITE
	DSP_HOST_WORD	24
	DSP_HOST_WORD	DSP_P_FILTER1_24DB_BP_DEST

; ---- DSP program, operators ----
	org	$11d698
	dc.b	$fe,$5e,$3d,$7d,$c3,$39,$0a,$63,$49,$45,$ef,$3b
	dc.b	$31,$bb,$df,$f3,$64,$9b,$bd,$a7,$2d,$ad,$1d,$de
	dc.b	$35,$e7,$39,$ea,$db,$41,$f3,$64,$bc,$51,$f3,$39
	dc.b	$19,$6b,$1b,$16,$f3,$93,$d2,$09,$2d,$d2,$09,$ef
	dc.b	$e0,$cb,$ee,$7d,$bf,$39,$e2,$d3,$e9,$06,$f7,$d3
	dc.b	$9e,$93,$db,$d2,$09,$39,$4c,$2f,$db,$a5,$93,$39

; ---- DSP_P_FILTER1_12DB_BP ----
	org	DSP_P_FILTER1_12DB_BP
	; DSP HDI08 record: P-memory write, length 24 words, destination $000590.
	DSP_HOST_WORD	DSP_HOST_CMD_P_WRITE
	DSP_HOST_WORD	24
	DSP_HOST_WORD	DSP_P_FILTER1_12DB_BP_DEST

; ---- DSP program, operators ----
	org	$11d6e9
	dc.b	$fe,$5e,$3d,$7d,$c3,$39,$0a,$63,$49,$41,$e7,$3b
	dc.b	$35,$ab,$ef,$f3,$64,$93,$d2,$0b,$2d,$9e,$93,$ee
	dc.b	$d2,$09,$39,$ea,$c9,$39,$f3,$64,$b7,$d2,$11,$39
	dc.b	$0a,$67,$1b,$45,$b9,$39,$e3,$d9,$39,$21,$f3,$f9
	dc.b	$bd,$9f,$db,$d2,$1f,$41,$ac,$13,$db,$6d,$b7,$39
	dc.b	$f2,$42,$39,$f2,$42,$39,$f2,$42,$39,$f2,$42,$39

; ---- DSP_P_FILTER1_12DB_HP ----
	org	DSP_P_FILTER1_12DB_HP
	; DSP HDI08 record: P-memory write, length 24 words, destination $0005a8.
	DSP_HOST_WORD	DSP_HOST_CMD_P_WRITE
	DSP_HOST_WORD	24
	DSP_HOST_WORD	DSP_P_FILTER1_12DB_HP_DEST

; ---- DSP program, operators ----
	org	$11d73a
	dc.b	$fe,$5e,$3d,$7d,$c3,$39,$0a,$63,$49,$45,$ef,$3b
	dc.b	$31,$bb,$df,$f3,$64,$9b,$d2,$09,$2d,$ad,$1d,$de
	dc.b	$1f,$f1,$39,$e6,$cf,$39,$d2,$09,$1b,$9e,$97,$1b
	dc.b	$f3,$64,$9c,$e2,$c9,$39,$0e,$63,$d9,$ad,$8b,$eb
	dc.b	$d2,$19,$41,$40,$b7,$eb,$4d,$f7,$39,$f2,$42,$39
	dc.b	$f2,$42,$39,$f2,$42,$39,$f2,$42,$39,$f2,$42,$39

; ---- DSP_P_FILTER1_SIN_X_LP ----
	org	DSP_P_FILTER1_SIN_X_LP
	; DSP HDI08 record: P-memory write, length 24 words, destination $0005c0.
	DSP_HOST_WORD	DSP_HOST_CMD_P_WRITE
	DSP_HOST_WORD	24
	DSP_HOST_WORD	DSP_P_FILTER1_SIN_X_LP_DEST

; ---- DSP program, operators ----
	org	$11d78b
	dc.b	$fe,$5e,$3d,$ad,$26,$39,$fe,$5f,$3d,$d2,$19,$39
	dc.b	$d3,$87,$1f,$0e,$f9,$39,$d3,$86,$58,$d2,$09,$9f
	dc.b	$71,$f7,$39,$a4,$1b,$49,$35,$ab,$3b,$f3,$64,$93
	dc.b	$d2,$0b,$ef,$45,$b9,$2d,$9e,$93,$ee,$12,$ff,$13
	dc.b	$eb,$e7,$13,$f3,$64,$b5,$e1,$d9,$39,$2b,$27,$f9
	dc.b	$ad,$8f,$db,$b6,$91,$41,$ac,$21,$db,$4d,$f9,$39

; ---- DSP_P_FILTER1_LP_SHAPER ----
	org	$11d7d6
	DSP_HOST_WORD	24
	DSP_HOST_WORD	DSP_P_FILTER1_LP_SHAPER_DEST

; ---- DSP program, operators ----
	org	$11d7dc
	dc.b	$fe,$5e,$3d,$7d,$c3,$39,$3a,$23,$49,$65,$e5,$3b
	dc.b	$bb,$89,$6d,$02,$e1,$d3,$d2,$0b,$ef,$d3,$f6,$ef
	dc.b	$df,$42,$39,$eb,$cf,$13,$06,$e7,$49,$bd,$9e,$cb
	dc.b	$d3,$66,$40,$3b,$41,$f7,$e0,$a5,$f2,$fe,$5e,$bc
	dc.b	$9e,$a3,$9b,$e9,$89,$79,$37,$f1,$39,$44,$a9,$99
	dc.b	$b6,$93,$db,$d2,$19,$41,$ac,$19,$db,$4d,$f3,$39

; ---- DSP_P_FILTER1_DUAL_LP_BP ----
	org	DSP_P_FILTER1_DUAL_LP_BP
	; DSP HDI08 record: P-memory write, length 24 words, destination $0005f0.
	DSP_HOST_WORD	DSP_HOST_CMD_P_WRITE
	DSP_HOST_WORD	24
	DSP_HOST_WORD	DSP_P_FILTER1_DUAL_LP_BP_DEST

; ---- DSP program, operators ----
	org	$11d82d
	dc.b	$23,$af,$39,$75,$d9,$f1,$fe,$5f,$b4,$fe,$5e,$3d
	dc.b	$e9,$a5,$39,$bd,$89,$93,$ea,$5b,$2d,$d2,$09,$cf
	dc.b	$45,$bb,$39,$ef,$db,$39,$00,$e3,$f3,$bd,$93,$9b
	dc.b	$1f,$63,$f5,$ac,$27,$25,$30,$fb,$61,$9e,$91,$79
	dc.b	$fe,$5e,$3d,$ec,$d3,$39,$e6,$d7,$d3,$02,$b7,$d9
	dc.b	$2d,$6f,$eb,$d2,$1f,$41,$70,$e1,$eb,$4d,$f7,$39

; ---- DSP_P_FILTER1_FM ----
	org	DSP_P_FILTER1_FM
	; DSP HDI08 record: P-memory write, length 24 words, destination $000608.
	DSP_HOST_WORD	DSP_HOST_CMD_P_WRITE
	DSP_HOST_WORD	24
	DSP_HOST_WORD	DSP_P_FILTER1_FM_DEST

; ---- DSP program, operators ----
	org	$11d87e
	dc.b	$26,$b7,$1b,$71,$c1,$c1,$fe,$5f,$b2,$d2,$13,$1b
	dc.b	$96,$8b,$51,$d2,$69,$22,$bd,$9b,$0b,$ed,$a5,$ff
	dc.b	$bd,$a6,$93,$d2,$0b,$2d,$ad,$1d,$13,$e2,$9b,$89
	dc.b	$9e,$93,$13,$68,$e1,$39,$e1,$df,$9b,$35,$bf,$39
	dc.b	$2b,$79,$c9,$d2,$17,$eb,$d2,$09,$41,$50,$f7,$eb
	dc.b	$6d,$b7,$39,$f2,$42,$39,$f2,$42,$39,$f2,$42,$39

; ---- DSP_P_FILTER1_SAMPLE_HOLD ----
	org	DSP_P_FILTER1_SAMPLE_HOLD
	; DSP HDI08 record: P-memory write, length 24 words, destination $000620.
	DSP_HOST_WORD	DSP_HOST_CMD_P_WRITE
	DSP_HOST_WORD	24
	DSP_HOST_WORD	DSP_P_FILTER1_SAMPLE_HOLD_DEST

; ---- DSP program, operators ----
	org	$11d8cf
	dc.b	$bd,$99,$1b,$75,$c9,$39,$31,$e5,$1b,$d2,$1f,$45
	dc.b	$f0,$72,$59,$b7,$97,$77,$22,$bf,$39,$af,$23,$39
	dc.b	$39,$2b,$df,$d2,$09,$93,$9e,$91,$2d,$75,$bb,$13
	dc.b	$eb,$e7,$13,$bc,$99,$fb,$e1,$db,$39,$0b,$67,$f9
	dc.b	$21,$f1,$db,$d2,$1d,$41,$ac,$21,$db,$4d,$f9,$39
	dc.b	$f2,$42,$39,$f2,$42,$39,$f2,$42,$39,$f2,$42,$39

; ---- DSP_P_FILTER1_24DB_NOTCH ----
	org	$11d91a
	DSP_HOST_WORD	24
	DSP_HOST_WORD	DSP_P_FILTER1_24DB_NOTCH_DEST

; ---- DSP program, operators ----
	org	$11d920
	dc.b	$d2,$1b,$1b,$71,$db,$1b,$35,$bb,$1b,$f3,$64,$9b
	dc.b	$bc,$9f,$2d,$d2,$09,$df,$45,$bb,$de,$bd,$a3,$39
	dc.b	$ee,$cf,$29,$f3,$64,$9c,$b6,$97,$cf,$3d,$69,$cf
	dc.b	$d2,$13,$93,$e7,$d9,$2d,$5d,$f3,$39,$e7,$89,$c9
	dc.b	$9e,$91,$93,$06,$b7,$39,$2d,$6f,$db,$d2,$1f,$41
	dc.b	$70,$e1,$db,$4d,$f7,$39,$f2,$42,$39

; ---- DSP_P_FILTER1_12DB_NOTCH ----
	org	DSP_P_FILTER1_12DB_NOTCH
	; DSP HDI08 record: P-memory write, length 24 words, destination $000650.
	DSP_HOST_WORD	DSP_HOST_CMD_P_WRITE
	DSP_HOST_WORD	24
	DSP_HOST_WORD	DSP_P_FILTER1_12DB_NOTCH_DEST

; ---- DSP program, operators ----
	org	$11d971
	dc.b	$d2,$1b,$1b,$75,$db,$39,$02,$eb,$1b,$ad,$a5,$ef
	dc.b	$f3,$64,$93,$d2,$09,$2d,$bd,$93,$ee,$41,$b3,$39
	dc.b	$ee,$c9,$29,$fe,$5e,$3d,$f3,$64,$97,$e6,$cb,$39
	dc.b	$0e,$67,$e9,$21,$e3,$39,$9e,$93,$db,$d2,$09,$41
	dc.b	$ac,$19,$db,$4d,$f3,$39,$f2,$42,$39,$f2,$42,$39
	dc.b	$f2,$42,$39,$f2,$42,$39,$f2,$42,$39,$f2,$42,$39

; ---- DSP_P_FILTER1_12DB_BAND_STOP ----
	org	DSP_P_FILTER1_12DB_BAND_STOP
	; DSP HDI08 record: P-memory write, length 157 words, destination $000668.
	DSP_HOST_WORD	DSP_HOST_CMD_P_WRITE
	DSP_HOST_WORD	157
	DSP_HOST_WORD	DSP_P_FILTER1_12DB_BAND_STOP_DEST

; ---- DSP program, operators ----
	org	$11d9c2
	dc.b	$22,$bf,$39,$75,$d9,$e1,$fe,$5f,$ae,$fe,$5e,$3d
	dc.b	$e9,$a5,$39,$eb,$4b,$93,$bc,$a1,$2d,$45,$a1,$df
	dc.b	$bc,$89,$39,$ea,$d7,$d5,$d2,$1b,$eb,$23,$bf,$41
	dc.b	$38,$7f,$39,$9e,$91,$9b,$b7,$a3,$25,$ac,$13,$69

; ---- DSP program, operators ----
	org	$11d9f5
	dc.b	$ec,$d7,$39,$e2,$99,$e3,$b7,$93,$99,$2d,$6b,$db
	dc.b	$b6,$91,$41,$ac,$21,$db,$4d,$f9,$39,$f2,$42,$39
	dc.b	$c2,$4a,$39,$96,$b6,$39,$f2,$43,$d4,$b7,$b6,$39
	dc.b	$a7,$17,$6c,$d5,$c6,$22,$ae,$c8,$39,$c0,$45,$39
	dc.b	$b6,$9a,$39,$f4,$48,$b9,$f2,$44,$b6,$0d,$58,$1a
	dc.b	$d2,$62,$07,$b6,$9a,$93,$d2,$62,$4a,$a5,$20,$39
	dc.b	$a5,$d1,$39,$ae,$48,$12,$fc,$41,$9a,$a7,$51,$39
	dc.b	$f2,$42,$39,$f2,$42,$39,$f2,$42,$39,$f2,$42,$39
	dc.b	$f2,$42,$39,$f2,$42,$39,$f2,$42,$39,$f2,$42,$39
	dc.b	$f2,$42,$39,$f2,$42,$39,$f2,$42,$39,$f2,$42,$39
	dc.b	$f2,$42,$39,$f2,$42,$39,$f2,$42,$39,$f2,$42,$39
	dc.b	$f2,$42,$39,$f2,$42,$39,$f2,$42,$39,$f2,$42,$39
	dc.b	$f2,$42,$39,$f2,$42,$39

; ---- DSP program, operators ----
	org	$11da91
	dc.b	$f2,$41,$ea

; ---- DSP program, operators ----
	org	$11da9a
	dc.b	$ff,$40,$b0

; ---- DSP program, operators ----
	org	$11dab8
	dc.b	$ac,$d7,$39,$f2,$42,$33,$ac,$57,$39,$fc,$34,$ac
	dc.b	$c2,$62,$39,$9a,$57,$39,$fe,$44,$a3,$f2,$42,$39
	dc.b	$f2,$42,$39,$f2,$42,$39,$f2,$42,$39,$f2,$42,$39
	dc.b	$f2,$42,$39

; ---- DSP_P_EFFECT_KERNELS ----
	org	$11db9c
	DSP_HOST_WORD	DSP_P_EFFECT_KERNELS_WORDS

; ---- DSP program, effect_kernels ----
	org	$11dba2
	dc.b	$f0,$5b,$8e,$ff,$44,$f8,$f6,$43,$4a,$f0,$63,$e6
	dc.b	$ff,$4d,$da,$f0,$4b,$f7,$f0,$6b,$a6,$ff,$4d,$da
	dc.b	$06,$fd,$39,$03,$fd,$39,$00,$fd,$91,$d3,$a6,$79
	dc.b	$b7,$93,$39,$bb,$b9,$39,$d2,$1d,$c3,$d3,$c7,$39
	dc.b	$96,$a5,$58,$d3,$fe,$1f,$d3,$ff,$0f,$9f,$9d,$02
	dc.b	$e7,$53,$13,$d2,$0e,$cd,$17,$c3,$5d,$d3,$64,$d1
	dc.b	$ac,$13,$89,$ef,$86,$22,$d2,$0f,$8f,$bd,$9f,$49
	dc.b	$bb,$0b,$85,$bd,$87,$41,$b4,$9d,$83,$bd,$a5,$39
	dc.b	$d3,$85,$f9,$d3,$a6,$70,$9a,$a3,$83,$91,$9b,$39
	dc.b	$ad,$26,$e1,$b4,$a5,$51,$b1,$95,$8b,$ad,$27,$f1
	dc.b	$b1,$a1,$d3,$d2,$15,$61,$9f,$25,$49,$96,$25,$39
	dc.b	$b8,$21,$39,$d0,$75,$39,$f8,$a2,$b9,$ff,$44,$ec
	dc.b	$b8,$9d,$39,$d7,$43,$1b,$b6,$9b,$33,$bc,$9b,$2c
	dc.b	$b5,$9d,$17,$bc,$93,$89,$d2,$42,$24,$d2,$42,$2a
	dc.b	$ed,$53,$39,$b1,$9d,$81,$fe,$5f,$b2,$bc,$9d,$55
	dc.b	$d2,$69,$22,$37,$f5,$41,$ba,$0b,$d9,$e5,$dd,$40
	dc.b	$97,$a3,$cb,$9a,$9b,$39,$ea,$5d,$78,$b5,$9d,$39
	dc.b	$b0,$9d,$39,$d2,$42,$cf,$b0,$95,$7d,$d2,$42,$c7
	dc.b	$eb,$e5,$75,$d2,$42,$8b,$d3,$a5,$50,$eb,$65,$83
	dc.b	$bf,$9d,$89,$d3,$a7,$59,$a5,$15,$d1,$e0,$1d,$71
	dc.b	$ad,$1d,$39,$a4,$a7,$39,$bc,$a5,$39,$be,$a7,$ef
	dc.b	$d3,$a6,$70,$b6,$a5,$e7,$d0,$75,$ff,$d2,$42,$97
	dc.b	$b8,$27,$39,$f8,$a2,$b9,$f0,$5b,$8f,$ff,$44,$ef
	dc.b	$b8,$9d,$39,$b0,$9d,$29,$b5,$9d,$1b,$b4,$95,$22
	dc.b	$d3,$85,$f9,$bb,$0b,$cb,$97,$93,$39,$eb,$5d,$39
	dc.b	$be,$9d,$81,$fe,$5f,$ac,$9e,$9d,$39,$ef,$9d,$39
	dc.b	$f3,$40,$c1,$d2,$1d,$39,$e4,$dd,$39,$be,$9e,$e9
	dc.b	$be,$9e,$91,$bc,$9e,$39,$e6,$dd,$d9,$b4,$9d,$83
	dc.b	$be,$9e,$93,$be,$9e,$9b,$bc,$a6,$eb,$03,$e5,$03
	dc.b	$9a,$9b,$eb,$b4,$a7,$2b,$f2,$42,$39,$a4,$15,$1b
	dc.b	$b6,$15,$39,$ee,$55,$68,$ad,$a7,$8b,$b7,$25,$83
	dc.b	$d0,$75,$39,$b8,$27,$39,$f8,$a2,$b9,$f0,$5b,$ae
	dc.b	$ff,$44,$f8,$f6,$43,$fa,$f0,$4b,$a6,$ff,$4d,$da
	dc.b	$f7,$b6,$1d,$f2,$3d,$c6,$f6,$43,$4b,$f6,$43,$29
	dc.b	$f6,$43,$1e,$9e,$a2,$39,$bd,$9d,$39,$b0,$9d,$39
	dc.b	$b7,$a5,$c1,$b5,$a3,$93,$a5,$1d,$39,$fe,$5e,$b0
	dc.b	$d3,$ed,$39,$ff,$44,$de,$b6,$a7,$39,$d2,$15,$79
	dc.b	$3b,$67,$39,$a5,$9d,$39,$fe,$5e,$b0,$d3,$e6,$39
	dc.b	$bb,$b9,$39,$d2,$42,$71,$ff,$44,$de,$be,$a7,$39
	dc.b	$9e,$22,$79,$f6,$26,$9c,$ac,$27,$39,$fe,$44,$db
	dc.b	$f0,$5b,$ee,$ff,$44,$f8,$f6,$43,$fa,$f0,$63,$e6
	dc.b	$ff,$4d,$da,$f6,$43,$2b,$b8,$9d,$39,$96,$9d,$29
	dc.b	$b0,$9d,$1b,$b1,$9d,$39,$b6,$a5,$f1,$d2,$42,$e3
	dc.b	$f7,$b6,$1d,$f2,$3d,$c6,$a5,$1d,$39,$fe,$5e,$b0
	dc.b	$d3,$fe,$13,$d3,$f9,$39,$d2,$0e,$39,$be,$86,$39
	dc.b	$f0,$63,$af,$b5,$9d,$70,$d2,$42,$97,$d2,$42,$d3
	dc.b	$d3,$a4,$39,$f0,$63,$b6,$bb,$b9,$8b,$d1,$27,$39
	dc.b	$ac,$26,$51,$d3,$fe,$02,$d2,$0e,$13,$d3,$67,$39
	dc.b	$bd,$9e,$39,$ac,$96,$39,$d2,$06,$4d,$d3,$84,$40
	dc.b	$b1,$9d,$d3,$d3,$a7,$f9,$b5,$a5,$d1,$b0,$a3,$39
	dc.b	$d2,$16,$cb,$96,$20,$f3,$fe,$44,$e4,$f6,$43,$fa
	dc.b	$f0,$63,$e6,$ff,$4d,$da,$f0,$53,$b7,$bd,$9d,$39
	dc.b	$b0,$9d,$39,$b0,$9d,$91,$32,$bb,$93,$f7,$b6,$1d
	dc.b	$f2,$3d,$c6,$55,$fd,$13,$d2,$42,$68,$ee,$a5,$59
	dc.b	$b7,$9d,$50,$d3,$c7,$d3,$96,$95,$58,$d3,$fe,$1f
	dc.b	$d2,$15,$0f,$97,$ab,$02,$e6,$5d,$13,$d2,$0e,$dd
	dc.b	$d3,$67,$5d,$bc,$96,$39,$bc,$86,$d1,$ac,$1d,$d7
	dc.b	$bf,$a5,$61,$96,$1d,$99,$e4,$dd,$cb,$f0,$63,$ae
	dc.b	$d2,$42,$87,$f0,$63,$8d,$d2,$42,$f3,$d3,$a6,$39
	dc.b	$f0,$63,$9d,$b0,$a5,$9b,$ac,$26,$39,$b1,$a3,$d9
	dc.b	$d2,$42,$30,$d2,$42,$eb,$d2,$42,$f3,$fe,$44,$e4
	dc.b	$ff,$44,$ec,$f6,$43,$89,$f0,$63,$8d,$90,$a2,$39
	dc.b	$d0,$b1,$39,$b8,$a0,$39,$d3,$a4,$39,$d2,$42,$ea
	dc.b	$d3,$85,$39,$d2,$42,$f6,$f7,$b6,$1d,$f2,$3d,$c6
	dc.b	$b8,$20,$39,$23,$fd,$39,$bb,$9d,$39,$97,$93,$39
	dc.b	$ba,$a3,$39,$d2,$42,$25,$fe,$5e,$aa,$b7,$9d,$29
	dc.b	$b1,$95,$c1,$b2,$13,$0a,$d2,$13,$93,$d3,$de,$1b
	dc.b	$ed,$a5,$39,$d3,$46,$87,$ac,$a5,$c3,$b1,$a3,$39
	dc.b	$bf,$1d,$cb,$ed,$9d,$8f,$b1,$95,$39,$bf,$1d,$c3
	dc.b	$e4,$a3,$87,$bf,$13,$39,$d2,$13,$39,$b1,$9b,$39
	dc.b	$ad,$1d,$8f,$a5,$9d,$cb,$b1,$a5,$39,$b4,$9d,$a3
	dc.b	$9e,$93,$a3,$fe,$5e,$b2,$54,$f5,$39,$ec,$e5,$39
	dc.b	$ac,$a5,$87,$bd,$9d,$cb,$d2,$06,$c7,$bc,$95,$8f
	dc.b	$bc,$9e,$61,$bf,$9e,$39,$b9,$25,$e9,$bf,$9e,$91
	dc.b	$bc,$8e,$9f,$d2,$42,$59,$b0,$95,$e7,$d3,$84,$61
	dc.b	$d2,$15,$d9,$d3,$a4,$e1,$d2,$42,$d3,$b1,$a3,$ef
	dc.b	$ad,$23,$61,$a4,$1b,$49,$f6,$41,$e9,$f0,$61,$af
	dc.b	$ef,$a2,$39,$d2,$42,$d7,$d3,$86,$83,$ad,$22,$ef
	dc.b	$b5,$a2,$39,$bd,$9b,$8b,$a4,$22,$41,$bd,$a5,$39
	dc.b	$ad,$16,$49,$b1,$a0,$39,$ac,$26,$39,$9e,$23,$fd
	dc.b	$d2,$42,$df,$d0,$33,$c5,$b0,$a1,$e7,$d2,$42,$59
	dc.b	$d2,$42,$71,$fe,$44,$e4,$ff,$44,$ec,$f6,$43,$fa
	dc.b	$f0,$6b,$e6,$ff,$4d,$da,$f0,$63,$b5,$07,$fd,$39
	dc.b	$f7,$a3,$1d,$9e,$9d,$39,$86,$9d,$39,$ac,$9d,$39
	dc.b	$b6,$9d,$39,$d2,$1e,$91,$9e,$1b,$f3,$d2,$1b,$39
	dc.b	$bc,$9b,$39,$17,$fd,$39,$33,$a3,$83,$f3,$4b,$df
	dc.b	$ad,$06,$79,$a5,$95,$39,$58,$fd,$41,$be,$96,$39
	dc.b	$a7,$1d,$39,$86,$9d,$39,$ec,$d5,$39,$d2,$69,$07
	dc.b	$f3,$48,$cf,$3f,$7d,$60,$bf,$95,$17,$f3,$48,$ca
	dc.b	$bf,$a5,$39,$ad,$15,$39,$d2,$15,$70,$a4,$25,$f7
	dc.b	$fe,$5e,$29,$f0,$5b,$ad,$d2,$42,$eb,$bc,$8e,$0a
	dc.b	$be,$9e,$1b,$bc,$a6,$83,$b2,$13,$f9,$d2,$42,$69
	dc.b	$d2,$13,$8f,$d3,$a5,$39,$d3,$86,$2a,$b1,$a3,$c7
	dc.b	$d2,$15,$99,$97,$ab,$29,$d2,$42,$41,$d3,$85,$21
	dc.b	$b0,$a7,$9b,$bc,$a5,$69,$d2,$42,$51,$d2,$42,$79
	dc.b	$f0,$63,$ec,$b9,$27,$39,$d2,$42,$48,$d2,$42,$cf
	dc.b	$d2,$42,$db,$f6,$26,$9c,$ac,$25,$39,$fe,$44,$db
	dc.b	$d0,$b1,$39,$f6,$43,$5b,$d2,$1d,$39,$d2,$0b,$39
	dc.b	$97,$93,$39,$bb,$93,$39,$ba,$9d,$39,$12,$e5,$2d
	dc.b	$fe,$5e,$2b,$34,$bb,$21,$be,$a5,$9b,$d2,$1b,$9f
	dc.b	$b3,$13,$39,$e0,$1d,$39,$d2,$1d,$e3,$b1,$a5,$39
	dc.b	$d3,$fe,$02,$ac,$9d,$13,$9e,$a5,$cb,$d3,$64,$df
	dc.b	$f7,$95,$1d,$ac,$15,$39,$03,$f5,$39,$bb,$93,$39
	dc.b	$d2,$06,$39,$bf,$9d,$39,$bf,$9e,$c7,$bf,$8e,$d9
	dc.b	$d3,$fe,$df,$d2,$1d,$59,$b1,$a0,$39,$d3,$87,$39
	dc.b	$d2,$06,$df,$d2,$42,$8b,$d2,$42,$02,$a4,$18,$39
	dc.b	$e7,$60,$13,$06,$a1,$39,$d3,$67,$91,$bc,$9e,$83
	dc.b	$bd,$a1,$39,$be,$8e,$f3,$bc,$93,$d9,$ad,$16,$79
	dc.b	$b0,$9b,$9f,$ed,$93,$39,$b6,$9b,$e7,$9e,$25,$93
	dc.b	$d3,$86,$39,$b7,$98,$39,$ad,$23,$39,$b1,$a0,$39
	dc.b	$d0,$33,$f5,$b0,$a1,$cd,$d2,$42,$df,$d2,$42,$e7
	dc.b	$fe,$44,$e4,$b0,$8b,$2a,$97,$93,$39,$a5,$93,$39
	dc.b	$91,$a3,$39,$ba,$25,$39,$f4,$52,$b9,$f2,$4b,$fc
	dc.b	$ac,$19,$39,$ac,$19,$39,$f3,$03,$b5,$91,$1b,$39
	dc.b	$a5,$1b,$39,$fc,$7b,$f7,$f0,$75,$cf,$f1,$bd,$df
	dc.b	$f0,$75,$f7,$f0,$75,$d7,$9a,$9b,$39,$b8,$a7,$39
	dc.b	$d0,$75,$59,$d2,$42,$71,$b8,$27,$39,$f8,$a2,$b9

; ---- DSP_HOST_COMMON_STREAM_END ----
	org	DSP_HOST_COMMON_STREAM_END
DSP_P_EFFECT_KERNELS_WORDS  equ  (DSP_HOST_COMMON_STREAM_END-DSP_P_EFFECT_KERNELS)/DSP_HOST_WORD_BYTES-DSP_HOST_HEADER_WORDS
; The includes carry the XOR-encoded stream.

; v2.33's stream goes on for the words this one saves.
	include	"features/region_effects.asm"
	if	*>EDITION_REGION_EFFECTS_END
	error	"The effects region overflows"
	endif
	if	*<EDITION_REGION_EFFECTS_END
	dc.b	[EDITION_REGION_EFFECTS_END-*]$ff
	endif

; ---- DSP_HOST_STREAM_1_DATA ----
	org	$11e1a3
	DSP_HOST_WORD	103

; ---- DSP program, private_1 ----
	org	$11e1a9
	dc.b	$fe,$45,$1c,$f2,$42,$38,$b7,$1a,$68,$b6,$1a,$1b
	dc.b	$b0,$e2,$1b,$b7,$1a,$1b,$b6,$1a,$60,$f3,$12,$b1
	dc.b	$d3,$96,$47,$b0,$e1,$2a,$ad,$7c,$39,$b7,$1a,$39
	dc.b	$b6,$1a,$39,$b0,$89,$39,$b7,$1a,$39,$b6,$1a,$39
	dc.b	$b0,$89,$39,$b7,$1a,$39,$b6,$1a,$39,$b0,$a1,$39
	dc.b	$07,$5a,$39,$02,$5a,$39,$b1,$6b,$39,$b5,$1a,$39
	dc.b	$b4,$1a,$39,$ba,$63,$39,$ba,$62,$39,$ba,$61,$39
	dc.b	$ba,$01,$39,$ba,$01,$39,$ba,$21,$39,$fe,$43,$39
	dc.b	$d5,$42,$39,$fa,$b6,$84,$ff,$42,$3f,$fa,$b6,$80
	dc.b	$f0,$45,$00,$fa,$85,$01,$fa,$85,$0e,$fa,$85,$0f
	dc.b	$fa,$b6,$82,$f3,$66,$18,$ff,$44,$fe,$f6,$85,$f5
	dc.b	$f5,$b6,$1c,$e2,$52,$39,$f5,$b6,$1f,$f1,$7e,$39
	dc.b	$c3,$7e,$39,$f6,$93,$f6,$f5,$b6,$0c,$d2,$5a,$3e
	dc.b	$f5,$b6,$0f,$f0,$7e,$39,$f6,$93,$e6,$c3,$43,$39
	dc.b	$fa,$93,$0a,$fa,$b6,$8b,$0d,$bd,$38,$fa,$b6,$98
	dc.b	$f2,$7d,$f9,$fa,$b6,$9a,$f2,$40,$39,$fa,$b6,$9b
	dc.b	$0d,$bd,$95,$fa,$93,$08,$fa,$b6,$89,$0d,$bd,$d8
	dc.b	$fa,$b6,$a4,$f2,$45,$f9,$fa,$b6,$a7,$f2,$42,$79
	dc.b	$fa,$b6,$a6,$0d,$bd,$81,$a4,$b6,$39,$a1,$16,$39
	dc.b	$f3,$a5,$be,$f2,$45,$68,$f6,$06,$f1,$d2,$42,$7c
	dc.b	$f7,$65,$e5,$f6,$86,$f5,$f6,$06,$f1,$fa,$b6,$99
	dc.b	$5c,$2c,$29,$fa,$06,$1a,$f8,$86,$3e,$f2,$45,$63
	dc.b	$fa,$b6,$a5,$5c,$14,$7d,$fe,$45,$1d,$f2,$42,$39
	dc.b	$f2,$42,$39,$f2,$42,$39,$f2,$42,$39,$f2,$42,$39
	dc.b	$f2,$42,$39,$f2,$42,$39,$f2,$42,$39,$f2,$42,$39
	dc.b	$f2,$42,$39,$f2,$42,$39,$f2,$42,$39

; ---- DSP_HOST_STREAM_1_DATA ----
	org	$11e2de
	DSP_HOST_WORD	DSP_HOST_CMD_P_WRITE
	DSP_HOST_WORD	6
	DSP_HOST_WORD	DSP_HOST_STREAM_1_RECORD1_DEST

; ---- DSP program, private_1 ----
	org	$11e2e7
	dc.b	$fa,$0c,$1a,$b1,$fc,$39,$91,$dc,$6a,$c9,$52,$4f
	dc.b	$fc,$e4,$b8,$fe,$44,$83

; ---- DSP_HOST_STREAM_1_DATA ----
	org	$11e2f9
	DSP_HOST_WORD	DSP_HOST_CMD_P_WRITE
	DSP_HOST_WORD	9
	DSP_HOST_WORD	DSP_HOST_STREAM_1_RECORD2_DEST

; ---- DSP program, private_1 ----
	org	$11e302
	dc.b	$fa,$0c,$1a,$b1,$fc,$39,$b0,$e3,$6a,$d2,$92,$4f
	dc.b	$fc,$65,$3e,$ff,$44,$92,$91,$dc,$39,$c9,$52,$39
	dc.b	$fe,$44,$ac

; ---- DSP_HOST_STREAM_2_DATA ----
	org	$11e327
	DSP_HOST_WORD	98

; ---- DSP program, private_2 ----
	org	$11e32d
	dc.b	$fe,$45,$09,$f2,$42,$38,$a4,$9a,$39,$a5,$92,$59
	dc.b	$b0,$e2,$71,$a4,$1a,$39,$a5,$1a,$39,$a4,$9a,$39
	dc.b	$a5,$92,$59,$b0,$e1,$71,$a4,$1a,$39,$a5,$1a,$39
	dc.b	$a4,$9a,$39,$a5,$92,$59,$b0,$89,$71,$a4,$1a,$39
	dc.b	$a5,$1a,$39,$a4,$9a,$39,$a5,$92,$59,$b0,$89,$71
	dc.b	$a4,$1a,$39,$a5,$1a,$39,$a4,$9a,$39,$a5,$92,$59
	dc.b	$b0,$a1,$71,$a4,$1a,$39,$a5,$1a,$39,$a4,$9a,$39
	dc.b	$a5,$92,$59,$d1,$26,$71,$a4,$1a,$68,$a5,$1a,$79
	dc.b	$b7,$9a,$4f,$b6,$9a,$22,$b0,$6b,$39,$ae,$7c,$39
	dc.b	$bb,$63,$39,$bb,$62,$39,$bb,$61,$39,$bb,$01,$39
	dc.b	$bb,$01,$39,$bb,$21,$39,$fe,$43,$39,$d5,$42,$39
	dc.b	$fa,$b6,$84,$ff,$42,$3f,$fa,$b6,$80,$f0,$45,$00
	dc.b	$fa,$85,$01,$fa,$85,$0e,$fa,$85,$0f,$fa,$b6,$82
	dc.b	$f3,$66,$18,$ff,$44,$fe,$f6,$85,$f5,$f5,$b6,$1c
	dc.b	$e2,$52,$39,$f5,$b6,$1f,$f1,$7e,$39,$f5,$b6,$16
	dc.b	$f2,$42,$05,$c3,$43,$39,$fa,$93,$0a,$fa,$b6,$8b
	dc.b	$0d,$bd,$38,$fa,$b6,$98,$f2,$7d,$f9,$98,$fc,$39
	dc.b	$fa,$90,$1a,$fa,$b6,$9b,$0d,$bd,$95,$fa,$93,$08
	dc.b	$fa,$b6,$89,$0d,$bd,$38,$fa,$b6,$9c,$f2,$7d,$f9
	dc.b	$fa,$90,$1f,$fa,$b6,$9e,$0d,$bd,$91,$a4,$b6,$39
	dc.b	$a1,$16,$39,$f3,$a5,$be,$f2,$45,$6f,$f6,$06,$f1
	dc.b	$d2,$42,$7c,$f7,$65,$e5,$f6,$86,$f5,$f6,$06,$f1
	dc.b	$fa,$b6,$99,$5c,$2c,$29,$f4,$52,$b9,$f2,$45,$5a
	dc.b	$f3,$e5,$be,$f2,$45,$58,$f6,$06,$f1,$fa,$b6,$9d
	dc.b	$5c,$24,$69,$fe,$45,$16

; ---- DSP_HOST_STREAM_2_DATA ----
	org	$11e453
	DSP_HOST_WORD	DSP_HOST_CMD_P_WRITE
	DSP_HOST_WORD	6
	DSP_HOST_WORD	DSP_HOST_STREAM_2_RECORD1_DEST

; ---- DSP program, private_2 ----
	org	$11e45c
	dc.b	$fa,$0c,$1f,$b1,$fc,$39,$91,$dc,$6a,$c9,$52,$4f
	dc.b	$fc,$e4,$b8,$fe,$44,$83

; ---- DSP_HOST_STREAM_2_DATA ----
	org	$11e46e
	DSP_HOST_WORD	DSP_HOST_CMD_P_WRITE
	DSP_HOST_WORD	9
	DSP_HOST_WORD	DSP_HOST_STREAM_2_RECORD2_DEST

; ---- DSP program, private_2 ----
	org	$11e477
	dc.b	$fa,$0c,$1f,$b1,$fc,$39,$b0,$e3,$6a,$d2,$92,$4f
	dc.b	$fc,$65,$3e,$ff,$44,$92,$91,$dc,$39,$c9,$52,$39
	dc.b	$fe,$44,$ac

; ---- DSP_HOST_STREAM_3_DATA ----
	org	$11e49d
	DSP_HOST_WORD	147

; ---- DSP program, private_3 ----
	org	$11e4a3
	dc.b	$fe,$45,$1d,$f2,$42,$39,$9e,$a2,$39,$b9,$e3,$39
	dc.b	$b6,$1a,$39,$a4,$1a,$39,$b7,$1a,$39,$a5,$12,$39
	dc.b	$14,$de,$39,$12,$de,$39,$b0,$63,$39,$b1,$60,$39
	dc.b	$36,$de,$39,$b6,$9e,$6a,$b0,$62,$39,$74,$de,$39
	dc.b	$b6,$9e,$39,$b0,$61,$39,$b7,$9e,$39,$b6,$9e,$39
	dc.b	$b0,$09,$39,$b7,$9e,$39,$b6,$9e,$39,$b0,$09,$39
	dc.b	$b7,$9e,$39,$b6,$9e,$39,$b0,$21,$39,$b7,$9e,$39
	dc.b	$b6,$9e,$39,$b0,$6b,$39,$fe,$43,$39,$d5,$42,$39
	dc.b	$fa,$b6,$84,$ef,$42,$29,$f4,$8a,$99,$f2,$42,$39
	dc.b	$fa,$b6,$80,$fa,$45,$00,$fa,$b6,$81,$f0,$45,$18
	dc.b	$fa,$b6,$8e,$f6,$45,$18,$fa,$85,$0f,$fa,$b6,$82
	dc.b	$f3,$66,$18,$d6,$42,$2a,$f6,$85,$b2,$f4,$b6,$b8
	dc.b	$f2,$45,$00,$f6,$0d,$e4,$f3,$0a,$b7,$d3,$a6,$72
	dc.b	$d2,$42,$29,$f3,$08,$bc,$f7,$d6,$3c,$f5,$b6,$0f
	dc.b	$f1,$fe,$39,$f6,$85,$be,$f7,$4e,$34,$f5,$b6,$32
	dc.b	$f2,$c0,$19,$f5,$b6,$3e,$f2,$c0,$49,$f5,$b6,$3f
	dc.b	$0d,$bd,$c7,$f5,$b6,$3c,$0d,$bd,$c6,$f3,$45,$19
	dc.b	$f3,$49,$19,$f5,$b6,$0f,$f1,$fe,$29,$ff,$44,$fe
	dc.b	$c3,$02,$39,$f7,$5d,$98,$cb,$41,$39,$90,$b6,$39
	dc.b	$f2,$40,$b9,$c8,$52,$39,$c1,$c2,$39,$f4,$4a,$b9
	dc.b	$f2,$45,$62,$98,$1b,$39,$f6,$0b,$2c,$d2,$08,$39
	dc.b	$9f,$1b,$39,$99,$1b,$39,$d2,$1b,$39,$b6,$b6,$39
	dc.b	$fb,$c2,$39,$b6,$5d,$39,$f5,$b6,$0c,$d2,$5a,$3e
	dc.b	$f5,$b6,$06,$f2,$42,$04,$f6,$85,$f5,$f5,$b6,$1c
	dc.b	$e2,$52,$39,$f5,$b6,$1f,$f1,$7e,$29,$f5,$b6,$16
	dc.b	$f2,$42,$05,$fa,$b6,$8a,$f2,$42,$3b,$fa,$b6,$8b
	dc.b	$0d,$bd,$db,$fa,$b6,$94,$f2,$41,$f9,$fa,$b6,$96
	dc.b	$f2,$42,$78,$fa,$b6,$97,$0d,$bd,$85,$fa,$b6,$90
	dc.b	$f2,$41,$f9,$fa,$b6,$92,$f2,$42,$79,$fa,$b6,$93
	dc.b	$0d,$bd,$82,$fa,$b6,$88,$f2,$42,$38,$fa,$b6,$89
	dc.b	$0d,$bd,$38,$fa,$b6,$9c,$f2,$7d,$f9,$fa,$b6,$9f
	dc.b	$f2,$40,$39,$fa,$b6,$9e,$0d,$bd,$91,$f6,$06,$f1
	dc.b	$b6,$b6,$39,$f2,$5d,$79,$f4,$86,$19,$f2,$42,$39
	dc.b	$a4,$b6,$39,$a1,$16,$39,$f6,$8e,$f5,$f3,$a5,$be
	dc.b	$f2,$45,$b5,$f6,$06,$f1,$d2,$42,$7c,$f7,$65,$e5
	dc.b	$fa,$b6,$95,$5c,$1c,$39,$fa,$b6,$91,$5c,$1c,$39
	dc.b	$fa,$b6,$9d,$5c,$24,$69,$fe,$45,$1a

; ---- DSP_HOST_STREAM_3_DATA ----
	org	$11e65c
	DSP_HOST_WORD	DSP_HOST_CMD_P_WRITE
	DSP_HOST_WORD	9
	DSP_HOST_WORD	DSP_HOST_STREAM_3_RECORD1_DEST

; ---- DSP program, private_3 ----
	org	$11e665
	dc.b	$fa,$0c,$16,$b1,$e0,$39,$d2,$92,$6a,$b0,$e2,$4f
	dc.b	$fc,$65,$3e,$ff,$44,$92,$91,$dc,$39,$c9,$52,$39
	dc.b	$fe,$44,$ac

; ---- DSP_HOST_STREAM_4_DATA ----
	org	$11e68b
	DSP_HOST_WORD	60

; ---- DSP program, private_4 ----
	org	$11e691
	dc.b	$fe,$45,$2d,$f2,$42,$3b,$fe,$5e,$b4,$ba,$e3,$39
	dc.b	$fe,$5e,$35,$a3,$1b,$39,$a2,$1b,$39,$a7,$1b,$22
	dc.b	$a6,$23,$39,$bb,$62,$68,$f3,$06,$b9,$bb,$61,$4f
	dc.b	$bb,$63,$40,$b9,$60,$39,$fe,$43,$39,$fa,$b6,$84
	dc.b	$fe,$42,$28,$fa,$b6,$80,$f0,$4b,$18,$fa,$b6,$81
	dc.b	$f0,$cb,$18,$fa,$b6,$8e,$f1,$4b,$18,$fa,$b6,$8f
	dc.b	$f1,$cb,$18,$fa,$b6,$82,$f3,$66,$18,$f3,$49,$19
	dc.b	$ff,$44,$fe,$f5,$b6,$0c,$da,$5a,$3e,$f5,$b6,$0f
	dc.b	$f3,$fe,$29,$f5,$b6,$06,$f2,$42,$04,$fa,$b6,$8a
	dc.b	$f2,$42,$3b,$fa,$b6,$8b,$0d,$bd,$db,$fa,$b6,$94
	dc.b	$f2,$41,$f9,$fa,$b6,$96,$f2,$42,$78,$fa,$b6,$97
	dc.b	$0d,$bd,$85,$fa,$b6,$90,$f2,$41,$f9,$fa,$b6,$92
	dc.b	$f2,$42,$79,$fa,$b6,$93,$0d,$bd,$82,$fa,$b6,$95
	dc.b	$5c,$1c,$39,$fa,$b6,$91,$5c,$1c,$39,$fe,$45,$2a
	dc.b	$f2,$42,$39,$f2,$42,$39,$f2,$42,$39,$f2,$42,$39

; ---- DSP_HOST_STREAM_4_DATA ----
	org	$11e745
	DSP_HOST_WORD	DSP_HOST_CMD_P_WRITE
	DSP_HOST_WORD	7
	DSP_HOST_WORD	DSP_HOST_STREAM_4_RECORD1_DEST

; ---- DSP program, private_4 ----
	org	$11e74e
	dc.b	$fa,$0c,$16,$b1,$e0,$39,$d2,$93,$6a,$bb,$e2,$4f
	dc.b	$fc,$65,$3e,$ff,$44,$92,$fe,$44,$ac

; ---- DSP_HOST_STREAM_5_DATA ----
	org	$11e76d
	DSP_HOST_WORD	82

; ---- DSP program, private_5 ----
	org	$11e773
	dc.b	$fe,$45,$2a,$f2,$42,$39,$ba,$e3,$39,$d2,$97,$39
	dc.b	$bb,$62,$39,$bb,$63,$39,$bb,$61,$39,$01,$7b,$39
	dc.b	$a2,$1b,$39,$06,$7b,$39,$38,$63,$39,$b1,$60,$39
	dc.b	$b8,$6b,$39,$fe,$43,$39,$fa,$b6,$84,$ef,$42,$34
	dc.b	$f4,$8a,$99,$f2,$42,$39,$fa,$b6,$80,$fa,$45,$18
	dc.b	$fa,$b6,$81,$f0,$45,$18,$fa,$b6,$8e,$f6,$45,$18
	dc.b	$fa,$b6,$8f,$b2,$4e,$18,$fa,$b6,$82,$f3,$66,$18
	dc.b	$f3,$49,$19,$ff,$44,$fe,$c7,$03,$39,$cf,$46,$39
	dc.b	$c3,$06,$39,$cb,$46,$39,$f7,$5d,$98,$f4,$4a,$b9
	dc.b	$f2,$45,$12,$9b,$0f,$39,$d2,$0b,$39,$f5,$b6,$0c
	dc.b	$d2,$5a,$3e,$f5,$b6,$0f,$f3,$fe,$29,$f5,$b6,$06
	dc.b	$f2,$42,$04,$f5,$b6,$1c,$d2,$52,$39,$f5,$b6,$1f
	dc.b	$f0,$7e,$29,$f5,$b6,$16,$f2,$42,$05,$c3,$40,$39
	dc.b	$fa,$93,$0a,$fa,$b6,$8b,$0d,$bd,$db,$b6,$b6,$39
	dc.b	$f2,$41,$f9,$fa,$86,$14,$fa,$b6,$96,$f2,$42,$78
	dc.b	$fa,$b6,$97,$0d,$bd,$85,$fa,$86,$10,$fa,$b6,$92
	dc.b	$f2,$42,$79,$fa,$b6,$93,$0d,$bd,$82,$fa,$93,$08
	dc.b	$fa,$b6,$89,$0d,$bd,$db,$fa,$86,$1c,$fa,$b6,$9f
	dc.b	$f2,$42,$79,$fa,$b6,$9e,$0d,$bd,$91,$fa,$b6,$95
	dc.b	$5c,$1c,$39,$fa,$b6,$91,$5c,$1c,$39,$fa,$b6,$9d
	dc.b	$5c,$24,$7d,$fe,$45,$2b

; ---- DSP_HOST_STREAM_5_DATA ----
	org	$11e869
	DSP_HOST_WORD	DSP_HOST_CMD_P_WRITE
	DSP_HOST_WORD	2
	DSP_HOST_WORD	DSP_HOST_STREAM_5_RECORD1_DEST

; ---- DSP program, private_5 ----
	org	$11e872
	dc.b	$fa,$b6,$be,$d0,$06,$5f

; ---- DSP_HOST_STREAM_5_DATA ----
	org	$11e878
	DSP_HOST_WORD	DSP_HOST_CMD_P_WRITE
	DSP_HOST_WORD	7
	DSP_HOST_WORD	DSP_HOST_STREAM_5_RECORD2_DEST

; ---- DSP program, private_5 ----
	org	$11e881
	dc.b	$fa,$0c,$16,$b1,$e0,$22,$d2,$93,$6a,$b0,$e2,$4f
	dc.b	$fc,$65,$3e,$ff,$44,$92,$fe,$44,$ac

; ---- DSP_HOST_STREAM_6_DATA ----
	org	$11e8a1
	DSP_HOST_WORD	100

; ---- DSP program, private_6 ----
	org	$11e8a7
	dc.b	$fe,$45,$2a,$f2,$42,$39,$ba,$e3,$39,$d2,$97,$39
	dc.b	$bb,$62,$39,$bb,$63,$39,$bb,$61,$39,$01,$7b,$39
	dc.b	$a2,$1b,$39,$06,$7b,$39,$38,$63,$39,$b1,$60,$39
	dc.b	$b8,$6b,$39,$fe,$43,$39,$fa,$b6,$84,$f7,$42,$3e
	dc.b	$f4,$8a,$99,$f2,$42,$39,$fa,$b6,$80,$fa,$45,$18
	dc.b	$fa,$b6,$81,$f0,$45,$18,$fa,$b6,$8e,$f6,$45,$18
	dc.b	$fa,$b6,$8f,$b2,$4e,$18,$fa,$b6,$82,$f3,$66,$18
	dc.b	$d6,$42,$2a,$f6,$86,$b2,$f6,$86,$be,$f4,$1a,$bb
	dc.b	$f2,$45,$10,$f6,$0d,$e4,$f3,$0a,$b7,$d3,$a6,$72
	dc.b	$d2,$42,$29,$f3,$08,$bc,$f7,$d6,$3f,$f5,$b6,$0f
	dc.b	$f1,$fe,$39,$f5,$b6,$3e,$f2,$42,$39,$f7,$4e,$3f
	dc.b	$f5,$b6,$32,$f2,$c0,$19,$f5,$b6,$0f,$f1,$fe,$29
	dc.b	$f3,$49,$19,$ff,$44,$fe,$c7,$03,$39,$cf,$46,$39
	dc.b	$c3,$06,$39,$cb,$46,$39,$f7,$5d,$98,$f4,$4a,$b9
	dc.b	$f2,$45,$06,$9b,$0f,$39,$d2,$0b,$39,$f5,$b6,$0c
	dc.b	$d2,$5a,$3e,$f5,$b6,$02,$f2,$42,$39,$f5,$b6,$02
	dc.b	$f2,$42,$39,$f5,$b6,$06,$f2,$42,$04,$c3,$40,$39
	dc.b	$fa,$93,$0a,$fa,$b6,$8b,$0d,$bd,$db,$b6,$b6,$39
	dc.b	$f2,$41,$f9,$fa,$86,$14,$fa,$b6,$96,$f2,$42,$78
	dc.b	$fa,$b6,$97,$0d,$bd,$85,$fa,$86,$10,$fa,$b6,$92
	dc.b	$f2,$42,$79,$fa,$b6,$93,$0d,$bd,$82,$fa,$93,$08
	dc.b	$fa,$b6,$89,$0d,$bd,$db,$fa,$86,$1c,$fa,$b6,$9f
	dc.b	$f2,$42,$79,$fa,$b6,$9e,$0d,$bd,$81,$fa,$b6,$95
	dc.b	$5c,$1c,$39,$fa,$b6,$91,$5c,$1c,$39,$fa,$b6,$9d
	dc.b	$5c,$14,$7d,$f7,$42,$82,$fe,$45,$2b,$f2,$42,$39

; ---- DSP_HOST_STREAM_6_DATA ----
	org	$11e9d3
	DSP_HOST_WORD	DSP_HOST_CMD_P_WRITE
	DSP_HOST_WORD	7
	DSP_HOST_WORD	DSP_HOST_STREAM_6_RECORD1_DEST

; ---- DSP program, private_6 ----
	org	$11e9dc
	dc.b	$fa,$0c,$16,$b1,$e0,$22,$d2,$93,$6a,$b0,$e2,$4f
	dc.b	$fc,$65,$3e,$ff,$44,$92,$fe,$44,$ac

; ---- DSP_HOST_STREAM_LOAD ----
	org	$11ea84
	lea.l	DSP_HOST_COMMON_STREAM_END(pc),a3

; ---- dsp_host_stream_next ----
	org	dsp_host_stream_next
	jmp	xmod_dsp_stream_next.l
	nop
	nop
	nop
; ---- The extension ----

	org	ROM_IMAGE_END+1
	include	"features/features.asm"
	if	*>EDITION_IMAGE_END+1
	error	"The Tallent Edition extension overflows the OS bank's update packets"
	endif

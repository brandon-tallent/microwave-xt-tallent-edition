; The dials and buttons of an XT, as soon as the panel's answer is there.

; ui_service_idle: the main loop has no tick to serve.
panel_input_early:
	cmpi.w	#PLATFORM_MODEL_XT_TAG,PLATFORM_MODEL_TAG.w
	bne.b	panel_input_early_done
	move.w	PANEL_ANSWER_TICK.w,d0
	cmp.w	PANEL_READ_TICK.w,d0
	beq.b	panel_input_early_done
	st	PANEL_EARLY.w
	addq.l	#4,sp
	jmp	ui_service_update_lcd_contrast.l
panel_input_early_done:
	jmp	waves_service.l

; In place of the first two instructions of ui_service_update_lcd_contrast:
; goes on, or when the answer of an XT's panel is read already, with what the
; UI service does after the panel.
panel_input_start:
	cmpi.w	#PLATFORM_MODEL_XT_TAG,PLATFORM_MODEL_TAG.w
	bne.b	panel_input_read
	move.w	PANEL_ANSWER_TICK.w,d0
	cmp.w	PANEL_READ_TICK.w,d0
	bne.b	panel_input_new
	addq.l	#4,sp
	jmp	ui_service_periodic_callback.l
panel_input_new:
	move.w	d0,PANEL_READ_TICK.w
panel_input_read:
	move.b	GLOBAL_LCD_CONTRAST.w,d0
	lsr.b	#1,d0
	rts

panel_input_end:
	cmpi.w	#PLATFORM_MODEL_XT_TAG,PLATFORM_MODEL_TAG.w
	bne.b	panel_input_end_tick
	tst.b	PANEL_EARLY.w
	beq.b	panel_input_end_tick
	clr.b	PANEL_EARLY.w
	jsr	panel_text_send.l
	addq.l	#4,sp
	jmp	ui_service_exit.l
panel_input_end_tick:
	move.w	PLATFORM_TIMER_TICK_COUNT.w,d0
	rts

; The frames for the XT's panel.
	move.l	#platform_xt_panel_sent_isr,PANEL_QSPI_ISR_VECTOR.w
	jsr	panel_link_busy.l
	beq.b	panel_tick_done
	bsr.b	panel_frame
panel_tick_done:
	movem.l	(a7)+,d0-d4/a0-a3
	rte

; Send the next frame.
panel_frame:
	jsr	panel_text_place.l
	subq.b	#1,PANEL_TURN.w
	bpl.b	panel_frame_leds
	cmpa.w	#PANEL_PLACE,a3
	bne.b	panel_frame_leds_again
	cmpi.b	#-PANEL_TURNS_LATE,PANEL_TURN.w
	bge.b	panel_frame_leds
panel_frame_leds_again:
	move.b	#PANEL_TURNS-1,PANEL_TURN.w
	clr.b	PANEL_SHOWN_LEDS.w
	subq.b	#1,PLATFORM_MIDI_LED_HOLD_TICKS.w
	bne.b	panel_frame_leds
	bclr.b	#MIDI_ACTIVITY_LED_BIT,PLATFORM_PANEL_LED_FLAGS.w
panel_frame_leds:
	lea	PLATFORM_QSPI_TRANSMIT_RAM.w,a1
	moveq	#PANEL_RUN,d4
	; The first LED byte takes bits 0..3 of PLATFORM_PANEL_LED_FLAGS, the second
	; bits 4..6.
	move.b	PLATFORM_PANEL_LED_FLAGS.w,d1
	moveq	#PLATFORM_PANEL_LED_FLAGS_BITS0_3_MASK,d0
	and.b	d1,d0
	moveq	#PLATFORM_PANEL_OUTPUT_FIRST_KEEP_MASK,d2
	and.b	PLATFORM_PANEL_OUTPUT_FLAGS_FIRST.w,d2
	or.b	d2,d0
	ori.b	#PLATFORM_PANEL_OUTPUT_ENABLE,d0
	move.b	d0,PLATFORM_PANEL_OUTPUT_FLAGS_FIRST.w
	lsr.b	#4,d1
	andi.b	#PLATFORM_PANEL_LED_FLAGS_BITS4_6_MASK,d1
	moveq	#PLATFORM_PANEL_OUTPUT_SECOND_KEEP_MASK,d2
	and.b	PLATFORM_PANEL_OUTPUT_FLAGS_SECOND.w,d2
	or.b	d2,d1
	ori.b	#PLATFORM_PANEL_OUTPUT_ENABLE,d1
	move.b	d1,PLATFORM_PANEL_OUTPUT_FLAGS_SECOND.w
	move.l	PLATFORM_PANEL_OUTPUT_FLAGS_FIRST.w,d1
	cmp.l	PANEL_SHOWN_LEDS.w,d1
	beq.b	panel_frame_run
	move.l	d1,PANEL_SHOWN_LEDS.w
	moveq	#PANEL_RUN_WITH_LEDS,d4
	move.w	#PLATFORM_PANEL_FIRST_OUTPUT_COMMAND,PLATFORM_QSPI_TX_SLOT7_WORD(a1)
	movep.l	d1,PANEL_QSPI_TX_LCD_GLYPH1_OFFSET(a1)
	move.w	#PLATFORM_PANEL_SECOND_OUTPUT_COMMAND,PLATFORM_QSPI_TX_SLOT12_WORD(a1)
	move.b	PLATFORM_PANEL_SECOND_OUTPUT_DATA.w,d1
	move.b	d1,PANEL_QSPI_TX_PANEL_CODE_OFFSET(a1)
	move.b	d1,PANEL_QSPI_TX_PANEL_VALUE_OFFSET(a1)
	move.b	d1,PLATFORM_QSPI_TX_SLOT15_WORD+WORD_LOW_BYTE(a1)
panel_frame_run:
	cmpa.w	#PANEL_PLACE,a3
	seq	PANEL_MORE.w
	move.w	#PLATFORM_PANEL_DISPLAY_WRITE_COMMAND,(a1)+
	moveq	#0,d1
	move.b	d3,d1
	cmpi.b	#UI_DISPLAY_ROW_LENGTH,d1
	blt.b	panel_frame_address
	addi.b	#PANEL_ROW_2_ADDRESS-UI_DISPLAY_ROW_LENGTH,d1
panel_frame_address:
	ori.b	#PANEL_SET_ADDRESS,d1
	move.w	d1,(a1)+
	lea	PANEL_SHOWN.w,a2
	moveq	#0,d1
panel_frame_character:
	move.b	(a0,d3.w),d1
	move.b	d1,(a2,d3.w)
	move.w	d1,(a1)+
	addq.w	#1,d3
	cmpi.w	#PANEL_SHOWN_BYTES,d3
	bne.b	panel_frame_character_next
	moveq	#0,d3
panel_frame_character_next:
	subq.w	#1,d4
	bne.b	panel_frame_character
	move.b	d3,(a3)
	andi.b	#PANEL_QSPI_SPSR_CLEAR_SPIF,PANEL_QSPI_SPSR.w
	move.w	#PANEL_LINK_QUEUE,PLATFORM_QSPI_SPCR2.w
	move.w	#PANEL_LINK_RUNS,PLATFORM_QSPI_SPCR1.w
	rts

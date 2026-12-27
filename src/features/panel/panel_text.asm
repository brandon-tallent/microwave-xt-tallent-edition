panel_text_place:
	moveq	#0,d3
	lea	PANEL_SHOWN.w,a0
	tst.b	PANEL_HOLD.w
	beq.b	panel_text_changed
	subq.b	#1,PANEL_HOLD.w
	bra.b	panel_text_in_turn
panel_text_changed:
	lea	PANEL_PLACE.w,a3
	move.b	(a3),d3
	bsr.b	panel_text_compare
	bne.b	panel_text_found
	moveq	#0,d3
	bsr.b	panel_text_compare
	bne.b	panel_text_found
	lea	PLATFORM_DISPLAY_BUFFER.w,a0
panel_text_in_turn:
	lea	PANEL_REFRESH.w,a3
	move.b	(a3),d3
	rts
panel_text_found:
	move.w	a0,d3
	subi.w	#PLATFORM_DISPLAY_BUFFER+1,d3
	lea	PLATFORM_DISPLAY_BUFFER.w,a0
	rts
panel_text_compare:
	andi.w	#-4,d3
	lea	PLATFORM_DISPLAY_BUFFER.w,a0
	adda.w	d3,a0
	lea	PANEL_SHOWN.w,a2
	adda.w	d3,a2
	moveq	#PANEL_SHOWN_BYTES-4,d2
	sub.w	d3,d2
	lsr.w	#2,d2
panel_text_compare_next:
	cmpm.l	(a0)+,(a2)+
	dbne	d2,panel_text_compare_next
	beq.b	panel_text_compare_done
	subq.l	#4,a0
	subq.l	#4,a2
panel_text_compare_character:
	cmpm.b	(a0)+,(a2)+
	beq.b	panel_text_compare_character
panel_text_compare_done:
	rts

panel_frame_more:
	jsr	panel_link_busy.l
	beq.b	panel_frame_more_later
	tst.b	PANEL_HOLD.w
	bne.b	panel_frame_more_done
	bsr.b	panel_text_place
	cmpa.w	#PANEL_PLACE,a3
	bne.b	panel_frame_more_done
	jmp	panel_frame_leds.l
panel_frame_more_done:
	rts
panel_frame_more_later:
	st	PANEL_MORE.w
	rts

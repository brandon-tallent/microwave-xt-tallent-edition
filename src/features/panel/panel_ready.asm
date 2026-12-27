; The UI has written a text that it began with platform_clear_display: the
; panel may show it, and on an XT its first frame goes out now instead of in
; the next tick.
panel_text_ready:
	tst.b	PANEL_HOLD.w
	beq.b	panel_text_ready_done
	clr.b	PANEL_HOLD.w
panel_text_send:
	cmpi.w	#PLATFORM_MODEL_XT_TAG,PLATFORM_MODEL_TAG.w
	bne.b	panel_text_ready_done
	move.w	sr,-(a7)
	ori.w	#PLATFORM_SR_SUPERVISOR_IPL3,sr
	movem.l	d0-d4/a0-a3,-(a7)
	jsr	panel_frame_more.l
	movem.l	(a7)+,d0-d4/a0-a3
	move.w	(a7)+,sr
panel_text_ready_done:
	rts

; EQ: a frame is on its way, or it is sent and platform_xt_panel_sent_isr has
; not read its answer yet.
panel_link_busy:
	cmpi.w	#PANEL_LINK_RUNS,PLATFORM_QSPI_SPCR1.w
	beq.b	panel_link_busy_done
	cmpi.w	#PANEL_LINK_QUEUE,PLATFORM_QSPI_SPCR2.w
	bne.b	panel_link_busy_done
	moveq	#SPSR_SPIF_MASK-$100,d0
	and.b	PANEL_QSPI_SPSR.w,d0
	cmpi.b	#SPSR_SPIF_MASK,d0
panel_link_busy_done:
	rts

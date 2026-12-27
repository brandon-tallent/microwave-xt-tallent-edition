; Warp: the [Warp] page's mode fields (features/region_output.asm).

warp_mode_adjust:
	movem.l	d1-d2,-(sp)
	jsr	ui_adjust_menu_parameter.l
	movem.l	(sp)+,d1-d2
	addq.w	#1,d1
	clr.w	d0
	jmp	ui_update_menu_parameter.l

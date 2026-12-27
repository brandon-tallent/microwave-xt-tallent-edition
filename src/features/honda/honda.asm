; Honda: Aliasing 6 and 7 read the wave the way the Piston Honda MkII does.

honda_display:
	cmpi.b	#ALIASING_FORMAT,d1
	beq.b	honda_display_aliasing
	bra.w	morph_display
honda_display_aliasing:
	cmpi.w	#ALIASING_STOCK_LAST,d3
	bhi.b	honda_display_name
	jmp	ui_display_case_mode_suffix.l
honda_display_name:
	movea.l	d2,a0
	lea	honda_names(pc),a1
	cmpi.w	#ALIASING_HONDA,d3
	beq.b	honda_display_copy
	lea	HONDA_NAME_CHARS(a1),a1
honda_display_copy:
	moveq	#HONDA_NAME_CHARS-1,d0
honda_display_char:
	move.b	(a1)+,(a0)+
	dbf	d0,honda_display_char
	jmp	ui_dispatch_display_parameter_return.l

honda_names:
	dc.b	" Honda   "
	dc.b	"Honda Raw"
	if	(*-honda_names)&1
	dc.b	0
	endif

; Voice Spread, matrix source 32: a place around 0 for each voice, the idea
; and the six places of the Matrix-1000 Tallent Edition.

spread_note:
	moveq	#0,d0
	move.b	PLAN_SPREAD_NEXT(a4),d0
	move.w	(spread_place_table,pc,d0.w*2),VOICE_SPREAD(a3)
	addq.b	#1,d0
	cmpi.b	#SPREAD_PLACES,d0
	bcs.b	spread_note_next
	moveq	#0,d0
spread_note_next:
	move.b	d0,PLAN_SPREAD_NEXT(a4)
	rts
spread_pair:
	move.w	#-SPREAD_FULL,VOICE_SPREAD(a3)
	move.w	#SPREAD_FULL,VOICE_SPREAD(a5)
	lea.l	FRAME_VOICE_DSP_REFRESH_PHYSICAL_VOICE_INDEX.l,a2
	rts
spread_place_table:
	dc.w	-SPREAD_FULL,SPREAD_FULL,-SPREAD_FULL*3/5,SPREAD_FULL*3/5,-SPREAD_FULL/5,SPREAD_FULL/5

mod_source_names:
	lea	UI_MODULATION_SOURCE_NAMES.l,a1
	cmpi.w	#MOD_SOURCE_SPREAD,d0
	bcs.b	mod_source_names_stock
	lea	mod_source_spread_name-MOD_SOURCE_SPREAD*MOD_DEST_NAME_CHARS(pc),a1
mod_source_names_stock:
	rts
mod_source_spread_name:
	dc.b	"V. Spread",0

plans_unchecked:
	; The bytes of any Sound may have changed.
	lea	(SOUND_POOL_BASE+PLAN_ENTRY).l,a0
	move.l	#plan_check,d0
	move.l	d0,(a0)
	move.l	d0,SOUND_RECORD_STRIDE(a0)
	move.l	d0,2*SOUND_RECORD_STRIDE(a0)
	move.l	d0,3*SOUND_RECORD_STRIDE(a0)
	move.l	d0,4*SOUND_RECORD_STRIDE(a0)
	move.l	d0,5*SOUND_RECORD_STRIDE(a0)
	move.l	d0,6*SOUND_RECORD_STRIDE(a0)
	move.l	d0,7*SOUND_RECORD_STRIDE(a0)
	if	SOUND_POOL_SLOT_LAST<>7
	error	"plans_unchecked needs one store a Sound"
	endif
	rts

; Hooks in platform_select_or_initialize_sound, where a record of the Sound
; pool gets another Sound, also for a note.
sound_slot_changes:
	bsr.b	plans_unchecked
	btst	#SOUND_STATUS_EDITED_BIT,SOUND_STATUS_FLAGS(a3)
	rts
sound_pool_changes:
	; v2.33: lea SOUND_POOL_BASE.l,a3
	bsr.b	plans_unchecked
	lea	SOUND_POOL_BASE.w,a3
	rts

; Hook in midi_control_change_pan_scan: Pan (CC 10) goes to the Sound of each
; voice on the channel.
sound_pan_control:
	move.b	MIDI_DISPATCH_PACKET_DATA_2_OFFSET(a5),SOUND_PAN(a0)
	move.l	#plan_check,PLAN_ENTRY(a0)
	rts

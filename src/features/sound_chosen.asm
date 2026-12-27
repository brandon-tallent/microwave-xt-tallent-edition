; A Sound chosen with the Page dial goes to MIDI Out as Bank Select (CC 32)
; and Program Change, on the channel of the panel's Control Changes, while
; Parameter Send is on.

SOUND_CHOSEN_MESSAGE_BYTES  equ  5
SOUND_CHOSEN_FRAME_BYTES    equ  6

sound_chosen:
	move.w	d4,d0
	movea.l	0(a2,a0.l*4),a0
	cmpa.l	#ui_update_playback_menu,a0
	beq.b	sound_chosen_play_page
	jmp	(a0)
sound_chosen_play_page:
	move.w	SELECTED_SOUND_INDEX.w,-(sp)
	jsr	(a0)
	move.w	SELECTED_SOUND_INDEX.w,d0
	cmp.w	(sp)+,d0
	beq.b	sound_chosen_return
	tst.w	MULTI_MODE_FLAG.w
	bne.b	sound_chosen_return
	tst.b	GLOBAL_PARAMETER_SEND.w
	beq.b	sound_chosen_return
	jsr	ui_get_edited_sound.l
	movea.l	d0,a0
	moveq	#MIDI_CHANNEL_MASK,d1
	and.b	SOUND_MIDI_CHANNEL(a0),d1
	subq.l	#SOUND_CHOSEN_FRAME_BYTES,sp
	movea.l	sp,a0
	ori.b	#MIDI_STATUS_CONTROL_CHANGE,d1
	move.b	d1,(a0)+
	move.b	#MIDI_CC_BANK_SELECT_LSB,(a0)+
	move.w	SELECTED_SOUND_INDEX.w,d0
	move.w	d0,d2
	lsr.w	#MIDI_PROGRAM_BANK_SHIFT,d2
	move.b	d2,(a0)+
	addi.b	#MIDI_STATUS_PROGRAM_CHANGE-MIDI_STATUS_CONTROL_CHANGE,d1
	move.b	d1,(a0)+
	andi.b	#MIDI_DATA_MASK,d0
	move.b	d0,(a0)
	moveq	#SOUND_CHOSEN_MESSAGE_BYTES,d1
	move.l	sp,d0
	jsr	midi_serial_queue_block.l
	addq.l	#SOUND_CHOSEN_FRAME_BYTES,sp
sound_chosen_return:
	rts

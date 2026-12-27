; Voices: the refresh of an expanded XT's 30 voices, a row at a time: a row is
; a voice on each DSP.

VOICES_EVENT_BUFFER       equ  ui_service_stack_event_buffer_offset+3*4

voices_refresh:
	bsr.w	plans_unchecked
	cmpi.w	#VOICE_EXPANDED_COUNT,VOICE_COUNT.w
	beq.b	voices_refresh_rows
	jmp	ui_service_refresh_configured_voices.l
voices_refresh_rows:
	; The frames keep A3, A4 and A6 only, and what the drains call keeps D3-D7
	; and A2-A6, so the row waits on the stack while its frames run.
	st	VOICES_PASS.w
	movem.l	d7/a5-a6,-(sp)
	movea.w	#VOICE_TABLE_BASE,a3
voices_refresh_row:
	move.w	d3,-(sp)
	move.w	d3,dsp_voice_row_index.w
	moveq	#0,d0
	move.w	d3,d0
	add.w	d0,d0
	add.w	d3,d0
	add.w	d0,d0
	addi.w	#FRAME_DSP_FRAME_REFRESH_SELECTOR_BASE,d0
	move.l	d0,FRAME_ROW_SELECTOR.w
	movea.w	#PLATFORM_DSP_HOST_DATA,a6
	jsr	voice_frame.w
	lea	VOICE_DSP_VOICE_COUNT*VOICE_RECORD_STRIDE(a3),a3
	movea.w	#PLATFORM_DSP_EXPANSION2_HOST_DATA,a6
	jsr	voice_frame.w
	lea	VOICE_DSP_VOICE_COUNT*VOICE_RECORD_STRIDE(a3),a3
	movea.w	#PLATFORM_DSP_EXPANSION1_HOST_DATA,a6
	jsr	voice_frame.w
	lea	(1-2*VOICE_DSP_VOICE_COUNT)*VOICE_RECORD_STRIDE(a3),a3
	move.w	(sp)+,d3
	tst.b	UI_DEMO_ACTIVE.w
	bne.b	voices_refresh_next_row
	; Notes of an XTk's keyboard, then what MIDI has received.
	cmpi.w	#PLATFORM_MODEL_XTK_TAG,PLATFORM_MODEL_TAG.w
	bne.b	voices_refresh_drain_midi
voices_refresh_drain_notes:
	lea	VOICES_EVENT_BUFFER(sp),a2
	move.l	a2,d0
	jsr	midi_read_transposed_note_event.l
	tst.l	d0
	beq.b	voices_refresh_drain_midi
	moveq	#MIDI_DISPATCH_SOURCE_LOCAL,d1
	move.l	a2,d0
	jsr	midi_dispatch.l
	bra.b	voices_refresh_drain_notes
voices_refresh_drain_midi:
	move.w	PLATFORM_RAM_MIDI_STATE+MIDI_EVENT_RING_READ_INDEX_OFFSET.w,d0
	cmp.w	PLATFORM_RAM_MIDI_STATE+MIDI_EVENT_RING_WRITE_INDEX_OFFSET.w,d0
	beq.b	voices_refresh_next_row
	lea	VOICES_EVENT_BUFFER(sp),a2
	move.l	a2,d0
	jsr	midi_event_queue_pop.l
	moveq	#MIDI_DISPATCH_SOURCE_SERIAL,d1
	move.l	a2,d0
	moveq	#MIDI_STATUS_CLASS_MASK-256,d4
	and.b	(a2),d4
	cmpi.b	#MIDI_STATUS_PROGRAM_CHANGE,d4
	beq.b	voices_refresh_any_sound
	cmpi.b	#MIDI_STATUS_SYSTEM_CLASS,d4
	beq.b	voices_refresh_any_sound
	jsr	midi_dispatch.l
	bra.b	voices_refresh_drain_midi
voices_refresh_any_sound:
	; A Program Change or a SysEx message may write any Sound: as outside the
	; pass.
	clr.b	VOICES_PASS.w
	jsr	midi_dispatch.l
	bsr.w	plans_unchecked
	st	VOICES_PASS.w
	bra.b	voices_refresh_drain_midi
voices_refresh_next_row:
	addq.w	#1,d3
	cmpi.w	#VOICE_DSP_VOICE_COUNT,d3
	blo.w	voices_refresh_row
	clr.b	VOICES_PASS.w
	movem.l	(sp)+,d7/a5-a6
	jmp	ui_service_read_volume_dial.l

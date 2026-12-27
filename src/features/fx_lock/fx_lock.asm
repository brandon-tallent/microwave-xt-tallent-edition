; FX Lock (Global 13).

	if	FX_LOCK_INSTRUMENTS<>UI_EFFECT_GROUP_COUNT
	error	"FX Lock has an entry for each effect group"
	endif
fx_lock_select:
	moveq	#1,d2
	add.w	d1,d2
	cmpi.w	#FX_LOCK_INSTRUMENTS,d2
	bhi.w	fx_lock_no_effect
	movem.l	d3-d4/a2-a3,-(sp)
	move.w	d1,d4
	moveq	#1,d3
	add.w	d0,d3
	lea	FX_LOCK_RAM.w,a2
	mulu.w	#FX_LOCK_ENTRY_BYTES,d2
	adda.w	d2,a2
	cmp.w	FX_LOCK_SOUND(a2),d3
	beq.b	fx_lock_chosen
	; Another Sound.
	jsr	fx_lock_leave.l
	move.l	a2,-(sp)
	lea	FX_LOCK_RAM.w,a2
	tst.w	d4
	bpl.b	fx_lock_leave_one
	moveq	#FX_LOCK_INSTRUMENTS-1,d4
fx_lock_leave_next:
	lea	FX_LOCK_ENTRY_BYTES(a2),a2
	jsr	fx_lock_leave.l
	dbra	d4,fx_lock_leave_next
	bra.b	fx_lock_left
fx_lock_leave_one:
	jsr	fx_lock_leave.l
fx_lock_left:
	movea.l	(sp)+,a2
fx_lock_chosen:
	move.w	d4,d1
	move.w	d3,d0
	subq.w	#1,d0
	jsr	platform_select_or_initialize_sound.l
	movea.l	d0,a3
	cmp.w	FX_LOCK_SOUND(a2),d3
	beq.b	fx_lock_same_sound
	bsr.b	fx_lock_copied
	move.w	d3,FX_LOCK_SOUND(a2)
	move.w	a3,FX_LOCK_RECORD(a2)
	tst.b	GLOBAL_FX_LOCK.w
	bne.b	fx_lock_keep
	clr.b	FX_LOCK_VALID(a2)
	bra.b	fx_lock_done
fx_lock_same_sound:
	move.w	a3,FX_LOCK_RECORD(a2)
	tst.b	GLOBAL_FX_LOCK.w
	beq.b	fx_lock_done
	btst	#SOUND_STATUS_FX_LOCK_BIT,SOUND_STATUS_FLAGS(a3)
	bne.b	fx_lock_still
	; The lock was just switched on, the record was loaded again, or a Sound was
	; received, which counts as edited.
	btst	#SOUND_STATUS_EDITED_BIT,SOUND_STATUS_FLAGS(a3)
	beq.b	fx_lock_keep
	clr.b	FX_LOCK_VALID(a2)
fx_lock_keep:
	lea	FX_LOCK_OWN(a2),a1
	jsr	fx_lock_get.l
	bset	#SOUND_STATUS_FX_LOCK_BIT,SOUND_STATUS_FLAGS(a3)
	tst.b	FX_LOCK_VALID(a2)
	beq.b	fx_lock_still
	lea	FX_LOCK_KEPT(a2),a1
	jsr	fx_lock_put.l
	bra.b	fx_lock_done
fx_lock_still:
	jsr	fx_lock_remember.l
fx_lock_done:
	move.l	a3,d0
	movem.l	(sp)+,d3-d4/a2-a3
	rts
fx_lock_no_effect:
	; The Instruments 4 to 8 have no effect.
	movem.l	d3/a3,-(sp)
	moveq	#1,d3
	add.w	d0,d3
	jsr	platform_select_or_initialize_sound.l
	movea.l	d0,a3
	bsr.b	fx_lock_copied
	move.l	a3,d0
	movem.l	(sp)+,d3/a3
	rts

fx_lock_copied:
	; The record A3 of the Sound D3.w - 1 can be a copy of the one that another
	; Instrument has with the effect that it keeps.
	bclr	#SOUND_STATUS_FX_LOCK_BIT,SOUND_STATUS_FLAGS(a3)
	beq.b	fx_lock_copied_done
	lea	FX_LOCK_RAM.w,a1
	moveq	#FX_LOCK_INSTRUMENTS,d1
fx_lock_find:
	cmp.w	FX_LOCK_SOUND(a1),d3
	beq.b	fx_lock_found
	lea	FX_LOCK_ENTRY_BYTES(a1),a1
	dbra	d1,fx_lock_find
fx_lock_copied_done:
	rts
fx_lock_found:
	lea	FX_LOCK_OWN(a1),a1
	jmp	fx_lock_put.l

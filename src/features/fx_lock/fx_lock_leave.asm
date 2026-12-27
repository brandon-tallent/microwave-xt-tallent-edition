fx_lock_leave:
	; The Sound of the entry A2 is no longer chosen: its record has its own
	; effect again.
	move.w	FX_LOCK_SOUND(a2),d2
	beq.b	fx_lock_leave_done
	movea.w	FX_LOCK_RECORD(a2),a3
	clr.l	FX_LOCK_SOUND(a2)
	subq.w	#1,d2
	cmp.w	STORAGE_SOUND_RECORD_IDENTIFIER_OFFSET(a3),d2
	bne.b	fx_lock_leave_done
	tst.b	GLOBAL_FX_LOCK.w
	beq.b	fx_lock_leave_off
	btst	#SOUND_STATUS_FX_LOCK_BIT,SOUND_STATUS_FLAGS(a3)
	bne.b	fx_lock_leave_on
	tst.b	FX_LOCK_VALID(a2)
	bne.b	fx_lock_leave_done
fx_lock_leave_on:
	bsr.w	fx_lock_remember
	bra.b	fx_lock_give_back
fx_lock_leave_off:
	; Without the lock an effect that was changed since stays with its Sound.
	clr.b	FX_LOCK_VALID(a2)
	lea	FX_LOCK_KEPT(a2),a1
	lea	fx_lock_bytes(pc),a0
	moveq	#FX_LOCK_SETTINGS-1,d1
fx_lock_compare:
	moveq	#0,d0
	move.b	(a0)+,d0
	move.b	(a3,d0.w),d0
	cmp.b	(a1)+,d0
	dbne	d1,fx_lock_compare
	beq.b	fx_lock_give_back
	bclr	#SOUND_STATUS_FX_LOCK_BIT,SOUND_STATUS_FLAGS(a3)
fx_lock_give_back:
	bclr	#SOUND_STATUS_FX_LOCK_BIT,SOUND_STATUS_FLAGS(a3)
	beq.b	fx_lock_leave_done
	lea	FX_LOCK_OWN(a2),a1
	; Falls through.

fx_lock_put:
	; The effect at A1 goes to the record A3.
	lea	fx_lock_bytes(pc),a0
	moveq	#FX_LOCK_SETTINGS-1,d1
fx_lock_put_byte:
	moveq	#0,d0
	move.b	(a0)+,d0
	move.b	(a1)+,(a3,d0.w)
	dbra	d1,fx_lock_put_byte
fx_lock_leave_done:
	rts

fx_lock_store:
	; Before a Store packs the record A0.
	bclr	#SOUND_STATUS_FX_LOCK_BIT,SOUND_STATUS_FLAGS(a0)
	beq.b	fx_lock_store_edited
	tst.b	GLOBAL_FX_LOCK.w
	bne.b	fx_lock_store_own
	bset	#SOUND_STATUS_FX_LOCK_BIT,SOUND_STATUS_FLAGS(a0)
	moveq	#1,d0
	rts
fx_lock_store_own:
	movem.l	a0/a2-a3,-(sp)
	movea.l	a0,a3
	lea	FX_LOCK_RAM-FX_LOCK_ENTRY_BYTES.w,a2
	moveq	#FX_LOCK_INSTRUMENTS,d0
fx_lock_store_find:
	lea	FX_LOCK_ENTRY_BYTES(a2),a2
	cmpa.w	FX_LOCK_RECORD(a2),a3
	dbeq	d0,fx_lock_store_find
	bne.b	fx_lock_store_found_none
	bsr.b	fx_lock_remember
	lea	FX_LOCK_OWN(a2),a1
	bsr.b	fx_lock_put
fx_lock_store_found_none:
	movem.l	(sp)+,a0/a2-a3
fx_lock_store_edited:
	moveq	#SOUND_STATUS_EDITED_MASK,d0
	and.b	SOUND_STATUS_FLAGS(a0),d0
	rts

fx_lock_remember:
	st	FX_LOCK_VALID(a2)
	lea	FX_LOCK_KEPT(a2),a1
	; Falls through.
fx_lock_get:
	; The effect of the record A3 goes to A1.
	lea	fx_lock_bytes(pc),a0
	moveq	#FX_LOCK_SETTINGS-1,d1
fx_lock_get_byte:
	moveq	#0,d0
	move.b	(a0)+,d0
	move.b	(a3,d0.w),(a1)+
	dbra	d1,fx_lock_get_byte
	rts

fx_lock_bytes:
	dc.b	SOUND_EFFECT_TYPE,SOUND_CHORUS_ENABLED
	dc.b	SOUND_FX_PARAMETER_1,SOUND_FX_PARAMETER_2,SOUND_FX_PARAMETER_3
	dc.b	SOUND_FX_PARAMETER_4,SOUND_FX_PARAMETER_5,SOUND_FX_PARAMETER_6
	if	*-fx_lock_bytes<>FX_LOCK_SETTINGS
	error	"fx_lock_bytes has FX_LOCK_SETTINGS bytes"
	endif

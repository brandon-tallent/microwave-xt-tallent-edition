; Kernels that the CPU writes when the main DSP runs.

DSP_KERNELS_BYTE_SHIFT  equ  8
DSP_KERNELS_ADDRESS     equ  $fffff
DSP_KERNELS_SPACE_SHIFT equ  4

dsp_kernels_load:
	; Reads the IDs of the DSPs as v2.33 does here and returns their table in D0.
	jsr	DSP_HOST_ID_TABLE_INIT.l
	movem.l	d0/d3-d4/a2,-(sp)
	lea	dsp_routines_table.l,a2
	bsr.b	dsp_kernels_load_run
	lea	dsp_kernels_table.l,a2
	bsr.b	dsp_kernels_load_run
	movem.l	(sp)+,d0/d3-d4/a2
	rts
dsp_kernels_load_run:
	bsr.b	dsp_kernels_word
	beq.b	dsp_kernels_load_done
	move.l	d2,d3
	bsr.b	dsp_kernels_word
	move.w	d2,d4
dsp_kernels_load_word:
	bsr.b	dsp_kernels_word
	move.l	#DSP_KERNELS_ADDRESS,d1
	and.l	d3,d1
	move.l	d3,d0
	swap	d0
	lsr.w	#DSP_KERNELS_SPACE_SHIFT,d0
	jsr	ui_dsp_memory_write.l
	addq.l	#1,d3
	subq.w	#1,d4
	bne.b	dsp_kernels_load_word
	bra.b	dsp_kernels_load_run
dsp_kernels_load_done:
	rts

dsp_kernels_word:
	moveq	#0,d2
	move.b	(a2)+,d2
	lsl.l	#DSP_KERNELS_BYTE_SHIFT,d2
	move.b	(a2)+,d2
	lsl.l	#DSP_KERNELS_BYTE_SHIFT,d2
	move.b	(a2)+,d2
	tst.l	d2
	rts

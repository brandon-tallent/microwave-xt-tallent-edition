; X-Mod: how Osc2 modulates Osc1, chosen per Sound (byte $08).

xmod_dsp_stream_next:
	tst.b	d5
	bne.b	xmod_dsp_stream_second
	lea	xmod_dsp_stream.l,a2
	lea	xmod_dsp_stream_end.l,a3
	addq.w	#1,d5
	jmp	DSP_HOST_STREAM_WAIT_READY.l
xmod_dsp_stream_second:
	cmpi.b	#1,d5
	bne.b	xmod_dsp_stream_private
	lea	xmod_dsp_stream_morph(pc),a2
	lea	xmod_dsp_stream_morph_end(pc),a3
	addq.w	#1,d5
	jmp	DSP_HOST_STREAM_WAIT_READY.l
xmod_dsp_stream_private:
	cmpi.b	#2,d5
	bne.b	xmod_dsp_stream_done
	movea.l	(a1)+,a3
	addq.w	#1,d5
	movea.l	a1,a2
	jmp	DSP_HOST_STREAM_WAIT_READY.l
xmod_dsp_stream_done:
	rts

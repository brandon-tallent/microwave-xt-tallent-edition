xmod_dsp_stream_morph:
	include	"features/xmod/dsp_stream_morph.inc"
xmod_dsp_stream_morph_end:
	if	(xmod_dsp_stream_morph_end-xmod_dsp_stream_morph)&1
	dc.b	0
	endif

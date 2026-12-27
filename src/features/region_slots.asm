; Extension region in place of the voice slots in the DSP stream: 915 bytes.
	include	"features/dsp_kernels/dsp_kernels_table.asm"
	if	(*)&1
	dc.b	0
	endif
	include	"features/waves/waves_need.asm"

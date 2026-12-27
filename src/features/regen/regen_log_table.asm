; Regen envelopes: the logarithm of regen_shape and regen_rate, read by tblu,
; in the space of v2.33's ui_install_control_source_callbacks (36 bytes from
; $108f94), which no page descriptor uses.

regen_log_table:
	dc.w	0,5732,11136,16248,21098,25711,30109,34312,38336
	dc.w	42196,45904,49472,52911,56229,59434,62534,65535
	dc.w	ROM_FILL_WORD

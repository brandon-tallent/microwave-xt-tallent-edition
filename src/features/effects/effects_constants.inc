; ---- Types ----
; The effect types of the Tallent Edition take numbers v2.33 leaves free
; between Amp Mod and the Delays.
EFFECT_TYPE_CHORUS    equ  1
EFFECT_TYPE_OVERDRIVE equ  6
EFFECT_TYPE_DELAY     equ  32
EFFECT_TYPE_LAST      equ  34
EFFECT_TYPE_SPIRAL    equ  8
EFFECT_TYPE_CRYSTAL   equ  9
EFFECT_TYPE_GROWL     equ  10
EFFECT_TYPE_HALL      equ  11
EFFECT_TYPE_ROOM      equ  12
FX_TYPE_FIRST         equ  EFFECT_TYPE_SPIRAL
FX_TYPE_LAST          equ  EFFECT_TYPE_ROOM
FX_TYPE_COUNT              equ  FX_TYPE_LAST-FX_TYPE_FIRST+1
; Their places in the menu, behind Mod Delay.
FX_MENU_FIRST         equ  11
FX_MENU_LAST          equ  FX_MENU_FIRST+FX_TYPE_COUNT-1

; ---- Records and lists ----
FX_RECORD_LAST        equ  12
FX_RECORD_SPARE       equ  14
FX_RING_WORDS         equ  1<<MIDI_DSP_GROUP_DELAY_BUFFER_SHIFT
FX_RING_MASK          equ  FX_RING_WORDS-1

FX_PLACE_MASK         equ  15
FX_PLACE_Y_BIT        equ  4
FX_PLACE_RING_BIT     equ  5
FX_PLACE_SETTING_BIT  equ  6
                                ; the setting's word of the cutoff curve,
                                ; shifted right by the value
FX_CODE_MARK          equ  $80
FX_PLACE_Y            equ  1<<FX_PLACE_Y_BIT
FX_PLACE_RING         equ  1<<FX_PLACE_RING_BIT
FX_PLACE_LINE         equ  1<<FX_PLACE_SETTING_BIT
FX_PLACE_CURVE        equ  FX_PLACE_LINE+FX_PLACE_RING

; (The macros' arguments have names that are no part of another name: ASL
; replaces them there too.)
FX_WORD	macro	argplace,argword
	dc.b	argplace,((argword)>>16)&BYTE_MASK,((argword)>>8)&BYTE_MASK,(argword)&BYTE_MASK
	endm
FX_X	macro	argplace,argword
	FX_WORD	argplace,argword
	endm
FX_Y	macro	argplace,argword
	FX_WORD	argplace+FX_PLACE_Y,argword
	endm
FX_X_RING	macro	argplace,argword
	FX_WORD	argplace+FX_PLACE_RING,argword
	endm
FX_Y_RING	macro	argplace,argword
	FX_WORD	argplace+FX_PLACE_Y+FX_PLACE_RING,argword
	endm
FX_X_LINE	macro	argplace,argword,argstep
	FX_WORD	argplace+FX_PLACE_LINE,argword
	dc.l	argstep
	endm
FX_Y_LINE	macro	argplace,argword,argstep
	FX_WORD	argplace+FX_PLACE_Y+FX_PLACE_LINE,argword
	dc.l	argstep
	endm
FX_Y_CURVE	macro	argplace,argshift
	FX_WORD	argplace+FX_PLACE_Y+FX_PLACE_CURVE,argshift
	endm
FX_CODE	macro
	dc.b	FX_CODE_MARK,0
	endm
; The first of a record's words when its kernel has a ring: the kernel, and
; how many words of the ring the initializer clears before it.
FX_KERNEL	macro	argkernel,argclear
	FX_X_RING	MIDI_DSP_GROUP_CLEAR_CURSOR_OFFSET,0
	FX_Y	MIDI_DSP_GROUP_CLEAR_CURSOR_OFFSET,argkernel
	FX_X	MIDI_DSP_GROUP_CLEAR_COUNT_OFFSET,((argclear)+MIDI_DSP_CLEAR_WORDS-1)/MIDI_DSP_CLEAR_WORDS-1
	endm
FX_END	macro	argword
	FX_WORD	0,argword
	endm

; ---- Types ----
; A row of fx_rows: the places of the list for the record and of those for the
; six settings, then the formats of the settings.
FX_ROW	macro	argrecord,argone,argtwo,argthree,argfour,argfive,argsix
	dc.w	argrecord-fx_rows,argone-fx_rows,argtwo-fx_rows,argthree-fx_rows,argfour-fx_rows,argfive-fx_rows,argsix-fx_rows
	endm
FX_FORMATS	macro	argone,argtwo,argthree,argfour,argfive,argsix
	dc.b	argone,argtwo,argthree,argfour,argfive,argsix
	endm
FX_ROW_LISTS          equ  2
FX_ROW_FORMATS        equ  FX_ROW_LISTS+2*EFFECT_PARAM_6
FX_ROW_BYTES          equ  FX_ROW_FORMATS+EFFECT_PARAM_6
FX_ROW_COUNT          equ  FX_TYPE_LAST-EFFECT_TYPE_CHORUS+1+EFFECT_TYPE_LAST-EFFECT_TYPE_DELAY+1
; A format: what the stored byte is XORed with for its place on the dial, 0 to
; 127.
FX_PLAIN              equ  0
FX_SIGNED             equ  64
FX_REVERSED           equ  127
FX_NAMED              equ  128
FX_SWITCH             equ  FX_NAMED+FX_PLAIN
FX_MIX                equ  FX_NAMED+FX_SIGNED
FX_BLEND              equ  FX_NAMED+FX_REVERSED

; ---- Controllers (effects_cc.asm) ----
; Free in v2.33 and in the Tallent Edition, and no number that MPE, RPNs or
; Bank Select use.
FX_PARA_1_CC          equ  66
FX_PARA_2_CC          equ  67
FX_PARA_3_CC          equ  68
FX_PARA_4_CC          equ  69
FX_PARA_5_CC          equ  96
FX_PARA_6_CC          equ  97

; ---- Settings ----
FX_CUT_PLACE          equ  9
FX_DRY_PLACE          equ  5
FX_MIX_STEP           equ  66052
FX_MIX_LEAST          equ  $fffffc
FX_DRY_STEP           equ  133152
FX_LOW_CUT_FIRST      equ  43
FX_LOW_CUT_SPAN       equ  85
FX_LOW_CUT_SHIFT      equ  3
FX_SAMPLE_BITS        equ  11
FX_SAMPLE             equ  1<<FX_SAMPLE_BITS
FX_DSP_FRACTION_BITS  equ  24
FX_OCTAVE             equ  12
FX_CENTER             equ  64
FX_FEEDBACK_SCALE     equ  62749
FX_GAIN_FULL          equ  $400000
FX_GAIN_SQUARE        equ  84
FX_RATE_OCTAVE        equ  6
FX_PERIOD_FIRST       equ  20734
; The settings of a group in its row of MIDI_RAM_EFFECT_PARAMETER_CACHE, words
; as stored.
FX_ROW_PARA_1         equ  0
FX_ROW_PARA_2         equ  2
FX_ROW_PARA_3         equ  4
FX_ROW_PARA_4         equ  6
FX_ROW_PARA_5         equ  8
FX_ROW_PARA_6         equ  10

; ---- Pages (effects_page.asm) ----
FX_CAPTION_STRIDE     equ  10
; How the display shows a setting on its dial, for
; ui_dispatch_display_parameter.
FX_SHOW_PLAIN         equ  0
FX_SHOW_SIGNED        equ  1
FX_SHOW_SWITCH        equ  4
FX_SHOW_MIX           equ  55

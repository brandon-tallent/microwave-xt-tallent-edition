; ---- Modulation ----
MOD_DEST_FX_PARA_1   equ  38
MOD_DEST_FX_PARA_2   equ  39
MOD_DEST_FX_PARA_3   equ  40
MOD_DEST_FX_PARA_4   equ  41
MOD_DEST_FX_PARA_5   equ  42
MOD_DEST_FX_PARA_6   equ  43
FRAME_SUM_FX_PARA_1  equ  FRAME_SUMS+4*MOD_DEST_FX_PARA_1
FXPARA_SETTINGS      equ  EFFECT_PARAM_6

; ---- Effect types ----

; ---- Effect state ----
; MIDI_EFFECT_UPDATE_DISPATCH keeps each value it sends, a word a setting in a
; group's row (MIDI_EFFECT_PARAMETER_CACHE_STRIDE bytes): the values the group
; plays.
FXPARA_SENT          equ  MIDI_RAM_EFFECT_PARAMETER_CACHE-2*EFFECT_PARAM_1

; ---- RAM ----
FXPARA_VOICES        equ  OSC2_TABLE_RAM+OSC2_TABLE_RAM_BYTES
FXPARA_VOICES_BYTES  equ  4
FXPARA_ALL_GROUPS    equ  (1<<UI_EFFECT_GROUP_COUNT)-1

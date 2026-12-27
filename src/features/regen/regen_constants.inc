SOUND_ATTACK_CURVE    equ  $5b
SOUND_DECAY_CURVE     equ  $76
ENV_CURVE_LAST        equ  127
ENV_CURVE_SIGN        equ  $40
ENV_CURVE_SPAN        equ  64
ENV_FULL              equ  ENV_SIGNED_WORD_MAX

; A bend is what a curve makes of a stage, in halves of a curve step,
; -128..127.
REGEN_FALL_STOCK      equ  64

REGEN_K_OCTAVES_STEP  equ  4432
REGEN_POWER_ONE       equ  1<<15
REGEN_EXP_FRACTION    equ  $fff
REGEN_OCTAVES_LAST    equ  9
REGEN_SUM_BITS        equ  31-REGEN_OCTAVES_LAST
REGEN_LOG_ONE         equ  1<<28
REGEN_KEY_RISE        equ  $8000
REGEN_RATE_COUNT      equ  22
REGEN_RATE_MAX        equ  $1ffff
REGEN_ATTACK_INSTANT_LAST equ 8
REGEN_FIELD_DECAY     equ  1
REGEN_FIELD_SUSTAIN   equ  2
REGEN_FIELD_RELEASE   equ  3

REGEN_DSP_ON          equ  1
REGEN_DSP_START       equ  2
REGEN_DSP_HOLD        equ  4
REGEN_DSP_LEVEL_SHIFT equ  8
REGEN_DSP_KAPPA_MAX   equ  $7fffff
REGEN_KAPPA_RANGE_SHIFT equ 3
REGEN_PEAK_LINEAR     equ  258
REGEN_PEAK_DIVISOR    equ  1524
REGEN_PEAK_BITS       equ  23
REGEN_PEAK_RANGE_SHIFT equ 7
REGEN_TURN_SAMPLES    equ  9
REGEN_TURN_RECIPROCAL equ  7282
REGEN_TURN_SHIFT      equ  8
REGEN_FRAME_SHIFT     equ  9

; ---- Voice record ----
; What the Amp and the Filter envelope keep from frame to frame with a curve,
; a word each for the Filter and, REGEN_AMP past it, for the Amp envelope, as
; v2.33's two levels lie.
REGEN_AMP             equ  VOICE_AMP_ENVELOPE-VOICE_FILTER_ENVELOPE
REGEN_LEVEL           equ  VOICE_FILTER_ENVELOPE
REGEN_PART            equ  $6e
REGEN_KEY             equ  $72
REGEN_LAST            equ  $76
REGEN_SENT            equ  $7a
REGEN_SENT_NONE       equ  $ff
REGEN_MAKE            equ  $7b
REGEN_MAKE_ON         equ  CONTROL_7BIT_MAX
REGEN_MAKE_START      equ  -1
VOICE_GENERATION      equ  $82
VOICE_CURVES          equ  VOICE_GENERATION+2
VOICE_FALL_STEEPEST   equ  VOICE_CURVES+2
; The Amp gain's envelope word while the DSP runs the Amp envelope: the Attack
; sets it to the level, full at its end, and the DSP falls from there.
VOICE_REGEN_GAIN      equ  VOICE_NOISE_LEVEL+2

; ---- Plan of the Sound ----
REGEN_STAGE_FLIP      equ  0
REGEN_STAGE_OCTAVES   equ  2
REGEN_STAGE_RANGE     equ  4
REGEN_STAGE_TABLE     equ  8
REGEN_STAGE_BYTES     equ  12
; For a segment of the Wave or the Free envelope:
REGEN_SEGMENT_FLIP    equ  0
REGEN_SEGMENT_TABLE   equ  2
REGEN_SEGMENT_BYTES   equ  6
PLAN_RISE             equ  PLAN_CURVES+2
PLAN_FALL             equ  PLAN_RISE+REGEN_STAGE_BYTES
PLAN_FALL_PEAK        equ  PLAN_FALL+REGEN_STAGE_BYTES
PLAN_SEGMENT_RISE     equ  PLAN_FALL_PEAK+4
PLAN_SEGMENT_FALL     equ  PLAN_SEGMENT_RISE+REGEN_SEGMENT_BYTES
PLAN_CURVES_END       equ  PLAN_SEGMENT_FALL+REGEN_SEGMENT_BYTES

; ---- RAM ----
; The law's constants for one bend (regen_law): for the tables, for where in a
; stage a level is, and for the DSP's words.
REGEN_LAW_BEND        equ  (MOD_DEST_ORDER_INVERSE_RAM+MOD_DEST_ORDER_COUNT+1)&~1
REGEN_LAW_OCTAVES     equ  REGEN_LAW_BEND+2
REGEN_LAW_POWER       equ  REGEN_LAW_OCTAVES+2
REGEN_LAW_SHIFT       equ  REGEN_LAW_POWER+2
REGEN_LAW_RANGE       equ  REGEN_LAW_SHIFT+2
BOARD1_FLAG           equ  REGEN_LAW_RANGE+4
; A frame's part of a Decay or Release by its time (regen_rate), made at
; start-up in the vectors past v2.33's: a word each, 0 for time 0, which is
; all of it.
REGEN_RATE_RAM        equ  $100
REGEN_RATE_RAM_END    equ  REGEN_RATE_RAM+2*(CONTROL_7BIT_MAX+1)
; The three tables of a Sound, in its work area (WORK_CURVE_TABLES), for its
; Attacks and rising segments, its falls and its falling segments: 1 - S(a), a
; from 0 to 1, after a word that says for which size of bend, made even (0:
; straight, the part itself).
REGEN_TABLE_FINE_STEP equ  $100
REGEN_TABLE_FINE_END  equ  $2000
REGEN_TABLE_SHIFT     equ  3
REGEN_TABLE_STEP      equ  REGEN_TABLE_FINE_STEP<<REGEN_TABLE_SHIFT
REGEN_TABLE_PLACE_ADD equ  REGEN_TABLE_FINE_END-(REGEN_TABLE_FINE_END>>REGEN_TABLE_SHIFT)
REGEN_TABLE_PARTS     equ  REGEN_TABLE_FINE_END/REGEN_TABLE_FINE_STEP+($10000-REGEN_TABLE_FINE_END)/REGEN_TABLE_STEP
REGEN_TABLE_WORDS     equ  2
REGEN_TABLE_BYTES     equ  REGEN_TABLE_WORDS+2*(REGEN_TABLE_PARTS+1)
REGEN_TABLE_NONE      equ  -1
; The part a, a data register's word, to its place in a table, for tblu.
REGEN_TABLE_PLACE macro part
	cmpi.w	#REGEN_TABLE_FINE_END,part
	bcs.b	place
	lsr.w	#REGEN_TABLE_SHIFT,part
	addi.w	#REGEN_TABLE_PLACE_ADD,part
place:
	endm

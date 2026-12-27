; ---- RAM ----
; The bit of the slot whose block still misses waves, or 0.
WAVES_PENDING          equ  OSC2_TABLE_OWN_MASK+1
	if	WAVES_PENDING>=OSC2_TABLE_RAM+OSC2_TABLE_RAM_BYTES
	error	"WAVES_PENDING is outside the Osc2 table's RAM slice"
	endif
WAVES_RAM              equ  (FX_LOCK_RAM+FX_LOCK_RAM_BYTES+1)&~1
WAVES_RAM_BYTES        equ  10
WAVES_TODO             equ  WAVES_RAM
WAVES_TODO_BYTES       equ  (WAVE_LAST+1)/8
WAVES_SLOT             equ  WAVES_TODO+WAVES_TODO_BYTES
WAVE_SLOT_SHIFT        equ  6
WAVES_CURSOR             equ  WAVES_SLOT+1
	if	WAVES_CURSOR+1>WAVES_RAM+WAVES_RAM_BYTES
	error	"The state of the waves overflows its RAM slice"
	endif
EDITION_RAM_USED_END   equ  WAVES_RAM+WAVES_RAM_BYTES

; ---- A wave on its way to the DSPs (wave_upload.asm) ----
; The samples as words: the cycle from its last three samples on, then copies
; of 64 to 2 samples.
WAVE_WORK_WRAP_WORDS   equ  3
WAVE_WORK_CYCLE_WORDS  equ  2*SYNTH_WAVE_ROW_SIZE
WAVE_WORK_COPY_WORDS   equ  64+32+16+8+4+2
WAVE_WORK_BYTES        equ  (2*(WAVE_WORK_WRAP_WORDS+WAVE_WORK_CYCLE_WORDS+WAVE_WORK_COPY_WORDS)+3)&~3
WAVE_WORK_SAMPLE_0     equ  2*WAVE_WORK_WRAP_WORDS
WAVE_PACKET_SAMPLES    equ  85
WAVE_PACKET_WORDS      equ  (WAVE_PACKET_SAMPLES+2)/3
WAVE_PACKET_OVERRUN    equ  2*(3*WAVE_PACKET_WORDS-WAVE_PACKET_SAMPLES)
WAVE_PACKETS           equ  3
DSP_CHANNEL_LAST       equ  2

; ---- Wavetable 065 True PWM, which has no rows in the CPU's RAM but its Triangle and Square ----
WAVETABLE_TRUE_PWM     equ  64
WAVES_TRUE_PWM_ADDRESS equ  $1149b4
TRUE_PWM_PULSES        equ  61
TRUE_PWM_FIRST_SAMPLE  equ  50
TRUE_PWM_WIDTH         equ  64
TRUE_PWM_SKIP_1        equ  14
TRUE_PWM_SKIP_2        equ  23
TRUE_PWM_LEVEL         equ  $6400
TRUE_PWM_SAW_START     equ  $4000
TRUE_PWM_SAW_STEP      equ  $100

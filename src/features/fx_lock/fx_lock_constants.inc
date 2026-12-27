; FX Lock (Global 13): another Sound keeps the effect that plays.
GLOBAL_FX_LOCK        equ  GLOBAL_PARAMETERS+13
FX_LOCK_NUMBER        equ  13
SOUND_STATUS_FX_LOCK_BIT equ  6

FX_LOCK_SETTINGS      equ  8

; What is known of the Sound that is chosen, one entry for Sound mode and one
; for each Instrument with an effect group.
FX_LOCK_SOUND         equ  0
FX_LOCK_RECORD        equ  2
FX_LOCK_VALID         equ  4
FX_LOCK_KEPT          equ  6
FX_LOCK_OWN           equ  FX_LOCK_KEPT+FX_LOCK_SETTINGS
FX_LOCK_ENTRY_BYTES   equ  FX_LOCK_OWN+FX_LOCK_SETTINGS
FX_LOCK_INSTRUMENTS   equ  3
FX_LOCK_RAM           equ  (BOARD1_FLAG+2)&~1
FX_LOCK_RAM_BYTES     equ  (1+FX_LOCK_INSTRUMENTS)*FX_LOCK_ENTRY_BYTES

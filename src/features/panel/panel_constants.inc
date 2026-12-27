; ---- RAM ----
; What the panel shows, in the RAM of the XTk's own panel link
; (PANEL_QSPI_INIT), which an XT does not run.
PANEL_RAM              equ  PANEL_QSPI_RX_BITFIELDS
PANEL_SHOWN            equ  PANEL_RAM
PANEL_SHOWN_BYTES      equ  2*UI_DISPLAY_ROW_LENGTH
PANEL_SHOWN_LEDS       equ  PANEL_SHOWN+PANEL_SHOWN_BYTES
PANEL_PLACE            equ  PANEL_SHOWN_LEDS+4
PANEL_REFRESH          equ  PANEL_PLACE+1
PANEL_TURN             equ  PANEL_REFRESH+1
PANEL_EARLY            equ  PANEL_TURN+1
PANEL_MORE             equ  PANEL_EARLY+1
PANEL_ANSWER_TICK      equ  PANEL_MORE+2
PANEL_READ_TICK        equ  PANEL_ANSWER_TICK+2
PANEL_RAM_END          equ  PANEL_READ_TICK+2
	if	PANEL_ANSWER_TICK&1
	error	"The panel's words need even addresses"
	endif
	if	PANEL_RAM_END>PANEL_QSPI_RX_PENDING_WORD
	error	"What the panel shows overflows the RAM of the XTk's panel link"
	endif
; Frames that still leave the characters as they are: platform_clear_display
; sets it, the end of the UI service clears it.
PANEL_HOLD             equ  EDITION_RAM_END-2
PANEL_HOLD_FRAMES      equ  4

; ---- Frame ----
; The command for characters, their address and PANEL_RUN of them; or
; PANEL_RUN_WITH_LEDS, the LEDs and the contrast.
PANEL_RUN              equ  PLATFORM_QSPI_LAST_SLOT+1-2
PANEL_RUN_WITH_LEDS    equ  5
PANEL_TURNS            equ  6
PANEL_TURNS_LATE       equ  6
PANEL_PAUSE            equ  $70
PANEL_LINK_RUNS        equ  PLATFORM_QSPI_ENABLE|PANEL_PAUSE
PANEL_LINK_QUEUE       equ  SPCR2_SPIFIE_MASK|PLATFORM_QSPI_FULL_QUEUE_END
PANEL_SET_ADDRESS      equ  $80
PANEL_ROW_2_ADDRESS    equ  $40
PLATFORM_PANEL_LED_FLAGS_BITS4_6_MASK  equ  7

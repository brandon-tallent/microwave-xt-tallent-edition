fx_caption_words:
	; Nine characters and one for an even address.
FX_TEXT_MIX           equ  *-fx_caption_words
	dc.b	"   Mix    "
FX_TEXT_TIME          equ  *-fx_caption_words
	dc.b	"  Time    "
FX_TEXT_SIZE          equ  *-fx_caption_words
	dc.b	"  Size    "
FX_TEXT_FEEDBACK      equ  *-fx_caption_words
	dc.b	"Feedback  "
FX_TEXT_SHIFT         equ  *-fx_caption_words
	dc.b	"  Shift   "
FX_TEXT_PITCH         equ  *-fx_caption_words
	dc.b	"  Pitch   "
FX_TEXT_DEPTH         equ  *-fx_caption_words
	dc.b	"  Depth   "
FX_TEXT_SHIMMER       equ  *-fx_caption_words
	dc.b	" Shimmer  "
FX_TEXT_CHORUS        equ  *-fx_caption_words
	dc.b	" Chorus   "
FX_TEXT_DAMPING       equ  *-fx_caption_words
	dc.b	" Damping  "
FX_TEXT_SPREAD        equ  *-fx_caption_words
	dc.b	" Spread   "
FX_TEXT_WINDOW        equ  *-fx_caption_words
	dc.b	" Window   "
FX_TEXT_TONE          equ  *-fx_caption_words
	dc.b	"  Tone    "
FX_TEXT_LOW_CUT       equ  *-fx_caption_words
	dc.b	" Low Cut  "
FX_TEXT_DELAY         equ  *-fx_caption_words
	dc.b	"  Delay   "
FX_TEXT_REGEN         equ  *-fx_caption_words
	dc.b	"  Regen   "
FX_TEXT_INVERT        equ  *-fx_caption_words
	dc.b	" Invert   "
FX_TEXT_ATTACK        equ  *-fx_caption_words
	dc.b	" Attack   "
FX_TEXT_DECAY         equ  *-fx_caption_words
	dc.b	"  Decay   "
FX_TEXT_LEVEL         equ  *-fx_caption_words
	dc.b	"  Level   "
FX_TEXT_SHAPE         equ  *-fx_caption_words
	dc.b	"  Shape   "
FX_TEXT_FOLLOW        equ  *-fx_caption_words
	dc.b	" Follow   "
FX_TEXT_RATIO         equ  *-fx_caption_words
	dc.b	"  Ratio   "
	if	*-fx_caption_words>BYTE_MASK
	error	"fx_captions has a byte for a word's place"
	endif
fx_captions:
	; [Effect 2], in the order of fx_rows
	dc.b	FX_TEXT_FEEDBACK,FX_TEXT_DELAY,FX_TEXT_LOW_CUT
	dc.b	FX_TEXT_REGEN,FX_TEXT_DELAY,FX_TEXT_INVERT
	dc.b	FX_TEXT_DEPTH,FX_TEXT_DELAY,FX_TEXT_INVERT
	dc.b	FX_TEXT_MIX,FX_TEXT_ATTACK,FX_TEXT_DECAY
	dc.b	FX_TEXT_MIX,FX_TEXT_ATTACK,FX_TEXT_DECAY
	dc.b	FX_TEXT_MIX,FX_TEXT_TONE,FX_TEXT_LEVEL
	dc.b	FX_TEXT_SHAPE,FX_TEXT_FOLLOW,FX_TEXT_LOW_CUT
	dc.b	FX_TEXT_SHIFT,FX_TEXT_DAMPING,FX_TEXT_SPREAD
	dc.b	FX_TEXT_PITCH,FX_TEXT_DAMPING,FX_TEXT_WINDOW
	dc.b	FX_TEXT_DEPTH,FX_TEXT_DAMPING,FX_TEXT_TONE
	dc.b	FX_TEXT_SHIMMER,FX_TEXT_TONE,FX_TEXT_LOW_CUT
	dc.b	FX_TEXT_CHORUS,FX_TEXT_TONE,FX_TEXT_LOW_CUT
	dc.b	FX_TEXT_DAMPING,FX_TEXT_LOW_CUT,FX_TEXT_SPREAD
	dc.b	FX_TEXT_DAMPING,FX_TEXT_LOW_CUT,FX_TEXT_RATIO
	dc.b	FX_TEXT_MIX,FX_TEXT_FEEDBACK,FX_TEXT_DAMPING
	if	*-fx_captions<>FX_ROW_COUNT*EFFECT_PARAM_3
	error	"a row of captions for each type"
	endif
	; [Effect] for our types
	dc.b	FX_TEXT_TIME,FX_TEXT_FEEDBACK,FX_TEXT_MIX
	dc.b	FX_TEXT_TIME,FX_TEXT_FEEDBACK,FX_TEXT_MIX
	dc.b	FX_TEXT_TIME,FX_TEXT_FEEDBACK,FX_TEXT_MIX
	dc.b	FX_TEXT_SIZE,FX_TEXT_FEEDBACK,FX_TEXT_MIX
	dc.b	FX_TEXT_SIZE,FX_TEXT_DECAY,FX_TEXT_MIX

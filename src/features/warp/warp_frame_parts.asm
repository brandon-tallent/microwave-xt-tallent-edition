warp_osc_mirror:
	moveq	#WARP_DSP_MIRROR,d2
	mulu.w	#WARP_MIRROR_KNEE_STEP,d1
	addi.l	#WARP_MIRROR_KNEE_ORIGIN,d1
	move.l	d1,d0
	move.l	d2,(a6)
	swap	d0
	clr.w	d1
	add.l	d1,d1
	move.l	d1,(a6)
	move.l	(warp_mirror_rising.l,d0.w*4),(a6)
	neg.w	d0
	move.l	(warp_mirror_falling.l,d0.w*4),(a6)
	jmp	(a0)
warp_osc_quantize:
	moveq	#WARP_DSP_QUANTIZE,d3
	move.w	(warp_quantize_powers.l,d1.w*2),d2
	mulu.w	#WARP_QUANTIZE_SCALE,d2
	addi.l	#WARP_QUANTIZE_FEWEST_FRACTION,d2
	move.l	d2,d1
	moveq	#WARP_QUANTIZE_DIVISOR_SHIFT,d0
	move.l	d3,(a6)
	lsr.l	d0,d1
	move.l	#WARP_QUANTIZE_NUMERATOR,d3
	divu.l	d1,d3
	move.l	d2,(a6)
	move.l	d3,(a6)
	move.l	d3,(a6)
	jmp	(a0)

warp_quantize_powers:
	dc.w	15751,15141,14550,13978,13424,12887,12367,11865
	dc.w	11378,10908,10453,10014,9589,9180,8784,8403
	dc.w	8034,7678,7336,7005,6686,6379,6085,5801
	dc.w	5526,5264,5011,4767,4533,4309,4094,3888
	dc.w	3689,3498,3316,3142,2975,2815,2662,2516
	dc.w	2376,2242,2115,1993,1877,1767,1661,1562
	dc.w	1466,1375,1290,1208,1130,1057,988,922
	dc.w	859,801,745,692,643,597,553,512
	dc.w	472,436,402,370,340,312,286,262
	dc.w	239,218,199,181,164,148,134,121
	dc.w	109,98,87,78,69,62,55,48
	dc.w	42,37,32,28,24,21,18,16
	dc.w	13,11,9,8,6,5,4,3
	dc.w	3,2,1,1,1,0,0,0
	dc.w	0,0,0,0,0,0,0,0
	dc.w	0,0,0,0,0,0,0,0
warp_mirror_slopes:
	dc.l	$555555,$400000,$333333,$2aaaaa,$249249,$200000
	dc.l	$1c71c7,$199999,$1745d1,$155555,$13b13b,$124924
	dc.l	$111111,$100000,$f0f0f,$e38e3,$d7943,$ccccc
	dc.l	$c30c3,$ba2e8,$b2164,$aaaaa,$a3d70,$9d89d
	dc.l	$97b42,$92492,$8d3dc
warp_mirror_rising   equ  warp_mirror_slopes-4*WARP_MIRROR_KNEE_MIN
warp_mirror_falling  equ  warp_mirror_slopes+4*(WARP_MIRROR_HALF_TURN-WARP_MIRROR_KNEE_MIN)
	if	*-warp_mirror_slopes<>4*(WARP_MIRROR_KNEE_MAX-WARP_MIRROR_KNEE_MIN+1)
	error	"warp_mirror_slopes needs one entry a knee"
	endif

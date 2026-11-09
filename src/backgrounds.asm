; PRG page for background data (8KB)
; 1 8KB page should contain 10 backgrounds (704 bytes each)
; As well as 10 attribute tables (64 bytes each)

StandardBG:
  .incbin "../res/nam/playfield/blankbg.nam"

StandardAttr:
	.incbin "../res/nam/newplayfield.atr"

HeartBG:
	.incbin "../res/nam/playfield/newheart.nam"

HeartAttr:
	.incbin "../res/nam/playfield/heartfield.atr"

SkullBG:
	.incbin "../res/nam/playfield/skullbg.nam"

SkullAttr:
	.incbin "../res/nam/playfield/skullfield.atr"
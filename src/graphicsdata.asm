; Graphics Data
; Raw Nametable data for the title screen.
; Built using http://fsp.fm/wrk/playpower/
TitleScreen:
	.incbin "../res/nam/deluxetitle.nam"

OptionsScreen:
  .incbin "../res/nam/options.nam"

;PlayScreen:
;  .incbin "../res/nam/playfield.nam"

PlayfieldTop:
  .incbin "../res/nam/playfield/fieldtop.nam"

PlayfieldBottom:
	.incbin "../res/nam/playfield/fieldbottom.nam"

SkullBGTop:
	.byte $DA, $82, $DA, $82, $DA, $82, $82, $82, $82, $B4, $B5, $82, $82, $82, $82, $DA, $82, $DA, $82, $DA

SkullBGBottom:
	.byte $93, $85, $85, $BE, $85, $BE, $85, $85, $85, $85, $85, $85, $85, $85, $85, $85, $85, $85, $BE, $85, $BE, $85, $85, $93

RetroCard:
  .incbin "../res/nam/retroredux.nam"

CreditsBG:
  .incbin "../res/nam/creditsred.nam"

Credits1ATR:
  .incbin "../res/nam/credits1.atr"

Credits2ATR:
  .incbin "../res/nam/credits2.atr"

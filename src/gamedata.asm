; Game Constants
  .alias LEFTWALL    	$0C
  .alias RIGHTWALL   	$ED
  .alias TOPWALL     	$24
  .alias BOTTOMWALL  	$D4
  .alias PADDLETOP 		$26
  .alias PADDLEBOTTOM $DA
  .alias PADDLELENGTH	$18
  .alias BOTTOMBOUND  $C0
  .alias TOPBOUND     $BD

  .alias STATETITLE     $00
  .alias STATEPLAYING   $01
  .alias STATEGAMEOVER  $02
  .alias STATETITLECARD $03
  .alias STATEOPTIONS   $04
  .alias STATECREDITS   $05
  .alias STATEPAUSED    $06
  .alias PADDLE1X       $18
  .alias PADDLE2X       $E2

  ; Smoke trail
  .alias BALLMAXSPEED   $05   ; BallSpeedY at which the smoke trail appears.
  .alias BALLHISTMASK   $07   ; Ball position history is 8 frames long.
  .alias PUFF3DELAY     $02   ; Frames behind the ball for each puff.
  .alias PUFF2DELAY     $04
  .alias PUFF1DELAY     $06
  .alias PUFF1TILE      $85   ; Small puff
  .alias PUFF2TILE      $86   ; Medium puff
  .alias PUFF3TILE      $87   ; Large puff

  ; AI difficulty
  .alias AILEVELS       $04   ; Easy, Normal, Hard, Cheating Bastard.
  .alias AIDEFAULT      $03   ; Cheating Bastard, the original AI.

; These are the locations in the PPU
; Memory where the tables should be changed.
; Found by starting at $2000 and counting
; forward 1 byte per tile (32 tiles per row).
  .alias  ScoreP1Loc        $284C
  .alias  ScoreP2Loc        $285B

; All Options Strings are 10 ($0A) bytes long.
  .alias  OptionsModeLoc    $28F3
  .alias  OptionsTilesLoc		$2933
  .alias  OptionsTextLoc    $2973
  .alias  OptionsMusicLoc   $29B3

; The AI string is 16 ($10) bytes long, to fit "Cheating Bastard".
  .alias  OptionsAILoc      $29ED

  .alias  gameOverField     $29CB
  .alias  pressStartField   $29E6

; The strip of the playfield covered by the pause message,
; and where that strip starts in the current background.
  .alias  PauseRowLoc       $28E4
  .alias  PauseRowBG        $44
  .alias  PauseRowLength    $17

; Aliases for partial playfield rendering
  .alias 	PlayfieldBGCenter				$28A0
  .alias  PlayfieldBGBottom				$2B60
  .alias 	PlayfieldBorderTop 			$2886
  .alias 	PlayfieldBorderBottom 	$2B64

ModeString0:
  .byte "  Standard"

ModeString1:
  .byte "   Extreme"

TileString0:
  .byte "Old School"

TileString1:
  .byte "SkullBones"

TileString2:
  .byte "CandyHeart"

FontString0:
  .byte "  Retro PC"

FontString1:
  .byte "AltReality"

FontString2:
  .byte " Boxy Bold"

FontString3:
  .byte "AllYerBase"

FontString4:
	.byte "  Iriquois"

FontString5:
	.byte "    SR-388"

FontString6:
	.byte "     Kodos"

FontString7:
	.byte " Creampuff"

;BGTable:
;  .word 

MusicString0:
  .byte "  Holder 1"

MusicString1:
  .byte "  Holder 2"

MusicString2:
  .byte "  Holder 3"

; AI difficulty names, 16 bytes each, indexed by OptionsAIIndex * 16.
AIStrings:
  .byte "            Easy"
  .byte "          Normal"
  .byte "            Hard"
  .byte "Cheating Bastard"

; How many pixels per frame the AI paddle moves.
AISpeedTable:
  .byte $01, $02, $03, $04

; The AI only chases the ball once BallX reaches this point.
; Lower values mean the AI starts reacting sooner.
AIReactTable:
  .byte $A0, $80, $40, $00

TitleCursors:
  .byte $97, $9E, $A7, $AE, $B7, $BE

OptionsCursors:
  .byte $36, $46, $56, $66, $76

scoreRow:
  .byte "  Player 1: 0    Player 2: 0    "

scoreWin:
  .byte "WIN"

scoreLose:
  .byte "LOSE"

gameOverLine1:
  .byte "GAME OVER!"

gameOverLine2:
  .byte "Press A to continue."

scoreTable:
  .byte "0", "1", "2", "3", "4", "5", "6", "7", "8", "9"
; Game engine

 .include "titlecard.asm"
 .include "titlescreen.asm"
 .include "creditscreen.asm"
 .include "options.asm"
 .include "gameplay.asm"

SwitchGameBanks:
  STX MMC3BankControl
  STY MMC3BankSelect
  RTS

.macro setGameSprites
  LDX #CHR1K2
  LDY #_1
  STY SpriteBank
  JSR SwitchGameBanks
.macend

.macro setPlayfieldAttr ; `setPlayfieldAttr Background, Attribute
  LDX #<_1
  LDY #>_1
  JSR SetFieldBG
  LDX #<_2
  LDY #>_2
  JSR SetFieldAttr
.macend

EnginePaused:

  LDA ButtonsP1
  AND #BUTTON_A
  BEQ +
  JSR RestorePauseRow
  JSR ResetScroll
  LDA #STATEPLAYING
  STA GameState
* RTS

EngineGameOver:

  LDA ButtonsP1
  AND #BUTTON_A
  BEQ +
  LDA #$00
  STA PlayScoreSound
  LDA #STATETITLE
  STA GameState
* RTS

CheckPauseTimer:
  LDA GamePaused        ; Check if pause flag is set.
  CMP #$01
  BNE ++                ; If it isn't, skip ahead and return.
  LDX FrameCounter      ; Read out the frame counter.
  INX                   ; Increment frame counter on X register.
  CPX #$3C              ; Is the frame counter at 60? (1 second)
  BNE +                 ; If not, skip the next two instructions.
  INC PauseTimer        ; Increment the pause timer by one second.
  LDX #$00              ; Reset the frame counter on X.
* STX FrameCounter      ; Store new X value into frame counter.

  LDA PauseTimer                ; Read pause timer (updated once per second).
  CMP PauseDuration             ; Has the duration passed?
  BNE +                         ; If not, branch ahead.
  LDA #$00                      ; If so, clear out the accumulator.
  STA PauseTimer                ; Clear the pause timer.
  STA PauseDuration             ; Clear pause duration.
  STA GamePaused                ; Unpause the game logic.
* RTS

DrawScore:
  LDA ScoreP1Updated
  BEQ +
  JSR SetScoreP1
  LDA #$00
  STA ScoreP1Updated

* LDA ScoreP2Updated
  BEQ +
  JSR SetScoreP2
  LDA #$00
  STA ScoreP2Updated
* RTS

ResetPlayfield:
  LDA #$01
  STA BallDown
  LDA #$00
  STA BallUp

  LDA #$20
  STA BallY

  LDA #$80
  STA BallX

  LDA #$02
  STA BallSpeedX
  STA BallSpeedY

  LDA #$78
  STA Paddle1YTop
  STA Paddle2YTop

  LDA #$90
  STA Paddle1YBot
  STA Paddle2YBot

  RTS

SetScoreP1:
  `setPPU ScoreP1Loc
  LDX ScoreP1
  CPX #$0A
  BEQ SetP1Win
  LDA scoreTable, X
  STA VRAMIO
  JMP SetP1Done

SetP1Win:
  `setPPU ScoreP1Loc
  LDX #$00
* LDA scoreWin, X
  STA VRAMIO
  INX
  CPX #$03
  BNE -
  `setPPU ScoreP2Loc
  LDX #$00
* LDA scoreLose, X
  STA VRAMIO
  INX
  CPX #$04
  BNE -
  JSR FamiToneMusicStop
  LDA #$03                ; Set the track
  JSR FamiToneMusicPlay   ; Play the track
  LDA #STATEGAMEOVER
  STA GameState
SetP1Done:
  RTS

SetScoreP2:
  `setPPU ScoreP2Loc
  LDX ScoreP2
  CPX #$0A
  BEQ SetP2Win
  LDA scoreTable, X
  STA VRAMIO
  JMP SetP2Done

SetP2Win:
  `setPPU ScoreP2Loc
  LDX #$00
* LDA scoreWin, X
  STA VRAMIO
  INX
  CPX #$03
  BNE -
  `setPPU ScoreP1Loc
  LDX #$00
* LDA scoreLose, X
  STA VRAMIO
  INX
  CPX #$04
  BNE -
  JSR FamiToneMusicStop
  LDA #$04
  JSR FamiToneMusicPlay
  LDA #STATEGAMEOVER
  STA GameState

SetP2Done:
  RTS

RotateBall:
  LDA BallFrame           ; Load the ball's frame counter.
  CMP #$10                ; Check if it's reached 16.
  BNE +                   ; If not, skip to the rotation logic.
  LDA #$00                ; If so, reset the counter.
  STA BallFrame           ; Store back into RAM.
* TAY                     ; Transfer A to Y
  LDX #$02                ; Load sprite attribute byte offset
  LDA BallSprite, X       ; Read default ball attributes.
  ORA BallAngle, Y        ; OR attributes with Rotation LUT + Frame offset.
  STA BallAttr            ; Store new attributes into OAM.
  LDA BallRotation, Y
  STA BallIndex
  INY                     ; Increment frame counter.
  STY BallFrame           ; Store back into RAM.
  RTS

UpdateSprites:
  ; The first OAM byte for a sprite is always
  ; The Y position, so to update Y, it's safe
  ; to write an 8-bit value directly to its 
  ; base address in memory.

  LDA GameState
  CMP #STATEPLAYING
  BNE +

  ; Update Ball
  LDA BallY
  STA Ball

  ; This doesn't necessarily need to be between
  ; the X and Y bytes, but I feel it's cleaner
  ; to update the OAM in sequence rather than
  ; doing it all in random order.
  
  JSR RotateBall

  ; X is always the 4th OAM byte, so we update
  ; that by either writing to Base+3, or by
  ; Declaring an X variable in our OAM copy
  ; Stored 3 bytes ahead of the first OAM byte.
  LDA BallX
  STA BallXPos

  ; Update Player 1 Paddle
  LDA Paddle1YTop
  STA PaddleP1Top
  CLC
  ADC #$08
  STA PaddleP1Mid
  CLC
  ADC #$08
  STA PaddleP1Bot

  ; Update Player 2 Paddle
  LDA Paddle2YTop
  STA PaddleP2Top
  CLC
  ADC #$08
  STA PaddleP2Mid
  CLC
  ADC #$08
  STA PaddleP2Bot

* LDA GameState
  CMP #STATEGAMEOVER
  BNE +
  JSR RotateBall

* LDA GameState
  CMP #STATETITLE
  BNE ++

  LDY TitleCursorIndex  ; Pull current cursor index
  LDA TitleCursors, Y   ; Load position + index from LUT
  STA TitleCursor       ; Store position
  LDX #$01              ; Start on byte 1 of cursor OAM
* LDA TCSprite, X       ; Pull attribute byte
  STA TitleCursor, X    ; Store attribute byte
  INX                   ; Increment X
  CPX #$04              ; Are we finished yet?
  BNE -                 ; Nope, loop back.

* LDA GameState
  CMP #STATEOPTIONS
  BNE UpdateSpritesDone

  LDY OptionsCursorIndex  ; Pull current cursor index
  LDA OptionsCursors, Y   ; Load position + index from LUT
  STA OptionsCursor       ; Store position
  LDX #$01                ; Start on byte 1 of cursor OAM
* LDA OCSprite, X         ; Pull attribute byte
  STA OptionsCursor, X    ; Store attribute byte
  INX                     ; Increment X
  CPX #$04                ; Are we finished yet?
  BNE -                   ; Nope, loop back.

UpdateSpritesDone:
  RTS
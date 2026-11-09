EngineTitle:
  LDA TitleShowing	 	; Check if the title screen is already showing.
  CMP #$01
  BEQ ReadTitleInput				; If yes, skip the rendering and setup code.

  LDA #$01
  STA TitleShowing
  LDA #$00
  STA TitleCardShowing
  STA FieldRendered
  STA GameOverShowing
  STA OptionsShowing
  STA CreditsShowing
  STA CreditsScreen
  JSR DisableGFX

  `LoadBGPalette titleBGPal                 ; Load the default game palette.
  LDX #CHR2K0
  LDY #TitleScreenBank
  JSR SwitchGameBanks

  LDX #<TitleScreen
  LDY #>Titlescreen
  LDA #NT2
  JSR RenderNameTable
  
  ; Check for 4-player adapter.
  JSR Check4Players
  LDA HasFourScore
  CMP #$01
  BEQ +

  JSR Clear4PlayersTitle  ; If only 2 players, remove 3P and 4P lines.
  JSR ResetScroll         ; Reset the scroll after writing to nametable.

* `ConfigurePPU NMIonVBlank|BGAddr0|Sprite8x8|SprAddr1|PPUInc1|NameTable20
  JSR ClearSprites
  JSR EnableGFX

  ; Set some initial game stats
  JSR ResetPlayfield
  
  LDA #$00
  STA BallLeft    ; Clear the left-moving flag.
  STA BallFrame   ; Set frame lookup to zero.
  STA GamePaused  ; Ensure game is unpaused.

  ; Clear out the scores.
  STA ScoreP1
  STA ScoreP2

  ; Set up the title music.
  LDA #$01                      ; Select Track #2 (LawnMower Title)
  STA BallRight   ; Set the ball moving right.
  JSR FamiToneMusicPlay         ; Hit the music!

ReadTitleInput:
  ; Read controller 1
  LDA ButtonsP1
  AND #BUTTON_START     ; Is start pressed?
  BEQ TitleDPad         ; If not, skip to the D-Pad.
  
  ; NOTE: NES button states are active-low, so if
  ; the particular button bit is set to 0, it means
  ; it's pressed. This is why we BEQ instead of BNE.

  CMP BufferP1          ; Compare button state to previous state
  BEQ TitleDPad         ; Skip if button held.

  LDA TitleCursorIndex
  CMP #$00
  BNE +
  LDA #$01
  STA numPlayers
  LDA #STATEPLAYING     ; 1P Game selected, set "PLAYING" state.
  STA GameState

* LDA TitleCursorIndex
  CMP #$01
  BNE +
  LDA #$02
  STA numPlayers
  LDA #STATEPLAYING     ; 2P Game selected, set "PLAYING" state.
  STA GameState

* LDA TitleCursorIndex
  CMP #$02
  BNE +
  LDA #$03
  STA numPlayers
  LDA #STATEPLAYING     ; 3P Game selected, set "PLAYING" state.
  STA GameState

* LDA TitleCursorIndex
  CMP #$03
  BNE +
  LDA #$04
  STA numPlayers
  LDA #STATEPLAYING     ; 4P Game selected, set "PLAYING" state.
  STA GameState

* LDA TitleCursorIndex
  CMP #$04
  BNE +
  JSR FamiToneMusicStop
  LDA #STATEOPTIONS
  STA GameState

* LDA TitleCursorIndex
  CMP #$05
  BNE TitleDPad
  LDA #STATECREDITS
  STA GameState

TitleDPad:
  LDA ButtonsP1
  AND #DPAD_DOWN
  BEQ TitleUp
  CMP BufferP1
  BEQ TitleUp

  LDY TitleCursorIndex  ; Pull current cursor index
  INY                   ; Add one
  STY TitleCursorIndex  ; Store new cursor index
  CPY #$06              ; Is it out of bounds?
  BNE +                 ; If not, skip ahead.
  LDY #$00              ; If yes, reset to zero (wrap around)
  STY TitleCursorIndex  ; Store new cursor index

  ; Four Score Bounds Check
* LDA HasFourScore
  BNE TitleUp           ; Lines 3 and 4 are on the menu, nothing to skip.
  CPY #$02              ; Did we just step past 2 Players?
  BNE TitleUp
  LDY #$04              ; If so, hop over the missing lines to Options.
  STY TitleCursorIndex

TitleUp:
  LDA ButtonsP1
  AND #DPAD_UP
  BEQ TitleInputDone
  CMP BufferP1
  BEQ TitleInputDone

  LDY TitleCursorIndex  ; Pull current cursor index
  DEY                   ; Subtract one
  STY TitleCursorIndex  ; Store new cursor index
  CPY #$FF              ; Is it out of bounds?
  BNE +                 ; If not, skip ahead.
  LDY #$05              ; If yes, reset to index 5
  STY TitleCursorIndex  ; (wrap to bottom) and store

  ; Four Score Bounds Check
* LDA HasFourScore
  BNE TitleInputDone    ; Lines 3 and 4 are on the menu, nothing to skip.
  CPY #$03              ; Did we just step up from Options?
  BNE TitleInputDone
  LDY #$01              ; If so, hop over the missing lines to 2 Players.
  STY TitleCursorIndex

TitleInputDone:
  RTS

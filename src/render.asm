; This function sets the palette based on the index set in RAM.
; This allows us to set the proper sprite/BG palettes from the
; options screen, then switch back when loading a different screen
; (title, credits, etc.) and reload the proper palette at the
; start of gameplay. Just store the palette index from the options
; menu in the PaletteIndex variable, and call this function to set.
SetPalette:
  LDA PaletteIndex
  CMP #$00
  BNE +
  ; Old School
  `loadBGPalette OldSchoolBGPal
  `LoadSpritePalette OldSchoolSpritePal
* LDA PaletteIndex
  CMP #$01
  BNE +
  ; Skull & Bones
  `loadBGPalette skullBGPal
  `loadSpritePalette skullSpritePal

* LDA PaletteIndex
  CMP #$02
  BNE +
  ; Hearts
  `loadBGPalette heartBGPal
  `loadSpritePalette heartSpritePal
* RTS

;SetBGPtr:
;  `SetPointer BGPtr, BGTable

;.macro SetPointer    ; `SetPointer pointer, table
;  ASL
;  TAX
;  LDA _2+1,X
;  STA _1+1
;  LDA _2,X
;  STA _1
;.macend

; These two functions are self-explanatory. Just store the 
; low byte of the memory address in X, and the high byte in
; the Y register, and call this function. There are also
; macros to make this easier.

SetFieldBG:
  STX BgPtr
  STY BgPtr+1
  RTS

SetFieldAttr:
  STX AttrPtr
  STY AttrPtr+1
  RTS

; This just sets the initial sprite data and attributes in OAM.
InitSprites:
  ; Paddle 1 Top
  LDX #$00
* LDA Paddle1Top, X
  STA PaddleP1Top, X
  INX
  CPX #$04
  BNE -
  ; Paddle 1 Center
  LDX #$00
* LDA Paddle1Mid, X
  STA PaddleP1Mid, X
  INX
  CPX #$04
  BNE -
  ; Paddle 1 Bottom
  LDX #$00
* LDA Paddle1Bot, X
  STA PaddleP1Bot, X
  INX
  CPX #$04
  BNE -
  ; Paddle 2 Top
  LDX #$00
* LDA Paddle2Top, X
  STA PaddleP2Top, X
  INX
  CPX #$04
  BNE -
  ; Paddle 2 Center
  LDX #$00
* LDA Paddle2Mid, X
  STA PaddleP2Mid, X
  INX
  CPX #$04
  BNE -
  ; Paddle 2 Bottom
  LDX #$00
* LDA Paddle2Bot, X
  STA PaddleP2Bot, X
  INX
  CPX #$04
  BNE -
  ; Ball
  LDX #$00
* LDA BallSprite, X
  STA Ball, X
  INX
  CPX #$04
  BNE -
  RTS

; This is just a special case for the skull & bones theme,
; since the top and bottom borders are also different, due to
; the candles and spears coming up from the floor, and the
; chains and cage hanging from the ceiling. This may also be
; required for other themes, and will be expanded if necessary.
RenderSkullBorders:
  `setPPU PlayfieldBorderTop      ; Set the VRAM location to the top row.
  LDX #$00                        ; Set up a counter
* LDA SkullBGTop, X               ; Read out a border byte.
  STA VRAMIO                      ; Write to VRAM.
  INX                             ; Increment the counter and move ahead.
  CPX #$14                        ; Have we finished?
  BNE -                           ; If not, loop back.
  `setPPU PlayfieldBorderBottom   ; If so, set VRAM to the bottom row.
  LDX #$00                        ; Reset our counter.
* LDA SkullBGBottom, X            ; Same as above from here.
  STA VRAMIO
  INX
  CPX #$18
  BNE -
  RTS

RenderSplitField:

  LDA BGPtr+1         ; Load LSB of BgPtr
  STA BGPtrLow        ; Store for later

  `setPPU NameTable2  ; Set nametable address in PPU RAM
  
  ; Render the top part of the playfield
  LDX #$00            ; Clear byte counter
* LDA PlayfieldTop, X ; Load byte from top table
  STA VRAMIO          ; Store in PPU RAM
  INX                 ; Increment byte counter
  CPX #$A0            ; Have we reached the end? (160 bytes)
  BNE -               ; If not, loop back.
  
  `setPPU PlayfieldBGCenter
  ; Load the center backdrop  
  LDY #$00                  ; Use Y as byte counter, clear it.
  LDX #$02                  ; Set loop counter to 2 (512 bytes)

* LDA (BgPtr), Y          ; Load byte, addressed indirect + Y
  STA VRAMIO                ; Write to VRAM
  INY                       ; Increment byte counter.
  CPY #$FF                  ; Check byte limit
  BNE -                     ; Loop back.
  INC BgPtr+1             ; Start next 256-byte block
  DEX                       ; Decrease loop counter
  CPX #$00                  ; Are we done looping? (512 bytes read)
  BNE -                     ; If not, loop back again.

  ; Write the remaining 192 bytes.
* LDA (BgPtr), Y
  STA VRAMIO
  INY
  CPY #$C0
  BNE -

  ; Fill in the bottom of the playfield.
  `setPPU PlayfieldBGBottom
  LDX #$00                  ; Clear byte counter
* LDA PlayfieldBottom, X    ; Load byte from top table
  STA VRAMIO                ; Store in PPU RAM
  INX                       ; Increment byte counter
  CPX #$60                  ; Have we reached the end? (96 bytes)
  BNE -                     ; If not, loop back.

  ; Check for special cases (Skull BG for now)
  LDX BGBank
  CPX #SkullBGBank
  BNE +
  JSR RenderSkullBorders

  ; Finally, fill in the attribute table.
* `setPPU AttributeTable2
  LDY #$00                  ; Clear byte counter
* LDA (AttrPtr), Y          ; Load byte from top table
  STA VRAMIO                ; Store in PPU RAM
  INY                       ; Increment byte counter
  CPY #$40                  ; Have we reached the end? (64 bytes)
  BNE -                     ; If not, loop back.

  LDA BGPtrLow              ; Pull stored low byte of BG Pointer.
  STA BGPtr+1               ; Restore BG Pointer to normal.

  RTS                       ; TA-DAAAAAH! We're done!

; The same as InitSprites, but for the preview on the options screen.
RenderOptionsSprites:
  ; Paddle 1 Top
  LDX #$00
* LDA PreviewP1Top, X
  STA OptionsPaddle1Top, X
  INX
  CPX #$04
  BNE -
  ; Paddle 1 Center
  LDX #$00
* LDA PreviewP1Mid, X
  STA OptionsPaddle1Mid, X
  INX
  CPX #$04
  BNE -
  ; Paddle 1 Bottom
  LDX #$00
* LDA PreviewP1Bot, X
  STA OptionsPaddle1Bot, X
  INX
  CPX #$04
  BNE -
  ; Paddle 2 Top
  LDX #$00
* LDA PreviewP2Top, X
  STA OptionsPaddle2Top, X
  INX
  CPX #$04
  BNE -
  ; Paddle 2 Center
  LDX #$00
* LDA PreviewP2Mid, X
  STA OptionsPaddle2Mid, X
  INX
  CPX #$04
  BNE -
  ; Paddle 2 Bottom
  LDX #$00
* LDA PreviewP2Bot, X
  STA OptionsPaddle2Bot, X
  INX
  CPX #$04
  BNE -
  ; Ball
  LDX #$00
* LDA PreviewBall, X
  STA OptionsBall, X
  INX
  CPX #$04
  BNE -
  RTS

; These string rendering functions need more work, but they're 
; much more efficient now than they were. Perhaps a jump table
; will do the trick here? TODO: Research that shit.
RenderOptionsStringMode:
  LDY OptionsModeIndex
  CPY #$00
  BNE +
  ; ModeString0 - Standard
  LDX #<ModeString0
  LDY #>ModeString0
  STX ModeStrPtr
  STY ModeStrPtr+1

* LDY OptionsModeIndex
  CPY #$01
  BNE RenderModeString
  ; ModeString1 - Extreme
  LDX #<ModeString1
  LDY #>ModeString1
  STX ModeStrPtr
  STY ModeStrPtr+1

RenderModeString:
  ;LDA #>OptionsModeLoc
  ;STA PPUAddress
  ;LDA #<OptionsModeLoc
  ;STA PPUAddress+1
  ;JSR SetPPU
  `setPPU OptionsModeLoc
  LDY #$00
* LDA (ModeStrPtr), Y
  STA VRAMIO
  INY
  CPY #$0A
  BNE -

* RTS

RenderOptionsStringTiles:
  LDY OptionsTileIndex
  CPY #$00
  BNE +
  ; TileString0 - Old School

  LDA #$00
  STA PaletteIndex
  JSR SetPalette

  LDX #OldSchoolSpriteBank
  STX SpriteBank
  LDX #RetroBGBank
  STX BGBank

  LDX #<StandardBG
  LDY #>StandardBG
  JSR SetFieldBG

  LDX #<StandardAttr
  LDY #>StandardAttr
  JSR SetFieldAttr

  LDX #<TileString0
  LDY #>TileString0
  STX TileStrPtr
  STY TileStrPtr+1

* LDY OptionsTileIndex
  CPY #$01
  BNE +
  
  ; TileString1 - SkullBones
  ;JSR SetSkullFieldBG

  LDA #$01
  STA PaletteIndex
  JSR SetPalette

  LDX #SkullBGBank
  STX BGBank

  `setGameSprites SkullSpriteBank
  `setPlayfieldAttr SkullBG, SkullAttr

  LDX #<TileString1
  LDY #>TileString1
  STX TileStrPtr
  STY TileStrPtr+1

* LDY OptionsTileIndex
  CPY #$02
  BNE RenderTileString

  ; TileString2 - CandyHeart
  ;JSR SetHeartFieldBG

  LDA #$02
  STA PaletteIndex
  JSR SetPalette

  LDX #HeartSpriteBank
  STX SpriteBank
  LDX #HeartBGBank
  STX BGBank

  LDX #<HeartBG
  LDY #>HeartBG
  JSR SetFieldBG

  LDX #<HeartAttr
  LDY #>HeartAttr
  JSR SetFieldAttr

  LDX #<TileString2
  LDY #>TileString2
  STX TileStrPtr
  STY TileStrPtr+1

RenderTileString:
  LDX #CHR1K2
  LDY SpriteBank
  JSR SwitchGameBanks

  LDX #CHR2K1
  LDY BGBank
  JSR SwitchGameBanks
  `setPPU OptionsTilesLoc
  LDY #$00
* LDA (TileStrPtr), Y
  STA VRAMIO
  INY
  CPY #$0A
  BNE -

  RTS 

RenderOptionsStringText:
  LDY OptionsTextIndex
  CPY #$00
  BNE +
  ; FontString0 - Retro PC
  LDX #RetroFontBank
  STX FontBank
  LDX #<FontString0
  LDY #>FontString0
  STX FontStrPtr
  STY FontStrPtr+1

* LDY OptionsTextIndex
  CPY #$01
  BNE +
  ; FontString1 - AltReality
  LDX #AltFontBank
  STX FontBank
  LDX #<FontString1
  LDY #>FontString1
  STX FontStrPtr
  STY FontStrPtr+1

* LDY OptionsTextIndex
  CPY #$02
  BNE +
  ; FontString2 - Boxy Bold
  LDX #BoxyFontBank
  STX FontBank
  LDX #<FontString2
  LDY #>FontString2
  STX FontStrPtr
  STY FontStrPtr+1

* LDY OptionsTextIndex
  CPY #$03
  BNE +
  ; FontString3 - Zero Wing
  LDX #AYBFontBank
  STX FontBank
  LDX #<FontString3
  LDY #>FontString3
  STX FontStrPtr
  STY FontStrPtr+1

* LDY OptionsTextIndex
  CPY #$04
  BNE +
  ; FontString4 - Iriquois
  LDX #IriquoisFontBank
  STX FontBank
  LDX #<FontString4
  LDY #>FontString4
  STX FontStrPtr
  STY FontStrPtr+1

* LDY OptionsTextIndex
  CPY #$05
  BNE +
  ; FontString5 - SR-388
  LDX #SR388FontBank
  STX FontBank
  LDX #<FontString5
  LDY #>FontString5
  STX FontStrPtr
  STY FontStrPtr+1

* LDY OptionsTextIndex
  CPY #$06
  BNE +
  ; FontString6 - Kodos
  LDX #KodosFontBank
  STX FontBank
  LDX #<FontString6
  LDY #>FontString6
  STX FontStrPtr
  STY FontStrPtr+1

* LDY OptionsTextIndex
  CPY #$07
  BNE RenderTextString

  ; FontString7 - Creampuff
  LDX #CreampuffFontBank
  STX FontBank
  LDX #<FontString7
  LDY #>FontString7
  STX FontStrPtr
  STY FontStrPtr+1

RenderTextString:
  `setPPU OptionsTextLoc
  LDY #$00
* LDA (FontStrPtr), Y
  STA VRAMIO
  INY
  CPY #$0A
  BNE -
  
* LDX #CHR2K0
  LDY FontBank
  JSR SwitchGameBanks

  RTS

RenderOptionsStringMusic:
LDY OptionsMusicIndex
  CPY #$00
  BNE ++
  ; MusicString0
  `setPPU OptionsMusicLoc
  LDX #$00
* LDA MusicString0, X
  STA VRAMIO
  INX
  CPX #$0A
  BNE -

* LDY OptionsMusicIndex
  CPY #$01
  BNE ++
  ; MusicString1
  `setPPU OptionsMusicLoc
  LDX #$00
* LDA MusicString1, X
  STA VRAMIO
  INX
  CPX #$0A
  BNE -

* LDY OptionsMusicIndex
  CPY #$02
  BNE ++
  ; MusicString2
  `setPPU OptionsMusicLoc
  LDX #$00
* LDA MusicString2, X
  STA VRAMIO
  INX
  CPX #$0A
  BNE -

* RTS

RenderOptionsStringAI:
  `setPPU OptionsAILoc
  LDA OptionsAIIndex  ; Each AI string is 16 bytes long,
  ASL                 ; so multiply the index by 16 to
  ASL                 ; find the start of the string.
  ASL
  ASL
  TAX
  LDY #$00
* LDA AIStrings, X
  STA VRAMIO
  INX
  INY
  CPY #$10
  BNE -
  RTS

Clear4PlayersTitle:
  ; Clear "3 Players" Line
  `setPPU NameTable2+$2AC
  LDX #$09
  LDA #$00
* STA VRAMIO
  DEX
  CPX #$00
  BNE -
  ; Clear "4 Players" Line
  `setPPU NameTable2+$2CC
  LDX #$09
  LDA #$00
* STA VRAMIO
  DEX
  CPX #$00
  BNE -
  RTS

; Redux can blank the pause message with spaces because its field
; is empty, but the Deluxe themes have artwork behind it, so put
; the original tiles back from the current background instead.
RestorePauseRow:
  `setPPU PauseRowLoc
  LDY #PauseRowBG
* LDA (BgPtr), Y
  STA VRAMIO
  INY
  CPY #PauseRowBG+PauseRowLength
  BNE -
  RTS

; HonkeyPong Sprites
; Sprites are stored in OAM
; in the following order:
; Y Pos, Index, Attr, X Pos

Paddle1Top:
  .byte $78, $80, $00, $10	; Paddle 1 top
Paddle1Mid:
  .byte $80, $81, $00, $10	; Paddle 1 center
Paddle1Bot:
  .byte $88, $82, $00, $10	; Paddle 1 bottom

Paddle2Top:
  .byte $78, $80, $41, $E8	; Paddle 2 top
Paddle2Mid:
  .byte $80, $81, $41, $E8	; Paddle 2 center
Paddle2Bot:
  .byte $88, $82, $41, $E8	; Paddle 2 bottom

BallSprite:
  .byte $80, $83, $02, $7C	; Initial ball state

TCSprite:
  .byte $96, $83, $02, $50	; Title Cursor sprite

OCSprite:
  .byte $36, $83, $02, $20	; Options Cursor sprite

; TODO:	Construct sprite data for options sprite previews

PreviewP1Top:
  .byte $C0, $80, $00, $70	; Paddle 1 top
PreviewP1Mid:
  .byte $C8, $81, $00, $70	; Paddle 1 center
PreviewP1Bot:
  .byte $D0, $82, $00, $70	; Paddle 1 bottom

PreviewP2Top:
  .byte $C0, $80, $41, $90	; Paddle 2 top
PreviewP2Mid:
  .byte $C8, $81, $41, $90	; Paddle 2 center
PreviewP2Bot:
  .byte $D0, $82, $41, $90	; Paddle 2 bottom

PreviewBall:
  .byte $C8, $83, $02, $80	; Initial ball state

BallRotation:
  .byte $83, $83, $83, $83, $84, $84, $84, $84
  .byte $83, $83, $83, $83, $84, $84, $84, $84

BallAngle:
  .byte $00, $00, $00, $00, $00, $00, $00, $00
  .byte SpriteFlipY|SpriteFlipX, SpriteFlipY|SpriteFlipX, SpriteFlipY|SpriteFlipX, SpriteFlipY|SpriteFlipX
  .byte SpriteFlipY|SpriteFlipX, SpriteFlipY|SpriteFlipX, SpriteFlipY|SpriteFlipX, SpriteFlipY|SpriteFlipX
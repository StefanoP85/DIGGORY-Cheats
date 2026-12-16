' Visualizzatore completo livelli e sprite CGA -> EGA per DIGGORY.DTA
CLS
PRINT "Diggory (.DTA) Full Sprite & Level Viewer (EGA 16 Colors)"
FileName$ = "DIGGORY.DTA"

OPEN FileName$ FOR BINARY AS #1
IF LOF(1) = 0 THEN
  CLOSE #1
  KILL FileName$
  PRINT "File DIGGORY.DTA not found!"
  END
END IF
PRINT "Press left and right keys to change levels, ESC to exit."
PRINT "Press any key to continue..."
DO
LOOP WHILE INKEY$ = ""

DIM ByteVal AS STRING * 1
DIM PalEGA(0 TO 3) AS INTEGER

' Buffer per gli sprite 16x16 in SCREEN 7
DIM SprDiggory(1 TO 140) AS INTEGER
DIM SprEnemy(1 TO 140) AS INTEGER
DIM SprWall(1 TO 140) AS INTEGER
DIM SprCrystal(1 TO 140) AS INTEGER
DIM SprKey(1 TO 140) AS INTEGER
DIM SprEmpty(1 TO 140) AS INTEGER
DIM SprGoal(1 TO 140) AS INTEGER

' Conversione palette CGA (0..3) -> EGA 16 colori
' Puoi personalizzare i numeri (0=Nero, 4=Rosso, 6=Marrone, 10=Verde, 11=Ciano, 14=Giallo, 15=Bianco)
PalEGA(0) = 0
PalEGA(1) = 11
PalEGA(2) = 12
PalEGA(3) = 15

SCREEN 7, , 1, 0
CLS

' Caricamento degli sprite reali 16x16 da DIGGORY.DTA
OffsetDTA& = &H200 + 1: GOSUB LoadSprite16: GET (0, 0)-(15, 15), SprDiggory
OffsetDTA& = &H400 + 1: GOSUB LoadSprite16: GET (0, 0)-(15, 15), SprEnemy
OffsetDTA& = &H840 + 1: GOSUB LoadSprite16: GET (0, 0)-(15, 15), SprWall
OffsetDTA& = &H880 + 1: GOSUB LoadSprite16: GET (0, 0)-(15, 15), SprCrystal
OffsetDTA& = &H8C0 + 1: GOSUB LoadSprite16: GET (0, 0)-(15, 15), SprKey
OffsetDTA& = &H900 + 1: GOSUB LoadSprite16: GET (0, 0)-(15, 15), SprEmpty
OffsetDTA& = &H940 + 1: GOSUB LoadSprite16: GET (0, 0)-(15, 15), SprGoal

Level% = 0
MaxLevel% = (LOF(1) - &HB80) \ 264 - 1

ShowLevel:
CLS
SEEK #1, &HB80 + 1 + Level% * 264

FOR Row% = 0 TO 11
  FOR Col% = 0 TO 21
    GET #1, , ByteVal
    Code% = ASC(ByteVal)
    IF Col% < 20 THEN
      X% = Col% * 16
      Y% = Row% * 16
      SELECT CASE Code%
        CASE 32  ' ' ' (vuoto / galleria)
          PUT (X%, Y%), SprEmpty, PSET
        CASE 119 ' 'w' (muro)
          PUT (X%, Y%), SprWall, PSET
        CASE 99  ' 'c' (gemma / fungo)
          PUT (X%, Y%), SprCrystal, PSET
        CASE 104 ' 'h' (Diggory - posizione iniziale)
          PUT (X%, Y%), SprDiggory, PSET
        CASE 103 ' 'g' (uscita / obiettivo)
          PUT (X%, Y%), SprGoal, PSET
        CASE 107 ' 'k' (chiave)
          PUT (X%, Y%), SprKey, PSET
        CASE 98  ' 'b' (nemico)
          PUT (X%, Y%), SprEnemy, PSET
      END SELECT
    END IF
  NEXT Col%
NEXT Row%

LOCATE 25, 1
COLOR 14
PRINT "Level:"; Level%; "/"; MaxLevel%; " - ESC: exit";
PCOPY 1, 0

DO
  K$ = INKEY$
  IF K$ = CHR$(0) + "M" THEN
    GOSUB ClearKeyBuffer
    IF Level% < MaxLevel% THEN
      Level% = Level% + 1
      GOTO ShowLevel
    END IF
  ELSEIF K$ = CHR$(0) + "K" THEN
    GOSUB ClearKeyBuffer
    IF Level% > 0 THEN
      Level% = Level% - 1
      GOTO ShowLevel
    END IF
  ELSEIF K$ = CHR$(27) THEN
    GOTO CloseAndExit
  END IF
LOOP

LoadSprite16:
  CLS
  SEEK #1, OffsetDTA&
  FOR Y% = 0 TO 15
    FOR B% = 0 TO 3
      GET #1, , ByteVal
      V% = ASC(ByteVal)
      PSET (B% * 4 + 0, Y%), PalEGA((V% \ 64) AND 3)
      PSET (B% * 4 + 1, Y%), PalEGA((V% \ 16) AND 3)
      PSET (B% * 4 + 2, Y%), PalEGA((V% \ 4) AND 3)
      PSET (B% * 4 + 3, Y%), PalEGA(V% AND 3)
    NEXT B%
  NEXT Y%
RETURN

ClearKeyBuffer:
  DEF SEG = &H40
  POKE &H1A, PEEK(&H1C)
  POKE &H1B, PEEK(&H1D)
  DEF SEG
RETURN

CloseAndExit:
  CLOSE #1
  SCREEN 0
  WIDTH 80
  END

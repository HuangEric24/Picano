
#include <xc.inc>

GLOBAL check_position, Set_Do
GLOBAL Generate_Re, Set_Re
GLOBAL Generate_Mi, Set_Mi
GLOBAL Generate_Fa, Set_Fa
GLOBAL Generate_So, Set_So
GLOBAL Generate_La, Set_La
GLOBAL Generate_Ti, Set_Ti
Global Generate_Upper_Do, Set_Upper_Do
EXTRN X_COORD_H


PSECT music_code, class=CODE, reloc=2

check_position:
    MOVLW   0x02
    CPFSGT  X_COORD_H, A        ; Skip if X > 10
    BRA     Set_Do              ; If <= 10, go to Set
    GOTO    Generate_Re         ; If > 10, check next

Set_Do:
    MOVLW   0xBC
    MOVWF   CCPR4L, A
    MOVLW   0x3B
    MOVWF   CCPR4H, A
    RETURN
;Set_Do:
;    MOVLW   0xFF
;    MOVWF   CCPR4L, A
;    MOVLW   0xFF
;    MOVWF   CCPR4H, A
;    RETURN
; Re (D2) -> Check 10-20
Generate_Re:
    MOVLW   0x04
    CPFSGT  X_COORD_H, A
    BRA     Set_Re
    GOTO    Generate_Mi

Set_Re:
    MOVLW   0x35
    MOVWF   CCPR4L, A
    MOVLW   0x35
    MOVWF   CCPR4H, A
    RETURN

; Mi (E2) -> Check 20-30
Generate_Mi:
    MOVLW   0x06
    CPFSGT  X_COORD_H, A
    BRA     Set_Mi
    GOTO    Generate_Fa

Set_Mi:
    MOVLW   0x65
    MOVWF   CCPR4L, A
    MOVLW   0x2F
    MOVWF   CCPR4H, A
    RETURN

; Fa (F2) -> Check 30-40
Generate_Fa:
    MOVLW   0x08
    CPFSGT  X_COORD_H, A
    BRA     Set_Fa
    GOTO    Generate_So

Set_Fa:
    MOVLW   0xC0
    MOVWF   CCPR4L, A
    MOVLW   0x2C
    MOVWF   CCPR4H, A
    RETURN

; So (G2) -> Check 40-50
Generate_So:
    MOVLW   0x0A
    CPFSGT  X_COORD_H, A
    BRA     Set_So
    GOTO    Generate_La

Set_So:
    MOVLW   0xDC
    MOVWF   CCPR4L, A
    MOVLW   0x27
    MOVWF   CCPR4H, A
    RETURN

; La (A2) -> Check 50-60
Generate_La:
    MOVLW   0x0C
    CPFSGT  X_COORD_H, A
    BRA     Set_La
    GOTO    Generate_Ti

Set_La:
    MOVLW   0x83
    MOVWF   CCPR4L, A
    MOVLW   0x23
    MOVWF   CCPR4H, A
    RETURN


Generate_Ti:
    MOVLW   0x0E
    CPFSGT  X_COORD_H, A
    BRA     Set_Ti
    GOTO    Generate_Upper_Do
Set_Ti:
    MOVLW   0xA4
    MOVWF   CCPR4L, A
    MOVLW   0x1F
    MOVWF   CCPR4H, A
    RETURN
 


Generate_Upper_Do:
 
Set_Upper_Do:
    MOVLW   0xDD
    MOVWF   CCPR4L, A
    MOVLW   0x1D
    MOVWF   CCPR4H, A
    RETURN

; ==============================================================================
; WAVE GENERATOR MODULE (ccp.s)
; Generates 129Hz Square Wave on Pin RC1 (CCP2)

#include <xc.inc>

GLOBAL Wave_Init, Wave_ISR_Handler


; 0 = Access Bank, 1 = Banked Memory

;ACC_BANK    EQU 0
;BNK_BANK    EQU 1
;; 0 = Destination W, 1 = Destination File
;DEST_W      EQU 0
;DEST_F      EQU 1
;PSECT udata_acs
;ACC_BANK:    ds 1
;BNK_BANK:    ds 1
;DEST_W:      ds 1
;DEST_F:      ds 1
 
 

WAVE_LAT    EQU     LATC
WAVE_TRIS   EQU     TRISC
WAVE_PIN    EQU     1

PSECT wave_code, class=CODE, reloc=2


Wave_Init:
    ; 1. Configure Output Pin (RC1)
    BCF     WAVE_TRIS, WAVE_PIN, A

    ; 2. Configure Timer 1
    ; TMR1CS=00 (Fosc/4), T1CKPS=01 (1:2 Prescale), T1SYNC=1, RD16=1, ON=0
    ;MOVLW  0b00010010
    MOVLW   0b00010000
    MOVWF   T1CON, A

    ; 3. Configure CCP2 for Special Event Trigger (0x0B)
    MOVLW   0x0B
    MOVWF   CCP4CON, A
    
    ; 4. Set Compare Value for 129Hz (7752 = 0x1E48)
;    MOVLW   0xA4
;    MOVWF   CCPR4L, A
;    MOVLW   0x1F
;    MOVWF   CCPR4H, A

    ; 5. Select Timer 1 for CCP2 (CCPTMRS0)
    ; CCPTMRS0 is in Bank 15 (0xF59) on 18F87K22.
    Banksel CCPTMRS1                      ; Select Bank 15
    BCF     C4TSEL0        ; Read CCPTMRS0 (W, Banked)               
    BCF     C4TSEL1        ; Write back (Banked)
    MOVLB   0  ; 6. Configure Interrupts
    
    
    BCF     CCP4IF      ; Clear CCP2 Flag (PIR3 is in Access Bank on 87K22?)
                                    ; Note: PIR3 is at 0xFA4 (Access Bank High) -> OK
    BSF     CCP4IE      ; Enable CCP2 Interrupt
    BSF     PEIE       ; Enable PEIE
    BSF     GIE       ; Enable GIE

    ; 7. Start Timer
    BSF     TMR1ON
    RETURN

Wave_ISR_Handler:
    ; Check if CCP4 Interrupt fired
    BTFSS   CCP4IF      ; Skip next if Flag is SET
    RETURN                          ; Not our interrupt

    ; Clear Flag
    BCF     CCP4IF

    ; Toggle the Pin manually
    BTG     WAVE_LAT, WAVE_PIN, A
    retfie  f


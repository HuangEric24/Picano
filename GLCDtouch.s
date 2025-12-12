#include <xc.inc>

; ==============================================================================
; EXPORT SYMBOLS
; ==============================================================================
GLOBAL READ_X_COORDINATE, READ_Y_COORDINATE
GLOBAL X_COORD_L, X_COORD_H, Y_COORD_L, Y_COORD_H
GLOBAL DELAY_MS, ADC_Setup

; ==============================================================================
; VARIABLE ALLOCATION (Fix: Use DS 1, not EQU)
; ==============================================================================
PSECT udata_acs
X_COORD_L: DS 1   ; Linker will pick a safe address (e.g., 0x08)
X_COORD_H: DS 1   ; Linker will pick e.g., 0x09
Y_COORD_L: DS 1
Y_COORD_H: DS 1

; ==============================================================================
; CODE SECTION
; ==============================================================================
PSECT touch_code, class=CODE, reloc=2
ADC_Setup:
	 ; Configure analog pins
	MOVLB   15                  ; Switch to Bank 15 for ANSEL registers
    
	; Set AN7 (RF2) to analog for Y reading
	BSF     ANCON1, 7, 1        ; ANCON1 bit 7 controls AN7

	; Set AN10 (RF5) to analog for X reading
	BSF     ANCON2, 2, 1        ; ANCON2 bit 2 controls AN10

	MOVLB   0                   ; Return to Bank 0
	movlw   0x01	    ; select AN0 for measurement
	movwf   ADCON0, A        ; and turn ADC on
	movlw   0x30	    ; Select 4.096V positive reference
	movwf   ADCON1,	A   ; 0V for -ve reference and -ve input
	movlw   0xBE	    ; Right justified output
	movwf   ADCON2, A   ; Fosc/64 clock and acquisition times
	return    
; ==============================================================================
; SUBROUTINE: READ_X_COORDINATE
; ==============================================================================
READ_X_COORDINATE:
    ; 0. CONFIGURE ADC FORMAT (Crucial Fix!)
    ; ADCON2: Right Justified (Bit 7=1), Acq Time=20TAD, Clock=Fosc/64
  
   
    bcf	    TRISE, 4, A
    bcf	    TRISE, 5, A
    ; 1. CONFIGURE DRIVERS (Horizontal Gradient)
    BSF     LATE, 4, A         ; Drive A = HIGH
    BCF     LATE, 5, A         ; Drive B = LOW
    
    ; 2. CONFIGURE READ PIN (RF5)
    BSF     TRISF, 5, A        ; Input
    
    ; 3. SELECT ADC CHANNEL FOR RF5 (Channel 10)
    ; Channel 10 (1010) + ADON (1) = 0x29
    MOVLW   0x29               
    MOVWF   ADCON0, A

    
    
     CALL    DELAY_MS

    

    ; 5. START CONVERSION
     BSF     ADCON0, 1, A       ; Set GO bit

WAIT_X:
    BTFSC   ADCON0, 1, A       ; Wait for GO to clear
    BRA     WAIT_X 

    ; 6. SAVE RESULT
    MOVFF   ADRESL, X_COORD_L
    MOVFF   ADRESH, X_COORD_H
    
    RETURN

; ==============================================================================
; SUBROUTINE: READ_Y_COORDINATE
; ==============================================================================
READ_Y_COORDINATE:
    ; 0. CONFIGURE ADC FORMAT
    bcf	    TRISE, 4, A
    bcf	    TRISE, 5, A

    ; 1. CONFIGURE DRIVERS (Vertical Gradient)
    BCF     LATE, 4, A         ; Drive A = LOW
    BSF     LATE, 5, A         ; Drive B = HIGH

    ; 2. CONFIGURE READ PIN (RF2)
    BSF     TRISF, 2, A        ; Input

    ; 3. SELECT ADC CHANNEL FOR RF2 (Channel 7)
    ; Channel 7 (0111) + ADON (1) = 0x1D
    MOVLW   0x1D               
    MOVWF   ADCON0, A

    ; 4. ACQUISITION DELAY
    RCALL   DELAY_MS

    ; 5. START CONVERSION
    BSF     ADCON0, 1, A

WAIT_Y:
    BTFSC   ADCON0, 1, A
    BRA     WAIT_Y

    ; 6. SAVE RESULT
    MOVFF   ADRESL, Y_COORD_L
    MOVFF   ADRESH, Y_COORD_H

    RETURN

; ==============================================================================
; HELPER: Small Delay
; ==============================================================================
DELAY_MS:
    MOVLW   40
DELAY_LOOP:
    DECFSZ  WREG, F
    BRA     DELAY_LOOP
    RETURN
    
END
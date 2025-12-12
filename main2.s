; ==============================================================================
; MAIN MODULE
; Contains: Reset Vector, Startup, Main Loop, Touch Logic
; ==============================================================================
#include <xc.inc>
EXTRN check_0, check_f  
EXTRN Wave_Init, Wave_ISR_Handler ; Import from ccp.s
EXTRN check_position, Set_Do, Generate_Re, Set_Re,Generate_Mi,Set_Mi,Generate_Fa,Set_Fa,Generate_So,Set_So,Generate_La,Set_La,Generate_Ti,Set_Ti
    
EXTRN Generate_Upper_Do, Set_Upper_Do
; ------------------------------------------------------------------------------
; IMPORTS (External Functions & Variables)
; ------------------------------------------------------------------------------
; From GLCDtouch.s
EXTRN READ_X_COORDINATE, READ_Y_COORDINATE
EXTRN X_COORD_L, X_COORD_H, Y_COORD_L, Y_COORD_H, DELAY_MS

; From glcd.s
EXTRN GLCD_Init, GLCD_Clear, Draw_Even_Grid
EXTRN Delay_100ms, ADC_Setup

; ------------------------------------------------------------------------------
; RESET VECTOR
; ------------------------------------------------------------------------------
PSECT   code, abs
rst: ORG     0x0000
    GOTO    Start
org 0x0008
    goto    Wave_ISR_Handler

; ------------------------------------------------------------------------------
; MAIN CODE SECTION
; -----------------------------------------------------------------


; ==============================================================================
; STARTUP ROUTINE
; ==============================================================================
Start:
    ; Configure Oscillator (16MHz)
    MOVLB   0
    MOVLW   0x70
    MOVWF   OSCCON, A
    
    ; Wait for stabilization
    CALL    Delay_100ms
    
    ; Go to Main
    GOTO    Main

; ==============================================================================
; MAIN INITIALIZATION AND LOOP
; ==============================================================================
Main:
    ; Initialize Hardware
    CALL    GLCD_Init
    CALL    ADC_Setup
    CALL    Wave_Init
    
    ; Draw Graphics
    CALL    GLCD_Clear
    CALL    Draw_Even_Grid
    
    ; Fall through to touch read loop

; ------------------------------------------------------------------------------
; TOUCH SCREEN LOOP
; ------------------------------------------------------------------------------
GLCD_Touch_Read:
    CALL    READ_X_COORDINATE
    CALL    DELAY_MS
    bsf     TRISC, 1, A
    Call    check_0
    call    check_position
    CALL    DELAY_MS
    GOTO    GLCD_Touch_Read

END rst
#include <xc.inc>
    
    
  EXTRN X_COORD_L, X_COORD_H  
  global check_0, check_f 
  
PSECT checkpress_code, class=CODE, reloc=2
 check_0:
    movlw   0x00
    cpfseq  X_COORD_H  
    goto    check_f
    bsf     TRISC, 1, A
    bcf     PORTC, 1, A
    return
    
 check_f:
    movlw   0x0f
    cpfsgt  X_COORD_H, A  
    goto    enable_c
    bsf     TRISC, 1, A
    bcf     PORTC, 1, A
    return
    
 enable_c:
    bcf     TRISC, 1, A
    return
   
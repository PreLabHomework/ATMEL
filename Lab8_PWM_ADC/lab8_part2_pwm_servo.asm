;==============================================================================
; Lab 8 - Part 2: Fast PWM Servo Control via Pushbuttons
; Target : ATmega32 on STK500 (JTAGICE mkII)
; Clock  : 1 MHz
;
; Timer0 in Fast PWM, prescaler 64, drives OC0 (PB3) to make a ~50 Hz servo
; signal. Each of SW0..SW6 on PORTD selects one of seven positions (0..180
; deg in 30 deg steps) by loading the matching OCR0 compare value.
;
; PWM period @ prescaler 64, 1 MHz:  256 * 64 / 1e6 = 16.4 ms  (~61 Hz)
; High time = (OCR0 + 1) * 64 us.  OCR0 values below were tuned in-lab
; against the actual servo (the supplied datasheet did not match the motor).
; Theoretical pulse widths at 1 MHz / prescaler 64:
;   OCR0  8 -> 0.58 ms ->   0 deg   (empirically verified)
;   OCR0 12 -> 0.83 ms ->  30 deg
;   OCR0 17 -> 1.15 ms ->  60 deg
;   OCR0 21 -> 1.41 ms ->  90 deg
;   OCR0 26 -> 1.73 ms -> 120 deg
;   OCR0 30 -> 1.98 ms -> 150 deg
;   OCR0 34 -> 2.24 ms -> 180 deg
;==============================================================================

.include "m32def.inc"

.org 0x0000
    rjmp Init
.org 0x002A
Init:
    ldi   r16, LOW(RAMEND)
    out   SPL, r16
    ldi   r16, HIGH(RAMEND)
    out   SPH, r16

    ldi   r16, 0x00
    out   DDRD, r16           ; PORTD = switch inputs
    ldi   r16, 0xFF
    out   PORTD, r16          ; pull-ups on switches

    sbi   DDRB, 3             ; PB3 / OC0 as output (PWM pin)

    ldi   r16, 8
    out   OCR0, r16           ; start at 0 deg
    ldi   r16, 0x6B          ; WGM=fast PWM, COM=non-inverting, CS=prescaler 64
    out   TCCR0, r16

Main:
    in    r20, PIND           ; switches are active-low
    sbrs  r20, 0
    rjmp  sw0
    sbrs  r20, 1
    rjmp  sw1
    sbrs  r20, 2
    rjmp  sw2
    sbrs  r20, 3
    rjmp  sw3
    sbrs  r20, 4
    rjmp  sw4
    sbrs  r20, 5
    rjmp  sw5
    sbrs  r20, 6
    rjmp  sw6
    rjmp  Main

sw0:
    sbis  PIND, 0             ; wait for release (debounce)
    rjmp  sw0
    rcall Debounce
    ldi   r16, 8
    out   OCR0, r16
    rjmp  Main
sw1:
    sbis  PIND, 1
    rjmp  sw1
    rcall Debounce
    ldi   r16, 12
    out   OCR0, r16
    rjmp  Main
sw2:
    sbis  PIND, 2
    rjmp  sw2
    rcall Debounce
    ldi   r16, 17
    out   OCR0, r16
    rjmp  Main
sw3:
    sbis  PIND, 3
    rjmp  sw3
    rcall Debounce
    ldi   r16, 21
    out   OCR0, r16
    rjmp  Main
sw4:
    sbis  PIND, 4
    rjmp  sw4
    rcall Debounce
    ldi   r16, 26
    out   OCR0, r16
    rjmp  Main
sw5:
    sbis  PIND, 5
    rjmp  sw5
    rcall Debounce
    ldi   r16, 30
    out   OCR0, r16
    rjmp  Main
sw6:
    sbis  PIND, 6
    rjmp  sw6
    rcall Debounce
    ldi   r16, 34
    out   OCR0, r16
    rjmp  Main

Debounce:
    ldi   r16, 10
DbLoop:
    dec   r16
    brne  DbLoop
    ret

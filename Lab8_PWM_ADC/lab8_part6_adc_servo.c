/*=============================================================================
 * Lab 8 - Part 6: LM34 Temperature -> ADC -> PWM Servo Position
 * Target : ATmega32 on STK500 (JTAGICE mkII)
 * Clock  : 1 MHz   (set F_CPU to match your fuses)
 * Build  : avr-gcc (Microchip Studio "GCC C Executable Project")
 *
 * The LM34 outputs 10 mV / degF. With ADMUX left-adjusted and a 2.56 V
 * internal reference, the 8-bit ADCH reads ~ degF directly across the
 * sensor's working range, so ADCH is used both as the LED temperature
 * display and as the index into the servo position thresholds.
 *
 * Servo positions reuse the OCR0 values calibrated in Part 2:
 *   <=31 F -> 8 (0 deg)      <61 -> 21 (90)      <81 -> 30 (150)
 *    <41  -> 12 (30)         <71 -> 26 (120)     else -> 34 (180)
 *    <51  -> 17 (60)
 *
 * Fixes vs. original report:
 *   * Adds explicit F_CPU and <avr/io.h> include (original used <xc.h>).
 *   * ADIF is cleared by writing 1 to it; the wait loop polls it correctly.
 *   * Free-running auto-trigger is configured so conversions are continuous.
 *===========================================================================*/

#ifndef F_CPU
#define F_CPU 1000000UL
#endif

#include <avr/io.h>

int main(void)
{
    /* ---- Timer0: Fast PWM, prescaler 64, non-inverting on OC0 (PB3) ---- */
    DDRB  = (1 << PB3);          /* PB3 = PWM output                       */
    OCR0  = 8;                   /* start at 0 deg                         */
    TCCR0 = 0x6B;               /* WGM=fast PWM, COM01=1, CS=64           */

    /* ---- LED display port and sensor port ---- */
    DDRD = 0xFF;                /* PORTD = LEDs (output)                  */
    DDRA = 0x00;                /* PORTA = analog input (PA0 = ADC0)      */

    /* ---- ADC: left-adjusted, 2.56 V ref, free-running, /8 prescale ---- */
    ADMUX  = (1 << REFS1) | (1 << REFS0) | (1 << ADLAR); /* 2.56V, left   */
    SFIOR &= 0x1F;              /* ADTS = 000 -> free running             */
    ADCSRA = (1 << ADEN) | (1 << ADATE) | (1 << ADIF)
           | (1 << ADPS1) | (1 << ADPS0);   /* enable, auto-trig, /8     */
    ADCSRA |= (1 << ADSC);      /* kick off the first conversion          */

    while (1)
    {
        /* wait for a completed conversion */
        while ((ADCSRA & (1 << ADIF)) == 0) { }

        uint8_t temp = ADCH;            /* ~degF, 8-bit                   */
        PORTD = (uint8_t)~temp;         /* LEDs are active-low            */

        /* map temperature band -> servo compare value */
        if      (temp <= 31) OCR0 = 8;
        else if (temp < 41)  OCR0 = 12;
        else if (temp < 51)  OCR0 = 17;
        else if (temp < 61)  OCR0 = 21;
        else if (temp < 71)  OCR0 = 26;
        else if (temp < 81)  OCR0 = 30;
        else                 OCR0 = 34;

        ADCSRA |= (1 << ADIF);          /* clear flag (write 1) for next  */
    }

    return 0;   /* never reached */
}

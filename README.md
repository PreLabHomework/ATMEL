[![AVR Build](https://github.com/PreLabHomework/ATMEL/actions/workflows/avr-build.yml/badge.svg)](https://github.com/PreLabHomework/ATMEL/actions/workflows/avr-build.yml)

# AVR Embedded Control System

Register-level ATmega32 firmware using interrupts, timers, keypad input, SRAM,
ADC, PWM, and servo control.

> Reconstructed and corrected from completed ATmega32/STK500 laboratory
> experiments and surviving project materials.

Buildable, corrected, and commented source for three ECE microprocessor labs on
the **ATmega32 / STK500 / JTAGICE mkII** platform.

| Lab | Topic | Language | Files |
|-----|-------|----------|-------|
| 6 | External interrupts, priority, vector table, SREG/stack save | AVR asm | `Lab6_Interrupts/` |
| 7 | Timer0, prescalers, keypad scan, ASCII lookup, SRAM messages | AVR asm | `Lab7_Timers_Keypad/` |
| 8 | PWM servo control + LM34 ADC temperature sensing | AVR asm + C | `Lab8_PWM_ADC/` |

Each lab folder has its own `README.md` with wiring, math, build steps, and a
list of what changed from the original report.

## Target

- **MCU:** ATmega32 (registers used: `GICR`, `MCUCSR`, `TIFR`, `OCR0`,
  `SFIOR`, left-adjusted `ADCH`).
- **Clock:** 1 MHz assumed for all delay/timer math. Scale constants if your
  fuses differ (see each README).
- **Toolchain:** Atmel Studio 7 / Microchip Studio (AVRASM2 for `.asm`,
  avr-gcc for `.c`).

## Verification

All sources were build-checked during reconstruction:

- `.asm` files assemble clean with **avra 1.4.2** (`Assembly complete with no
  errors`). They use `m32def.inc`, which both AVRASM2 and avra provide.
- `lab8_part6_adc_servo.c` compiles clean with **avr-gcc 7.3** at
  `-Wall -Wextra` for `-mmcu=atmega32`.

(Assembling in Microchip Studio with AVRASM2 may surface trivial syntax-dialect
differences; none are expected here, but flag any and they're a one-line fix.)

## Quick start (Microchip Studio)

1. New Project → AVR Assembler (or GCC C Executable) → device **ATmega32**.
2. Drop in the relevant source file.
3. Build (F7), then Tools → Device Programming → JTAGICE mkII → program flash.

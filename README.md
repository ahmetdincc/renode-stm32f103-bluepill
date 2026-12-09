# STM32F103 Blue Pill for Renode

Platform files for running STM32F103C8T6 / STM32F103C6T6 "Blue Pill" firmware in
[Renode](https://github.com/renode/renode).

The `platforms/`, `scripts/single-node/` and `tests/platforms/` folders use the same layout as the
Renode repository, so those files can be copied there unchanged.

## Layout

| Path | What it is |
|---|---|
| `platforms/cpus/stm32f103x8.repl` | Medium-density STM32F103 (C8/R8/V8): 64 KB flash, 20 KB SRAM |
| `platforms/cpus/stm32f103x6.repl` | Low-density STM32F103 (C6/R6): 32 KB flash, 10 KB SRAM |
| `platforms/boards/stm32f103c8_bluepill.repl` | Blue Pill board with STM32F103C8T6 (LED on PC13) |
| `platforms/boards/stm32f103c6_bluepill.repl` | Blue Pill board with STM32F103C6T6 |
| `scripts/single-node/stm32f103c8_bluepill.resc` | Runs the demo binary on the Blue Pill |
| `tests/platforms/STM32F103C8_BluePill.robot` | Robot tests: UART output and LED blinking |
| `binaries/` | Prebuilt demo firmware used by the script and tests |
| `firmware/` | STM32CubeIDE projects: UART/LED demos (`renode_demo_buildA/B`) and an I2C test (`renode_i2c_test`) |
| `upstream/` | Patches prepared for renode-infrastructure |

## Quick start

Tested with Renode 1.17.0.

```sh
renode scripts/single-node/stm32f103c8_bluepill.resc   # Blue Pill with the demo firmware
```

Use your own firmware by setting `$bin` before including the script:

```
(monitor) $bin=@/path/to/firmware.elf
(monitor) include @scripts/single-node/stm32f103c8_bluepill.resc
(monitor) start
```

Run the tests:

```sh
renode-test tests/platforms/STM32F103C8_BluePill.robot
```

## What is modelled

| Peripheral | Address | IRQ | Model |
|---|---|---|---|
| Cortex-M3, NVIC (4 priority bits), SysTick 72 MHz | 0xE000E000 | | CortexM, NVIC |
| GPIOA-D (+E-G, needed by the AFIO model) | 0x40010800.. | | STM32F1GPIOPort |
| AFIO (EXTI routing, timer remaps) | 0x40010000 | | STM32F1AFIO |
| EXTI | 0x40010400 | 6-10, 23, 40 | STM32F4_EXTI |
| USART1-3 | 0x40013800, 0x40004400, 0x40004800 | 37-39 | STM32_UART |
| I2C1-2 | 0x40005400, 0x40005800 | 31-34 | STM32F1_I2C |
| SPI1-2 | 0x40013000, 0x40003800 | 35-36 | STM32SPI (F1) |
| TIM1-4 (72 MHz) | 0x40012C00, 0x40000000.. | 24-30 | STM32_Timer |
| DMA1 (7 channels) | 0x40020000 | 11-17 | STM32G0DMA |
| IWDG (LSI 40 kHz) | 0x40003000 | | STM32_IndependentWatchdog |
| CRC | 0x40023000 | | STM32_CRC |
| RCC, flash interface | 0x40021000, 0x40022000 | | Python: registers + ready flags |
| Bit-banding (peripherals, SRAM) | 0x42000000, 0x22000000 | | BitBanding |

The C6 variant has no USART3, I2C2, SPI2 or TIM4, as on the real chip.

## Not modelled

- ADC, bxCAN, USB, RTC, BKP, PWR, WWDG: accesses are logged and read as 0.
- The clock tree: RCC only stores registers and sets the ready flags; SysTick and timers always
  run as if SYSCLK = 72 MHz, and peripherals work even if their clock is not enabled.
- Pin-level signals of USART/I2C/SPI, pull-ups, electrical limits, low-power modes.

## Contributing to Renode

See `upstream/README.md`.

## License

MIT, see `LICENSE`. The STM32Cube HAL and CMSIS files under `firmware/*/Drivers` keep the
licenses in their folders.

<!-- TR: renode/renode'a açacağın PR'ın açıklaması. Başlık ilk satır. [#1124] yerine issue numarasını yaz. -->
<!-- TR: Branch adı: 1124-stm32f103_bluepill -->
<!-- TR: Değişiklikler renode-0001-stm32f103-bluepill.patch dosyasında: fork'unda `git am` ile uygula. -->

**Title:** [#1124] stm32f103: Add low- and medium-density platforms and Blue Pill board

Closes #1124.

### Changes

- `platforms/cpus/stm32f103x8.repl`: STM32F103x8 (medium density): 64 KB flash at 0x08000000
  (aliased at 0x0), 20 KB SRAM, USART1-3, I2C1-2, SPI1-2, TIM1-4, DMA1, EXTI, AFIO, GPIOA-D, IWDG,
  CRC, bit-banding. No FSMC, UART4/5, TIM5-14 or DMA2.
- `platforms/cpus/stm32f103x6.repl`: STM32F103x6 (low density): 32 KB flash, 10 KB SRAM, and no
  USART3, I2C2, SPI2 or TIM4.
- RCC: a Python peripheral that stores the registers and makes HSIRDY/HSERDY/PLLRDY, SWS, LSERDY
  and LSIRDY follow their enable bits, so the STM32Cube HAL clock configuration completes.
- Timers use 72 MHz (TIM1 on APB2 and TIM2-4 on APB1 x2 with SYSCLK = 72 MHz) instead of 10 MHz.
- `platforms/boards/stm32f103c8_bluepill.repl`, `stm32f103c6_bluepill.repl`: Blue Pill board,
  user LED on PC13 (active low).
- `scripts/single-node/stm32f103c8_bluepill.resc`, `tests/platforms/STM32F103C8_BluePill.robot`
  (added to `tests/tests.yaml`).

### Binary

The script and the test use a demo built with STM32CubeIDE (HAL): it toggles PC13 and prints
`hello` on USART1 every 500 ms. Could you host it on dl.antmicro.com under:

`stm32f103c8_bluepill-hello.elf-s_693236-aa796a14f7641f3ff88b9319433da5b27d35f1d1`

The ELF is attached to this PR; its sources are at
https://github.com/ahmetdincc/renode-stm32f103-bluepill/tree/main/firmware/renode_demo_buildB

### Testing

`renode-test tests/platforms/STM32F103C8_BluePill.robot` passes (with `--variable BIN:@<local ELF>`
until the binary is hosted). Also checked with a CubeMX project using I2C1, SPI1 and
USART1 on both the x8 and x6 platforms.

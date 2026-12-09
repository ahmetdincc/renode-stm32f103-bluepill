*** Variables ***
${UART}                         sysbus.usart1
${LED}                          sysbus.gpioPortC.led
${PLATFORM}                     @${CURDIR}/../../platforms/boards/stm32f103c8_bluepill.repl
${BIN}                          @${CURDIR}/../../binaries/stm32f103c8_bluepill-hello.elf

*** Keywords ***
Create Machine
    Execute Command             mach create
    Execute Command             machine LoadPlatformDescription ${PLATFORM}
    Execute Command             sysbus LoadELF ${BIN}

*** Test Cases ***
Should Print Hello On USART1
    Create Machine
    Create Terminal Tester      ${UART}

    Start Emulation

    Wait For Line On Uart       hello
    Wait For Line On Uart       hello

Should Blink User LED
    Create Machine
    Create LED Tester           ${LED}  defaultTimeout=2

    Assert LED Is Blinking      testDuration=4  onDuration=0.5  offDuration=0.5  pauseEmulation=true

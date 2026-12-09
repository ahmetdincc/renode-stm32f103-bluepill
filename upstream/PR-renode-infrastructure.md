<!-- TR: renode/renode-infrastructure'a açacağın PR'ın açıklaması. Önce renode/renode'da ayrı bir issue açman önerilir -->
<!-- TR: (bu repoda issue'lar kapalı olabilir; Renode issue'ları ana repoda tutuluyor). Patch: renode-infrastructure-0001-STM32F1_I2C-NACK.patch -->

**Title:** [#1126] STM32F1_I2C: Do not clear AF on SR1 read and handle STOP after a NACK

### Problem

`HAL_I2C_IsDeviceReady()` (STM32CubeF1) on an address with no device returns `HAL_TIMEOUT` in
Renode instead of `HAL_ERROR`, and the next transfer may hang:

1. `SR1.AF` is defined as read-to-clear. On the STM32F1 it is `rc_w0` (RM0008, 26.6.6): only
   writing 0 clears it. The HAL reads SR1 several times while waiting for ADDR or AF, so the first
   read clears AF and the HAL never sees the NACK.
2. After the NACK the HAL sets STOP while no transfer is in progress. The model treats it as the
   end of a pending read, leaves STOP set, and ignores the next START.

### Fix

- AF is `Read | WriteZeroToClear`.
- STOP with `dataState == Idle` only clears STOP, returns to slave mode and updates BUSY.

### Testing

An STM32CubeIDE firmware scanning the I2C bus (`HAL_I2C_IsDeviceReady` on empty addresses, then
reading WHO_AM_I of an MPU-6050 at 0x68), on the current nightly:

| | Device at 0x68 | No device at 0x68 |
|---|---|---|
| Current model | `HAL_OK`, WHO_AM_I = 0x68 | `HAL_TIMEOUT` (3) |
| With this fix | `HAL_OK`, WHO_AM_I = 0x68 | `HAL_ERROR` (1), as on hardware |

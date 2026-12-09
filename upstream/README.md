# Upstreaming to Renode

## Status (2026-12-08)

| What | Issue | PR | Fork branch |
|---|---|---|---|
| STM32F103x6/x8 platforms + Blue Pill board, script, test | [renode#1124](https://github.com/renode/renode/issues/1124) | [renode#1125](https://github.com/renode/renode/pull/1125) | `ahmetdincc/renode:1124-stm32f103_bluepill` |
| STM32F1_I2C: AF rc_w0, STOP after NACK | [renode#1126](https://github.com/renode/renode/issues/1126) | [renode-infrastructure#312](https://github.com/renode/renode-infrastructure/pull/312) | `ahmetdincc/renode-infrastructure:1126-stm32f1_i2c_nack` |

CLA signed on both PRs. Waiting for review. Asked Antmicro to host the demo binary as
`stm32f103c8_bluepill-hello.elf-s_693236-aa796a14f7641f3ff88b9319433da5b27d35f1d1`.
Both were tested on Renode 1.17.0 and on the master nightly (1.17.1+20261207git9832d72f5).

Ready to use: `ISSUE-renode.md`, `PR-renode.md` + `renode-0001-stm32f103-bluepill.patch` (against renode master),
`PR-renode-infrastructure.md` + `renode-infrastructure-0001-STM32F1_I2C-NACK.patch`.
Apply with `git am --keep-non-patch <patch>` (keeps `[#ISSUE]` in the title), then replace `#ISSUE` with the issue number (`git commit --amend`).

Renode's rules are in its [CONTRIBUTING.md](https://github.com/renode/renode/blob/master/CONTRIBUTING.md):
open an issue first, fork, branch named `<issue number>-short_name`, sign the CLA in the PR,
commit messages like `[#1234] tag: Short description in imperative mood`.

## renode/renode (platform files)

Copy these files to the same paths in a Renode checkout:

- `platforms/cpus/stm32f103x8.repl`, `platforms/cpus/stm32f103x6.repl`
- `platforms/boards/stm32f103c8_bluepill.repl`, `platforms/boards/stm32f103c6_bluepill.repl`
- `scripts/single-node/stm32f103c8_bluepill.resc`
- `tests/platforms/STM32F103C8_BluePill.robot`

Then:

1. In the board files, change `using "../cpus/..."` to `using "platforms/cpus/..."` (Renode style).
2. Renode does not keep binaries in the repository: attach `binaries/stm32f103c8_bluepill-hello.elf`
   (and its source, `firmware/renode_demo_buildB`) to the PR and ask the maintainers to host it on
   dl.antmicro.com; then use that URL for `$bin` and `${BIN}`.
3. Add the test file to `tests/tests.yaml`.
4. Run `renode-test tests/platforms/STM32F103C8_BluePill.robot` in the Renode checkout.

## renode/renode-infrastructure (C# models)

- `renode-infrastructure-0001-STM32F1_I2C-NACK.patch`: the two STM32F1_I2C fixes, against current master. Apply with `git am`.

# Multi-Board SpinalHDL LED Chaser

SpinalHDL project that drives 8 LEDs in sequence, advancing every 250 ms per LED, with board-specific wrappers for:

- `cyc5000`
- `qmtech-ep4cgx150gx`

## Behavior

- One LED ON at a time (one-hot pattern).
- Step period: 250 ms.
- 8 LEDs: `LED0 -> LED1 -> ... -> LED7 -> LED0`.
- Default output polarity is active-low (common on FPGA boards).

## Project Layout

- `src/main/scala/core/LedChaser.scala`: board-agnostic LED chaser logic.
- `src/main/scala/boards/*`: board wrappers exposing board-level ports.
- `src/main/scala/gen/*`: board-specific SystemVerilog generators.
- `boards/*.mk`: per-board build variables used by `Makefile`.
- `quartus/<board>/`: board-specific Quartus project and pin files.

## Generate SystemVerilog

```bash
make gen-sv BOARD=cyc5000
make gen-sv BOARD=qmtech-ep4cgx150gx
```

Generated file:

- `hw/gen/cyc5000/CYC5000Top.sv`
- `hw/gen/qmtech-ep4cgx150gx/QmtechEp4cgx150gxTop.sv`

## Build and Program

Compile:

```bash
make quartus-build BOARD=cyc5000
make quartus-build BOARD=qmtech-ep4cgx150gx
```

Program FPGA:

```bash
make program BOARD=cyc5000
make program BOARD=qmtech-ep4cgx150gx
```

Optional:

- List JTAG cables: `make jtag`
- Program existing `.sof` without recompiling:
  - `make program-only BOARD=cyc5000`
  - `make program-only BOARD=qmtech-ep4cgx150gx`

## Quartus CLI (your install path)

```bash
export QUARTUS_BIN=/opt/altera/25.1/quartus/bin
```

Compile:

```bash
$QUARTUS_BIN/quartus_sh --flow compile <revision>
```

Program (USB-Blaster example):

```bash
$QUARTUS_BIN/quartus_pgm -m jtag -c 1 -o "p;quartus/<board>/output_files/<revision>.sof"
```

## Notes

- Clock is assumed to be 50 MHz in both board wrappers.
- `quartus/qmtech-ep4cgx150gx/pins.qsf` is a template; fill real board pin numbers before compile/program.

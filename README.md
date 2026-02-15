# CYC5000 SpinalHDL LED Chaser

SpinalHDL project that drives 8 LEDs in sequence, advancing every 250 ms per LED.

## Behavior

- One LED ON at a time (one-hot pattern).
- Step period: 250 ms.
- 8 LEDs: `LED0 -> LED1 -> ... -> LED7 -> LED0`.
- Default output polarity is active-low (common on FPGA boards).

## Project Layout

- `src/main/scala/cyc5000/CYC5000LedChaser.scala`: HDL module + SystemVerilog generator.
- `Makefile`: one-command flow for generate/build/program.
- `quartus/cyc5000_template.qsf`: Quartus pin-assignment template.
- `quartus/cyc5000_led_chaser.qpf` + `quartus/cyc5000_led_chaser.qsf`: Quartus project files.

## Generate SystemVerilog

```bash
make gen-sv
```

Generated file:

- `hw/gen/CYC5000LedChaser.sv`

## Build and Program

1. Set your FPGA part in `quartus/cyc5000_led_chaser.qsf`:
2. Add `set_global_assignment -name DEVICE <YOUR_DEVICE_PART>`.
3. Compile:

```bash
make quartus-build
```

4. Program FPGA:

```bash
make program
```

Optional:

- List JTAG cables: `make jtag`
- Program existing `.sof` without recompiling: `make program-only`

## Quartus CLI (your install path)

```bash
export QUARTUS_BIN=/opt/altera/25.1/quartus/bin
```

Compile:

```bash
$QUARTUS_BIN/quartus_sh --flow compile cyc5000_led_chaser
```

Program (USB-Blaster example):

```bash
$QUARTUS_BIN/quartus_pgm -m jtag -c 1 -o "p;quartus/output_files/cyc5000_led_chaser.sof"
```

## Notes

- Clock is assumed to be 50 MHz (`clockFreqHz = 50_000_000L`).
- If your board LED polarity is active-high, set `activeLow = false` in `CYC5000LedChaserSystemVerilog`.

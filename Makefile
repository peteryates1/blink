SBT ?= sbt
SBT_FLAGS ?=
SPINAL_MAIN ?= cyc5000.CYC5000LedChaserSystemVerilog
XDG_CACHE_HOME ?= /tmp/.cache
COURSIER_CACHE ?= /tmp/.coursier/cache
SBT_OPTS ?= -Dsbt.boot.directory=/tmp/sbt/boot -Dsbt.ivy.home=/tmp/.ivy2 -Dsbt.global.base=/tmp/.sbt -Dsbt.coursier.home=/tmp/.coursier

QUARTUS_BIN ?= /opt/altera/25.1/quartus/bin
QUARTUS_DIR ?= quartus
QUARTUS_REV ?= cyc5000_led_chaser
QUARTUS_QPF ?= $(QUARTUS_DIR)/$(QUARTUS_REV).qpf
QUARTUS_QSF ?= $(QUARTUS_DIR)/$(QUARTUS_REV).qsf

GEN_SV ?= hw/gen/CYC5000LedChaser.sv
SOF ?= $(QUARTUS_DIR)/output_files/$(QUARTUS_REV).sof
JTAG_CABLE ?= 1

.PHONY: help gen-sv quartus-build program program-only jtag clean

help:
	@echo "Targets:"
	@echo "  make gen-sv         # Generate SystemVerilog from SpinalHDL"
	@echo "  make quartus-build  # Compile Quartus project to .sof"
	@echo "  make program        # Build then program FPGA over JTAG"
	@echo "  make program-only   # Program existing .sof over JTAG"
	@echo "  make jtag           # List JTAG cables"
	@echo "Variables:"
	@echo "  QUARTUS_BIN=$(QUARTUS_BIN)"
	@echo "  QUARTUS_REV=$(QUARTUS_REV)"
	@echo "  JTAG_CABLE=$(JTAG_CABLE)"

check-tools:
	@test -x "$(QUARTUS_BIN)/quartus_sh" || (echo "Missing $(QUARTUS_BIN)/quartus_sh" && exit 1)
	@test -x "$(QUARTUS_BIN)/quartus_pgm" || (echo "Missing $(QUARTUS_BIN)/quartus_pgm" && exit 1)

check-project:
	@test -f "$(QUARTUS_QPF)" || (echo "Missing $(QUARTUS_QPF)" && exit 1)
	@test -f "$(QUARTUS_QSF)" || (echo "Missing $(QUARTUS_QSF)" && exit 1)
	@grep -Eq '^[[:space:]]*set_global_assignment[[:space:]]+-name[[:space:]]+DEVICE[[:space:]]+' "$(QUARTUS_QSF)" || (echo "Add DEVICE in $(QUARTUS_QSF) before compiling." && exit 1)

gen-sv:
	XDG_CACHE_HOME="$(XDG_CACHE_HOME)" COURSIER_CACHE="$(COURSIER_CACHE)" SBT_OPTS="$(SBT_OPTS)" $(SBT) $(SBT_FLAGS) "runMain $(SPINAL_MAIN)"
	@test -f "$(GEN_SV)" || (echo "Expected generated file $(GEN_SV) not found" && exit 1)

quartus-build: check-tools check-project gen-sv
	cd "$(QUARTUS_DIR)" && "$(QUARTUS_BIN)/quartus_sh" --flow compile "$(QUARTUS_REV)"
	@test -f "$(SOF)" || (echo "Expected SOF not found: $(SOF)" && exit 1)

program: quartus-build
	"$(QUARTUS_BIN)/quartus_pgm" -m jtag -c "$(JTAG_CABLE)" -o "p;$(SOF)"

program-only: check-tools
	@test -f "$(SOF)" || (echo "Missing SOF: $(SOF)" && exit 1)
	"$(QUARTUS_BIN)/quartus_pgm" -m jtag -c "$(JTAG_CABLE)" -o "p;$(SOF)"

jtag: check-tools
	"$(QUARTUS_BIN)/quartus_pgm" -l

clean:
	rm -rf hw/gen
	rm -rf $(QUARTUS_DIR)/db $(QUARTUS_DIR)/incremental_db $(QUARTUS_DIR)/output_files

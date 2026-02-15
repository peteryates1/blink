SBT ?= sbt
SBT_FLAGS ?=
XDG_CACHE_HOME ?= /tmp/.cache
COURSIER_CACHE ?= /tmp/.coursier/cache
SBT_OPTS ?= -Dsbt.boot.directory=/tmp/sbt/boot -Dsbt.ivy.home=/tmp/.ivy2 -Dsbt.global.base=/tmp/.sbt -Dsbt.coursier.home=/tmp/.coursier

QUARTUS_BIN ?= /opt/altera/25.1/quartus/bin
BOARD ?= cyc5000
BOARD_MK := boards/$(BOARD).mk

ifeq ("$(wildcard $(BOARD_MK))","")
$(error Unsupported BOARD '$(BOARD)'. Missing $(BOARD_MK))
endif

include $(BOARD_MK)

QUARTUS_QPF := $(QUARTUS_DIR)/$(QUARTUS_REV).qpf
QUARTUS_QSF := $(QUARTUS_DIR)/$(QUARTUS_REV).qsf

SCALA_SRCS := $(shell find src/main/scala -type f -name '*.scala')
SCALA_INPUTS := build.sbt project/build.properties $(SCALA_SRCS)
QUARTUS_INPUTS := $(QUARTUS_QPF) $(wildcard $(QUARTUS_DIR)/*.qsf)

.PHONY: help gen-sv quartus-build program program-only jtag clean clean-all

help:
	@echo "Targets:"
	@echo "  make gen-sv BOARD=<name>       # Generate SystemVerilog from SpinalHDL"
	@echo "  make quartus-build BOARD=<name> # Compile Quartus project to .sof"
	@echo "  make program BOARD=<name>       # Build then program FPGA over JTAG"
	@echo "  make program-only BOARD=<name>  # Program existing .sof over JTAG"
	@echo "  make jtag                       # List JTAG cables"
	@echo "Boards:"
	@echo "  cyc5000"
	@echo "  qmtech-ep4cgx150gx"
	@echo "Variables:"
	@echo "  BOARD=$(BOARD)"
	@echo "  QUARTUS_BIN=$(QUARTUS_BIN)"
	@echo "  QUARTUS_DIR=$(QUARTUS_DIR)"
	@echo "  QUARTUS_REV=$(QUARTUS_REV)"
	@echo "  JTAG_CABLE=$(JTAG_CABLE)"
	@echo "  SPINAL_MAIN=$(SPINAL_MAIN)"
	@echo "  GEN_SV=$(GEN_SV)"
	@echo "  SOF=$(SOF)"
	@echo ""
	@echo "Examples:"
	@echo "  make program BOARD=cyc5000"
	@echo "  make program BOARD=qmtech-ep4cgx150gx"
	@echo ""
	@echo "Legacy aliases:"
	@echo "  make gen-sv         # Generate SystemVerilog from SpinalHDL"
	@echo "  make quartus-build  # Compile Quartus project to .sof"
	@echo "  make program        # Build then program FPGA over JTAG"
	@echo "  make program-only   # Program existing .sof over JTAG"

check-tools:
	@test -x "$(QUARTUS_BIN)/quartus_sh" || (echo "Missing $(QUARTUS_BIN)/quartus_sh" && exit 1)
	@test -x "$(QUARTUS_BIN)/quartus_pgm" || (echo "Missing $(QUARTUS_BIN)/quartus_pgm" && exit 1)

check-project:
	@test -f "$(QUARTUS_QPF)" || (echo "Missing $(QUARTUS_QPF)" && exit 1)
	@test -f "$(QUARTUS_QSF)" || (echo "Missing $(QUARTUS_QSF)" && exit 1)
	@grep -Eq '^[[:space:]]*set_global_assignment[[:space:]]+-name[[:space:]]+DEVICE[[:space:]]+' "$(QUARTUS_QSF)" || (echo "Add DEVICE in $(QUARTUS_QSF) before compiling." && exit 1)

gen-sv:
	@$(MAKE) "$(GEN_SV)"

$(GEN_SV): $(SCALA_INPUTS)
	XDG_CACHE_HOME="$(XDG_CACHE_HOME)" COURSIER_CACHE="$(COURSIER_CACHE)" SBT_OPTS="$(SBT_OPTS)" $(SBT) $(SBT_FLAGS) "runMain $(SPINAL_MAIN)"
	@test -f "$(GEN_SV)" || (echo "Expected generated file $(GEN_SV) not found" && exit 1)

quartus-build: $(SOF)

$(SOF): $(GEN_SV) $(QUARTUS_INPUTS) | check-tools check-project
	cd "$(QUARTUS_DIR)" && "$(QUARTUS_BIN)/quartus_sh" --flow compile "$(QUARTUS_REV)"
	@test -f "$(SOF)" || (echo "Expected SOF not found: $(SOF)" && exit 1)

program: $(SOF)
	"$(QUARTUS_BIN)/quartus_pgm" -m jtag -c "$(JTAG_CABLE)" -o "p;$(SOF)"

program-only: check-tools
	@test -f "$(SOF)" || (echo "Missing SOF: $(SOF)" && exit 1)
	"$(QUARTUS_BIN)/quartus_pgm" -m jtag -c "$(JTAG_CABLE)" -o "p;$(SOF)"

jtag: check-tools
	"$(QUARTUS_BIN)/quartus_pgm" -l

clean:
	rm -rf hw/gen/$(BOARD)
	rm -rf $(QUARTUS_DIR)/db $(QUARTUS_DIR)/incremental_db $(QUARTUS_DIR)/output_files

clean-all:
	rm -rf hw/gen
	rm -rf quartus/*/db quartus/*/incremental_db quartus/*/output_files

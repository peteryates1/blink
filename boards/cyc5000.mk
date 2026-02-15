SPINAL_MAIN ?= gen.CYC5000Gen
GEN_SV ?= hw/gen/cyc5000/CYC5000Top.sv

QUARTUS_DIR ?= quartus/cyc5000
QUARTUS_REV ?= cyc5000_led_chaser
SOF ?= $(QUARTUS_DIR)/output_files/$(QUARTUS_REV).sof
JTAG_CABLE ?= 1

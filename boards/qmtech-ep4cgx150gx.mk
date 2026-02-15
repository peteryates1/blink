SPINAL_MAIN ?= gen.QmtechEp4cgx150gxGen
GEN_SV ?= hw/gen/qmtech-ep4cgx150gx/QmtechEp4cgx150gxTop.sv

QUARTUS_DIR ?= quartus/qmtech-ep4cgx150gx
QUARTUS_REV ?= qmtech_ep4cgx150gx_led_chaser
SOF ?= $(QUARTUS_DIR)/output_files/$(QUARTUS_REV).sof
JTAG_CABLE ?= 2

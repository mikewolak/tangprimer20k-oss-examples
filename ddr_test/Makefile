# DDR3 Test Example - Open Source Build
# Tang Primer 20K (GW2A-LV18PG256C8/I7)
# Uses nand2mario's open-source DDR3 controller

TOOLCHAIN_PATH := /home/mwolak/autotest/olimex-ice40hx8k-picorv32/downloads/oss-cad-suite/bin
export PATH := $(TOOLCHAIN_PATH):$(PATH)

YOSYS := yosys
NEXTPNR := nextpnr-himbaechel
GOWIN_PACK := gowin_pack
OPENFPGALOADER := openFPGALoader

PROJECT := ddr3_test
TOP_MODULE := ddr3_top
DEVICE := GW2A-LV18PG256C8/I7
FAMILY := GW2A-18
SYNTH_FAMILY := gw2a

# Use open-source DDR3 controller from ddr3-controller directory
DDR3_SRC := ../ddr3-controller/src
VERILOG_SRCS := $(DDR3_SRC)/ddr3_top.v \
                $(DDR3_SRC)/ddr3_controller.v \
                $(DDR3_SRC)/print.v \
                $(DDR3_SRC)/uart_tx_V2.v \
                $(DDR3_SRC)/gowin_rpll/gowin_rpll.v

CONSTRAINTS := $(DDR3_SRC)/tang20k.cst
SDC_FILE := $(DDR3_SRC)/ddr3.sdc

JSON := $(PROJECT).json
PNR_JSON := $(PROJECT)_pnr.json
BITSTREAM := $(PROJECT).fs

.PHONY: all synth pnr pack program clean

all: $(BITSTREAM)

synth: $(JSON)

$(JSON): $(VERILOG_SRCS)
	@echo "=== Synthesis with Yosys ==="
	@echo "Using open-source DDR3 controller from nand2mario/ddr3-tang-primer-20k"
	@echo "Note: print.v is included by ddr3_top.v, not compiled separately"
	@echo "Note: Using DLL blackbox for Yosys compatibility"
	$(YOSYS) -p "read_verilog -sv dll_blackbox.v; \
	             read_verilog -sv $(DDR3_SRC)/gowin_rpll/gowin_rpll.v; \
	             read_verilog -sv $(DDR3_SRC)/uart_tx_V2.v; \
	             read_verilog -sv $(DDR3_SRC)/ddr3_controller.v; \
	             read_verilog -sv $(DDR3_SRC)/ddr3_top.v; \
	             synth_gowin -top $(TOP_MODULE) -json $@ -family $(SYNTH_FAMILY)"

pnr: $(PNR_JSON)

$(PNR_JSON): $(JSON) $(CONSTRAINTS)
	@echo "=== Place and Route with nextpnr-himbaechel ==="
	$(NEXTPNR) --json $(JSON) \
	           --write $@ \
	           --device $(DEVICE) \
	           --vopt family=$(FAMILY) \
	           --vopt cst=$(CONSTRAINTS)

pack: $(BITSTREAM)

$(BITSTREAM): $(PNR_JSON)
	@echo "=== Packing bitstream ==="
	$(GOWIN_PACK) -d $(FAMILY) -o $@ $(PNR_JSON)

program: $(BITSTREAM)
	@echo "=== Programming FPGA ==="
	$(OPENFPGALOADER) -b tangprimer20k $(BITSTREAM)

clean:
	rm -f $(JSON) $(PNR_JSON) $(BITSTREAM) *.rpt *.json abc.history

.PHONY: help
help:
	@echo "DDR3 Test - Open Source Build"
	@echo "Uses nand2mario's DDR3 controller (DDR3-800, low latency)"
	@echo "Device: $(DEVICE) | Family: $(FAMILY)"
	@echo ""
	@echo "Features:"
	@echo "  - DDR3-800 speed"
	@echo "  - ~90ns read latency"
	@echo "  - ZQ calibration, write/read leveling"
	@echo "  - 1377 LUTs (6% of GW2A-18C)"

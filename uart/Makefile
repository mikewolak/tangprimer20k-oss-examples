# UART Example - Open Source Build
# Tang Primer 20K (GW2A-LV18PG256C8/I7)

# Toolchain paths - MUST use OSS CAD Suite
TOOLCHAIN_PATH := /home/mwolak/autotest/olimex-ice40hx8k-picorv32/downloads/oss-cad-suite/bin
export PATH := $(TOOLCHAIN_PATH):$(PATH)

# Tools
YOSYS := yosys
NEXTPNR := nextpnr-himbaechel
GOWIN_PACK := gowin_pack
OPENFPGALOADER := openFPGALoader

# Project settings
PROJECT := uart_test
TOP_MODULE := uart_test
DEVICE := GW2A-LV18PG256C8/I7
FAMILY := GW2A-18
SYNTH_FAMILY := gw2a

# Source files from original example
SRC_DIR := ../../UART/src
VERILOG_SRCS := $(SRC_DIR)/uart_top.v \
                $(SRC_DIR)/uart_tx.v \
                $(SRC_DIR)/uart_rx.v

CONSTRAINTS := $(SRC_DIR)/top.cst

# Output files
JSON := $(PROJECT).json
PNR_JSON := $(PROJECT)_pnr.json
BITSTREAM := $(PROJECT).fs

.PHONY: all synth pnr pack program clean

all: $(BITSTREAM)

# Synthesis with Yosys
synth: $(JSON)

$(JSON): $(VERILOG_SRCS)
	@echo "=== Synthesis with Yosys ==="
	$(YOSYS) -p "read_verilog $(VERILOG_SRCS); \
	             synth_gowin -top $(TOP_MODULE) -json $@ -family $(SYNTH_FAMILY)"

# Place and Route with nextpnr-himbaechel
pnr: $(PNR_JSON)

$(PNR_JSON): $(JSON) $(CONSTRAINTS)
	@echo "=== Place and Route with nextpnr-himbaechel ==="
	$(NEXTPNR) --json $(JSON) \
	           --write $@ \
	           --device $(DEVICE) \
	           --vopt family=$(FAMILY) \
	           --vopt cst=$(CONSTRAINTS)

# Pack bitstream
pack: $(BITSTREAM)

$(BITSTREAM): $(PNR_JSON)
	@echo "=== Packing bitstream ==="
	$(GOWIN_PACK) -d $(FAMILY) -o $@ $(PNR_JSON)

# Program FPGA
program: $(BITSTREAM)
	@echo "=== Programming FPGA ==="
	$(OPENFPGALOADER) -b tangprimer20k $(BITSTREAM)

# Clean build artifacts
clean:
	rm -f $(JSON) $(PNR_JSON) $(BITSTREAM)
	rm -f *.rpt *.json abc.history

.PHONY: help
help:
	@echo "UART Example - Open Source Build"
	@echo ""
	@echo "Targets:"
	@echo "  all      - Build complete bitstream (default)"
	@echo "  synth    - Run synthesis only"
	@echo "  pnr      - Run place and route only"
	@echo "  pack     - Pack bitstream only"
	@echo "  program  - Program FPGA with bitstream"
	@echo "  clean    - Remove build artifacts"
	@echo ""
	@echo "Device: $(DEVICE)"
	@echo "Family: $(FAMILY)"

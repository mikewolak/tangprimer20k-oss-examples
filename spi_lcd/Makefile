# SPI LCD Example - Open Source Build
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
PROJECT := spi_lcd
TOP_MODULE := lcd114_test
DEVICE := GW2A-LV18PG256C8/I7
FAMILY := GW2A-18
SYNTH_FAMILY := gw2a

# Source files from original example
SRC_DIR := ../../SPI_lcd/spi_lcd/src
VERILOG_SRCS := $(SRC_DIR)/top.v

CONSTRAINTS := $(SRC_DIR)/lcd114_test.cst

# Output files
JSON := $(PROJECT).json
PNR_JSON := $(PROJECT)_pnr.json
BITSTREAM := $(PROJECT).fs

.PHONY: all synth pnr pack program clean

all: $(BITSTREAM)

synth: $(JSON)

$(JSON): $(VERILOG_SRCS)
	@echo "=== Synthesis with Yosys ==="
	$(YOSYS) -p "read_verilog $(VERILOG_SRCS); \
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
	rm -f $(JSON) $(PNR_JSON) $(BITSTREAM)
	rm -f *.rpt *.json abc.history

.PHONY: help
help:
	@echo "SPI LCD Example - Open Source Build"
	@echo "Device: $(DEVICE) | Family: $(FAMILY)"

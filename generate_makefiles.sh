#!/bin/sh
# Script to generate Makefiles for all Tang Primer 20K examples
# Uses open-source toolchain (Yosys/nextpnr-himbaechel/Apicula)

TOOLCHAIN_PATH="/home/mwolak/autotest/olimex-ice40hx8k-picorv32/downloads/oss-cad-suite/bin"

# Function to create a standard Makefile
create_makefile() {
    local project_name=$1
    local top_module=$2
    local src_dir=$3
    local verilog_files=$4
    local constraints=$5
    local out_dir=$6

    cat > "$out_dir/Makefile" << 'MAKEFILEEND'
# PROJECT_NAME - Open Source Build
# Tang Primer 20K (GW2A-LV18PG256C8/I7)

# Toolchain paths - MUST use OSS CAD Suite
TOOLCHAIN_PATH := TOOLCHAIN_PATH_PLACEHOLDER
export PATH := $(TOOLCHAIN_PATH):$(PATH)

# Tools
YOSYS := yosys
NEXTPNR := nextpnr-himbaechel
GOWIN_PACK := gowin_pack
OPENFPGALOADER := openFPGALoader

# Project settings
PROJECT := PROJECT_PLACEHOLDER
TOP_MODULE := TOP_MODULE_PLACEHOLDER
DEVICE := GW2A-LV18PG256C8/I7
FAMILY := GW2A-18
SYNTH_FAMILY := gw2a

# Source files from original example
SRC_DIR := SRC_DIR_PLACEHOLDER
VERILOG_SRCS := VERILOG_SRCS_PLACEHOLDER

CONSTRAINTS := CONSTRAINTS_PLACEHOLDER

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
	@echo "PROJECT_NAME - Open Source Build"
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
MAKEFILEEND

    # Replace placeholders
    sed -i "s|TOOLCHAIN_PATH_PLACEHOLDER|$TOOLCHAIN_PATH|g" "$out_dir/Makefile"
    sed -i "s|PROJECT_PLACEHOLDER|$project_name|g" "$out_dir/Makefile"
    sed -i "s|TOP_MODULE_PLACEHOLDER|$top_module|g" "$out_dir/Makefile"
    sed -i "s|SRC_DIR_PLACEHOLDER|$src_dir|g" "$out_dir/Makefile"
    sed -i "s|VERILOG_SRCS_PLACEHOLDER|$verilog_files|g" "$out_dir/Makefile"
    sed -i "s|CONSTRAINTS_PLACEHOLDER|$constraints|g" "$out_dir/Makefile"

    echo "Created Makefile for $project_name in $out_dir"
}

# WS2812 Example
echo "Generating WS2812 Makefile..."
create_makefile "ws2812" "ws2812" "../../WS2812/src" "\$(SRC_DIR)/top.v \$(SRC_DIR)/ws2812.v" "\$(SRC_DIR)/top.cst" "ws2812"

# PT8211 Audio Example
echo "Generating PT8211 Makefile..."
create_makefile "pt8211" "pt8211_test" "../../PT8211/src" "\$(SRC_DIR)/pt8211_test.v \$(SRC_DIR)/sin_gen.v" "\$(SRC_DIR)/pt8211.cst" "pt8211"

# SPI LCD Example
echo "Generating SPI LCD Makefile..."
create_makefile "spi_lcd" "VGAMod" "../../SPI_lcd/spi_lcd/src" "\$(SRC_DIR)/VGAMod.v \$(SRC_DIR)/Gowin_OSC/Gowin_OSC.v \$(SRC_DIR)/lcd_init/lcd_init.v \$(SRC_DIR)/spi/spi.v" "\$(SRC_DIR)/lcd114_test.cst" "spi_lcd"

echo "Makefile generation complete!"

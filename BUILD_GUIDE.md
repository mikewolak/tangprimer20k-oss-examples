# Tang Primer 20K - Open Source Build Guide

## Quick Start

### 1. Set Up Environment

```bash
# Navigate to opensource directory
cd /home/mwolak/TangPrimer-20K-example/opensource

# Set PATH to use OSS CAD Suite (REQUIRED!)
export PATH="/home/mwolak/autotest/olimex-ice40hx8k-picorv32/downloads/oss-cad-suite/bin:$PATH"

# Verify tools are accessible
which yosys nextpnr-himbaechel gowin_pack openFPGALoader
```

**IMPORTANT**: Always set PATH before building! The Makefiles require this specific toolchain.

### 2. Build Your First Example (UART)

```bash
cd uart
make all
```

This will:
1. Synthesize with Yosys (~10 seconds)
2. Place and route with nextpnr-himbaechel (~30 seconds)
3. Pack bitstream with gowin_pack (~1 second)
4. Generate `uart_test.fs` bitstream

### 3. Program the FPGA

```bash
make program
```

Or manually:
```bash
openFPGALoader -b tangprimer20k uart_test.fs
```

### 4. Test UART

Connect to the board's UART at 115200 baud:
```bash
screen /dev/ttyUSB0 115200
# Or
minicom -D /dev/ttyUSB0 -b 115200
```

You should see: "你好  GOWIN" repeated every second.

## Build Examples

### Basic Examples

```bash
# LED Control
cd ws2812
make all
make program

# Audio DAC
cd ../pt8211
make all
make program
# Warning: Output is loud! Have volume low.

# SPI LCD
cd ../spi_lcd
make all
make program
```

### RGB LCD Examples

```bash
# 4.3" Display (480x272)
cd rgb_lcd_4.3_cross
make all && make program

# 5" Display (800x480)
cd ../rgb_lcd_5_cross
make all && make program

# Color bar patterns
cd ../rgb_lcd_4.3_colorbar
make all && make program
```

### DDR3 Memory Test

```bash
cd ddr_test
make all
make program

# Monitor UART output at 115200 baud to see test results
```

Expected output:
```
Perform Reset
Auto Reset Every 100s
Init Complete
DDR Size: 1G
Begin to Fill
Fill Stage 1 Finished
Begin to Check Stage 1
Check Stage 1 Finished without Mismatch
...
```

## Build Process Explained

### Step 1: Synthesis (Verilog → JSON Netlist)

```bash
make synth
```

What happens:
- Yosys reads all Verilog source files
- Performs synthesis optimizations
- Maps to Gowin primitives (LUTs, FFs, BRAMs, PLLs)
- Outputs JSON netlist (`<project>.json`)

**Log files**: Check `abc.history` for optimization details

### Step 2: Place and Route (JSON → Placed/Routed JSON)

```bash
make pnr
```

What happens:
- nextpnr-himbaechel reads JSON netlist
- Places logic cells on FPGA fabric
- Routes connections between cells
- Applies timing constraints from .cst file
- Outputs routed JSON (`<project>_pnr.json`)

**Check timing**: Look for "Max frequency" in output

### Step 3: Pack Bitstream (JSON → .fs Bitstream)

```bash
make pack
```

What happens:
- gowin_pack converts routed JSON to Gowin format
- Generates `.fs` bitstream file
- Ready for programming

### Step 4: Program FPGA

```bash
make program
```

Uploads bitstream to FPGA SRAM (volatile, lost on power cycle).

For persistent flash programming:
```bash
openFPGALoader -b tangprimer20k -f <project>.fs
```

## Troubleshooting

### Build Errors

**"ERROR: File cells_xtra_GW2A-18.v not found"**
- Cause: Wrong family name in synthesis
- Fix: Use `-family gw2a` (lowercase) not `GW2A-18`
- Already fixed in provided Makefiles

**"ERROR: Module 'xyz' not found"**
- Cause: Missing source file in VERILOG_SRCS
- Fix: Add missing .v file to Makefile

**"ERROR: Max frequency not met"**
- Cause: Design doesn't meet timing
- Fix: May need clock constraints or design optimization
- Note: Usually just a warning for these examples

**"ERROR: Cannot find device GW2A-LV18PG256C8/I7"**
- Cause: Outdated OSS CAD Suite
- Fix: Update to latest version
- Check: `nextpnr-himbaechel --list-devices`

### Programming Errors

**"Error: Device not found"**
- Check USB connection
- Check permissions: `sudo usermod -a -G dialout $USER`
- Re-login after group change
- Try: `sudo openFPGALoader -b tangprimer20k design.fs`

**"Error: Unable to open FTDI device"**
- Install FTDI drivers
- Check: `lsusb` should show FTDI device
- Ubuntu/Debian: `sudo apt-get install libftdi1-dev`

### Runtime Errors

**UART not working:**
- Check baud rate (115200)
- Check TX/RX pins in constraints
- Verify ground connection

**LCD not displaying:**
- Check power connections
- Verify LCD model matches example
- Check CST pin assignments

**DDR3 test fails:**
- Check board has DDR3 populated
- Verify DDR3 pins in constraints
- May need power cycle reset

## Performance Tips

### Faster Builds

```bash
# Parallel builds
make -j4 all

# Skip programming step
make pack

# Just check syntax
make synth
```

### Resource Optimization

Check resource usage in PnR output:
```
Info: Device utilisation:
Info:   LUT4:     242/  20736     1%
Info:   DFF:      150/  16173     0%
```

To reduce resources:
- Remove unused features
- Share logic where possible
- Use block RAM instead of distributed RAM
- Pipeline long combinational paths

### Timing Optimization

Check max frequency in PnR output:
```
Info: Max frequency for clock 'clk': 85.50 MHz
```

To improve timing:
- Add pipeline stages
- Reduce fan-out
- Use registered I/O
- Add timing constraints in .sdc file

## Advanced Usage

### Custom Constraints

Edit the .cst file to change pin assignments:

```
IO_LOC "led" L16;
IO_PORT "led" IO_TYPE=LVCMOS33 PULL_MODE=UP DRIVE=8;
```

### Timing Constraints

Create/modify .sdc file:

```tcl
create_clock -name sys_clk -period 37.037 [get_ports {clk}]  # 27 MHz
set_false_path -from [get_ports {rst_n}]
```

### Synthesis Options

Modify Makefile Yosys command:

```make
$(YOSYS) -p "read_verilog -sv $(VERILOG_SRCS); \
             synth_gowin -nodffe -top $(TOP_MODULE) -json $@ -family $(SYNTH_FAMILY)"
```

Options:
- `-nodffe` - Disable DFF enables (may reduce LUTs)
- `-noalu` - Disable ALU inference
- `-nowidelut` - Disable wide LUT inference

### Place and Route Options

Modify Makefile nextpnr command:

```make
$(NEXTPNR) --json $(JSON) --write $@ --device $(DEVICE) \
           --vopt family=$(FAMILY) --vopt cst=$(CONSTRAINTS) \
           --threads 4 \
           --seed 42
```

Options:
- `--threads N` - Use N CPU cores
- `--seed N` - Random seed for reproducible builds
- `--freq N` - Target frequency in MHz

## Creating New Examples

### From Existing Example

1. Copy a similar example directory:
   ```bash
   cp -r uart my_project
   cd my_project
   ```

2. Edit Makefile:
   ```make
   PROJECT := my_project
   TOP_MODULE := my_top
   SRC_DIR := ../../MyProject/src
   VERILOG_SRCS := $(SRC_DIR)/my_top.v \
                   $(SRC_DIR)/my_module.v
   CONSTRAINTS := $(SRC_DIR)/pins.cst
   ```

3. Build and test:
   ```bash
   make clean
   make all
   ```

### From Scratch

See template in `uart/Makefile` - copy and modify as needed.

## Directory Structure

```
opensource/
├── README.md              # Main documentation
├── BUILD_GUIDE.md         # This file
├── EXAMPLES_STATUS.md     # Status of all examples
├── ddr3-controller/       # Open-source DDR3 controller (cloned)
├── uart/                  # UART example ✅ TESTED
│   ├── Makefile
│   └── uart_test.fs       # Generated bitstream
├── ws2812/                # WS2812 LED ✅ READY
├── pt8211/                # Audio DAC ✅ READY
├── spi_lcd/               # SPI LCD ✅ READY
├── rgb_lcd_*/             # RGB LCD variants ✅ READY
├── ddr_test/              # DDR3 memory test ✅ READY
└── [other examples]       # Work in progress
```

## Next Steps

1. **Build all ready examples** (uart, ws2812, pt8211, spi_lcd, rgb_lcd_*)
2. **Test with hardware** if available
3. **Port remaining examples** (Camera, HDMI, Ethernet, USB)
4. **Replace encrypted IPs** with open-source alternatives
5. **Document results** in EXAMPLES_STATUS.md

## Getting Help

- Check OSS CAD Suite docs: https://github.com/YosysHQ/oss-cad-suite-build
- Yosys manual: https://yosyshq.readthedocs.io/
- Apicula wiki: https://github.com/YosysHQ/apicula/wiki
- Tang Primer 20K wiki: https://wiki.sipeed.com/hardware/en/tang/tang-primer-20k/

## License

Build scripts and Makefiles: MIT License

Original examples: See source directories for individual licenses

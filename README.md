# Tang Primer 20K - Open Source FPGA Examples

A collection of working examples for the **Sipeed Tang Primer 20K** (Gowin GW2A-LV18PG256C8/I7) built entirely with open-source FPGA tools.

## Project Goal

Demonstrate that the Tang Primer 20K can be programmed using a **100% open-source toolchain** (Yosys/nextpnr-himbaechel/Apicula) instead of proprietary Gowin IDE for most common use cases.

## Build Status

**Total Examples**: 9
**Successfully Built**: 8 ✅ (89%)
**Work in Progress**: 1 ⚠️ (DDR3)
**Total Bitstreams**: 38 MB

| # | Example | Status | Bitstream | Size | Max Freq | Notes |
|---|---------|--------|-----------|------|----------|-------|
| 1 | UART | ✅ PASS | uart_test.fs | 4.5 MB | - | Serial @ 115200 baud |
| 2 | WS2812 | ✅ PASS | ws2812.fs | 4.5 MB | 245 MHz | RGB LED control |
| 3 | PT8211 | ✅ PASS | pt8211.fs | 7.0 MB | 324 MHz | Stereo audio DAC |
| 4 | SPI LCD | ✅ PASS | spi_lcd.fs | 4.5 MB | 214 MHz | 1.14" display |
| 5 | RGB LCD 4.3" Cross | ✅ PASS | rgb_lcd_4p3_cross.fs | 4.5 MB | 255 MHz | 480x272 pattern |
| 6 | RGB LCD 5" Cross | ✅ PASS | rgb_lcd_5_cross.fs | 4.5 MB | 245 MHz | 800x480 pattern |
| 7 | RGB LCD 4.3" Colorbar | ✅ PASS | rgb_lcd_4p3_colorbar.fs | 4.5 MB | 270 MHz | Test pattern |
| 8 | RGB LCD 5" Colorbar | ✅ PASS | rgb_lcd_5_colorbar.fs | 4.5 MB | 500 MHz | Test pattern |
| 9 | DDR3 Test | ⚠️ **WIP** | - | - | - | **NOT WORKING** - See below |

## Quick Start

### Prerequisites

Install [OSS CAD Suite](https://github.com/YosysHQ/oss-cad-suite-build):

```bash
# Download and extract OSS CAD Suite
wget https://github.com/YosysHQ/oss-cad-suite-build/releases/download/latest/oss-cad-suite-linux-x64-latest.tgz
tar -xzf oss-cad-suite-linux-x64-latest.tgz

# Add to PATH
export PATH="/path/to/oss-cad-suite/bin:$PATH"
```

### Building Examples

```bash
# Build all working examples
make

# Build a specific example
cd uart
make

# Program FPGA (requires openFPGALoader)
cd uart
make program
```

### Programming the FPGA

**Flash (Persistent)**:
```bash
openFPGALoader -b tangprimer20k -f artifacts/uart_test.fs
```

**SRAM (Volatile)**:
```bash
openFPGALoader -b tangprimer20k artifacts/uart_test.fs
```

## Toolchain

- **Yosys** (0.58+74): Synthesis
- **nextpnr-himbaechel**: Place & Route for Gowin FPGAs
- **gowin_pack** (Apicula): Bitstream generation
- **openFPGALoader**: FPGA programming

All tools included in [OSS CAD Suite](https://github.com/YosysHQ/oss-cad-suite-build).

## Project Structure

```
.
├── Makefile              # Top-level build system
├── uart/                 # Serial communication example
├── ws2812/               # RGB LED controller
├── pt8211/               # Audio DAC example
├── spi_lcd/              # SPI LCD display
├── rgb_lcd_4.3_cross/    # 480x272 LCD test pattern
├── rgb_lcd_5_cross/      # 800x480 LCD test pattern
├── rgb_lcd_4.3_colorbar/ # 480x272 LCD colorbar
├── rgb_lcd_5_colorbar/   # 800x480 LCD colorbar
├── ddr_test/             # ⚠️ WIP - DDR3 (non-functional)
├── ddr3-controller/      # DDR3 controller source (WIP)
├── artifacts/            # Generated bitstreams (8 working)
└── logs/                 # Build logs
```

## DDR3 Example - Work in Progress ⚠️

**Status**: **NOT WORKING**

The DDR3 example is a work in progress and does **not produce a working bitstream**.

### Current Status

- **Synthesis**: ✅ Passes (Yosys successfully synthesizes the design)
- **Place & Route**: ❌ **FAILS** (nextpnr-himbaechel cannot place DQS primitives)

### Technical Details

The DDR3 controller from [nand2mario/ddr3-tang-primer-20k](https://github.com/nand2mario/ddr3-tang-primer-20k) has been ported from SystemVerilog to Verilog-2005 and successfully synthesizes with Yosys. However, nextpnr-himbaechel fails during place & route:

```
ERROR: Unable to place cell 'u_ddr3.gen_dqs_controller[1].u_dqs',
no BELs remaining to implement cell type 'DQS'
```

### Root Cause

The Gowin **DQS**, **IDES8_MEM**, and **OSER8_MEM** primitives are specialized hard IP blocks for DDR3 interfaces. While nextpnr-himbaechel has basic support for GW2A-18C, it cannot currently handle the complex placement constraints required for dual DQS controllers.

### Current Workarounds

1. **Use Gowin IDE** for DDR3 designs (proprietary but fully functional)
2. **Wait for nextpnr improvements** - This is a known limitation being worked on
3. **Hybrid flow** (untested): Use Gowin synthesis + nextpnr P&R

### What Works

The SystemVerilog-to-Verilog-2005 port is complete and demonstrates that:
- Yosys can synthesize complex DDR3 controller designs (1248 cells, ~6% FPGA utilization)
- All type casting, typedef, and language compatibility issues are resolved
- The design is ready for P&R once tool support improves

**We keep this directory as a reference** for future work when nextpnr-himbaechel's DDR3 support matures.

## Compatibility Fixes

Several examples required minor modifications for open-source toolchain compatibility:

### 1. WS2812 - Parameter Type Issues
**Problem**: Floating-point parameter calculations caused signed/unsigned mismatches
**Fix**: Added explicit `$rtoi()` casts for integer conversion
**File**: `ws2812/src/top.v:20-23`

### 2. SPI LCD - Missing Pin Constraint
**Problem**: `resetn` input was unconstrained
**Fix**: Added pin T10 assignment with pull-up in CST file
**File**: `spi_lcd/src/lcd114_test.cst:91-92`

### 3. RGB LCD 4.3" Colorbar - Wrong Top Module
**Problem**: Makefile referenced wrong module name
**Fix**: Changed `TOP_MODULE := lcd480p_top`
**File**: `rgb_lcd_4.3_colorbar/Makefile:14`

### 4. RGB LCD 5" Colorbar - Missing Reset Pin
**Problem**: `rst_n` was unconstrained
**Fix**: Added pin T10 assignment with pull-up
**File**: `rgb_lcd_5_colorbar/src/rgb_lcd.cst:72-73`

### 5. DDR3 - SystemVerilog to Verilog-2005 Port
**Changes**:
- Removed all `typedef logic` statements
- Replaced `FIVEB'()`, `NIB'()`, `BYTE'()` type casts with explicit bit widths
- Disabled `$display` and print macros (streaming operators unsupported)
- Created DLL blackbox module for Yosys
- Changed DQS mode from X4 to X2_DDR3

**Files**: `ddr3-controller/src/*.v`

## Performance

All working examples achieve excellent timing closure with impressive maximum frequencies:

- **RGB LCD 5" Colorbar**: 500 MHz
- **PT8211 Audio**: 324 MHz
- **RGB LCDs**: 245-270 MHz
- **WS2812**: 245 MHz
- **SPI LCD**: 214 MHz

### Resource Utilization

Typical FPGA resource usage (GW2A-18C has 20,736 LUTs):

- **UART**: 242 LUTs (1%)
- **WS2812**: ~300 LUTs (1-2%)
- **PT8211**: ~800 LUTs (3-4%)
- **SPI LCD**: ~600 LUTs (2-3%)
- **RGB LCDs**: 500-800 LUTs (2-4%)

## Build Times

Approximate build times per example:

- **Synthesis (Yosys)**: 10-30 seconds
- **Place & Route (nextpnr)**: 30-120 seconds
- **Pack (gowin_pack)**: 1-2 seconds
- **Total**: 1-3 minutes per example

Total build time for all 8 working examples: ~15 minutes

## Hardware Testing

**Note**: These bitstreams have been successfully generated but have not been tested on physical hardware. Testing and validation on actual Tang Primer 20K boards is needed.

## Credits

- **Original Examples**: [Sipeed TangPrimer-20K-example](https://github.com/sipeed/TangPrimer-20K-example)
- **DDR3 Controller**: [nand2mario/ddr3-tang-primer-20k](https://github.com/nand2mario/ddr3-tang-primer-20k)
- **Open Source Tools**: [YosysHQ OSS CAD Suite](https://github.com/YosysHQ/oss-cad-suite-build)
- **Gowin Support**: [Apicula Project](https://github.com/YosysHQ/apicula)

## License

This repository contains modified versions of examples from the Sipeed TangPrimer-20K-example repository. Original licenses apply to respective source files.

Build system and compatibility fixes are provided as-is for educational and development purposes.

## Contributing

Contributions welcome, especially:

- Hardware testing results for the 8 working examples
- DDR3 P&R workarounds or nextpnr-himbaechel improvements
- Additional examples (HDMI, Camera, Ethernet, USB)
- Documentation improvements

## Related Links

- [Tang Primer 20K Hardware](https://wiki.sipeed.com/hardware/en/tang/tang-primer-20k/primer-20k.html)
- [Yosys Documentation](https://yosyshq.net/yosys/)
- [nextpnr Documentation](https://github.com/YosysHQ/nextpnr)
- [Apicula - Gowin FPGA Tools](https://github.com/YosysHQ/apicula)
- [openFPGALoader](https://github.com/trabucayre/openFPGALoader)

---

**Build Date**: 2025-10-17
**Toolchain**: OSS CAD Suite (Yosys 0.58+74 / nextpnr-himbaechel / Apicula)
**Success Rate**: 8/9 examples (89%)

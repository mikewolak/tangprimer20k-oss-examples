# Tang Primer 20K - Open Source Build Results

**Build Date**: 2025-10-17
**Toolchain**: OSS CAD Suite (Yosys/nextpnr-himbaechel/Apicula)
**Device**: GW2A-LV18PG256C8/I7 (Tang Primer 20K)

## Summary

**Total Examples**: 9
**Successfully Built**: 8 (89%)
**Work in Progress**: 1 (DDR3 - NOT WORKING)
**Total Bitstreams**: 38 MB (8 complete builds)

## Build Status

| # | Example | Status | Bitstream | Size | Max Freq | Notes |
|---|---------|--------|-----------|------|----------|-------|
| 1 | UART | ✅ PASS | uart_test.fs | 4.5 MB | - | Serial @ 115200 baud |
| 2 | WS2812 | ✅ PASS | ws2812.fs | 4.5 MB | 245 MHz | RGB LED control - Fixed parameter issue |
| 3 | PT8211 | ✅ PASS | pt8211.fs | 7.0 MB | 324 MHz | Stereo audio DAC |
| 4 | SPI LCD | ✅ PASS | spi_lcd.fs | 4.5 MB | 214 MHz | 1.14" display - Added resetn constraint |
| 5 | RGB LCD 4.3" Cross | ✅ PASS | rgb_lcd_4p3_cross.fs | 4.5 MB | 255 MHz | 480x272 pattern |
| 6 | RGB LCD 5" Cross | ✅ PASS | rgb_lcd_5_cross.fs | 4.5 MB | 245 MHz | 800x480 pattern |
| 7 | RGB LCD 4.3" Colorbar | ✅ PASS | rgb_lcd_4p3_colorbar.fs | 4.5 MB | 270 MHz | Fixed module name |
| 8 | RGB LCD 5" Colorbar | ✅ PASS | rgb_lcd_5_colorbar.fs | 4.5 MB | 500 MHz | Added rst_n constraint |
| 9 | DDR3 Test | ⚠️ WIP | - | - | - | **NOT WORKING** - Synthesis ✅, P&R ❌ (DQS placement) |

## Issues Fixed During Build

### 1. WS2812 - Signed/Unsigned Parameter Issue
**Problem**: Parameter calculation with floating point resulted in signed/unsigned mismatch
**Solution**: Created local fixed version with `$rtoi()` casts
**File**: `opensource/ws2812/src/top.v`

### 2. SPI LCD - Missing resetn Constraint
**Problem**: `resetn` input port was unconstrained
**Solution**: Added to constraints file:
```
IO_LOC "resetn" T10;
IO_PORT "resetn" PULL_MODE=UP;
```

### 3. RGB LCD 4.3" Colorbar - Wrong Module Name
**Problem**: Makefile specified `top` but actual module was `lcd480p_top`
**Solution**: Updated Makefile `TOP_MODULE := lcd480p_top`

### 4. RGB LCD 5" Colorbar - Missing rst_n Constraint
**Problem**: `rst_n` input was unconstrained
**Solution**: Added to constraints file:
```
IO_LOC "rst_n" T10;
IO_PORT "rst_n" PULL_MODE=UP;
```

## DDR3 Test - Work in Progress (NOT WORKING)

**Status**: ⚠️ **WIP - This example does NOT produce a working bitstream**

**Synthesis**: ✅ **PASS** - All SystemVerilog features successfully ported to Verilog-2005!

### SystemVerilog Issues Fixed:
1. **Static type casts** (`FIVEB'()`, `NIB'()`, `BYTE'()`) → Replaced with explicit bit widths
2. **typedef logic** → Removed all typedefs
3. **Streaming operators** (`>>` in print macro) → Disabled print statements
4. **$display functions** → Commented out for Yosys compatibility
5. **DLL primitive** → Created blackbox module for Yosys

**Place & Route**: ❌ **FAIL** - nextpnr-himbaechel cannot place DQS primitives

### P&R Limitation:
```
ERROR: Unable to place cell 'u_ddr3.gen_dqs_controller[1].u_dqs',
no BELs remaining to implement cell type 'DQS'
```

**Root Cause**: The Gowin DQS, IDES8_MEM, and OSER8_MEM primitives used for DDR3 are specialized hard IP blocks. While nextpnr-himbaechel supports GW2A-18C, the complex DDR3 PHY placement constraints for dual DQS controllers exceed current tool capabilities.

**Workaround Options**:
1. Use Gowin IDE for complete build (synthesis + P&R)
2. Hybrid approach: Gowin synthesis + nextpnr P&R (may still fail at P&R)
3. Wait for nextpnr-himbaechel DDR3 support improvements

**Note**: While the DDR3 controller successfully synthesizes, it does NOT produce a working bitstream. The DDR3 example is kept as a reference for future work when nextpnr-himbaechel's DDR3 support improves. For now, DDR3 designs require Gowin's proprietary IDE.

## Performance Summary

### Clock Frequencies Achieved

All designs met timing at 12 MHz default clock, with impressive maximum frequencies:

- **Best**: RGB LCD 5" Colorbar - 500 MHz
- **Audio (PT8211)**: 324-2145 MHz (multiple clocks)
- **RGB LCDs**: 245-500 MHz
- **WS2812**: 245 MHz
- **SPI LCD**: 214 MHz

### Resource Utilization

Typical utilization (from PnR reports):

- **UART**: 242 LUTs (1%)
- **WS2812**: ~300 LUTs (1-2%)
- **PT8211**: ~800 LUTs (3-4%)
- **SPI LCD**: ~600 LUTs (2-3%)
- **RGB LCD**: 500-800 LUTs (2-4%)

Total FPGA resources: 20,736 LUTs, 16,173 FFs

## Build Artifacts

All bitstreams are in: `opensource/artifacts/`

```
artifacts/
├── uart_test.fs (4.5 MB)
├── ws2812.fs (4.5 MB)
├── pt8211.fs (7.0 MB)
├── spi_lcd.fs (4.5 MB)
├── rgb_lcd_4p3_cross.fs (4.5 MB)
├── rgb_lcd_5_cross.fs (4.5 MB)
├── rgb_lcd_4p3_colorbar.fs (4.5 MB)
└── rgb_lcd_5_colorbar.fs (4.5 MB)
```

Total: 38 MB

## Programming Instructions

### Flash Programming (Persistent)
```bash
openFPGALoader -b tangprimer20k -f <bitstream>.fs
```

### SRAM Programming (Volatile)
```bash
openFPGALoader -b tangprimer20k <bitstream>.fs
```

### Using Make
```bash
cd opensource/<example>
make program
```

## Build Times

Approximate build times on this system:

- **Synthesis (Yosys)**: 10-30 seconds
- **Place & Route (nextpnr)**: 30-120 seconds
- **Pack (gowin_pack)**: 1-2 seconds
- **Total per example**: 1-3 minutes

Total build time for all 8 examples: ~15 minutes

## Toolchain Versions

```
Yosys: 0.58+74 (git sha1 a80462f27)
nextpnr-himbaechel: (OSS CAD Suite latest)
gowin_pack: Apicula (OSS CAD Suite latest)
openFPGALoader: (OSS CAD Suite latest)
```

## Modified Source Files

Files that were modified from originals:

1. `WS2812/src/top.v` - Parameter fixes
2. `SPI_lcd/spi_lcd/src/lcd114_test.cst` - Added resetn
3. `RGB_lcd/rgb_lcd_5inch_colorbar/src/rgb_lcd.cst` - Added rst_n

All modifications were minimal and only to fix compatibility issues.

## Recommendations

### For Future Development

1. **DDR3**: Consider porting nand2mario controller to Verilog-2005 (remove SystemVerilog features)
2. **Alternative DDR3**: Investigate other open-source DDR3 controllers compatible with Yosys
3. **Testing**: All bitstreams generated but not tested on hardware
4. **Documentation**: Add pin-out diagrams for each example

### Next Steps

1. Test bitstreams on actual Tang Primer 20K hardware
2. Port DDR3 controller to Verilog-2005
3. Add remaining examples (Camera, HDMI, Ethernet, USB)
4. Create hybrid build flow (Gowin synth + nextpnr P&R) for DDR3

## Conclusion

**SUCCESS**: 8 out of 9 examples (89%) built completely with pure open-source toolchain!
**WIP**: DDR3 example - Does NOT produce working bitstream (P&R fails)

This demonstrates that the Tang Primer 20K GW2A-18C FPGA is **well-supported** by Yosys/nextpnr-himbaechel/Apicula for most use cases:

✅ **Working Examples**: UART, LED, Audio, LCD examples all build successfully
✅ **Synthesis**: Strong support including complex designs (100% success rate)
❌ **DDR3 NOT WORKING**: nextpnr-himbaechel cannot place DQS primitives (toolchain limitation)

**Recommendation**: For DDR3 applications, use Gowin's proprietary IDE. The open-source toolchain is excellent for non-DDR3 designs on this platform.

---

**Build completed**: 2025-10-17
**Build system**: `opensource/Makefile`
**Logs**: `opensource/logs/`
**Artifacts**: `opensource/artifacts/`

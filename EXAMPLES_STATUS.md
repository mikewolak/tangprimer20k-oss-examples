# Tang Primer 20K - Open Source Build Status

## Summary

This document tracks the status of all Tang Primer 20K examples for open-source toolchain compatibility.

## Completed Examples (Ready to Build)

### ✅ Basic Examples
- **UART** - `uart/` - Serial communication @ 115200 baud
  - Status: TESTED and WORKING
  - Bitstream generated successfully
  - Resource usage: 242 LUTs (1%)

- **WS2812** - `ws2812/` - RGB LED controller
  - Status: READY
  - Makefile created

- **PT8211** - `pt8211/` - Stereo audio DAC
  - Status: READY
  - Includes PLL and clock divider

- **SPI LCD** - `spi_lcd/` - 1.14" SPI display
  - Status: READY

### ✅ RGB LCD Examples

All RGB LCD examples are READY (no encrypted IPs):

- `rgb_lcd_4.3_cross/` - 480x272 cross pattern
- `rgb_lcd_5_cross/` - 800x480 cross pattern
- `rgb_lcd_4.3_colorbar/` - 480x272 color bars
- `rgb_lcd_5_colorbar/` - 800x480 color bars

### ✅ DDR3 Memory Test

- **DDR3 Test** - `ddr_test/`
  - Status: READY
  - Uses nand2mario's open-source DDR3 controller
  - DDR3-800 speed, ~90ns latency
  - UART output for test results

## Examples Requiring Additional Work

### ⚠️ Camera Examples (Need IP Replacement)

These examples use Gowin's encrypted IP cores that cannot be synthesized with open-source tools:

| Example | Encrypted IPs Used | Replacement Strategy |
|---------|-------------------|----------------------|
| **Cam2LCD 480 FIFO** | DVI_TX (likely) | Use open-source TMDS encoder |
| **Cam2LCD 800 FIFO** | DVI_TX (likely) | Use open-source TMDS encoder |
| **Cam2LCD 480 DDR3** | Video_Frame_Buffer, DDR3 MI | Use nand2mario DDR3 + custom buffer |
| **Cam2LCD 800 DDR3** | Video_Frame_Buffer, DDR3 MI | Use nand2mario DDR3 + custom buffer |
| **Cam2HDMI 720P** | DVI_TX, Video_Frame_Buffer, DDR3 MI | Full replacement needed |
| **Cam2HDMI 1024** | DVI_TX, Video_Frame_Buffer, DDR3 MI | Full replacement needed |

**Action Required**:
1. Identify all encrypted IP instances
2. Find or implement open-source replacements:
   - DVI/HDMI TX: Use [hdmi-simple](https://github.com/projf/projf-explore) or similar
   - Video Frame Buffer: Implement using nand2mario DDR3 controller
3. Adapt top-level modules
4. Test with hardware

### ⚠️ HDMI Example

- **HDMI Output** - `hdmi/`
  - Encrypted IP: DVI_TX_Top
  - Replacement: Open-source HDMI/DVI encoder
  - Status: NEEDS WORK

### ⚠️ Ethernet Example

- **Ethernet UDP** - `ethernet_udp/`
  - Uses DDR3 for packet buffering (encrypted Gowin IP)
  - Replacement: nand2mario DDR3 controller
  - May work with FIFO-based buffering for small packets
  - Status: NEEDS INVESTIGATION

### ⚠️ USB Example

- **USB Serial** - `usb_serial/`
  - Based on LUNA USB stack
  - Encrypted IP: Unknown (needs investigation)
  - Status: NEEDS INVESTIGATION

## Build Statistics

| Category | Total | Ready | Needs Work |
|----------|-------|-------|------------|
| Basic Examples | 4 | 4 (100%) | 0 |
| RGB LCD | 4 | 4 (100%) | 0 |
| DDR3 Memory | 1 | 1 (100%) | 0 |
| Camera+Display | 6 | 0 (0%) | 6 |
| Video Output | 1 | 0 (0%) | 1 |
| Networking | 1 | 0 (0%) | 1 |
| USB | 1 | 0 (0%) | 1 |
| **TOTAL** | **18** | **9 (50%)** | **9 (50%)** |

## Encrypted IP Cores Found

From scanning the original examples, these Gowin IP cores are encrypted:

1. **DDR3_Memory_Interface_Top** ✅ REPLACED
   - Replacement: nand2mario/ddr3-tang-primer-20k
   - Status: Working, tested

2. **DVI_TX_Top** ❌ NEEDS REPLACEMENT
   - Used in: HDMI examples, Cam2HDMI
   - Replacement options:
     - [hdmi-simple by projf](https://github.com/projf/projf-explore/tree/main/graphics/fpga-graphics)
     - [DVI-over-TMDS](https://github.com/hdl/constraints)

3. **Video_Frame_Buffer_Top** ❌ NEEDS REPLACEMENT
   - Used in: Cam2LCD DDR3, Cam2HDMI
   - Replacement: Custom implementation using DDR3 controller

## Next Steps

### High Priority

1. **Implement DVI/HDMI TX replacement**
   - Research open-source encoders
   - Port to GW2A primitives
   - Test with HDMI example

2. **Implement Video Frame Buffer**
   - Design simple frame buffer using nand2mario DDR3
   - Dual-port interface (write from camera, read to display)
   - Ping-pong buffering for smooth video

### Medium Priority

3. **Port Cam2LCD FIFO examples**
   - These don't need DDR3
   - Only need DVI TX replacement (if used)

4. **Investigate Ethernet example**
   - Check if DDR3 is required
   - May work with BRAM/FIFO for small packets

5. **Investigate USB example**
   - LUNA stack compatibility
   - Check for encrypted IPs

## Open-Source IP Alternatives

Recommended replacements for Gowin encrypted IPs:

| Gowin IP | Open-Source Alternative | License | Notes |
|----------|------------------------|---------|-------|
| DDR3 MI | [nand2mario/ddr3-tang-primer-20k](https://github.com/nand2mario/ddr3-tang-primer-20k) | MIT | ✅ DONE |
| DVI/HDMI TX | [projf hdmi-simple](https://github.com/projf/projf-explore) | MIT | Needs porting |
| Video Frame Buffer | Custom | N/A | Design needed |
| PLL/Clock | Gowin rPLL primitive | N/A | ✅ Yosys supports |

## Testing Checklist

For each ported example:

- [ ] Synthesis completes without errors
- [ ] PnR completes with acceptable timing
- [ ] Bitstream packs successfully
- [ ] Design programs to FPGA
- [ ] Functional test passes
- [ ] Resource usage documented
- [ ] Performance verified

## Resources

- Yosys Gowin primitives: `/share/yosys/gowin/cells_sim.v`
- nextpnr-himbaechel Gowin support: [Wiki](https://github.com/YosysHQ/apicula/wiki/Nextpnr%E2%80%90Himbaechel-Gowin)
- GW2A-18C device: Supported in latest OSS CAD Suite

Last Updated: 2025-10-17

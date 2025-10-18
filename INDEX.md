# Tang Primer 20K - Open Source Builds - Quick Index

## 📚 Documentation Files

1. **START HERE** → [README.md](README.md) - Complete overview and reference
2. **Build Instructions** → [BUILD_GUIDE.md](BUILD_GUIDE.md) - Step-by-step guide
3. **Status Tracking** → [EXAMPLES_STATUS.md](EXAMPLES_STATUS.md) - What works, what needs work
4. **Summary** → [SUMMARY.txt](SUMMARY.txt) - Project accomplishments and statistics

## 🚀 Ready to Build Examples (9 total)

### Basic Examples
- [uart/](uart/) - ✅ TESTED - Serial communication @ 115200 baud
- [ws2812/](ws2812/) - RGB LED controller
- [pt8211/](pt8211/) - Stereo audio DAC
- [spi_lcd/](spi_lcd/) - 1.14" SPI LCD display

### RGB LCD Examples
- [rgb_lcd_4.3_cross/](rgb_lcd_4.3_cross/) - 480x272 cross pattern
- [rgb_lcd_5_cross/](rgb_lcd_5_cross/) - 800x480 cross pattern
- [rgb_lcd_4.3_colorbar/](rgb_lcd_4.3_colorbar/) - 480x272 color bars
- [rgb_lcd_5_colorbar/](rgb_lcd_5_colorbar/) - 800x480 color bars

### DDR3 Memory
- [ddr_test/](ddr_test/) - DDR3 memory test using open-source controller

## 🔧 Open-Source DDR3 Controller

- [ddr3-controller/](ddr3-controller/) - nand2mario's DDR3-800 controller (MIT License)
  - Replaces Gowin's encrypted DDR3 IP
  - DDR3-800 speed, ~90ns latency
  - Only 1377 LUTs (6% of FPGA)

## ⚠️ Examples Needing Work (9 total)

These require encrypted IP replacement:
- Camera examples (Cam2lcd, Cam2HDMI) - need DVI TX + frame buffer
- HDMI output - need open-source DVI/HDMI encoder
- Ethernet UDP - needs investigation
- USB serial - needs investigation

See [EXAMPLES_STATUS.md](EXAMPLES_STATUS.md) for details.

## 🛠️ Toolchain

**Location**: `/home/mwolak/autotest/olimex-ice40hx8k-picorv32/downloads/oss-cad-suite/bin`

**Tools**:
- Yosys - Synthesis
- nextpnr-himbaechel - Place & Route
- gowin_pack - Bitstream packing
- openFPGALoader - FPGA programming

**Device**: Gowin GW2A-LV18PG256C8/I7 (Tang Primer 20K)

## 🎯 Quick Start

```bash
cd /home/mwolak/TangPrimer-20K-example/opensource
export PATH="/home/mwolak/autotest/olimex-ice40hx8k-picorv32/downloads/oss-cad-suite/bin:$PATH"
cd uart
make all
make program  # if FPGA is connected
```

## 📖 File Organization

```
opensource/
├── Documentation
│   ├── README.md              ← Main docs
│   ├── BUILD_GUIDE.md         ← Build instructions
│   ├── EXAMPLES_STATUS.md     ← Status tracking
│   ├── SUMMARY.txt            ← Project summary
│   └── INDEX.md               ← This file
│
├── Working Examples (✅ Ready)
│   ├── uart/
│   ├── ws2812/
│   ├── pt8211/
│   ├── spi_lcd/
│   ├── rgb_lcd_4.3_cross/
│   ├── rgb_lcd_5_cross/
│   ├── rgb_lcd_4.3_colorbar/
│   ├── rgb_lcd_5_colorbar/
│   └── ddr_test/
│
├── Future Examples (⚠️ Need IP replacement)
│   ├── cam2lcd_480_fifo/
│   ├── cam2lcd_800_fifo/
│   ├── cam2lcd_480_ddr3/
│   ├── cam2lcd_800_ddr3/
│   ├── cam2hdmi_720p_ddr3/
│   ├── cam2hdmi_1024_ddr3/
│   ├── ethernet_udp/
│   ├── hdmi/
│   └── usb_serial/
│
└── Libraries
    └── ddr3-controller/       ← Open-source DDR3 controller
```

## 🎓 Learning Path

1. **First Time?** Read [BUILD_GUIDE.md](BUILD_GUIDE.md)
2. **Build Something** Try the UART example (already tested!)
3. **Understanding** Check [README.md](README.md) for details
4. **Porting** See [EXAMPLES_STATUS.md](EXAMPLES_STATUS.md) for guidance

## 🔗 External Resources

- [Yosys Manual](https://yosyshq.readthedocs.io/)
- [Apicula Wiki](https://github.com/YosysHQ/apicula/wiki)
- [nand2mario DDR3 Controller](https://github.com/nand2mario/ddr3-tang-primer-20k)
- [Tang Primer 20K Wiki](https://wiki.sipeed.com/hardware/en/tang/tang-primer-20k/)

---

**Last Updated**: 2025-10-17
**Status**: 9/18 examples ready (50%), UART tested ✅

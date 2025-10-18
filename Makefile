# Top-Level Makefile for Tang Primer 20K Open Source Builds
# Builds all examples with OSS CAD Suite

# CRITICAL: Toolchain path
TOOLCHAIN_PATH := /home/mwolak/autotest/olimex-ice40hx8k-picorv32/downloads/oss-cad-suite/bin
export PATH := $(TOOLCHAIN_PATH):/usr/bin:$(PATH)

# Directories
ARTIFACTS_DIR := artifacts
LOGS_DIR := logs
BUILD_LOG := $(LOGS_DIR)/build_all.log

# All example directories with working Makefiles
EXAMPLES := uart \
            ws2812 \
            pt8211 \
            spi_lcd \
            rgb_lcd_4.3_cross \
            rgb_lcd_5_cross \
            rgb_lcd_4.3_colorbar \
            rgb_lcd_5_colorbar \
            ddr_test

.PHONY: all clean artifacts logs $(EXAMPLES) check-tools

# Default target: build everything
all: artifacts logs check-tools
	@echo "================================================================================"
	@echo "BUILDING ALL TANG PRIMER 20K EXAMPLES WITH OPEN-SOURCE TOOLCHAIN"
	@echo "================================================================================"
	@echo "Start time: $$(date)" | tee -a $(BUILD_LOG)
	@echo "" | tee -a $(BUILD_LOG)
	@$(MAKE) build-all
	@echo "" | tee -a $(BUILD_LOG)
	@echo "================================================================================"
	@echo "BUILD COMPLETE!"
	@echo "================================================================================"
	@echo "End time: $$(date)" | tee -a $(BUILD_LOG)
	@echo "" | tee -a $(BUILD_LOG)
	@echo "Bitstreams saved to: $(ARTIFACTS_DIR)/"
	@echo "Build logs saved to: $(LOGS_DIR)/"
	@echo ""
	@echo "Summary:"
	@ls -lh $(ARTIFACTS_DIR)/*.fs 2>/dev/null | wc -l | xargs echo "  Bitstreams generated:"
	@du -sh $(ARTIFACTS_DIR) 2>/dev/null | awk '{print "  Total size: " $$1}'

# Build all examples
build-all: $(EXAMPLES)

# Check that tools are accessible
check-tools:
	@echo "Checking toolchain..." | tee -a $(BUILD_LOG)
	@which yosys >/dev/null 2>&1 || (echo "ERROR: yosys not found in PATH"; exit 1)
	@which nextpnr-himbaechel >/dev/null 2>&1 || (echo "ERROR: nextpnr-himbaechel not found in PATH"; exit 1)
	@which gowin_pack >/dev/null 2>&1 || (echo "ERROR: gowin_pack not found in PATH"; exit 1)
	@echo "  yosys: $$(which yosys)" | tee -a $(BUILD_LOG)
	@echo "  nextpnr-himbaechel: $$(which nextpnr-himbaechel)" | tee -a $(BUILD_LOG)
	@echo "  gowin_pack: $$(which gowin_pack)" | tee -a $(BUILD_LOG)
	@echo "Toolchain OK" | tee -a $(BUILD_LOG)
	@echo "" | tee -a $(BUILD_LOG)

# Create directories
artifacts:
	@mkdir -p $(ARTIFACTS_DIR)

logs:
	@mkdir -p $(LOGS_DIR)
	@echo "Tang Primer 20K - Build Log" > $(BUILD_LOG)
	@echo "Generated: $$(date)" >> $(BUILD_LOG)
	@echo "================================================================================" >> $(BUILD_LOG)
	@echo "" >> $(BUILD_LOG)

# Build individual examples
$(EXAMPLES):
	@echo "--------------------------------------------------------------------------------" | tee -a $(BUILD_LOG)
	@echo "Building: $@" | tee -a $(BUILD_LOG)
	@echo "--------------------------------------------------------------------------------" | tee -a $(BUILD_LOG)
	@echo "Start: $$(date)" | tee -a $(BUILD_LOG)
	@cd $@ && \
	    $(MAKE) clean >> ../$(LOGS_DIR)/$@.log 2>&1 || true && \
	    $(MAKE) all >> ../$(LOGS_DIR)/$@.log 2>&1 && \
	    echo "SUCCESS: $@ built" | tee -a ../$(BUILD_LOG) || \
	    (echo "FAILED: $@ build failed - see $(LOGS_DIR)/$@.log" | tee -a ../$(BUILD_LOG); exit 1)
	@echo "End: $$(date)" | tee -a $(BUILD_LOG)
	@echo "" | tee -a $(BUILD_LOG)
	@if [ -f $@/*.fs ]; then \
	    cp $@/*.fs $(ARTIFACTS_DIR)/ && \
	    echo "  Bitstream: $$(ls $@/*.fs | xargs basename) -> $(ARTIFACTS_DIR)/" | tee -a $(BUILD_LOG); \
	fi
	@echo "" | tee -a $(BUILD_LOG)

# Clean everything
clean:
	@echo "Cleaning all examples..."
	@for dir in $(EXAMPLES); do \
	    echo "  Cleaning $$dir..."; \
	    $(MAKE) -C $$dir clean 2>/dev/null || true; \
	done
	@rm -rf $(ARTIFACTS_DIR) $(LOGS_DIR)
	@echo "Clean complete"

# Clean only build artifacts, keep logs
clean-builds:
	@echo "Cleaning build artifacts (keeping logs)..."
	@for dir in $(EXAMPLES); do \
	    echo "  Cleaning $$dir..."; \
	    $(MAKE) -C $$dir clean 2>/dev/null || true; \
	done
	@rm -rf $(ARTIFACTS_DIR)
	@echo "Build artifacts cleaned"

# Show build status
status:
	@echo "================================================================================"
	@echo "BUILD STATUS"
	@echo "================================================================================"
	@echo ""
	@echo "Bitstreams in $(ARTIFACTS_DIR)/:"
	@ls -lh $(ARTIFACTS_DIR)/*.fs 2>/dev/null || echo "  (none yet)"
	@echo ""
	@echo "Logs in $(LOGS_DIR)/:"
	@ls -lh $(LOGS_DIR)/*.log 2>/dev/null || echo "  (none yet)"
	@echo ""
	@if [ -f $(BUILD_LOG) ]; then \
	    echo "Build log summary:"; \
	    grep -E "SUCCESS|FAILED" $(BUILD_LOG) 2>/dev/null || echo "  (no results yet)"; \
	fi

# Rebuild single example
rebuild-%:
	@echo "Rebuilding $*..."
	@$(MAKE) -C $* clean
	@$(MAKE) $*

# Test build single example (quick syntax check)
test-%:
	@echo "Testing $*..."
	@cd $* && $(MAKE) synth

# Help
help:
	@echo "Tang Primer 20K - Open Source Build System"
	@echo ""
	@echo "Targets:"
	@echo "  make          - Build all examples (default)"
	@echo "  make all      - Build all examples"
	@echo "  make clean    - Clean all builds and remove artifacts/logs"
	@echo "  make clean-builds - Clean builds but keep logs"
	@echo "  make status   - Show build status"
	@echo ""
	@echo "Individual examples:"
	@for ex in $(EXAMPLES); do echo "  make $$ex"; done
	@echo ""
	@echo "Rebuild single example:"
	@echo "  make rebuild-<example>  - Clean and rebuild specific example"
	@echo ""
	@echo "Test single example (syntax only):"
	@echo "  make test-<example>     - Quick synthesis test"
	@echo ""
	@echo "Examples: $(EXAMPLES)"
	@echo ""
	@echo "Output:"
	@echo "  Bitstreams: $(ARTIFACTS_DIR)/"
	@echo "  Logs:       $(LOGS_DIR)/"

.PHONY: status rebuild-% test-% help build-all clean-builds

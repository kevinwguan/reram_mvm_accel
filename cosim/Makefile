TOPLEVEL_LANG = verilog
SIM ?= icarus

CTRL_DIR = $(shell realpath ../verilog/rtl/controller)
VERILOG_SOURCES  = cosim_top.v
VERILOG_SOURCES += $(CTRL_DIR)/wishbone_slave.v
VERILOG_SOURCES += $(CTRL_DIR)/DFFRAM128x32.v
VERILOG_SOURCES += $(CTRL_DIR)/uart_module.v
VERILOG_SOURCES += $(CTRL_DIR)/uart_rx.v
VERILOG_SOURCES += $(CTRL_DIR)/uart_tx.v
VERILOG_SOURCES += $(CTRL_DIR)/encoder.v

COCOTB_TOPLEVEL = cosim_top

COCOTB_TEST_MODULES = test_mvm_wb

# Moderate baud for simulation speed while giving controller enough
# cycles for DFFRAM reads (100 MHz / 100 clks = 1 Mbaud)
COMPILE_ARGS += -Pcosim_top.CLKS_PER_BIT=100

ifeq ($(WAVES),1)
    VERILOG_SOURCES += dump.v
endif

include $(shell cocotb-config --makefiles)/Makefile.sim

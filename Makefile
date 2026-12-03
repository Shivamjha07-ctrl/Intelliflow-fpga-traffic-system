# Intelliflow FPGA Traffic System — Simulation & Build Makefile
# Author: Shivam Kumar Jha (Shivamjha07-ctrl)

IVERILOG ?= iverilog
VVP      ?= vvp
VIVADO   ?= vivado
SIM_DIR  ?= sim_build

.PHONY: all help normalize sim-unit sim-ema sim-fusion sim-axi vivado-bit clean

help:
	@echo "Intelliflow FPGA Traffic System — Available Targets"
	@echo "  make normalize   - Copy legacy .v/*.txt files into build/rtl_normalized/*.v"
	@echo "  make sim-unit    - Run standalone unit testbenches (EMA, Sensor Fusion, AXI Slave)"
	@echo "  make vivado-bit  - Run non-project Vivado synthesis & bitstream generation"
	@echo "  make clean       - Remove simulation and build artifacts"

normalize:
	python3 scripts/normalize_extensions.py --out build/rtl_normalized

$(SIM_DIR):
	mkdir -p $(SIM_DIR)

sim-unit: sim-ema sim-fusion sim-axi

sim-ema: $(SIM_DIR)
	$(IVERILOG) -g2012 -o $(SIM_DIR)/tb_ema.vvp tb/tb_ema_filter.sv
	$(VVP) $(SIM_DIR)/tb_ema.vvp

sim-fusion: $(SIM_DIR)
	$(IVERILOG) -g2012 -o $(SIM_DIR)/tb_fusion.vvp tb/tb_sensor_fusion.sv
	$(VVP) $(SIM_DIR)/tb_fusion.vvp

sim-axi: $(SIM_DIR)
	$(IVERILOG) -g2012 -o $(SIM_DIR)/tb_axi.vvp tb/tb_axi_slave.sv
	$(VVP) $(SIM_DIR)/tb_axi.vvp

vivado-bit: normalize
	$(VIVADO) -mode batch -source scripts/vivado_build.tcl

clean:
	rm -rf $(SIM_DIR) build/ vivado_project/ *.jou *.log

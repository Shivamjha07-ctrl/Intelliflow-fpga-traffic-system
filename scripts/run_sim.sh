#!/usr/bin/env bash
set -euo pipefail

mkdir -p sim_build

echo "[1/3] Running EMA filter unit testbench..."
iverilog -g2012 -o sim_build/tb_ema.vvp tb/tb_ema_filter.sv
vvp sim_build/tb_ema.vvp

echo "[2/3] Running Sensor Fusion unit testbench..."
iverilog -g2012 -o sim_build/tb_fusion.vvp tb/tb_sensor_fusion.sv
vvp sim_build/tb_fusion.vvp

echo "[3/3] Running AXI4-Lite Slave unit testbench..."
iverilog -g2012 -o sim_build/tb_axi.vvp tb/tb_axi_slave.sv
vvp sim_build/tb_axi.vvp

echo "All standalone Intelliflow unit testbenches passed!"

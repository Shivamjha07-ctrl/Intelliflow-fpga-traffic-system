# Changelog

All notable changes to **Intelliflow FPGA Traffic System** are documented here.

## [1.1.0] - 2026-12-03
### Added
- `LICENSE` (MIT) and Vivado/Icarus `.gitignore`.
- Automated simulation and synthesis automation: `Makefile`, `scripts/run_sim.sh`, `scripts/vivado_build.tcl`, and `scripts/normalize_extensions.py`.
- Standalone SystemVerilog unit testbenches for core submodules: `tb/tb_ema_filter.sv`, `tb/tb_sensor_fusion.sv`, and `tb/tb_axi_slave.sv`.
- MicroBlaze AXI4-Lite register map header (`firmware/axi_regs.h`) and firmware build `firmware/Makefile`.
- Architecture and simulation documentation (`docs/ARCHITECTURE.md`, `docs/SIMULATION_GUIDE.md`).
- GitHub Actions CI workflow (`.github/workflows/lint_and_sim.yml`).

## [1.0.0] - 2026-05-12
### Initial Release
- Core Verilog RTL modules (`final_top`, `Traffic_Light_Controller`, `sensor_fusion`, `ema_filter`, `traffic_axi_slave`, `ultrasonic_sensor`, `uart_tx`, `seven_seg_mux`, `vga_top`, `vga_sync`, `vga_draw`, `power_manager`, `clock_divider`).
- Basys-3 XDC constraints, MicroBlaze helper firmware, initial testbenches, and project report (`reports/info.pdf`).

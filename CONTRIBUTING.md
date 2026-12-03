# Contributing to Intelliflow FPGA Traffic System

Thank you for your interest in improving **Intelliflow FPGA Traffic System**!

## Development Workflow
1. Fork the repository and create a feature branch (`git checkout -b feat/your-feature`).
2. Keep RTL Verilog-2001/SystemVerilog synthesizable for Xilinx Vivado (Artix-7 / Basys-3).
3. Run the normalization and simulation checks before opening a pull request:
   ```bash
   python3 scripts/normalize_extensions.py --out build/rtl_normalized
   make sim-unit
   ```
4. Document any AXI4 register map changes in both `firmware/axi_regs.h` and `docs/ARCHITECTURE.md`.

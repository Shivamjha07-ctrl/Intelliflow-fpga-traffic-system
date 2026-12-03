# Simulation & Synthesis Guide

## 1. Normalizing Legacy File Extensions (Non-Destructive)
The original upload stores Verilog/XDC sources inside folders (for example `src/final_top.v/final_top.txt`).  
To generate a clean, tool-ready copy without touching the original directory tree, run:

```bash
python3 scripts/normalize_extensions.py --out build/rtl_normalized
```

## 2. Running Unit Testbenches (Icarus Verilog)
```bash
make sim-unit
```
Or via the shell helper:
```bash
bash scripts/run_sim.sh
```
Waveforms are written to `sim_build/*.vcd` and can be inspected in GTKWave:
```bash
gtkwave sim_build/tb_ema_filter.vcd
```

## 3. Running Vivado Bitstream Generation (Basys-3)
```bash
make vivado-bit
```
This invokes `scripts/vivado_build.tcl` in batch mode targeting `xc7a35tcpg236-1` and writes utilization, timing, and bitstream outputs to `build/vivado_out/`.

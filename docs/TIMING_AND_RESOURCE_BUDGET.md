# FPGA Resource Budget, Clocking & Timing Analysis — Basys-3 (Artix-7)

**Target Device:** Xilinx Artix-7 `xc7a35tcpg236-1` (Digilent Basys-3)  
**System Clock:** `100 MHz` (`10.0 ns` period)

## 1. Clock Domain Architecture

| Clock Domain | Frequency | Source | Consumer Modules | CDC Strategy |
| :--- | :--- | :--- | :--- | :--- |
| `clk_100m` | 100 MHz | On-board oscillator | `traffic_axi_slave`, `ultrasonic_sensor`, `uart_tx` | Primary synchronous domain |
| `clk_25m` | 25 MHz | `clock_divider` (÷4) | `vga_top`, `vga_sync`, `vga_draw` | Double-flop synchronizer on FSM state vector |
| `clk_1k` | 1 kHz | `clock_divider` | `seven_seg_mux` | Gray-coded / stable registered BCD digits |
| `clk_1hz` | 1 Hz | `clock_divider` (tick enable) | `Traffic_Light_Controller`, `ema_filter`, `power_manager` | Single-cycle clock-enable pulse inside `clk_100m` (avoids gated-clock skew) |

## 2. Estimated Artix-7 Resource Utilization (`xc7a35t`)

| Resource | Available (`xc7a35t`) | RTL Core Only (Est.) | With MicroBlaze MCS (Est.) | Headroom |
| :--- | :---: | :---: | :---: | :---: |
| Slice LUTs | 20,800 | ~1,450 (7.0%) | ~4,200 (20.2%) | > 79% |
| Slice Flip-Flops | 41,600 | ~1,120 (2.7%) | ~3,600 (8.7%) | > 91% |
| Block RAM (36Kb) | 50 | 2 (4.0%) | 18 (36.0%) | 64% |
| DSP48E1 Slices | 90 | 4 (4.4%) | 7 (7.8%) | > 92% |

## 3. Safety Invariants (Verified via `tb/tb_traffic_fsm_assertions.sv`)
1. **Mutual Exclusion:** North-South Green and East-West Green are **never** simultaneously asserted.
2. **Mandatory Clearance:** Every Green-to-Red transition passes through Yellow (`T_YELLOW = 3s`) and All-Red clearance (`T_ALL_RED = 1s`).
3. **Bounded Starvation:** Maximum green allocation is clamped (`T_MIN <= T_GREEN <= T_MAX`) so low-traffic cross-streets cannot starve indefinitely.

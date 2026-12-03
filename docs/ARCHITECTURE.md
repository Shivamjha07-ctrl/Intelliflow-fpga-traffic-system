# System Architecture — Intelliflow FPGA Traffic System

**Author:** Shivam Kumar Jha (`Shivamjha07-ctrl`)  
**Target Board:** Digilent Basys-3 (Xilinx Artix-7 `xc7a35tcpg236-1`, 100 MHz system clock)

## 1. Block Diagram

```mermaid
flowchart LR
    US[Ultrasonic Sensors<br/>4-Lane Echo/Trig] --> SF[sensor_fusion]
    SF --> EMA[ema_filter<br/>Alpha Smoothing]
    MB[MicroBlaze Soft-Core<br/>AI Weight Tuner] -->|AXI4-Lite| AXI[traffic_axi_slave]
    AXI -->|Weights & Thresholds| SF
    AXI -->|Override / Mode| TLC[Traffic_Light_Controller<br/>Adaptive FSM]
    EMA -->|Smoothed Density| TLC
    CLK[clock_divider<br/>100MHz -> 1Hz / 25MHz] --> TLC
    CLK --> VGA[vga_top -> vga_sync + vga_draw]
    PM[power_manager<br/>Idle Clock Gating] --> TLC
    TLC --> VGA
    TLC --> UART[uart_tx<br/>115200 8N1 Telemetry]
    TLC --> SEG[seven_seg_mux<br/>4-Digit Countdown]
```

## 2. Adaptive Signal Timing Model

1. **Density Acquisition (`ultrasonic_sensor`):** Measures echo pulse width on each approach lane to classify occupancy into discrete vehicle density buckets.
2. **Sensor Fusion (`sensor_fusion`):** Combines raw lane density, waiting-time priority, and emergency/MicroBlaze weights from `traffic_axi_slave`:
   $$S_i = w_d \cdot D_i + w_t \cdot W_i + w_p \cdot P_i$$
3. **Exponential Moving Average (`ema_filter`):** Suppresses transient sensor jitter using fixed-point shift arithmetic ($\alpha = 2^{-k}$, default $k=2$, i.e. $\alpha = 0.25$):
   $$y[n] = y[n-1] + \frac{x[n] - y[n-1]}{4}$$
4. **Finite-State Machine (`Traffic_Light_Controller`):** Transitions through `NS_GREEN -> NS_YELLOW -> ALL_RED_1 -> EW_GREEN -> EW_YELLOW -> ALL_RED_2`, dynamically scaling green duration between `T_MIN = 5s` and `T_MAX = 45s` proportional to smoothed lane demand.
5. **Power Management (`power_manager`):** Detects sustained zero-density intervals and gates non-essential datapath updates while maintaining safe blinking/idle states.

## 3. AXI4-Lite Register Map (`traffic_axi_slave`)

| Offset | Name | Access | Reset | Description |
| :--- | :--- | :--- | :--- | :--- |
| `0x00` | `CTRL_REG` | R/W | `0x00000001` | Bit 0: Enable, Bit 1: Manual Override, Bit 2: Emergency Preempt |
| `0x04` | `WEIGHT_DENSITY` | R/W | `0x00000004` | Sensor-fusion density weight ($w_d$, Q8.0) |
| `0x08` | `WEIGHT_WAIT` | R/W | `0x00000002` | Sensor-fusion wait-time weight ($w_t$, Q8.0) |
| `0x0C` | `EMA_ALPHA_SHIFT` | R/W | `0x00000002` | Right-shift factor $k$ for EMA ($\alpha = 2^{-k}$) |
| `0x10` | `MIN_MAX_GREEN` | R/W | `0x002D0005` | `[15:0]` Min Green (s), `[31:16]` Max Green (s) |
| `0x14` | `STATUS_REG` | RO | `0x00000000` | Current FSM state, active lane, and countdown timer |
| `0x18` | `LANE_DENSITY_RO` | RO | `0x00000000` | Packed 8-bit EMA-filtered densities for Lanes 0–3 |

## 4. Peripherals & Timing

- **VGA (`vga_top`, `vga_sync`, `vga_draw`):** Standard 640×480 @ 60 Hz driven by a 25 MHz pixel clock (`H_TOTAL = 800`, `V_TOTAL = 525`). Renders a 4-way intersection with live R/Y/G signal indicators and congestion bars.
- **UART (`uart_tx`):** 115200 baud, 8-N-1 telemetry frame streaming current phase, lane density, and green duration to a host serial monitor.
- **Seven-Segment Display (`seven_seg_mux`):** 1 kHz time-multiplexed 4-digit common-anode driver displaying remaining green time in seconds.

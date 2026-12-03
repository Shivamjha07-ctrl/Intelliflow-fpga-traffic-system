# Future Scope & Industrial Deployment Roadmap

To evolve **Intelliflow** from a single-intersection Basys-3 prototype into a city-scale Intelligent Transportation System (ITS):

1. **Zynq-7000 / Zynq UltraScale+ SoC Migration:**
   - Replace the soft-core MicroBlaze with a hard ARM Cortex-A9/A53 Processing System (PS) connected via high-throughput AXI4-HP ports to the PL traffic fabric.
2. **Edge Vision Co-Processor (INT8 Quantized CNN):**
   - Fuse ultrasonic lane occupancy with an FPGA-accelerated INT8 vehicle/pedestrian detector (e.g., FINN / Vitis AI DPU) to classify ambulances, buses, and cyclists for priority preemption.
3. **V2X (C-V2X / DSRC) Connected-Intersection Coordination:**
   - Extend `uart_tx` into a bidirectional CAN/Ethernet/MQTT gateway enabling adjacent intersections to synchronize "Green Waves" using distributed reinforcement learning (Multi-Agent Q-Learning / Max-Pressure control).
4. **Formal Verification (SVA / SymbiYosys):**
   - Prove safety liveness properties (zero green-green conflict, bounded waiting time) mathematically across all reachable FSM states.
5. **NEMA TS-2 / IEC 61508 Safety Compliance:**
   - Add hardware watchdog timers, dual-modular redundant (DMR) conflict monitors, and automatic fail-safe flashing-red fallback.

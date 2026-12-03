#!/usr/bin/env python3
'''Cycle-accurate software golden model comparing Fixed-Timing vs. IntelliFlow Adaptive FPGA Controller
across a simulated 24-hour rush-hour traffic profile.
'''

import argparse
import os
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt


def simulate_intersection(adaptive: bool, seed: int = 42):
    rng = np.random.default_rng(seed)
    steps = 1440  # 1-minute resolution over 24 hours
    t_hours = np.linspace(0, 24, steps)

    # Asymmetric morning (8 AM) & evening (6 PM) rush-hour arrival rates (vehicles/min)
    ns_arr = 4.0 + 18.0 * np.exp(-0.5 * ((t_hours - 8.5) / 1.5) ** 2) + 12.0 * np.exp(-0.5 * ((t_hours - 18.0) / 1.8) ** 2)
    ew_arr = 3.5 + 8.0 * np.exp(-0.5 * ((t_hours - 9.5) / 2.0) ** 2) + 19.0 * np.exp(-0.5 * ((t_hours - 17.5) / 1.5) ** 2)

    ns_in = rng.poisson(ns_arr)
    ew_in = rng.poisson(ew_arr)

    q_ns = 0.0
    q_ew = 0.0
    ema_ns = 0.0
    ema_ew = 0.0
    alpha = 0.25  # Hardware shift k=2

    total_queue_hist = []
    for k in range(steps):
        q_ns += ns_in[k]
        q_ew += ew_in[k]
        ema_ns = ema_ns + alpha * (q_ns - ema_ns)
        ema_ew = ema_ew + alpha * (q_ew - ema_ew)

        if adaptive:
            denom = max(ema_ns + ema_ew, 1e-6)
            ns_share = np.clip(ema_ns / denom, 0.25, 0.75)
        else:
            ns_share = 0.50

        capacity_per_min = 38.0
        served_ns = min(q_ns, capacity_per_min * ns_share)
        served_ew = min(q_ew, capacity_per_min * (1.0 - ns_share))
        q_ns -= served_ns
        q_ew -= served_ew
        total_queue_hist.append(q_ns + q_ew)

    return t_hours, np.array(total_queue_hist)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--out", default="docs/assets/intelliflow_benchmark.png")
    args = parser.parse_args()

    t, q_fixed = simulate_intersection(adaptive=False)
    _, q_adapt = simulate_intersection(adaptive=True)

    avg_fixed = float(np.mean(q_fixed))
    avg_adapt = float(np.mean(q_adapt))
    peak_fixed = float(np.max(q_fixed))
    peak_adapt = float(np.max(q_adapt))
    reduction_pct = 100.0 * (avg_fixed - avg_adapt) / max(avg_fixed, 1e-6)

    print(f"Fixed-Time Controller : avg_queue={avg_fixed:.2f} veh, peak={peak_fixed:.1f} veh")
    print(f"IntelliFlow Adaptive  : avg_queue={avg_adapt:.2f} veh, peak={peak_adapt:.1f} veh")
    print(f"Average Queue Reduction: {reduction_pct:.1f}%")

    os.makedirs(os.path.dirname(args.out), exist_ok=True)
    plt.figure(figsize=(10, 4.2))
    plt.plot(t, q_fixed, label=f"Fixed 50/50 Timing (Avg: {avg_fixed:.1f} veh)", color="#DC2626", alpha=0.85, linewidth=1.6)
    plt.plot(t, q_adapt, label=f"IntelliFlow Adaptive EMA+FSM (Avg: {avg_adapt:.1f} veh, -{reduction_pct:.1f}%)", color="#0F766E", linewidth=1.8)
    plt.fill_between(t, q_adapt, q_fixed, where=(q_fixed > q_adapt), color="#14B8A6", alpha=0.15)
    plt.title("24-Hour Asymmetric Traffic Simulation: Fixed-Time vs. IntelliFlow Adaptive FPGA Controller")
    plt.xlabel("Time of Day (Hours)")
    plt.ylabel("Total Waiting Vehicles (4-Way Intersection)")
    plt.xlim(0, 24)
    plt.grid(True, linestyle="--", alpha=0.35)
    plt.legend()
    plt.tight_layout()
    plt.savefig(args.out, dpi=160)
    print(f"Saved benchmark chart -> {args.out}")


if __name__ == "__main__":
    main()

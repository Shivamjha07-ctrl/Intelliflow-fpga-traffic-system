/**
 * @file axi_regs.h
 * @brief AXI4-Lite Register Map for Intelliflow FPGA Traffic Controller
 * @author Shivam Kumar Jha (Shivamjha07-ctrl)
 */

#ifndef INTELLIFLOW_AXI_REGS_H
#define INTELLIFLOW_AXI_REGS_H

#include <stdint.h>

#ifndef INTELLIFLOW_BASEADDR
#define INTELLIFLOW_BASEADDR  0x44A00000U
#endif

/* Register Offsets */
#define REG_CTRL_OFFSET          0x00U
#define REG_WEIGHT_DENSITY_OFF   0x04U
#define REG_WEIGHT_WAIT_OFF      0x08U
#define REG_EMA_SHIFT_OFF        0x0CU
#define REG_MIN_MAX_GREEN_OFF    0x10U
#define REG_STATUS_OFFSET        0x14U
#define REG_LANE_DENSITY_OFF     0x18U

/* Control Register Bit Masks */
#define CTRL_ENABLE_MASK         (1U << 0)
#define CTRL_MANUAL_OVR_MASK     (1U << 1)
#define CTRL_EMERGENCY_MASK      (1U << 2)

/* Helper Macros for Memory-Mapped I/O */
#define IF_WRITE_REG(offset, val) \
    (*(volatile uint32_t *)((uintptr_t)(INTELLIFLOW_BASEADDR) + (offset)) = (uint32_t)(val))

#define IF_READ_REG(offset) \
    (*(volatile uint32_t *)((uintptr_t)(INTELLIFLOW_BASEADDR) + (offset)))

static inline uint32_t if_pack_min_max_green(uint16_t min_sec, uint16_t max_sec) {
    return ((uint32_t)max_sec << 16) | (uint32_t)min_sec;
}

#endif /* INTELLIFLOW_AXI_REGS_H */

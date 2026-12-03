/**
 * @file ai_weight_tuner.c
 * @brief Closed-loop MicroBlaze online adaptive weight tuner for Intelliflow AXI4-Lite slave.
 *        Complements microblaze_ai.c without overlapping it.
 * @author Shivam Kumar Jha (Shivamjha07-ctrl)
 */

#include "axi_regs.h"
#include <stdint.h>

typedef struct {
    uint32_t w_density;
    uint32_t w_wait;
    uint32_t ema_shift;
    uint16_t min_green_s;
    uint16_t max_green_s;
} TunerConfig;

static uint32_t clamp_u32(uint32_t val, uint32_t lo, uint32_t hi) {
    if (val < lo) return lo;
    if (val > hi) return hi;
    return val;
}

/**
 * Updates AXI4-Lite sensor-fusion weights based on observed lane congestion imbalance.
 * High peak-to-average congestion increases density weight; prolonged cross-street queues
 * increase wait-time fairness weight.
 */
void intelliflow_adapt_weights(TunerConfig *cfg) {
    uint32_t packed = IF_READ_REG(REG_LANE_DENSITY_OFF);
    uint32_t d0 = (packed >> 0)  & 0xFFU;
    uint32_t d1 = (packed >> 8)  & 0xFFU;
    uint32_t d2 = (packed >> 16) & 0xFFU;
    uint32_t d3 = (packed >> 24) & 0xFFU;

    uint32_t ns_load = d0 + d1;
    uint32_t ew_load = d2 + d3;
    uint32_t diff = (ns_load > ew_load) ? (ns_load - ew_load) : (ew_load - ns_load);
    uint32_t total = ns_load + ew_load;

    if (total < 16U) {
        /* Low traffic regime: shorter green cycles for rapid responsiveness */
        cfg->min_green_s = 5;
        cfg->max_green_s = 20;
        cfg->ema_shift   = 1; /* alpha = 0.50 */
    } else if (diff > 60U) {
        /* Asymmetric rush-hour surge: prioritize density heavily */
        cfg->w_density   = clamp_u32(cfg->w_density + 1U, 2U, 12U);
        cfg->max_green_s = 45;
        cfg->ema_shift   = 2; /* alpha = 0.25 */
    } else {
        /* Balanced heavy load: emphasize fairness via wait-time weight */
        cfg->w_wait      = clamp_u32(cfg->w_wait + 1U, 1U, 8U);
        cfg->max_green_s = 35;
        cfg->ema_shift   = 2;
    }

    IF_WRITE_REG(REG_WEIGHT_DENSITY_OFF, cfg->w_density);
    IF_WRITE_REG(REG_WEIGHT_WAIT_OFF,    cfg->w_wait);
    IF_WRITE_REG(REG_EMA_SHIFT_OFF,      cfg->ema_shift);
    IF_WRITE_REG(REG_MIN_MAX_GREEN_OFF,  if_pack_min_max_green(cfg->min_green_s, cfg->max_green_s));
}

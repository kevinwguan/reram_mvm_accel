# MVM Spec Coverage Report


## tb_bimux_5bit.sp  (1/1 pass)

| Status | Spec | Detail |
|--------|------|--------|
| PASS | Max mux selection error <= 50 mV (sub-LSB of dac_wl) | `sel_err_max: measured +0.000974  spec [-1e+09, +0.05]` |

## tb_bimux_5bit_ron.sp  (1/1 pass)

| Status | Spec | Detail |
|--------|------|--------|
| PASS | Bimux on-resistance <= 5 kOhm (< 33% voltage loss into 10 kOhm load) | `ron_max: measured +475.1  spec [-1e+09, +5000]` |

## tb_dac_bl.sp  (2/2 pass)

| Status | Spec | Detail |
|--------|------|--------|
| PASS | BL off state (code 0x0 = no drive) | `v_code0: measured +5.541e-07  spec [-0.05, +0.05]` |
| PASS | BL max code >= 2.5 V (SET/FORM programming voltage) | `v_code8: measured +3.091  spec [+2.5, +3.5]` |

## tb_dac_sl.sp  (2/2 pass)

| Status | Spec | Detail |
|--------|------|--------|
| PASS | SL low state (sense ground for read) | `v_d0_low: measured +4.624e-08  spec [-0.05, +0.05]` |
| PASS | SL drive swing (high - low) >= 0.5 V | `sl_swing: measured +2.636  spec [+0.5, +1e+09]` |

## tb_dac_wl.sp  (4/4 pass)

| Status | Spec | Detail |
|--------|------|--------|
| PASS | WL off state (code 0x0 = no drive) | `v_code0: measured +5.218e-07  spec [-0.05, +0.05]` |
| PASS | MVM read voltage on selected WL (code 0x4) | `v_code4: measured +1.692  spec [+1.6, +1.8]` |
| PASS | WL DAC monotonic in active range (codes 1-8) | `mono_step_min: measured +0.09167  spec [+0.05, +1e+09]` |
| PASS | WL DAC active-range span (code 8 - code 1) >= 0.8 V | `span_1_8: measured +1.073  spec [+0.8, +1e+09]` |

## tb_encoder.sp  (4/4 pass)

| Status | Spec | Detail |
|--------|------|--------|
| PASS | Encoder: thermometer 00000000 -> binary 0 (dec=0V) | `dec_t0: measured +1.629e-05  spec [-0.3, +0.3]` |
| PASS | Encoder: thermometer 11000000 -> binary 1 (dec=1.8V) | `dec_t2: measured +1.8  spec [+1.5, +2.1]` |
| PASS | Encoder: thermometer 11110000 -> binary 3 (dec=5.4V) | `dec_t4: measured +5.4  spec [+5.1, +5.7]` |
| PASS | Encoder: thermometer 11111111 -> binary 7 (dec=12.6V, saturated) | `dec_t8: measured +12.6  spec [+12.3, +12.9]` |

## tb_flash_adc_3bit.sp  (2/2 pass)

| Status | Spec | Detail |
|--------|------|--------|
| PASS | ADC lowest comparator trips above vrefl=0.82V (HIGH at vin=0.90V) | `out7_at_0v90: measured +2.069  spec [+1.5, +1e+09]` |
| PASS | ADC highest comparator trips above vtop=1.61V (HIGH at vin=1.65V) | `out0_at_1v65: measured +2.06  spec [+1.5, +1e+09]` |

## tb_opamp.sp  (2/2 pass)

| Status | Spec | Detail |
|--------|------|--------|
| PASS | Unity-gain follower error <= 50 mV at vinp=1.0 V | `vout_at_1v0: measured +1.005  spec [+0.95, +1.05]` |
| PASS | Unity-gain follower error <= 50 mV at vinp=2.0 V | `vout_at_2v0: measured +2.009  spec [+1.95, +2.05]` |

## tb_opamp_adc.sp  (2/2 pass)

| Status | Spec | Detail |
|--------|------|--------|
| PASS | Comparator input offset <= 30 mV (systematic offset compensated by vtop/vbot shift) | `trip_offset: measured -0.02441  spec [-0.03, +0.03]` |
| PASS | Comparator rail-to-rail output swing >= 2.5 V | `out_swing: measured +3.292  spec [+2.5, +1e+09]` |

## tb_opamp_settle.sp  (1/1 pass)

| Status | Spec | Detail |
|--------|------|--------|
| PASS | Opamp settling to 1% within 100 ns (MVM step time budget) | `settle_t1pct: measured +8.48e-08  spec [-1e+09, +1e-07]` |

## tb_opamp_sky130.sp  (1/1 pass)

| Status | Spec | Detail |
|--------|------|--------|
| PASS | 1.8V opamp follower error <= 50 mV at vin_p=0.6 V (TIA operating point) | `vout_at_0v6: measured +0.6004  spec [+0.55, +0.65]` |

## tb_tia.sp  (4/4 pass)

| Status | Spec | Detail |
|--------|------|--------|
| PASS | TIA output centered at vcm when vin1=vcm (offset <= 30 mV) | `vout1_offset: measured +0.007527  spec [-0.03, +0.03]` |
| PASS | TIA differential gain >= 6 V/V (resolves 8 codes with re-centered vtop=1.10 vbot=0.82) | `gain_v_per_v: measured +8.785  spec [+6, +1e+09]` |
| PASS | TIA output at vin1=vcm-10mV is off both rails (0.05..1.75 V) | `lin_at_neg_10mv: measured +0.5197  spec [+0.05, +1.75]` |
| PASS | TIA output at vin1=vcm+10mV is off both rails (0.05..1.75 V) | `lin_at_pos_10mv: measured +0.6954  spec [+0.05, +1.75]` |

## tb_tia_adc_chain.sp  (3/3 pass)

| Status | Spec | Detail |
|--------|------|--------|
| PASS | Chain covers >= 5 distinct binary codes (span >= 9V in decoded units) | `chain_code_span: measured +12.6  spec [+9, +1e+09]` |
| PASS | Chain outputs code 0 at vin1 well below vcm | `dec_at_0v40: measured +4.603e-08  spec [-0.3, +0.3]` |
| PASS | Chain outputs code 7 at vin1 well above vcm | `dec_at_0v80: measured +12.6  spec [+12.3, +12.9]` |

---
**Total: 29 pass, 0 fail (29 specs checked)**


* tb_dac_sl_rcx.sp -- 1-bit SL switch (RCX-extracted)
*
* DUT: dac_sl_rcx from rcx/dac_sl/base/mag/dac_sl_rcx.spice
*   Port order: vdd vss vrefh vrefl d0 vout (identical to source)

.lib /usr/local/share/pdk/sky130A/libs.tech/ngspice/sky130.lib.spice tt
.include ../../rcx/dac_sl/base/mag/dac_sl_rcx.spice

.global VGND VNB VPB VPWR
VGND VGND 0 0
VNB  VNB  0 0
VPB  VPB  0 1.8
VPWR VPWR 0 1.8

Vdd   vdd   0 3.3
Vss   vss   0 0
Vrefh vrefh 0 3.3
Vrefl vrefl 0 0

* d0 = 0 for [0..1us], then 1.8V for [1us..2us], then back to 0
Vd0 d0 0 PWL 0 0  0.999u 0  1.000u 1.8  1.999u 1.8  2.000u 0  3.000u 0

X1 vdd vss vrefh vrefl d0 vout dac_sl_rcx

.tran 10n 3u

.meas tran v_d0_low  find v(vout) at=0.5u
.meas tran v_d0_high find v(vout) at=1.5u
.meas tran v_d0_low2 find v(vout) at=2.5u

* ==== Spec measurements (Layer 2) ====
.meas tran sl_swing param='v_d0_high - v_d0_low'

.end

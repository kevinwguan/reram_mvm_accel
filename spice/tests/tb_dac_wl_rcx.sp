* tb_dac_wl_rcx.sp -- 4-bit WL DAC (RCX-extracted)
*
* DUT: dac_wl_rcx from rcx/dac_wl/base/mag/dac_wl_rcx.spice
*   Port order: vdd vss vrefh vrefl d0 d1 d2 d3 vout (identical to source)

.lib /usr/local/share/pdk/sky130A/libs.tech/ngspice/sky130.lib.spice tt
.include ../../rcx/dac_wl/base/mag/dac_wl_rcx.spice

.global VGND VNB VPB VPWR
VGND VGND 0 0
VNB  VNB  0 0
VPB  VPB  0 1.8
VPWR VPWR 0 1.8

Vdd   vdd   0 3.3
Vss   vss   0 0
Vrefh vrefh 0 3.3
Vrefl vrefl 0 0

Vd0 d0 0 PWL 0 0
+ 0.999u 0    1.000u 1.8  1.999u 1.8  2.000u 0
+ 2.999u 0    3.000u 1.8  3.999u 1.8  4.000u 0
+ 4.999u 0    5.000u 1.8  5.999u 1.8  6.000u 0
+ 6.999u 0    7.000u 1.8  7.999u 1.8  8.000u 0
+ 8.999u 0    9.000u 1.8  9.999u 1.8 10.000u 0
+10.999u 0   11.000u 1.8 11.999u 1.8 12.000u 0
+12.999u 0   13.000u 1.8 13.999u 1.8 14.000u 0
+14.999u 0   15.000u 1.8 15.999u 1.8

Vd1 d1 0 PWL 0 0
+ 1.999u 0    2.000u 1.8  3.999u 1.8  4.000u 0
+ 5.999u 0    6.000u 1.8  7.999u 1.8  8.000u 0
+ 9.999u 0   10.000u 1.8 11.999u 1.8 12.000u 0
+13.999u 0   14.000u 1.8 15.999u 1.8

Vd2 d2 0 PWL 0 0
+ 3.999u 0    4.000u 1.8  7.999u 1.8  8.000u 0
+11.999u 0   12.000u 1.8 15.999u 1.8

Vd3 d3 0 PWL 0 0
+ 7.999u 0    8.000u 1.8 15.999u 1.8

X1 vdd vss vrefh vrefl d0 d1 d2 d3 vout dac_wl_rcx

.tran 50n 16u

.meas tran v_code0  find v(vout) at=0.5u
.meas tran v_code1  find v(vout) at=1.5u
.meas tran v_code2  find v(vout) at=2.5u
.meas tran v_code3  find v(vout) at=3.5u
.meas tran v_code4  find v(vout) at=4.5u
.meas tran v_code5  find v(vout) at=5.5u
.meas tran v_code6  find v(vout) at=6.5u
.meas tran v_code7  find v(vout) at=7.5u
.meas tran v_code8  find v(vout) at=8.5u
.meas tran v_code9  find v(vout) at=9.5u
.meas tran v_code10 find v(vout) at=10.5u
.meas tran v_code11 find v(vout) at=11.5u
.meas tran v_code12 find v(vout) at=12.5u
.meas tran v_code13 find v(vout) at=13.5u
.meas tran v_code14 find v(vout) at=14.5u
.meas tran v_code15 find v(vout) at=15.5u

* ==== Spec measurements (Layer 2) ====
.meas tran d_1_2  param='v_code2  - v_code1'
.meas tran d_2_3  param='v_code3  - v_code2'
.meas tran d_3_4  param='v_code4  - v_code3'
.meas tran d_4_5  param='v_code5  - v_code4'
.meas tran d_5_6  param='v_code6  - v_code5'
.meas tran d_6_7  param='v_code7  - v_code6'
.meas tran d_7_8  param='v_code8  - v_code7'
.meas tran mono_step_min param='min(min(min(d_1_2,d_2_3),min(d_3_4,d_4_5)),min(min(d_5_6,d_6_7),d_7_8))'
.meas tran span_1_8 param='v_code8 - v_code1'

.end

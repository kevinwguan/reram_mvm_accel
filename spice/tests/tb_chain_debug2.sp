* tb_chain_debug2.sp -- Debug encoder y outputs at the transition point

.lib /usr/local/share/pdk/sky130A/libs.tech/ngspice/sky130.lib.spice tt
.include ../src/sky130_fd_sc_hd.spice
.include ../src/tia_adc_v7.sp

.global VGND VNB VPB VPWR
VGND VGND 0 0
VNB  VNB  0 0
VPB  VPB  0 1.8
VPWR VPWR 0 1.8

Vv1v8 v1v8 0 1.8
Vvdd  vdd  0 3.3
Vcm   vcm  0 0.6
Vir   iref 0 0.84
Vrefh vrefh 0 1.10
Vrefl vrefl 0 0.82
Vref  vref_adc 0 0.8
Ven   en   0 1.8

Vin1 vin1 0 dc 0.6

XTIA v1v8 gnd vout1 vin1 vcm vout2 iref TIA
XADC vdd vref_adc vrefh vrefl vout1
+    adc_o0 adc_o1 adc_o2 adc_o3 adc_o4 adc_o5 adc_o6 adc_o7
+    gnd flash_adc_3bit
XENC en adc_o0 adc_o1 adc_o2 adc_o3 adc_o4 adc_o5 adc_o6 adc_o7
+    enc_r0 enc_r1 enc_r2 enc_r3 enc_r4 enc_r5 enc_r6 enc_r7
+    y_0_ y_1_ y_2_ encoder

.dc Vin1 0.61 0.67 0.002

* ADC outputs + encoder y bits + r bits at vin=0.63
.meas dc o0 find v(adc_o0) at=0.63
.meas dc o1 find v(adc_o1) at=0.63
.meas dc o2 find v(adc_o2) at=0.63
.meas dc o3 find v(adc_o3) at=0.63
.meas dc o4 find v(adc_o4) at=0.63
.meas dc o5 find v(adc_o5) at=0.63
.meas dc o6 find v(adc_o6) at=0.63
.meas dc o7 find v(adc_o7) at=0.63

.meas dc y0 find v(y_0_) at=0.63
.meas dc y1 find v(y_1_) at=0.63
.meas dc y2 find v(y_2_) at=0.63
.meas dc dec_0v63 param='4*y2 + 2*y1 + y0'

.meas dc r0 find v(enc_r0) at=0.63
.meas dc r1 find v(enc_r1) at=0.63
.meas dc r2 find v(enc_r2) at=0.63
.meas dc r3 find v(enc_r3) at=0.63
.meas dc r4 find v(enc_r4) at=0.63
.meas dc r5 find v(enc_r5) at=0.63
.meas dc r6 find v(enc_r6) at=0.63
.meas dc r7 find v(enc_r7) at=0.63

* Also at vin=0.64 (should have 3-4 comparators tripped)
.meas dc o0_64 find v(adc_o0) at=0.64
.meas dc o5_64 find v(adc_o5) at=0.64
.meas dc o6_64 find v(adc_o6) at=0.64
.meas dc o7_64 find v(adc_o7) at=0.64
.meas dc y0_64 find v(y_0_) at=0.64
.meas dc y1_64 find v(y_1_) at=0.64
.meas dc y2_64 find v(y_2_) at=0.64

.end

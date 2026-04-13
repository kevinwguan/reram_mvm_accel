* tb_chain_debug.sp -- Debug individual comparator outputs in the chain
*
* Same as tightened chain (vtop=1.10, vbot=0.82) but probe raw ADC outputs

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

.dc Vin1 0.55 0.72 0.002

* TIA output
.meas dc vout1_at_0v60 find v(vout1) at=0.60
.meas dc vout1_at_0v62 find v(vout1) at=0.62
.meas dc vout1_at_0v63 find v(vout1) at=0.63
.meas dc vout1_at_0v64 find v(vout1) at=0.64
.meas dc vout1_at_0v65 find v(vout1) at=0.65

* Raw ADC output voltages at vin=0.63 (where code unexpectedly jumps to 7)
.meas dc o0_at_0v63 find v(adc_o0) at=0.63
.meas dc o1_at_0v63 find v(adc_o1) at=0.63
.meas dc o2_at_0v63 find v(adc_o2) at=0.63
.meas dc o3_at_0v63 find v(adc_o3) at=0.63
.meas dc o4_at_0v63 find v(adc_o4) at=0.63
.meas dc o5_at_0v63 find v(adc_o5) at=0.63
.meas dc o6_at_0v63 find v(adc_o6) at=0.63
.meas dc o7_at_0v63 find v(adc_o7) at=0.63

* Same at vin=0.62 (where code is still 0)
.meas dc o0_at_0v62 find v(adc_o0) at=0.62
.meas dc o1_at_0v62 find v(adc_o1) at=0.62
.meas dc o2_at_0v62 find v(adc_o2) at=0.62
.meas dc o3_at_0v62 find v(adc_o3) at=0.62
.meas dc o4_at_0v62 find v(adc_o4) at=0.62
.meas dc o5_at_0v62 find v(adc_o5) at=0.62
.meas dc o6_at_0v62 find v(adc_o6) at=0.62
.meas dc o7_at_0v62 find v(adc_o7) at=0.62

* And at vin=0.65 (well past transition)
.meas dc o0_at_0v65 find v(adc_o0) at=0.65
.meas dc o1_at_0v65 find v(adc_o1) at=0.65
.meas dc o2_at_0v65 find v(adc_o2) at=0.65
.meas dc o3_at_0v65 find v(adc_o3) at=0.65
.meas dc o4_at_0v65 find v(adc_o4) at=0.65
.meas dc o5_at_0v65 find v(adc_o5) at=0.65
.meas dc o6_at_0v65 find v(adc_o6) at=0.65
.meas dc o7_at_0v65 find v(adc_o7) at=0.65

.end

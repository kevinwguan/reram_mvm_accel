* tb_tia_adc_chain_sweep_vtop.sp -- Chain test with tighter ADC window
*
* Keep vbot=0.82 (comparator minimum), lower vtop to tighten window around
* the TIA output range. Try vtop=1.10 (center=0.96V, span=0.28V).
* With gain~8.8, this gives input resolution = 0.28/8.8/8 = 4 mV per code.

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
* ADC references -- TIGHTENED: vbot stays at 0.82, vtop lowered to 1.10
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

* Fine sweep: 2 mV steps
.dc Vin1 0.55 0.72 0.002

.meas dc vout1_at_0v58 find v(vout1) at=0.58
.meas dc vout1_at_0v59 find v(vout1) at=0.59
.meas dc vout1_at_0v60 find v(vout1) at=0.60
.meas dc vout1_at_0v61 find v(vout1) at=0.61
.meas dc vout1_at_0v62 find v(vout1) at=0.62
.meas dc vout1_at_0v63 find v(vout1) at=0.63
.meas dc vout1_at_0v64 find v(vout1) at=0.64
.meas dc vout1_at_0v65 find v(vout1) at=0.65
.meas dc vout1_at_0v66 find v(vout1) at=0.66
.meas dc vout1_at_0v67 find v(vout1) at=0.67
.meas dc vout1_at_0v68 find v(vout1) at=0.68

* Decoded values at each 2mV step through the transition region
.meas dc y0_at_0v58 find v(y_0_) at=0.58
.meas dc y1_at_0v58 find v(y_1_) at=0.58
.meas dc y2_at_0v58 find v(y_2_) at=0.58
.meas dc dec_at_0v58 param='4*y2_at_0v58 + 2*y1_at_0v58 + y0_at_0v58'

.meas dc y0_at_0v59 find v(y_0_) at=0.59
.meas dc y1_at_0v59 find v(y_1_) at=0.59
.meas dc y2_at_0v59 find v(y_2_) at=0.59
.meas dc dec_at_0v59 param='4*y2_at_0v59 + 2*y1_at_0v59 + y0_at_0v59'

.meas dc y0_at_0v60 find v(y_0_) at=0.60
.meas dc y1_at_0v60 find v(y_1_) at=0.60
.meas dc y2_at_0v60 find v(y_2_) at=0.60
.meas dc dec_at_0v60 param='4*y2_at_0v60 + 2*y1_at_0v60 + y0_at_0v60'

.meas dc y0_at_0v61 find v(y_0_) at=0.61
.meas dc y1_at_0v61 find v(y_1_) at=0.61
.meas dc y2_at_0v61 find v(y_2_) at=0.61
.meas dc dec_at_0v61 param='4*y2_at_0v61 + 2*y1_at_0v61 + y0_at_0v61'

.meas dc y0_at_0v62 find v(y_0_) at=0.62
.meas dc y1_at_0v62 find v(y_1_) at=0.62
.meas dc y2_at_0v62 find v(y_2_) at=0.62
.meas dc dec_at_0v62 param='4*y2_at_0v62 + 2*y1_at_0v62 + y0_at_0v62'

.meas dc y0_at_0v63 find v(y_0_) at=0.63
.meas dc y1_at_0v63 find v(y_1_) at=0.63
.meas dc y2_at_0v63 find v(y_2_) at=0.63
.meas dc dec_at_0v63 param='4*y2_at_0v63 + 2*y1_at_0v63 + y0_at_0v63'

.meas dc y0_at_0v64 find v(y_0_) at=0.64
.meas dc y1_at_0v64 find v(y_1_) at=0.64
.meas dc y2_at_0v64 find v(y_2_) at=0.64
.meas dc dec_at_0v64 param='4*y2_at_0v64 + 2*y1_at_0v64 + y0_at_0v64'

.meas dc y0_at_0v65 find v(y_0_) at=0.65
.meas dc y1_at_0v65 find v(y_1_) at=0.65
.meas dc y2_at_0v65 find v(y_2_) at=0.65
.meas dc dec_at_0v65 param='4*y2_at_0v65 + 2*y1_at_0v65 + y0_at_0v65'

.meas dc y0_at_0v66 find v(y_0_) at=0.66
.meas dc y1_at_0v66 find v(y_1_) at=0.66
.meas dc y2_at_0v66 find v(y_2_) at=0.66
.meas dc dec_at_0v66 param='4*y2_at_0v66 + 2*y1_at_0v66 + y0_at_0v66'

.meas dc y0_at_0v67 find v(y_0_) at=0.67
.meas dc y1_at_0v67 find v(y_1_) at=0.67
.meas dc y2_at_0v67 find v(y_2_) at=0.67
.meas dc dec_at_0v67 param='4*y2_at_0v67 + 2*y1_at_0v67 + y0_at_0v67'

.meas dc y0_at_0v68 find v(y_0_) at=0.68
.meas dc y1_at_0v68 find v(y_1_) at=0.68
.meas dc y2_at_0v68 find v(y_2_) at=0.68
.meas dc dec_at_0v68 param='4*y2_at_0v68 + 2*y1_at_0v68 + y0_at_0v68'

.end

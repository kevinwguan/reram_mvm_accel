* tb_chain_fixed.sp -- Chain with FIXED encoder wiring + re-centered vtop/vbot
*
* Two fixes:
*   1. Encoder wiring reversed: adc_o7→i_0_, adc_o6→i_1_, ..., adc_o0→i_7_
*   2. vtop/vbot tightened: vbot=0.82 (comparator min), vtop=1.10
*      Span=0.28V, tap spacing=35mV, input resolution=35/8.78=4mV/code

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
* Re-centered ADC references
Vrefh vrefh 0 1.10
Vrefl vrefl 0 0.82
Vref  vref_adc 0 0.8
Ven   en   0 1.8

Vin1 vin1 0 dc 0.6

XTIA v1v8 gnd vout1 vin1 vcm vout2 iref TIA
XADC vdd vref_adc vrefh vrefl vout1
+    adc_o0 adc_o1 adc_o2 adc_o3 adc_o4 adc_o5 adc_o6 adc_o7
+    gnd flash_adc_3bit

* FIXED: reversed bit order — adc_o7 (lowest threshold, trips first) → i_0_
XENC en adc_o7 adc_o6 adc_o5 adc_o4 adc_o3 adc_o2 adc_o1 adc_o0
+    enc_r0 enc_r1 enc_r2 enc_r3 enc_r4 enc_r5 enc_r6 enc_r7
+    y_0_ y_1_ y_2_ encoder

* Fine 2mV sweep across the full TIA range
.dc Vin1 0.39 0.81 0.002

* Capture y outputs at many points
.meas dc y0_at_0v40 find v(y_0_) at=0.40
.meas dc y1_at_0v40 find v(y_1_) at=0.40
.meas dc y2_at_0v40 find v(y_2_) at=0.40

.meas dc y0_at_0v50 find v(y_0_) at=0.50
.meas dc y1_at_0v50 find v(y_1_) at=0.50
.meas dc y2_at_0v50 find v(y_2_) at=0.50

.meas dc y0_at_0v55 find v(y_0_) at=0.55
.meas dc y1_at_0v55 find v(y_1_) at=0.55
.meas dc y2_at_0v55 find v(y_2_) at=0.55

.meas dc y0_at_0v58 find v(y_0_) at=0.58
.meas dc y1_at_0v58 find v(y_1_) at=0.58
.meas dc y2_at_0v58 find v(y_2_) at=0.58

.meas dc y0_at_0v60 find v(y_0_) at=0.60
.meas dc y1_at_0v60 find v(y_1_) at=0.60
.meas dc y2_at_0v60 find v(y_2_) at=0.60

.meas dc y0_at_0v62 find v(y_0_) at=0.62
.meas dc y1_at_0v62 find v(y_1_) at=0.62
.meas dc y2_at_0v62 find v(y_2_) at=0.62

.meas dc y0_at_0v622 find v(y_0_) at=0.622
.meas dc y1_at_0v622 find v(y_1_) at=0.622
.meas dc y2_at_0v622 find v(y_2_) at=0.622

.meas dc y0_at_0v624 find v(y_0_) at=0.624
.meas dc y1_at_0v624 find v(y_1_) at=0.624
.meas dc y2_at_0v624 find v(y_2_) at=0.624

.meas dc y0_at_0v626 find v(y_0_) at=0.626
.meas dc y1_at_0v626 find v(y_1_) at=0.626
.meas dc y2_at_0v626 find v(y_2_) at=0.626

.meas dc y0_at_0v628 find v(y_0_) at=0.628
.meas dc y1_at_0v628 find v(y_1_) at=0.628
.meas dc y2_at_0v628 find v(y_2_) at=0.628

.meas dc y0_at_0v63 find v(y_0_) at=0.63
.meas dc y1_at_0v63 find v(y_1_) at=0.63
.meas dc y2_at_0v63 find v(y_2_) at=0.63

.meas dc y0_at_0v632 find v(y_0_) at=0.632
.meas dc y1_at_0v632 find v(y_1_) at=0.632
.meas dc y2_at_0v632 find v(y_2_) at=0.632

.meas dc y0_at_0v634 find v(y_0_) at=0.634
.meas dc y1_at_0v634 find v(y_1_) at=0.634
.meas dc y2_at_0v634 find v(y_2_) at=0.634

.meas dc y0_at_0v636 find v(y_0_) at=0.636
.meas dc y1_at_0v636 find v(y_1_) at=0.636
.meas dc y2_at_0v636 find v(y_2_) at=0.636

.meas dc y0_at_0v638 find v(y_0_) at=0.638
.meas dc y1_at_0v638 find v(y_1_) at=0.638
.meas dc y2_at_0v638 find v(y_2_) at=0.638

.meas dc y0_at_0v64 find v(y_0_) at=0.64
.meas dc y1_at_0v64 find v(y_1_) at=0.64
.meas dc y2_at_0v64 find v(y_2_) at=0.64

.meas dc y0_at_0v642 find v(y_0_) at=0.642
.meas dc y1_at_0v642 find v(y_1_) at=0.642
.meas dc y2_at_0v642 find v(y_2_) at=0.642

.meas dc y0_at_0v644 find v(y_0_) at=0.644
.meas dc y1_at_0v644 find v(y_1_) at=0.644
.meas dc y2_at_0v644 find v(y_2_) at=0.644

.meas dc y0_at_0v646 find v(y_0_) at=0.646
.meas dc y1_at_0v646 find v(y_1_) at=0.646
.meas dc y2_at_0v646 find v(y_2_) at=0.646

.meas dc y0_at_0v648 find v(y_0_) at=0.648
.meas dc y1_at_0v648 find v(y_1_) at=0.648
.meas dc y2_at_0v648 find v(y_2_) at=0.648

.meas dc y0_at_0v65 find v(y_0_) at=0.65
.meas dc y1_at_0v65 find v(y_1_) at=0.65
.meas dc y2_at_0v65 find v(y_2_) at=0.65

.meas dc y0_at_0v66 find v(y_0_) at=0.66
.meas dc y1_at_0v66 find v(y_1_) at=0.66
.meas dc y2_at_0v66 find v(y_2_) at=0.66

.meas dc y0_at_0v70 find v(y_0_) at=0.70
.meas dc y1_at_0v70 find v(y_1_) at=0.70
.meas dc y2_at_0v70 find v(y_2_) at=0.70

.meas dc y0_at_0v80 find v(y_0_) at=0.80
.meas dc y1_at_0v80 find v(y_1_) at=0.80
.meas dc y2_at_0v80 find v(y_2_) at=0.80

* TIA output diagnostics
.meas dc vout1_at_0v60 find v(vout1) at=0.60
.meas dc vout1_at_0v62 find v(vout1) at=0.62
.meas dc vout1_at_0v63 find v(vout1) at=0.63
.meas dc vout1_at_0v64 find v(vout1) at=0.64
.meas dc vout1_at_0v65 find v(vout1) at=0.65

* Decoded values
.meas dc dec_at_0v40 param='4*y2_at_0v40 + 2*y1_at_0v40 + y0_at_0v40'
.meas dc dec_at_0v50 param='4*y2_at_0v50 + 2*y1_at_0v50 + y0_at_0v50'
.meas dc dec_at_0v55 param='4*y2_at_0v55 + 2*y1_at_0v55 + y0_at_0v55'
.meas dc dec_at_0v58 param='4*y2_at_0v58 + 2*y1_at_0v58 + y0_at_0v58'
.meas dc dec_at_0v60 param='4*y2_at_0v60 + 2*y1_at_0v60 + y0_at_0v60'
.meas dc dec_at_0v62 param='4*y2_at_0v62 + 2*y1_at_0v62 + y0_at_0v62'
.meas dc dec_at_0v622 param='4*y2_at_0v622 + 2*y1_at_0v622 + y0_at_0v622'
.meas dc dec_at_0v624 param='4*y2_at_0v624 + 2*y1_at_0v624 + y0_at_0v624'
.meas dc dec_at_0v626 param='4*y2_at_0v626 + 2*y1_at_0v626 + y0_at_0v626'
.meas dc dec_at_0v628 param='4*y2_at_0v628 + 2*y1_at_0v628 + y0_at_0v628'
.meas dc dec_at_0v63 param='4*y2_at_0v63 + 2*y1_at_0v63 + y0_at_0v63'
.meas dc dec_at_0v632 param='4*y2_at_0v632 + 2*y1_at_0v632 + y0_at_0v632'
.meas dc dec_at_0v634 param='4*y2_at_0v634 + 2*y1_at_0v634 + y0_at_0v634'
.meas dc dec_at_0v636 param='4*y2_at_0v636 + 2*y1_at_0v636 + y0_at_0v636'
.meas dc dec_at_0v638 param='4*y2_at_0v638 + 2*y1_at_0v638 + y0_at_0v638'
.meas dc dec_at_0v64 param='4*y2_at_0v64 + 2*y1_at_0v64 + y0_at_0v64'
.meas dc dec_at_0v642 param='4*y2_at_0v642 + 2*y1_at_0v642 + y0_at_0v642'
.meas dc dec_at_0v644 param='4*y2_at_0v644 + 2*y1_at_0v644 + y0_at_0v644'
.meas dc dec_at_0v646 param='4*y2_at_0v646 + 2*y1_at_0v646 + y0_at_0v646'
.meas dc dec_at_0v648 param='4*y2_at_0v648 + 2*y1_at_0v648 + y0_at_0v648'
.meas dc dec_at_0v65 param='4*y2_at_0v65 + 2*y1_at_0v65 + y0_at_0v65'
.meas dc dec_at_0v66 param='4*y2_at_0v66 + 2*y1_at_0v66 + y0_at_0v66'
.meas dc dec_at_0v70 param='4*y2_at_0v70 + 2*y1_at_0v70 + y0_at_0v70'
.meas dc dec_at_0v80 param='4*y2_at_0v80 + 2*y1_at_0v80 + y0_at_0v80'

* Spec checks
.meas dc chain_code_min param='min(min(min(dec_at_0v40,dec_at_0v50),min(dec_at_0v55,dec_at_0v58)),min(min(dec_at_0v60,dec_at_0v62),min(dec_at_0v65,min(dec_at_0v70,dec_at_0v80))))'
.meas dc chain_code_max param='max(max(max(dec_at_0v40,dec_at_0v50),max(dec_at_0v55,dec_at_0v58)),max(max(dec_at_0v60,dec_at_0v62),max(dec_at_0v65,max(dec_at_0v70,dec_at_0v80))))'
.meas dc chain_code_span param='chain_code_max - chain_code_min'

.end

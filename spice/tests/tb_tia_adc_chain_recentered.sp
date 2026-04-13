* tb_tia_adc_chain_recentered.sp -- Chain test with vtop/vbot re-centered on TIA output
*
* Original: vtop=1.61, vbot=0.82, center=1.215V (mismatched vs TIA output ~0.607V)
* Re-centered: vtop=1.00, vbot=0.20, center=0.60V (matches TIA output at vcm)
*
* ADC tap spacing = (1.00-0.20)/8 = 0.10V per code
* With TIA gain ~8.8 V/V, input resolution = 0.10/8.8 = 11.4 mV per code

.lib /usr/local/share/pdk/sky130A/libs.tech/ngspice/sky130.lib.spice tt
.include ../src/sky130_fd_sc_hd.spice
.include ../src/tia_adc_v7.sp

.global VGND VNB VPB VPWR
VGND VGND 0 0
VNB  VNB  0 0
VPB  VPB  0 1.8
VPWR VPWR 0 1.8

* TIA supplies (1.8V opamp inside)
Vv1v8 v1v8 0 1.8
* ADC supplies (3.3V comparators)
Vvdd  vdd  0 3.3
* TIA bias and references
Vcm   vcm  0 0.6
Vir   iref 0 0.84
* ADC references -- RE-CENTERED
Vrefh vrefh 0 1.00
Vrefl vrefl 0 0.20
Vref  vref_adc 0 0.8
* Encoder enable
Ven   en   0 1.8

* Sweep vin1
Vin1 vin1 0 dc 0.6

XTIA v1v8 gnd vout1 vin1 vcm vout2 iref TIA
XADC vdd vref_adc vrefh vrefl vout1
+    adc_o0 adc_o1 adc_o2 adc_o3 adc_o4 adc_o5 adc_o6 adc_o7
+    gnd flash_adc_3bit
XENC en adc_o0 adc_o1 adc_o2 adc_o3 adc_o4 adc_o5 adc_o6 adc_o7
+    enc_r0 enc_r1 enc_r2 enc_r3 enc_r4 enc_r5 enc_r6 enc_r7
+    y_0_ y_1_ y_2_ encoder

* Fine sweep: 2 mV steps for clear code transition visibility
.dc Vin1 0.39 0.81 0.002

* Capture y outputs at sweep points (same as original + extra fine points)
.meas dc y0_at_0v40 find v(y_0_) at=0.40
.meas dc y1_at_0v40 find v(y_1_) at=0.40
.meas dc y2_at_0v40 find v(y_2_) at=0.40

.meas dc y0_at_0v50 find v(y_0_) at=0.50
.meas dc y1_at_0v50 find v(y_1_) at=0.50
.meas dc y2_at_0v50 find v(y_2_) at=0.50

.meas dc y0_at_0v55 find v(y_0_) at=0.55
.meas dc y1_at_0v55 find v(y_1_) at=0.55
.meas dc y2_at_0v55 find v(y_2_) at=0.55

.meas dc y0_at_0v56 find v(y_0_) at=0.56
.meas dc y1_at_0v56 find v(y_1_) at=0.56
.meas dc y2_at_0v56 find v(y_2_) at=0.56

.meas dc y0_at_0v57 find v(y_0_) at=0.57
.meas dc y1_at_0v57 find v(y_1_) at=0.57
.meas dc y2_at_0v57 find v(y_2_) at=0.57

.meas dc y0_at_0v58 find v(y_0_) at=0.58
.meas dc y1_at_0v58 find v(y_1_) at=0.58
.meas dc y2_at_0v58 find v(y_2_) at=0.58

.meas dc y0_at_0v59 find v(y_0_) at=0.59
.meas dc y1_at_0v59 find v(y_1_) at=0.59
.meas dc y2_at_0v59 find v(y_2_) at=0.59

.meas dc y0_at_0v60 find v(y_0_) at=0.60
.meas dc y1_at_0v60 find v(y_1_) at=0.60
.meas dc y2_at_0v60 find v(y_2_) at=0.60

.meas dc y0_at_0v61 find v(y_0_) at=0.61
.meas dc y1_at_0v61 find v(y_1_) at=0.61
.meas dc y2_at_0v61 find v(y_2_) at=0.61

.meas dc y0_at_0v62 find v(y_0_) at=0.62
.meas dc y1_at_0v62 find v(y_1_) at=0.62
.meas dc y2_at_0v62 find v(y_2_) at=0.62

.meas dc y0_at_0v63 find v(y_0_) at=0.63
.meas dc y1_at_0v63 find v(y_1_) at=0.63
.meas dc y2_at_0v63 find v(y_2_) at=0.63

.meas dc y0_at_0v64 find v(y_0_) at=0.64
.meas dc y1_at_0v64 find v(y_1_) at=0.64
.meas dc y2_at_0v64 find v(y_2_) at=0.64

.meas dc y0_at_0v65 find v(y_0_) at=0.65
.meas dc y1_at_0v65 find v(y_1_) at=0.65
.meas dc y2_at_0v65 find v(y_2_) at=0.65

.meas dc y0_at_0v70 find v(y_0_) at=0.70
.meas dc y1_at_0v70 find v(y_1_) at=0.70
.meas dc y2_at_0v70 find v(y_2_) at=0.70

.meas dc y0_at_0v80 find v(y_0_) at=0.80
.meas dc y1_at_0v80 find v(y_1_) at=0.80
.meas dc y2_at_0v80 find v(y_2_) at=0.80

* TIA output diagnostics
.meas dc vout1_at_0v50 find v(vout1) at=0.50
.meas dc vout1_at_0v55 find v(vout1) at=0.55
.meas dc vout1_at_0v58 find v(vout1) at=0.58
.meas dc vout1_at_0v60 find v(vout1) at=0.60
.meas dc vout1_at_0v62 find v(vout1) at=0.62
.meas dc vout1_at_0v65 find v(vout1) at=0.65
.meas dc vout1_at_0v70 find v(vout1) at=0.70

* Decoded binary value at each point
.meas dc dec_at_0v40 param='4*y2_at_0v40 + 2*y1_at_0v40 + y0_at_0v40'
.meas dc dec_at_0v50 param='4*y2_at_0v50 + 2*y1_at_0v50 + y0_at_0v50'
.meas dc dec_at_0v55 param='4*y2_at_0v55 + 2*y1_at_0v55 + y0_at_0v55'
.meas dc dec_at_0v56 param='4*y2_at_0v56 + 2*y1_at_0v56 + y0_at_0v56'
.meas dc dec_at_0v57 param='4*y2_at_0v57 + 2*y1_at_0v57 + y0_at_0v57'
.meas dc dec_at_0v58 param='4*y2_at_0v58 + 2*y1_at_0v58 + y0_at_0v58'
.meas dc dec_at_0v59 param='4*y2_at_0v59 + 2*y1_at_0v59 + y0_at_0v59'
.meas dc dec_at_0v60 param='4*y2_at_0v60 + 2*y1_at_0v60 + y0_at_0v60'
.meas dc dec_at_0v61 param='4*y2_at_0v61 + 2*y1_at_0v61 + y0_at_0v61'
.meas dc dec_at_0v62 param='4*y2_at_0v62 + 2*y1_at_0v62 + y0_at_0v62'
.meas dc dec_at_0v63 param='4*y2_at_0v63 + 2*y1_at_0v63 + y0_at_0v63'
.meas dc dec_at_0v64 param='4*y2_at_0v64 + 2*y1_at_0v64 + y0_at_0v64'
.meas dc dec_at_0v65 param='4*y2_at_0v65 + 2*y1_at_0v65 + y0_at_0v65'
.meas dc dec_at_0v70 param='4*y2_at_0v70 + 2*y1_at_0v70 + y0_at_0v70'
.meas dc dec_at_0v80 param='4*y2_at_0v80 + 2*y1_at_0v80 + y0_at_0v80'

* Code coverage
.meas dc chain_code_min param='min(min(min(dec_at_0v40,dec_at_0v50),min(dec_at_0v55,dec_at_0v58)),min(min(dec_at_0v60,dec_at_0v62),min(dec_at_0v65,min(dec_at_0v70,dec_at_0v80))))'
.meas dc chain_code_max param='max(max(max(dec_at_0v40,dec_at_0v50),max(dec_at_0v55,dec_at_0v58)),max(max(dec_at_0v60,dec_at_0v62),max(dec_at_0v65,max(dec_at_0v70,dec_at_0v80))))'
.meas dc chain_code_span param='chain_code_max - chain_code_min'

.end

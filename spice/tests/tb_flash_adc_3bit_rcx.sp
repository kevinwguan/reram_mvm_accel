* tb_flash_adc_3bit_rcx.sp -- 3-bit flash ADC (RCX-extracted)
*
* DUT: flash_adc_3bit_rcx from rcx/flash_adc_3bit/base/mag/flash_adc_3bit_rcx.spice
*   Port order: vdd vref vrefh vrefl in out0..out7 vss (identical to source)

.lib /usr/local/share/pdk/sky130A/libs.tech/ngspice/sky130.lib.spice tt
.include ../../rcx/flash_adc_3bit/base/mag/flash_adc_3bit_rcx.spice

.global VGND VNB VPB VPWR
VGND VGND 0 0
VNB  VNB  0 0
VPB  VPB  0 1.8
VPWR VPWR 0 1.8

Vdd   vdd      0 3.3
Vss   vss      0 0
Vrefh vrefh    0 1.61
Vrefl vrefl    0 0.82
* vref pin is unused inside flash_adc_3bit (just routed to opamp_adc.ref).
Vref  vref_adc 0 0.8

Vin in 0 dc 1.2

X1 vdd vref_adc vrefh vrefl in
+ out0 out1 out2 out3 out4 out5 out6 out7 vss
+ flash_adc_3bit_rcx

.dc Vin 0.7 1.7 0.025

.meas dc out0_at_0v75 find v(out0) when v(in)=0.75
.meas dc out0_at_0v90 find v(out0) when v(in)=0.90
.meas dc out0_at_1v05 find v(out0) when v(in)=1.05
.meas dc out0_at_1v20 find v(out0) when v(in)=1.20
.meas dc out0_at_1v35 find v(out0) when v(in)=1.35
.meas dc out0_at_1v50 find v(out0) when v(in)=1.50
.meas dc out0_at_1v65 find v(out0) when v(in)=1.65

.meas dc out3_at_0v75 find v(out3) when v(in)=0.75
.meas dc out3_at_1v20 find v(out3) when v(in)=1.20
.meas dc out3_at_1v65 find v(out3) when v(in)=1.65

.meas dc out7_at_0v75 find v(out7) when v(in)=0.75
.meas dc out7_at_0v90 find v(out7) when v(in)=0.90
.meas dc out7_at_1v05 find v(out7) when v(in)=1.05
.meas dc out7_at_1v20 find v(out7) when v(in)=1.20
.meas dc out7_at_1v35 find v(out7) when v(in)=1.35
.meas dc out7_at_1v50 find v(out7) when v(in)=1.50
.meas dc out7_at_1v65 find v(out7) when v(in)=1.65

.end

* tb_tia_rcx.sp -- TIA regression test (RCX-extracted)
*
* DUT: TIA_rcx from rcx/TIA/base/mag/TIA_rcx.spice
*   Port order: vdd vss vout1 vin1 vin2 vout2 iref (identical to source)

.lib /usr/local/share/pdk/sky130A/libs.tech/ngspice/sky130.lib.spice tt
.include ../../rcx/TIA/base/mag/TIA_rcx.spice

.global VGND VNB VPB VPWR
VGND VGND 0 0
VNB  VNB  0 0
VPB  VPB  0 1.8
VPWR VPWR 0 1.8

Vdd  vdd  0 1.8
Vss  vss  0 0
Vcm  vcm  0 0.6
Vir  iref 0 0.84

* Sweep vin1 from 0.3V to 0.9V centred on vcm=0.6V.
Vin1 vin1 0 dc 0.6

X1 vdd vss vout1 vin1 vcm vout2 iref TIA_rcx

.dc Vin1 0.3 0.9 0.005

.meas dc vout1_at_in_0v40 find v(vout1) when v(vin1)=0.40
.meas dc vout1_at_in_0v50 find v(vout1) when v(vin1)=0.50
.meas dc vout1_at_in_0v60 find v(vout1) when v(vin1)=0.60
.meas dc vout1_at_in_0v70 find v(vout1) when v(vin1)=0.70
.meas dc vout1_at_in_0v80 find v(vout1) when v(vin1)=0.80

.meas dc vout2_at_in_0v40 find v(vout2) when v(vin1)=0.40
.meas dc vout2_at_in_0v50 find v(vout2) when v(vin1)=0.50
.meas dc vout2_at_in_0v60 find v(vout2) when v(vin1)=0.60
.meas dc vout2_at_in_0v70 find v(vout2) when v(vin1)=0.70
.meas dc vout2_at_in_0v80 find v(vout2) when v(vin1)=0.80

* ==== Spec measurements (Layer 2) ====
.meas dc vout1_at_in_0v59 find v(vout1) when v(vin1)=0.59
.meas dc vout1_at_in_0v61 find v(vout1) when v(vin1)=0.61
.meas dc gain_v_per_v param='(vout1_at_in_0v61 - vout1_at_in_0v59)/0.02'
.meas dc vout1_offset param='vout1_at_in_0v60 - 0.6'
.meas dc lin_at_neg_10mv param='vout1_at_in_0v59'
.meas dc lin_at_pos_10mv param='vout1_at_in_0v61'

.end

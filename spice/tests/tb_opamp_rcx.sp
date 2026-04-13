* tb_opamp_rcx.sp -- 5V opamp unity-gain follower (RCX-extracted)
*
* DUT: opamp_rcx from rcx/opamp/base/mag/opamp_rcx.spice
*   Port order: vdd vss vref vinp vinn vout (identical to source)

.lib /usr/local/share/pdk/sky130A/libs.tech/ngspice/sky130.lib.spice tt
.include ../../rcx/opamp/base/mag/opamp_rcx.spice

.global VGND VNB VPB VPWR
VGND VGND 0 0
VNB  VNB  0 0
VPB  VPB  0 1.8
VPWR VPWR 0 1.8

Vdd  vdd  0 3.3
Vss  vss  0 0
Vref vref 0 2.0

* Unity-gain follower: vinn shorted to vout
Vinp vinp 0 dc 1.5

* Small load cap for DC analysis stability.
CL vout 0 100f

X1 vdd vss vref vinp vout vout opamp_rcx

.dc Vinp 0.5 2.8 0.05

.meas dc vout_at_0v8 find v(vout) when v(vinp)=0.8
.meas dc vout_at_1v0 find v(vout) when v(vinp)=1.0
.meas dc vout_at_1v5 find v(vout) when v(vinp)=1.5
.meas dc vout_at_2v0 find v(vout) when v(vinp)=2.0
.meas dc vout_at_2v5 find v(vout) when v(vinp)=2.5

.end

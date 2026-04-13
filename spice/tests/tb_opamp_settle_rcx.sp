* tb_opamp_settle_rcx.sp -- 5V opamp transient settling (RCX-extracted)
*
* DUT: opamp_rcx from rcx/opamp/base/mag/opamp_rcx.spice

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

* 0.5 V hold, then step to 1.5 V at t=100 ns.
Vinp vinp 0 PWL 0 0.5  99.999n 0.5  100n 1.5  500n 1.5

* Realistic load: 100 pF (array line capacitance through mux).
CL vout 0 100p

X1 vdd vss vref vinp vout vout opamp_rcx

.tran 0.5n 500n

* Final settled value (sampled at t = 490 ns, well after settling).
.meas tran vout_final find v(vout) at=490n
* Time when vout first crosses 0.99 * 1.5 V = 1.485 V (rising edge).
.meas tran t_99pct when v(vout)=1.485 td=100n cross=1
* Settling time relative to the step at t = 100 ns.
.meas tran settle_t1pct param='t_99pct - 100e-9'

.end

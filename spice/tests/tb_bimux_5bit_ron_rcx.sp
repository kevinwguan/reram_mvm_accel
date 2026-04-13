* tb_bimux_5bit_ron_rcx.sp -- Bimux on-resistance under load (RCX-extracted)
*
* DUT: bimux_rcx from rcx/bimux/base/mag/bimux_rcx.spice

.lib /usr/local/share/pdk/sky130A/libs.tech/ngspice/sky130.lib.spice tt
.include ../../rcx/bimux/base/mag/bimux_rcx.spice

.global VGND VNB VPB VPWR
VGND VGND 0 0
VNB  VNB  0 0
VPB  VPB  0 1.8
VPWR VPWR 0 1.8

Vdd    vdd   0 3.3
Vss    vss   0 0
Vpbody pbody 0 3.3

* All 32 b-ports tied to 0, except the one under test.
Vb00 b0  0 1.7
Vb01 b1  0 0
Vb02 b2  0 0
Vb03 b3  0 0
Vb04 b4  0 0
Vb05 b5  0 0
Vb06 b6  0 0
Vb07 b7  0 0
Vb08 b8  0 0
Vb09 b9  0 0
Vb10 b10 0 0
Vb11 b11 0 0
Vb12 b12 0 0
Vb13 b13 0 0
Vb14 b14 0 0
Vb15 b15 0 1.7
Vb16 b16 0 0
Vb17 b17 0 0
Vb18 b18 0 0
Vb19 b19 0 0
Vb20 b20 0 0
Vb21 b21 0 0
Vb22 b22 0 0
Vb23 b23 0 0
Vb24 b24 0 0
Vb25 b25 0 0
Vb26 b26 0 0
Vb27 b27 0 0
Vb28 b28 0 0
Vb29 b29 0 0
Vb30 b30 0 0
Vb31 b31 0 0

* 10 kOhm load on the a port.
Rload a 0 10k

* Phase 1: select code 0 (all d-bits = 0) for 200 ns -> route b0 to a.
* Phase 2: select code 15 (d3:d0 = 1111, d4 = 0) for 200 ns -> route b15 to a.
Bd0 d0 0 V = 1.8 * (floor(time/200n)  - 2*floor(time/400n))
Bd1 d1 0 V = 1.8 * (floor(time/400n)  - 2*floor(time/800n))
Bd2 d2 0 V = 1.8 * (floor(time/800n)  - 2*floor(time/1600n))
Bd3 d3 0 V = 1.8 * (floor(time/1600n) - 2*floor(time/3200n))
Vd4 d4 0 0

X1 vdd vss pbody d0 d1 d2 d3 d4 a
+ b0 b1 b2 b3 b4 b5 b6 b7 b8 b9 b10 b11 b12 b13 b14 b15
+ b16 b17 b18 b19 b20 b21 b22 b23 b24 b25 b26 b27 b28 b29 b30 b31
+ bimux_rcx

.tran 5n 6.4u

.meas tran va_code0  find v(a) at=100n
.meas tran va_code15 find v(a) at=3.1u

* Compute on-resistance: Ron = Rload * (Vb/Va - 1) = 10k * (1.7/Va - 1).
.meas tran ron_code0  param='10000*(1.7/va_code0 - 1)'
.meas tran ron_code15 param='10000*(1.7/va_code15 - 1)'

* Max of the two.
.meas tran ron_max param='max(ron_code0, ron_code15)'

.end

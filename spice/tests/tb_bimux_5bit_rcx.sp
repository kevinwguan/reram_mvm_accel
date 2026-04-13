* tb_bimux_5bit_rcx.sp -- 32:1 bidirectional mux (RCX-extracted)
*
* DUT: bimux_rcx from rcx/bimux/base/mag/bimux_rcx.spice
*   Port order: vdd vss pbody d0 d1 d2 d3 d4 a b0..b31 (identical to source bimux_5bit)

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

* 32 unique reference voltages on b0..b31
Vb00 b0  0 0.05
Vb01 b1  0 0.10
Vb02 b2  0 0.15
Vb03 b3  0 0.20
Vb04 b4  0 0.25
Vb05 b5  0 0.30
Vb06 b6  0 0.35
Vb07 b7  0 0.40
Vb08 b8  0 0.45
Vb09 b9  0 0.50
Vb10 b10 0 0.55
Vb11 b11 0 0.60
Vb12 b12 0 0.65
Vb13 b13 0 0.70
Vb14 b14 0 0.75
Vb15 b15 0 0.80
Vb16 b16 0 0.85
Vb17 b17 0 0.90
Vb18 b18 0 0.95
Vb19 b19 0 1.00
Vb20 b20 0 1.05
Vb21 b21 0 1.10
Vb22 b22 0 1.15
Vb23 b23 0 1.20
Vb24 b24 0 1.25
Vb25 b25 0 1.30
Vb26 b26 0 1.35
Vb27 b27 0 1.40
Vb28 b28 0 1.45
Vb29 b29 0 1.50
Vb30 b30 0 1.55
Vb31 b31 0 1.60

* 5-bit select code stair: each code held for 200 ns (32*200ns = 6.4us total).
Bd0 d0 0 V = 1.8 * (floor(time/200n)  - 2*floor(time/400n))
Bd1 d1 0 V = 1.8 * (floor(time/400n)  - 2*floor(time/800n))
Bd2 d2 0 V = 1.8 * (floor(time/800n)  - 2*floor(time/1600n))
Bd3 d3 0 V = 1.8 * (floor(time/1600n) - 2*floor(time/3200n))
Bd4 d4 0 V = 1.8 * (floor(time/3200n) - 2*floor(time/6400n))

X1 vdd vss pbody d0 d1 d2 d3 d4 a
+ b0 b1 b2 b3 b4 b5 b6 b7 b8 b9 b10 b11 b12 b13 b14 b15
+ b16 b17 b18 b19 b20 b21 b22 b23 b24 b25 b26 b27 b28 b29 b30 b31
+ bimux_rcx

.tran 5n 6.4u

.meas tran v_sel00 find v(a) at=0.10u
.meas tran v_sel01 find v(a) at=0.30u
.meas tran v_sel02 find v(a) at=0.50u
.meas tran v_sel03 find v(a) at=0.70u
.meas tran v_sel04 find v(a) at=0.90u
.meas tran v_sel05 find v(a) at=1.10u
.meas tran v_sel06 find v(a) at=1.30u
.meas tran v_sel07 find v(a) at=1.50u
.meas tran v_sel08 find v(a) at=1.70u
.meas tran v_sel09 find v(a) at=1.90u
.meas tran v_sel10 find v(a) at=2.10u
.meas tran v_sel11 find v(a) at=2.30u
.meas tran v_sel12 find v(a) at=2.50u
.meas tran v_sel13 find v(a) at=2.70u
.meas tran v_sel14 find v(a) at=2.90u
.meas tran v_sel15 find v(a) at=3.10u
.meas tran v_sel16 find v(a) at=3.30u
.meas tran v_sel17 find v(a) at=3.50u
.meas tran v_sel18 find v(a) at=3.70u
.meas tran v_sel19 find v(a) at=3.90u
.meas tran v_sel20 find v(a) at=4.10u
.meas tran v_sel21 find v(a) at=4.30u
.meas tran v_sel22 find v(a) at=4.50u
.meas tran v_sel23 find v(a) at=4.70u
.meas tran v_sel24 find v(a) at=4.90u
.meas tran v_sel25 find v(a) at=5.10u
.meas tran v_sel26 find v(a) at=5.30u
.meas tran v_sel27 find v(a) at=5.50u
.meas tran v_sel28 find v(a) at=5.70u
.meas tran v_sel29 find v(a) at=5.90u
.meas tran v_sel30 find v(a) at=6.10u
.meas tran v_sel31 find v(a) at=6.30u

* ==== Spec measurements (Layer 2) ====
.meas tran err_sel00 param='abs(v_sel00 - 0.050)'
.meas tran err_sel08 param='abs(v_sel08 - 0.450)'
.meas tran err_sel16 param='abs(v_sel16 - 0.850)'
.meas tran err_sel24 param='abs(v_sel24 - 1.250)'
.meas tran err_sel31 param='abs(v_sel31 - 1.600)'
.meas tran sel_err_max param='max(max(err_sel00, err_sel08), max(err_sel16, max(err_sel24, err_sel31)))'

.end

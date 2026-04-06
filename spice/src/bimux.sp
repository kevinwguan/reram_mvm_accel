** sch_path: /home/97ms/uci/ip/mux/1.schemetic/2.tm_gate/2bit_bimux.sch

.subckt mux_load vdd vss net
X0 con net vdd vdd sky130_fd_pr__pfet_g5v0d10v5 L=0.5 W=0.5
X1 con net vss vss sky130_fd_pr__pfet_g5v0d10v5 L=0.5 W=0.5
X2 net con vss vss sky130_fd_pr__nfet_g5v0d10v5 L=0.5 W=0.5
X3 vss con net net sky130_fd_pr__pfet_g5v0d10v5 L=0.5 W=0.5
.ends


.subckt 5bit_bimux vdd vss pbody d0 d1 d2 d3 d4 a b0 b1 b2 b3 b4 b5 b6 b7 b8 b9 b10 b11 b12 b13 b14 b15
+ b16 b17 b18 b19 b20 b21 b22 b23 b24 b25 b26 b27 b28 b29 b30 b31
X1 vdd vss pbody d0 d1 d2 d3 net1 b0 b1 b2 b3 b4 b5 b6 b7 b8 b9 b10 b11 b12 b13 b14 b15 4bit_bimux
X2 vdd vss pbody d0 d1 d2 d3 net2 b16 b17 b18 b19 b20 b21 b22 b23 b24 b25 b26 b27 b28 b29 b30 b31 4bit_bimux
X3 vdd vss pbody d4 a net1 net2 sw_bidir
XR0 b0 vss vss sky130_fd_pr__res_high_po_1p41 L=50 mult=1 m=1
XR1 b1 vss vss sky130_fd_pr__res_high_po_1p41 L=50 mult=1 m=1
XR2 b2 vss vss sky130_fd_pr__res_high_po_1p41 L=50 mult=1 m=1
XR3 b3 vss vss sky130_fd_pr__res_high_po_1p41 L=50 mult=1 m=1
XR4 b4 vss vss sky130_fd_pr__res_high_po_1p41 L=50 mult=1 m=1
XR5 b5 vss vss sky130_fd_pr__res_high_po_1p41 L=50 mult=1 m=1
XR6 b6 vss vss sky130_fd_pr__res_high_po_1p41 L=50 mult=1 m=1
XR7 b7 vss vss sky130_fd_pr__res_high_po_1p41 L=50 mult=1 m=1
XR8 b8 vss vss sky130_fd_pr__res_high_po_1p41 L=50 mult=1 m=1
XR9 b9 vss vss sky130_fd_pr__res_high_po_1p41 L=50 mult=1 m=1
XR10 b10 vss vss sky130_fd_pr__res_high_po_1p41 L=50 mult=1 m=1
XR11 b11 vss vss sky130_fd_pr__res_high_po_1p41 L=50 mult=1 m=1
XR12 b12 vss vss sky130_fd_pr__res_high_po_1p41 L=50 mult=1 m=1
XR13 b13 vss vss sky130_fd_pr__res_high_po_1p41 L=50 mult=1 m=1
XR14 b14 vss vss sky130_fd_pr__res_high_po_1p41 L=50 mult=1 m=1
XR15 b15 vss vss sky130_fd_pr__res_high_po_1p41 L=50 mult=1 m=1
XR16 b16 vss vss sky130_fd_pr__res_high_po_1p41 L=50 mult=1 m=1
XR17 b17 vss vss sky130_fd_pr__res_high_po_1p41 L=50 mult=1 m=1
XR18 b18 vss vss sky130_fd_pr__res_high_po_1p41 L=50 mult=1 m=1
XR19 b19 vss vss sky130_fd_pr__res_high_po_1p41 L=50 mult=1 m=1
XR20 b20 vss vss sky130_fd_pr__res_high_po_1p41 L=50 mult=1 m=1
XR21 b21 vss vss sky130_fd_pr__res_high_po_1p41 L=50 mult=1 m=1
XR22 b22 vss vss sky130_fd_pr__res_high_po_1p41 L=50 mult=1 m=1
XR23 b23 vss vss sky130_fd_pr__res_high_po_1p41 L=50 mult=1 m=1
XR24 b24 vss vss sky130_fd_pr__res_high_po_1p41 L=50 mult=1 m=1
XR25 b25 vss vss sky130_fd_pr__res_high_po_1p41 L=50 mult=1 m=1
XR26 b26 vss vss sky130_fd_pr__res_high_po_1p41 L=50 mult=1 m=1
XR27 b27 vss vss sky130_fd_pr__res_high_po_1p41 L=50 mult=1 m=1
XR28 b28 vss vss sky130_fd_pr__res_high_po_1p41 L=50 mult=1 m=1
XR29 b29 vss vss sky130_fd_pr__res_high_po_1p41 L=50 mult=1 m=1
XR30 b30 vss vss sky130_fd_pr__res_high_po_1p41 L=50 mult=1 m=1
XR31 b31 vss vss sky130_fd_pr__res_high_po_1p41 L=50 mult=1 m=1

.ends

.subckt 4bit_bimux vdd vss pbody d0 d1 d2 d3 a b0 b1 b2 b3 b4 b5 b6 b7 b8 b9 b10 b11 b12 b13 b14 b15
X1 vdd vss pbody d0 d1 d2 net1 b0 b1 b2 b3 b4 b5 b6 b7 3bit_bimux
X2 vdd vss pbody d0 d1 d2 net2 b8 b9 b10 b11 b12 b13 b14 b15 3bit_bimux
X3 vdd vss pbody d3 a net1 net2 sw_bidir
.ends

.subckt 3bit_bimux vdd vss pbody d0 d1 d2 a b0 b1 b2 b3 b4 b5 b6 b7
X1 vdd vss pbody d0 d1 net1 b0 b1 b2 b3 2bit_bimux
X2 vdd vss pbody d0 d1 net2 b4 b5 b6 b7 2bit_bimux
X3 vdd vss pbody d2 a net1 net2 sw_bidir
.ends

.subckt 2bit_bimux vdd vss pbody d0 d1 a b0 b1 b2 b3
X1 vdd vss pbody d0 net2 b0 b1 sw_bidir
X2 vdd vss pbody d0 net1 b2 b3 sw_bidir
X3 vdd vss pbody d1 a net2 net1 sw_bidir
.ends

* expanding   symbol:  /home/97ms/uci/ip/mux/1.schemetic/2.tm_gate/sw_bidir.sym # of pins=8
** sym_path: /home/97ms/uci/ip/mux/1.schemetic/2.tm_gate/sw_bidir.sym
** sch_path: /home/97ms/uci/ip/mux/1.schemetic/2.tm_gate/sw_bidir.sch
.subckt sw_bidir  vdd vss pbody d0 a b0 b1
*.iopin vdd
*.iopin vss
*.iopin pbody
*.iopin vss
*.iopin d0
*.iopin a
*.iopin b0
*.iopin b1

X3 vdd vss d0 net2 inv
X4 vdd vss net2 net1 inv

* X3 d0 vss vss pbody vdd net2 sky130_fd_sc_hd__inv_1
* X4 net2 vss vss pbody vdd net1 sky130_fd_sc_hd__inv_1

X1 pbody vss net1 net2 b1 a tm_gate
X2 pbody vss net2 net1 b0 a tm_gate

.ends


* expanding   symbol:  /home/97ms/uci/ip/mux/1.schemetic/2.tm_gate/inv.sym # of pins=4
** sym_path: /home/97ms/uci/ip/mux/1.schemetic/2.tm_gate/inv.sym
** sch_path: /home/97ms/uci/ip/mux/1.schemetic/2.tm_gate/inv.sch
.subckt inv  vdd vss in out
*.iopin vdd
*.iopin vss
*.iopin in
*.iopin out
XM1 out in vdd vdd sky130_fd_pr__pfet_g5v0d10v5 L=0.5 W=1 nf=1 ad='int((nf+1)/2) * W/nf * 0.29' as='int((nf+2)/2) * W/nf * 0.29'
+ pd='2*int((nf+1)/2) * (W/nf + 0.29)' ps='2*int((nf+2)/2) * (W/nf + 0.29)' nrd='0.29 / W' nrs='0.29 / W'
+ sa=0 sb=0 sd=0 mult=1
XM2 out in vss vss sky130_fd_pr__nfet_g5v0d10v5 L=0.5 W=0.42 nf=1 ad='int((nf+1)/2) * W/nf * 0.29' as='int((nf+2)/2) * W/nf * 0.29'
+ pd='2*int((nf+1)/2) * (W/nf + 0.29)' ps='2*int((nf+2)/2) * (W/nf + 0.29)' nrd='0.29 / W' nrs='0.29 / W'
+ sa=0 sb=0 sd=0 mult=1

* XM1 out in vdd vdd sky130_fd_pr__pfet_g5v0d10v5 L=1 W=2 nf=1 ad='int((nf+1)/2) * W/nf * 0.29' as='int((nf+2)/2) * W/nf * 0.29'
* + pd='2*int((nf+1)/2) * (W/nf + 0.29)' ps='2*int((nf+2)/2) * (W/nf + 0.29)' nrd='0.29 / W' nrs='0.29 / W'
* + sa=0 sb=0 sd=0 mult=1
* XM2 out in vss vss sky130_fd_pr__nfet_g5v0d10v5 L=1 W=0.84 nf=1 ad='int((nf+1)/2) * W/nf * 0.29' as='int((nf+2)/2) * W/nf * 0.29'
* + pd='2*int((nf+1)/2) * (W/nf + 0.29)' ps='2*int((nf+2)/2) * (W/nf + 0.29)' nrd='0.29 / W' nrs='0.29 / W'
* + sa=0 sb=0 sd=0 mult=1
.ends

* x1 net2 VGND VNB VPB VPWR pbody sky130_fd_sc_hd__inv_1

* expanding   symbol:  /home/97ms/uci/ip/mux/1.schemetic/2.tm_gate/tm_gate.sym # of pins=6
** sym_path: /home/97ms/uci/ip/mux/1.schemetic/2.tm_gate/tm_gate.sym
** sch_path: /home/97ms/uci/ip/mux/1.schemetic/2.tm_gate/tm_gate.sch
.subckt tm_gate  pbody vss din -din io0 io1
*.iopin pbody
*.iopin vss
*.iopin din
*.iopin -din
*.iopin io0
*.iopin io1
XM1 io1 -din io0 pbody sky130_fd_pr__pfet_g5v0d10v5 L=0.5 W=64 nf=1 ad='int((nf+1)/2) * W/nf * 0.29' as='int((nf+2)/2) * W/nf * 0.29'
+ pd='2*int((nf+1)/2) * (W/nf + 0.29)' ps='2*int((nf+2)/2) * (W/nf + 0.29)' nrd='0.29 / W' nrs='0.29 / W'
+ sa=0 sb=0 sd=0 mult=1
XM2 io0 din io1 vss sky130_fd_pr__nfet_g5v0d10v5 L=0.5 W=64 nf=1 ad='int((nf+1)/2) * W/nf * 0.29' as='int((nf+2)/2) * W/nf * 0.29'
+ pd='2*int((nf+1)/2) * (W/nf + 0.29)' ps='2*int((nf+2)/2) * (W/nf + 0.29)' nrd='0.29 / W' nrs='0.29 / W'
+ sa=0 sb=0 sd=0 mult=1
.ends

.end


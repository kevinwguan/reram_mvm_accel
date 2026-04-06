** sch_path: /home/97ms/uci/ip/mux/1.schemetic/1.dac/dac_wl.sch

.subckt dac_bl vdd vss vrefh vrefl d0 d1 d2 d3 vout
*.iopin vdd
*.iopin vss
*.iopin vrefh
*.iopin vrefl
*.iopin d0
*.iopin d1
*.iopin d2
*.iopin d3
*.iopin vout
X1 vdd vss d0 d1 d2 d3 vrefl vrefl vrefl vrefl vrefl vrefl vrefl net6 net5 net4 net3 net2 net1 net8
+ net7 vrefl vout 4bit_mux
* XR1 net6 vrefh vss sky130_fd_pr__res_xhigh_po_0p35 L=0.65 mult=1
* XR2 net5 net6 vss sky130_fd_pr__res_xhigh_po_0p35 L=0.27 mult=1
* XR3 net4 net5 vss sky130_fd_pr__res_xhigh_po_0p35 L=0.28 mult=1
* XR4 net3 net4 vss sky130_fd_pr__res_xhigh_po_0p35 L=0.28 mult=1
* XR5 net2 net3 vss sky130_fd_pr__res_xhigh_po_0p35 L=0.27 mult=1
* XR6 net1 net2 vss sky130_fd_pr__res_xhigh_po_0p35 L=0.28 mult=1
* XR7 net8 net1 vss sky130_fd_pr__res_xhigh_po_0p35 L=0.64 mult=1
* XR8 net7 net8 vss sky130_fd_pr__res_xhigh_po_0p35 L=8.59 mult=1
* XR9 vrefl net7 vss sky130_fd_pr__res_xhigh_po_0p35 L=0.28 mult=1

XR1 net6 vrefh vss sky130_fd_pr__res_xhigh_po_1p41 L=4 mult=1
XR2 net5 net6 vss sky130_fd_pr__res_xhigh_po_1p41 L=2 mult=1
XR3 net4 net5 vss sky130_fd_pr__res_xhigh_po_1p41 L=2 mult=1
XR4 net3 net4 vss sky130_fd_pr__res_xhigh_po_1p41 L=2 mult=1
XR5 net2 net3 vss sky130_fd_pr__res_xhigh_po_1p41 L=2 mult=1
XR6 net1 net2 vss sky130_fd_pr__res_xhigh_po_1p41 L=2 mult=1
XR7 net8 net1 vss sky130_fd_pr__res_xhigh_po_1p41 L=4 mult=1
XR8 net7 net8 vss sky130_fd_pr__res_xhigh_po_1p41 L=46 mult=1
XR9 vrefl net7 vss sky130_fd_pr__res_xhigh_po_1p41 L=2 mult=1

.ends

.subckt dac_wl vdd vss vrefh vrefl d0 d1 d2 d3 vout
*.iopin vdd
*.iopin vss
*.iopin vrefh
*.iopin vrefl
*.iopin d0
*.iopin d1
*.iopin d2
*.iopin d3
*.iopin vout
X1 vdd vss d0 d1 d2 d3 vrefl vrefl vrefl vrefl vrefl vrefl vrefl net6 net5 net4 net3 net2 net1 net8
+ net7 vrefl vout 4bit_mux
* XR1 net6 vrefh vss sky130_fd_pr__res_xhigh_po_0p35 L=2.91 mult=1
* XR2 net5 net6 vss sky130_fd_pr__res_xhigh_po_0p35 L=1.8 mult=1
* XR3 net4 net5 vss sky130_fd_pr__res_xhigh_po_0p35 L=0.27 mult=1
* XR4 net3 net4 vss sky130_fd_pr__res_xhigh_po_0p35 L=0.26 mult=1
* XR5 net2 net3 vss sky130_fd_pr__res_xhigh_po_0p35 L=0.27 mult=1
* XR6 net1 net2 vss sky130_fd_pr__res_xhigh_po_0p35 L=0.28 mult=1
* XR7 net8 net1 vss sky130_fd_pr__res_xhigh_po_0p35 L=0.28 mult=1
* XR8 net7 net8 vss sky130_fd_pr__res_xhigh_po_0p35 L=0.28 mult=1
* XR9 vrefl net7 vss sky130_fd_pr__res_xhigh_po_0p35 L=5.19 mult=1
XR1 net6 vrefh vss sky130_fd_pr__res_xhigh_po_1p41 L=16 mult=1
XR2 net5 net6 vss sky130_fd_pr__res_xhigh_po_1p41 L=10 mult=1
XR3 net4 net5 vss sky130_fd_pr__res_xhigh_po_1p41 L=2 mult=1
XR4 net3 net4 vss sky130_fd_pr__res_xhigh_po_1p41 L=2 mult=1
XR5 net2 net3 vss sky130_fd_pr__res_xhigh_po_1p41 L=2 mult=1
XR6 net1 net2 vss sky130_fd_pr__res_xhigh_po_1p41 L=2 mult=1
XR7 net8 net1 vss sky130_fd_pr__res_xhigh_po_1p41 L=2 mult=1
XR8 net7 net8 vss sky130_fd_pr__res_xhigh_po_1p41 L=2 mult=1
XR9 vrefl net7 vss sky130_fd_pr__res_xhigh_po_1p41 L=28 mult=1
.ends

.subckt dac_sl vdd vss vrefh vrefl d0 vout
*.iopin vdd
*.iopin vss
*.iopin vrefh
*.iopin vrefl
*.iopin d0
*.iopin vout
X1 vdd vss d0 net1 vrefl vout sw
XR1 net1 vrefh vss sky130_fd_pr__res_xhigh_po_1p41 L=14 mult=1
XR2 vrefl net1 vss sky130_fd_pr__res_xhigh_po_1p41 L=52 mult=1
* XR1 net1 vrefh vss sky130_fd_pr__res_xhigh_po_0p35 L=0.29 mult=1
* XR2 vrefl net1 vss sky130_fd_pr__res_xhigh_po_0p35 L=1.36 mult=1
.ends

* expanding   symbol:  /home/97ms/uci/ip/mux/1.schemetic/1.dac/4bit_mux.sym # of pins=23
** sym_path: /home/97ms/uci/ip/mux/1.schemetic/1.dac/4bit_mux.sym
** sch_path: /home/97ms/uci/ip/mux/1.schemetic/1.dac/4bit_mux.sch
.subckt 4bit_mux  vdd vss d0 d1 d2 d3 in0 in1 in2 in3 in4 in5 in6 in7 in8 in9 in10 in11 in12 in13
+ in14 in15 out
*.iopin d0
*.iopin d1
*.iopin d2
*.iopin vdd
*.iopin d3
*.iopin out
*.iopin in0
*.iopin in1
*.iopin in2
*.iopin in3
*.iopin in4
*.iopin in5
*.iopin in6
*.iopin in7
*.iopin in8
*.iopin in9
*.iopin in10
*.iopin in11
*.iopin in12
*.iopin in13
*.iopin in14
*.iopin in15
*.iopin vss
X1 in0 in1 in2 in3 in4 in5 in6 in7 d0 d1 d2 vdd net2 vss 3bit_mux
X2 in8 in9 in10 in11 in12 in13 in14 in15 d0 d1 d2 vdd net1 vss 3bit_mux
X3 vdd vss d3 net2 net1 out sw
.ends


* expanding   symbol:  /home/97ms/uci/ip/mux/1.schemetic/1.dac/3bit_mux.sym # of pins=14
** sym_path: /home/97ms/uci/ip/mux/1.schemetic/1.dac/3bit_mux.sym
** sch_path: /home/97ms/uci/ip/mux/1.schemetic/1.dac/3bit_mux.sch
.subckt 3bit_mux  in0 in1 in2 in3 in4 in5 in6 in7 d0 d1 d2 vdd out vss
*.iopin out
*.iopin in0
*.iopin in1
*.iopin in2
*.iopin in3
*.iopin in4
*.iopin in5
*.iopin in6
*.iopin in7
*.iopin vdd
*.iopin d2
*.iopin d1
*.iopin d0
*.iopin vss
X1 vdd net1 d0 d1 in0 in1 in2 in3 vss 2bit_mux
X2 vdd net2 d0 d1 in4 in5 in6 in7 vss 2bit_mux
X3 vdd vss d2 net1 net2 out sw
.ends


* expanding   symbol:  /home/97ms/uci/ip/mux/1.schemetic/1.dac/sw.sym # of pins=6
** sym_path: /home/97ms/uci/ip/mux/1.schemetic/1.dac/sw.sym
** sch_path: /home/97ms/uci/ip/mux/1.schemetic/1.dac/sw.sch
.subckt sw  vdd vss din vin1 vin2 vout
*.iopin vdd
*.iopin vss
*.iopin din
*.iopin vin1
*.iopin vin2
*.iopin vout
XM1 net1 din vdd vdd sky130_fd_pr__pfet_g5v0d10v5  L=0.5 W=1 nf=1 ad='int((nf+1)/2) * W/nf * 0.29' as='int((nf+2)/2) * W/nf * 0.29'
+ pd='2*int((nf+1)/2) * (W/nf + 0.29)' ps='2*int((nf+2)/2) * (W/nf + 0.29)' nrd='0.29 / W' nrs='0.29 / W'
+ sa=0 sb=0 sd=0 mult=1
XM2 net2 net1 vdd vdd sky130_fd_pr__pfet_g5v0d10v5  L=0.5 W=1 nf=1 ad='int((nf+1)/2) * W/nf * 0.29' as='int((nf+2)/2) * W/nf * 0.29'
+ pd='2*int((nf+1)/2) * (W/nf + 0.29)' ps='2*int((nf+2)/2) * (W/nf + 0.29)' nrd='0.29 / W' nrs='0.29 / W'
+ sa=0 sb=0 sd=0 mult=1
XM3 vout net1 vin1 vdd sky130_fd_pr__pfet_g5v0d10v5  L=0.5 W=1 nf=1 ad='int((nf+1)/2) * W/nf * 0.29' as='int((nf+2)/2) * W/nf * 0.29'
+ pd='2*int((nf+1)/2) * (W/nf + 0.29)' ps='2*int((nf+2)/2) * (W/nf + 0.29)' nrd='0.29 / W' nrs='0.29 / W'
+ sa=0 sb=0 sd=0 mult=1
XM4 vin2 net2 vout vdd sky130_fd_pr__pfet_g5v0d10v5  L=0.5 W=1 nf=1 ad='int((nf+1)/2) * W/nf * 0.29' as='int((nf+2)/2) * W/nf * 0.29'
+ pd='2*int((nf+1)/2) * (W/nf + 0.29)' ps='2*int((nf+2)/2) * (W/nf + 0.29)' nrd='0.29 / W' nrs='0.29 / W'
+ sa=0 sb=0 sd=0 mult=1
XM5 net1 din vss vss sky130_fd_pr__nfet_g5v0d10v5  L=0.5 W=0.42 nf=1 ad='int((nf+1)/2) * W/nf * 0.29' as='int((nf+2)/2) * W/nf * 0.29'
+ pd='2*int((nf+1)/2) * (W/nf + 0.29)' ps='2*int((nf+2)/2) * (W/nf + 0.29)' nrd='0.29 / W' nrs='0.29 / W'
+ sa=0 sb=0 sd=0 mult=1
XM6 net2 net1 vss vss sky130_fd_pr__nfet_g5v0d10v5  L=0.5 W=0.42 nf=1 ad='int((nf+1)/2) * W/nf * 0.29' as='int((nf+2)/2) * W/nf * 0.29'
+ pd='2*int((nf+1)/2) * (W/nf + 0.29)' ps='2*int((nf+2)/2) * (W/nf + 0.29)' nrd='0.29 / W' nrs='0.29 / W'
+ sa=0 sb=0 sd=0 mult=1
XM7 vout net1 vin2 vss sky130_fd_pr__nfet_g5v0d10v5  L=0.5 W=0.42 nf=1 ad='int((nf+1)/2) * W/nf * 0.29' as='int((nf+2)/2) * W/nf * 0.29'
+ pd='2*int((nf+1)/2) * (W/nf + 0.29)' ps='2*int((nf+2)/2) * (W/nf + 0.29)' nrd='0.29 / W' nrs='0.29 / W'
+ sa=0 sb=0 sd=0 mult=1
XM8 vin1 net2 vout vss sky130_fd_pr__nfet_g5v0d10v5  L=0.5 W=0.42 nf=1 ad='int((nf+1)/2) * W/nf * 0.29' as='int((nf+2)/2) * W/nf * 0.29'
+ pd='2*int((nf+1)/2) * (W/nf + 0.29)' ps='2*int((nf+2)/2) * (W/nf + 0.29)' nrd='0.29 / W' nrs='0.29 / W'
+ sa=0 sb=0 sd=0 mult=1
.ends
* nfet_g5v0d10v5
* pfet_g5v0d10v5


* expanding   symbol:  /home/97ms/uci/ip/mux/1.schemetic/1.dac/2bit_mux.sym # of pins=9
** sym_path: /home/97ms/uci/ip/mux/1.schemetic/1.dac/2bit_mux.sym
** sch_path: /home/97ms/uci/ip/mux/1.schemetic/1.dac/2bit_mux.sch
.subckt 2bit_mux  vdd out d0 d1 in0 in1 in2 in3 vss
*.iopin in0
*.iopin in1
*.iopin in2
*.iopin in3
*.iopin d0
*.iopin vdd
*.iopin d1
*.iopin out
*.iopin vss
X1 vdd vss d0 in0 in1 net2 sw
X2 vdd vss d0 in2 in3 net1 sw
X3 vdd vss d1 net2 net1 out sw
.ends

* .end

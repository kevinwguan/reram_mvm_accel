
.subckt dac_bl vdd vss vrefh vrefl d0 d1 d2 d3 vout
X1 vdd vss d0 d1 d2 d3 vrefl vrefl vrefl vrefl vrefl vrefl vrefl net6 net5 net4 net3 net2 net1 net8 net7 vrefl vout mux_4bit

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
X1 vdd vss d0 d1 d2 d3 vrefl vrefl vrefl vrefl vrefl vrefl vrefl net6 net5 net4 net3 net2 net1 net8 net7 vrefl vout mux_4bit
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
X1 vdd vss d0 net1 vrefl vout sw
XR1 net1 vrefh vss sky130_fd_pr__res_xhigh_po_1p41 L=14 mult=1
XR2 vrefl net1 vss sky130_fd_pr__res_xhigh_po_1p41 L=52 mult=1
.ends

.subckt mux_4bit  vdd vss d0 d1 d2 d3 in0 in1 in2 in3 in4 in5 in6 in7 in8 in9 in10 in11 in12 in13 in14 in15 out
X1 in0 in1 in2 in3 in4 in5 in6 in7 d0 d1 d2 vdd net2 vss mux_3bit
X2 in8 in9 in10 in11 in12 in13 in14 in15 d0 d1 d2 vdd net1 vss mux_3bit
X3 vdd vss d3 net2 net1 out sw
.ends


.subckt mux_3bit  in0 in1 in2 in3 in4 in5 in6 in7 d0 d1 d2 vdd out vss
X1 vdd net1 d0 d1 in0 in1 in2 in3 vss mux_2bit
X2 vdd net2 d0 d1 in4 in5 in6 in7 vss mux_2bit
X3 vdd vss d2 net1 net2 out sw
.ends


.subckt sw  vdd vss din vin1 vin2 vout
XM1 net1 din vdd vdd sky130_fd_pr__pfet_g5v0d10v5  L=0.5 W=1 nf=1
XM2 net2 net1 vdd vdd sky130_fd_pr__pfet_g5v0d10v5  L=0.5 W=1 nf=1
XM3 vout net1 vin1 vdd sky130_fd_pr__pfet_g5v0d10v5  L=0.5 W=1 nf=1
XM4 vin2 net2 vout vdd sky130_fd_pr__pfet_g5v0d10v5  L=0.5 W=1 nf=1
XM5 net1 din vss vss sky130_fd_pr__nfet_g5v0d10v5  L=0.5 W=0.42 nf=1
XM6 net2 net1 vss vss sky130_fd_pr__nfet_g5v0d10v5  L=0.5 W=0.42 nf=1
XM7 vout net1 vin2 vss sky130_fd_pr__nfet_g5v0d10v5  L=0.5 W=0.42 nf=1
XM8 vin1 net2 vout vss sky130_fd_pr__nfet_g5v0d10v5  L=0.5 W=0.42 nf=1
.ends


.subckt mux_2bit  vdd out d0 d1 in0 in1 in2 in3 vss
X1 vdd vss d0 in0 in1 net2 sw
X2 vdd vss d0 in2 in3 net1 sw
X3 vdd vss d1 net2 net1 out sw
.ends


* 2025-12-01 edited by Minsang Yu
* res_mult=4.4

.subckt TIA vdd vss vout1 vin1 vin2 vout2 iref
*.ipin vin1
*.ipin vin2
*.iopin vdd
*.iopin vss
*.opin vout2
*.opin vout1
x1 vdd net1 net2 vin1 vout1 vss opamp_sky130
x2 vdd net1 net3 vin2 vout2 vss opamp_sky130

* XR6 vout1 net2 vss sky130_fd_pr__res_high_po_2p85 L=40.3 mult=1 m=1
* XR7 net3 vout2 vss sky130_fd_pr__res_high_po_2p85 L=47.3 mult=1 m=1
* XR1 net2 vin2 vss sky130_fd_pr__res_high_po_2p85 L=2 mult=1 m=1
* XR3 net3 vin1 vss sky130_fd_pr__res_high_po_2p85 L=2 mult=1 m=1

XR6 vout1 net2 vss sky130_fd_pr__res_high_po_1p41 L=19.9 mult=1 m=1
XR7 net3 vout2 vss sky130_fd_pr__res_high_po_1p41 L=23.4 mult=1 m=1
XR1 net2 vin2 vss sky130_fd_pr__res_high_po_1p41 L=1 mult=1 m=1
XR3 net3 vin1 vss sky130_fd_pr__res_high_po_1p41 L=1 mult=1 m=1

XC0 vout2 vss sky130_fd_pr__cap_mim_m3_1 W=10 L=10 MF=1 m=1


XM1 net1 iref vss vss sky130_fd_pr__nfet_01v8 L=0.3 W=30 m=1 ad='int((nf+1)/2) * W/nf * 0.29' as='int((nf+2)/2) * W/nf * 0.29' pd='2*int((nf+1)/2) * (W/nf + 0.29)'
+ ps='2*int((nf+2)/2) * (W/nf + 0.29)' nrd='0.29 / W' nrs='0.29 / W' sa=0 sb=0 sd=0 mult=1 m=1
.ends


* .subckt flash_adc_3bit vdd vref vrefh vrefl in out0 out1 out2 out3 out4 out5 out6 out7 vss
* .subckt flash_adc_3bit vdd vref vrefh vrefl in out0 out1 out2 out3 out4 out5 out6 out7 vss out0_ out1_ out2_ out3_ out4_ out5_ out6_ out7_
.subckt flash_adc_3bit vdd vref vrefh vrefl in out0 out1 out2 out3 out4 out5 out6 out7 vss
* .subckt flash_adc_3bit vdd vref vrefh vrefl in out0 out1 out2 out3 out4 out5 out6 out7 vss
* + rnet1 rnet2 rnet3 rnet4 rnet5 rnet6 rnet7 rnet8
*.iopin vdd
*.iopin vss
*.iopin out0
*.iopin out2
*.iopin out4
*.iopin out6
*.iopin out1
*.iopin out3
*.iopin out5
*.iopin out7
*.iopin in
*.iopin ref

XR1 net1 vrefh vrefl sky130_fd_pr__res_high_po_1p41 L=2 mult=1 m=1
XR2 net2 net1 vrefl sky130_fd_pr__res_high_po_1p41 L=2 mult=1 m=1
XR3 net3 net2 vrefl sky130_fd_pr__res_high_po_1p41 L=2 mult=1 m=1
XR4 net4 net3 vrefl sky130_fd_pr__res_high_po_1p41 L=2 mult=1 m=1
XR5 net5 net4 vrefl sky130_fd_pr__res_high_po_1p41 L=2 mult=1 m=1
XR6 net6 net5 vrefl sky130_fd_pr__res_high_po_1p41 L=2 mult=1 m=1
XR7 net7 net6 vrefl sky130_fd_pr__res_high_po_1p41 L=2 mult=1 m=1
XR8 vrefl net7 vrefl sky130_fd_pr__res_high_po_1p41 L=2 mult=1 m=1

x1 vdd net1 out0_ in vref vss opamp_adc
x2 vdd net2 out1_ in vref vss opamp_adc
x3 vdd net3 out2_ in vref vss opamp_adc
x4 vdd net4 out3_ in vref vss opamp_adc
x5 vdd net5 out4_ in vref vss opamp_adc
x6 vdd net6 out5_ in vref vss opamp_adc
x7 vdd net7 out6_ in vref vss opamp_adc
x8 vdd vrefl out7_ in vref vss opamp_adc
* .subckt opamp_adc vdd pos out neg ref vss

XRH1 out0 out0_ vss sky130_fd_pr__res_high_po_1p41 L=2 mult=1 m=1
XRL1 vss out0 vss sky130_fd_pr__res_high_po_1p41 L=4.5 mult=1 m=1
XRH2 out1 out1_ vss sky130_fd_pr__res_high_po_1p41 L=2 mult=1 m=1
XRL2 vss out1 vss sky130_fd_pr__res_high_po_1p41 L=4.5 mult=1 m=1
XRH3 out2 out2_ vss sky130_fd_pr__res_high_po_1p41 L=2 mult=1 m=1
XRL3 vss out2 vss sky130_fd_pr__res_high_po_1p41 L=4.5 mult=1 m=1
XRH4 out3 out3_ vss sky130_fd_pr__res_high_po_1p41 L=2 mult=1 m=1
XRL4 vss out3 vss sky130_fd_pr__res_high_po_1p41 L=4.5 mult=1 m=1
XRH5 out4 out4_ vss sky130_fd_pr__res_high_po_1p41 L=2 mult=1 m=1
XRL5 vss out4 vss sky130_fd_pr__res_high_po_1p41 L=4.5 mult=1 m=1
XRH6 out5 out5_ vss sky130_fd_pr__res_high_po_1p41 L=2 mult=1 m=1
XRL6 vss out5 vss sky130_fd_pr__res_high_po_1p41 L=4.5 mult=1 m=1
XRH7 out6 out6_ vss sky130_fd_pr__res_high_po_1p41 L=2 mult=1 m=1
XRL7 vss out6 vss sky130_fd_pr__res_high_po_1p41 L=4.5 mult=1 m=1
XRH8 out7 out7_ vss sky130_fd_pr__res_high_po_1p41 L=2 mult=1 m=1
XRL8 vss out7 vss sky130_fd_pr__res_high_po_1p41 L=4.5 mult=1 m=1


.ends

.subckt encoder en i_0_ i_1_ i_2_ i_3_ i_4_ i_5_ i_6_ i_7_ r_0_ r_1_ r_2_ r_3_ r_4_ r_5_ r_6_ r_7_ y_0_ y_1_ y_2_
X1 en _00_ sky130_fd_sc_hd__inv_2
X2 i_2_ _01_ sky130_fd_sc_hd__inv_1
X3 i_1_ _01_ i_3_ _02_ sky130_fd_sc_hd__a21oi_1
X4 i_6_ i_5_ _03_ sky130_fd_sc_hd__nor2b_1
X5 i_7_ _03_ en _04_ sky130_fd_sc_hd__o21ai_1
X6 i_4_ i_6_ _00_ _02_ _04_ y_0_ sky130_fd_sc_hd__o41ai_2
X7 i_7_ i_6_ _05_ sky130_fd_sc_hd__nor2_1
X8 i_4_ i_5_ _06_ sky130_fd_sc_hd__nor2_1
X9 i_2_ i_3_ _06_ _07_ sky130_fd_sc_hd__o21ai_0
X10 _05_ _07_ _00_ y_1_ sky130_fd_sc_hd__a21oi_1
X11 i_7_ i_4_ i_5_ i_6_ _08_ sky130_fd_sc_hd__nor4_1
X12 _00_ _08_ y_2_ sky130_fd_sc_hd__nor2_1
X13 i_0_ r_0_ sky130_fd_sc_hd__buf_4
X14 i_1_ r_1_ sky130_fd_sc_hd__buf_4
X15 i_2_ r_2_ sky130_fd_sc_hd__buf_4
X16 i_3_ r_3_ sky130_fd_sc_hd__buf_4
X17 i_4_ r_4_ sky130_fd_sc_hd__buf_4
X18 i_5_ r_5_ sky130_fd_sc_hd__buf_4
X19 i_6_ r_6_ sky130_fd_sc_hd__buf_4
X20 i_7_ r_7_ sky130_fd_sc_hd__buf_4
.ends

.subckt opamp_sky130 vdd iref vin_n vin_p vout vss
*.iopin vdd
*.iopin vss
*.ipin vin_n
*.ipin vin_p
*.ipin iref
*.opin vout
XM1 vbn vin_n vp vp sky130_fd_pr__pfet_01v8 L=0.3 W=3 m=1 ad='W * 0.29' as='W * 0.29' pd='2 * (W + 0.29)' ps='2 * (W + 0.29)' nrd='0.29 / W'
+ nrs='0.29 / W' sa=0 sb=0 sd=0 mult=200 m=200
XM2 voe1 vin_p vp vp sky130_fd_pr__pfet_01v8 L=0.3 W=3 m=1 ad='W * 0.29' as='W * 0.29' pd='2 * (W + 0.29)' ps='2 * (W + 0.29)' nrd='0.29 / W'
+ nrs='0.29 / W' sa=0 sb=0 sd=0 mult=200 m=200
XM3 vbn vbn vss vss sky130_fd_pr__nfet_01v8 L=0.3 W=3 m=1 ad='W * 0.29' as='W * 0.29' pd='2 * (W + 0.29)' ps='2 * (W + 0.29)' nrd='0.29 / W'
+ nrs='0.29 / W' sa=0 sb=0 sd=0 mult=30 m=30
XM4 voe1 vbn vss vss sky130_fd_pr__nfet_01v8 L=0.3 W=3 m=1 ad='W * 0.29' as='W * 0.29' pd='2 * (W + 0.29)' ps='2 * (W + 0.29)' nrd='0.29 / W'
+ nrs='0.29 / W' sa=0 sb=0 sd=0 mult=30 m=30
XM5 vp iref vdd vdd sky130_fd_pr__pfet_01v8 L=0.3 W=3 m=1 ad='W * 0.29' as='W * 0.29' pd='2 * (W + 0.29)' ps='2 * (W + 0.29)' nrd='0.29 / W'
+ nrs='0.29 / W' sa=0 sb=0 sd=0 mult=30 m=30
XM7 vout iref vdd vdd sky130_fd_pr__pfet_01v8 L=0.3 W=3 m=1 ad='W * 0.29' as='W * 0.29' pd='2 * (W + 0.29)' ps='2 * (W + 0.29)' nrd='0.29 / W'
+ nrs='0.29 / W' sa=0 sb=0 sd=0 mult=150 m=150
XM8 iref iref vdd vdd sky130_fd_pr__pfet_01v8 L=0.3 W=3 m=1 ad='W * 0.29' as='W * 0.29' pd='2 * (W + 0.29)' ps='2 * (W + 0.29)' nrd='0.29 / W'
+ nrs='0.29 / W' sa=0 sb=0 sd=0 mult=15 m=15
XM9 net1 vdd voe1 vss sky130_fd_pr__nfet_01v8 L=0.15 W=0.75 m=1 ad='W * 0.29' as='W * 0.29' pd='2 * (W + 0.29)' ps='2 * (W + 0.29)'
+ nrd='0.29 / W' nrs='0.29 / W' sa=0 sb=0 sd=0 mult=6 m=6
XC1 net1 vout sky130_fd_pr__cap_mim_m3_1 W=17.55 L=15 MF=6 m=6
XM6 vout voe1 vss vss sky130_fd_pr__nfet_01v8 L=0.45 W=4.5 m=1 ad='W * 0.29' as='W * 0.29' pd='2 * (W + 0.29)' ps='2 * (W + 0.29)'
+ nrd='0.29 / W' nrs='0.29 / W' sa=0 sb=0 sd=0 mult=150 m=150
* Vopamp net2 vp 0
* Vopamp1 net3 vout 0
.ends


.subckt opamp_adc vdd in1 out in2 ref vss 
*.iopin in1: pos input
*.iopin in2: neg input
*.iopin vss
*.iopin vdd
*.iopin ref
*.iopin out
XM1 net1 in1 net3 vss sky130_fd_pr__nfet_g5v0d10v5 L=0.6 W=24 m=1 ad='int((nf+1)/2) * W/nf * 0.29' as='int((nf+2)/2) * W/nf * 0.29' pd='2*int((nf+1)/2) * (W/nf + 0.29)'
+ ps='2*int((nf+2)/2) * (W/nf + 0.29)' nrd='0.29 / W' nrs='0.29 / W' sa=0 sb=0 sd=0 mult=1 m=1
XM2 net2 in2 net3 vss sky130_fd_pr__nfet_g5v0d10v5 L=0.6 W=24 m=1 ad='int((nf+1)/2) * W/nf * 0.29' as='int((nf+2)/2) * W/nf * 0.29' pd='2*int((nf+1)/2) * (W/nf + 0.29)'
+ ps='2*int((nf+2)/2) * (W/nf + 0.29)' nrd='0.29 / W' nrs='0.29 / W' sa=0 sb=0 sd=0 mult=1 m=1
XM3 net2 net1 vdd vdd sky130_fd_pr__pfet_g5v0d10v5 L=0.6 W=16 m=1 ad='int((nf+1)/2) * W/nf * 0.29' as='int((nf+2)/2) * W/nf * 0.29' pd='2*int((nf+1)/2) * (W/nf + 0.29)'
+ ps='2*int((nf+2)/2) * (W/nf + 0.29)' nrd='0.29 / W' nrs='0.29 / W' sa=0 sb=0 sd=0 mult=1 m=1
XM4 net1 net1 vdd vdd sky130_fd_pr__pfet_g5v0d10v5 L=0.6 W=16 m=1 ad='int((nf+1)/2) * W/nf * 0.29' as='int((nf+2)/2) * W/nf * 0.29' pd='2*int((nf+1)/2) * (W/nf + 0.29)'
+ ps='2*int((nf+2)/2) * (W/nf + 0.29)' nrd='0.29 / W' nrs='0.29 / W' sa=0 sb=0 sd=0 mult=1 m=1
XM5 net3 ref vss vss sky130_fd_pr__nfet_g5v0d10v5 L=0.6 W=32 m=1 ad='int((nf+1)/2) * W/nf * 0.29' as='int((nf+2)/2) * W/nf * 0.29' pd='2*int((nf+1)/2) * (W/nf + 0.29)'
+ ps='2*int((nf+2)/2) * (W/nf + 0.29)' nrd='0.29 / W' nrs='0.29 / W' sa=0 sb=0 sd=0 mult=1 m=1
* XM5 net3 ref vss vss sky130_fd_pr__nfet_g5v0d10v5 L=1.2 W=64 m=1 ad='int((nf+1)/2) * W/nf * 0.29' as='int((nf+2)/2) * W/nf * 0.29' pd='2*int((nf+1)/2) * (W/nf + 0.29)'
* + ps='2*int((nf+2)/2) * (W/nf + 0.29)' nrd='0.29 / W' nrs='0.29 / W' sa=0 sb=0 sd=0 mult=1 m=1
XM6 out net2 vdd vdd sky130_fd_pr__pfet_g5v0d10v5 L=0.6 W=64 m=4 ad='int((nf+1)/2) * W/nf * 0.29' as='int((nf+2)/2) * W/nf * 0.29' pd='2*int((nf+1)/2) * (W/nf + 0.29)'
+ ps='2*int((nf+2)/2) * (W/nf + 0.29)' nrd='0.29 / W' nrs='0.29 / W' sa=0 sb=0 sd=0 mult=1 m=1
XM7 out bias vss vss sky130_fd_pr__nfet_g5v0d10v5 L=0.6 W=29 m=1 ad='int((nf+1)/2) * W/nf * 0.29' as='int((nf+2)/2) * W/nf * 0.29' pd='2*int((nf+1)/2) * (W/nf + 0.29)'
+ ps='2*int((nf+2)/2) * (W/nf + 0.29)' nrd='0.29 / W' nrs='0.29 / W' sa=0 sb=0 sd=0 mult=1 m=1
XM61 out net2 vdd vdd sky130_fd_pr__pfet_g5v0d10v5 L=0.6 W=64 m=4 ad='int((nf+1)/2) * W/nf * 0.29' as='int((nf+2)/2) * W/nf * 0.29' pd='2*int((nf+1)/2) * (W/nf + 0.29)'
+ ps='2*int((nf+2)/2) * (W/nf + 0.29)' nrd='0.29 / W' nrs='0.29 / W' sa=0 sb=0 sd=0 mult=1 m=1
XM71 out bias vss vss sky130_fd_pr__nfet_g5v0d10v5 L=0.6 W=29 m=1 ad='int((nf+1)/2) * W/nf * 0.29' as='int((nf+2)/2) * W/nf * 0.29' pd='2*int((nf+1)/2) * (W/nf + 0.29)'
+ ps='2*int((nf+2)/2) * (W/nf + 0.29)' nrd='0.29 / W' nrs='0.29 / W' sa=0 sb=0 sd=0 mult=1 m=1
XM62 out net2 vdd vdd sky130_fd_pr__pfet_g5v0d10v5 L=0.6 W=64 m=4 ad='int((nf+1)/2) * W/nf * 0.29' as='int((nf+2)/2) * W/nf * 0.29' pd='2*int((nf+1)/2) * (W/nf + 0.29)'
+ ps='2*int((nf+2)/2) * (W/nf + 0.29)' nrd='0.29 / W' nrs='0.29 / W' sa=0 sb=0 sd=0 mult=1 m=1
XM72 out bias vss vss sky130_fd_pr__nfet_g5v0d10v5 L=0.6 W=29 m=1 ad='int((nf+1)/2) * W/nf * 0.29' as='int((nf+2)/2) * W/nf * 0.29' pd='2*int((nf+1)/2) * (W/nf + 0.29)'
+ ps='2*int((nf+2)/2) * (W/nf + 0.29)' nrd='0.29 / W' nrs='0.29 / W' sa=0 sb=0 sd=0 mult=1 m=1

* I0 vdd vss 30u
XM8 ref ref vss vss sky130_fd_pr__nfet_g5v0d10v5 L=0.6 W=8 m=1 ad='int((nf+1)/2) * W/nf * 0.29' as='int((nf+2)/2) * W/nf * 0.29' pd='2*int((nf+1)/2) * (W/nf + 0.29)'
+ ps='2*int((nf+2)/2) * (W/nf + 0.29)' nrd='0.29 / W' nrs='0.29 / W' sa=0 sb=0 sd=0 mult=1 m=1
XM9 net4 ref vss vss sky130_fd_pr__nfet_g5v0d10v5 L=0.6 W=8 m=1 ad='int((nf+1)/2) * W/nf * 0.29' as='int((nf+2)/2) * W/nf * 0.29' pd='2*int((nf+1)/2) * (W/nf + 0.29)'
+ ps='2*int((nf+2)/2) * (W/nf + 0.29)' nrd='0.29 / W' nrs='0.29 / W' sa=0 sb=0 sd=0 mult=1 m=1
XM10 net4 net4 vdd vdd sky130_fd_pr__pfet_g5v0d10v5 L=0.6 W=8 m=1 ad='int((nf+1)/2) * W/nf * 0.29' as='int((nf+2)/2) * W/nf * 0.29' pd='2*int((nf+1)/2) * (W/nf + 0.29)'
+ ps='2*int((nf+2)/2) * (W/nf + 0.29)' nrd='0.29 / W' nrs='0.29 / W' sa=0 sb=0 sd=0 mult=1 m=1
XM11 bias net4 vdd vdd sky130_fd_pr__pfet_g5v0d10v5 L=0.6 W=32 m=1 ad='int((nf+1)/2) * W/nf * 0.29' as='int((nf+2)/2) * W/nf * 0.29' pd='2*int((nf+1)/2) * (W/nf + 0.29)'
+ ps='2*int((nf+2)/2) * (W/nf + 0.29)' nrd='0.29 / W' nrs='0.29 / W' sa=0 sb=0 sd=0 mult=1 m=1
XM12 bias bias vss vss sky130_fd_pr__nfet_g5v0d10v5 L=0.6 W=12 m=1 ad='int((nf+1)/2) * W/nf * 0.29' as='int((nf+2)/2) * W/nf * 0.29' pd='2*int((nf+1)/2) * (W/nf + 0.29)'
+ ps='2*int((nf+2)/2) * (W/nf + 0.29)' nrd='0.29 / W' nrs='0.29 / W' sa=0 sb=0 sd=0 mult=1 m=1
XR2 vss net7 vss sky130_fd_pr__res_high_po_1p41 L=3.78 mult=1 m=1
* XR2 vss net7 vss sky130_fd_pr__res_high_po_2p85 L=7.65 mult=1 m=1
XM13 net7 net7 vdd vdd sky130_fd_pr__pfet_g5v0d10v5 L=0.75 W=1 m=1 ad='int((nf+1)/2) * W/nf * 0.29' as='int((nf+2)/2) * W/nf * 0.29' pd='2*int((nf+1)/2) * (W/nf + 0.29)'
+ ps='2*int((nf+2)/2) * (W/nf + 0.29)' nrd='0.29 / W' nrs='0.29 / W' sa=0 sb=0 sd=0 mult=1 m=1
XM14 ref net7 vdd vdd sky130_fd_pr__pfet_g5v0d10v5 L=0.75 W=1 m=1 ad='int((nf+1)/2) * W/nf * 0.29' as='int((nf+2)/2) * W/nf * 0.29' pd='2*int((nf+1)/2) * (W/nf + 0.29)'
+ ps='2*int((nf+2)/2) * (W/nf + 0.29)' nrd='0.29 / W' nrs='0.29 / W' sa=0 sb=0 sd=0 mult=1 m=1
.ends


.GLOBAL GND
.end

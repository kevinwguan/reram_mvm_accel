* top integration as subcircuit /

* NOTE
* I'm not sure node clk really used for clk. It might be enable signal.

* DC signal(analog IO) 
* VDD: 3.3V 
* V1V8: 1.8V
* gnd: 0V
* vrefh, vrefl: DAC reference high/low voltage
* vref: BL/WL DAC opamp reference voltage
* vrefwl: WL DAC opamp reference voltage
* vcm: TIA common mode voltage
* iref: TIA bias current
* vtop, vbot: ADC reference voltages
* clk: encoder enable signal
.subckt top vdd v1v8 gnd vrefh vrefl vref vrefwl vcm iref vtop vbot clk
* MUX for select row and col
+ mux_row.d0 mux_row.d1 mux_row.d2 mux_row.d3 mux_row.d4
+ mux_col.d0 mux_col.d1 mux_col.d2 mux_col.d3 mux_col.d4
* DAC control signals (BL/WL/SL)
+ dac_bl0.d0 dac_bl0.d1 dac_bl0.d2 dac_bl0.d3
+ dac_bl1.d0 dac_bl1.d1 dac_bl1.d2 dac_bl1.d3
+ dac_wl0.d0 dac_wl0.d1 dac_wl0.d2 dac_wl0.d3
+ dac_wl1.d0 dac_wl1.d1 dac_wl1.d2 dac_wl1.d3
+ dac_wl2.d0 dac_wl2.d1 dac_wl2.d2 dac_wl2.d3
+ dac_wl3.d0 dac_wl3.d1 dac_wl3.d2 dac_wl3.d3
+ dac_wl4.d0 dac_wl4.d1 dac_wl4.d2 dac_wl4.d3
+ dac_wl5.d0 dac_wl5.d1 dac_wl5.d2 dac_wl5.d3
+ dac_wl6.d0 dac_wl6.d1 dac_wl6.d2 dac_wl6.d3
+ dac_wl7.d0 dac_wl7.d1 dac_wl7.d2 dac_wl7.d3
+ dac_sl0.d0 dac_sl1.d0
* READ/WRITE control
+ rw
* ADC outputs
+ adc0.out0 adc0.out1 adc0.out2 adc1.out0 adc1.out1 adc1.out2

XMUX_WL0 vdd gnd vdd mux_row.d0 mux_row.d1 mux_row.d2 mux_row.d3 mux_row.d4 vout_wl0.out wl0 wl1 wl2 wl3 wl4 wl5 wl6 wl7 wl8 wl9 wl10 wl11 wl12 wl13 wl14 wl15 wl16 wl17 wl18 wl19 wl20 wl21 wl22 wl23 wl24 wl25 wl26 wl27 wl28 wl29 wl30 wl31 5bit_bimux
XMUX_WL1 vdd gnd vdd mux_row.d0 mux_row.d1 mux_row.d2 mux_row.d3 mux_row.d4 vout_wl1.out wl32 wl33 wl34 wl35 wl36 wl37 wl38 wl39 wl40 wl41 wl42 wl43 wl44 wl45 wl46 wl47 wl48 wl49 wl50 wl51 wl52 wl53 wl54 wl55 wl56 wl57 wl58 wl59 wl60 wl61 wl62 wl63 5bit_bimux
XMUX_WL2 vdd gnd vdd mux_row.d0 mux_row.d1 mux_row.d2 mux_row.d3 mux_row.d4 vout_wl2.out wl64 wl65 wl66 wl67 wl68 wl69 wl70 wl71 wl72 wl73 wl74 wl75 wl76 wl77 wl78 wl79 wl80 wl81 wl82 wl83 wl84 wl85 wl86 wl87 wl88 wl89 wl90 wl91 wl92 wl93 wl94 wl95 5bit_bimux
XMUX_WL3 vdd gnd vdd mux_row.d0 mux_row.d1 mux_row.d2 mux_row.d3 mux_row.d4 vout_wl3.out wl96 wl97 wl98 wl99 wl100 wl101 wl102 wl103 wl104 wl105 wl106 wl107 wl108 wl109 wl110 wl111 wl112 wl113 wl114 wl115 wl116 wl117 wl118 wl119 wl120 wl121 wl122 wl123 wl124 wl125 wl126 wl127 5bit_bimux
XMUX_WL4 vdd gnd vdd mux_row.d0 mux_row.d1 mux_row.d2 mux_row.d3 mux_row.d4 vout_wl4.out wl128 wl129 wl130 wl131 wl132 wl133 wl134 wl135 wl136 wl137 wl138 wl139 wl140 wl141 wl142 wl143 wl144 wl145 wl146 wl147 wl148 wl149 wl150 wl151 wl152 wl153 wl154 wl155 wl156 wl157 wl158 wl159 5bit_bimux
XMUX_WL5 vdd gnd vdd mux_row.d0 mux_row.d1 mux_row.d2 mux_row.d3 mux_row.d4 vout_wl5.out wl160 wl161 wl162 wl163 wl164 wl165 wl166 wl167 wl168 wl169 wl170 wl171 wl172 wl173 wl174 wl175 wl176 wl177 wl178 wl179 wl180 wl181 wl182 wl183 wl184 wl185 wl186 wl187 wl188 wl189 wl190 wl191 5bit_bimux
XMUX_WL6 vdd gnd vdd mux_row.d0 mux_row.d1 mux_row.d2 mux_row.d3 mux_row.d4 vout_wl6.out wl192 wl193 wl194 wl195 wl196 wl197 wl198 wl199 wl200 wl201 wl202 wl203 wl204 wl205 wl206 wl207 wl208 wl209 wl210 wl211 wl212 wl213 wl214 wl215 wl216 wl217 wl218 wl219 wl220 wl221 wl222 wl223 5bit_bimux
XMUX_WL7 vdd gnd vdd mux_row.d0 mux_row.d1 mux_row.d2 mux_row.d3 mux_row.d4 vout_wl7.out wl224 wl225 wl226 wl227 wl228 wl229 wl230 wl231 wl232 wl233 wl234 wl235 wl236 wl237 wl238 wl239 wl240 wl241 wl242 wl243 wl244 wl245 wl246 wl247 wl248 wl249 wl250 wl251 wl252 wl253 wl254 wl255 5bit_bimux

XMUX_BL0 vdd gnd vdd mux_col.d0 mux_col.d1 mux_col.d2 mux_col.d3 mux_col.d4 vout_bl0.out bl0 bl1 bl2 bl3 bl4 bl5 bl6 bl7 bl8 bl9 bl10 bl11 bl12 bl13 bl14 bl15 bl16 bl17 bl18 bl19 bl20 bl21 bl22 bl23 bl24 bl25 bl26 bl27 bl28 bl29 bl30 bl31 5bit_bimux
XMUX_BL1 vdd gnd vdd mux_col.d0 mux_col.d1 mux_col.d2 mux_col.d3 mux_col.d4 vout_bl1.out bl32 bl33 bl34 bl35 bl36 bl37 bl38 bl39 bl40 bl41 bl42 bl43 bl44 bl45 bl46 bl47 bl48 bl49 bl50 bl51 bl52 bl53 bl54 bl55 bl56 bl57 bl58 bl59 bl60 bl61 bl62 bl63 5bit_bimux

XMUX_SL0 vdd gnd vdd mux_col.d0 mux_col.d1 mux_col.d2 mux_col.d3 mux_col.d4 sl_net0 sl0 sl1 sl2 sl3 sl4 sl5 sl6 sl7 sl8 sl9 sl10 sl11 sl12 sl13 sl14 sl15 sl16 sl17 sl18 sl19 sl20 sl21 sl22 sl23 sl24 sl25 sl26 sl27 sl28 sl29 sl30 sl31 5bit_bimux
XMUX_SL1 vdd gnd vdd mux_col.d0 mux_col.d1 mux_col.d2 mux_col.d3 mux_col.d4 sl_net1 sl32 sl33 sl34 sl35 sl36 sl37 sl38 sl39 sl40 sl41 sl42 sl43 sl44 sl45 sl46 sl47 sl48 sl49 sl50 sl51 sl52 sl53 sl54 sl55 sl56 sl57 sl58 sl59 sl60 sl61 sl62 sl63 5bit_bimux

* adc0_in <== ADC part
XSW0 vdd gnd vdd rw sl_net0 adc0_in vout_sl0.out sw_bidir
XSW1 vdd gnd vdd rw sl_net1 adc1_in vout_sl1.out sw_bidir

* net5, net6(ref) are floating
XTIA0 v1v8 gnd float1 adc0_in vcm in0 iref TIA
XTIA1 v1v8 gnd float2 adc1_in vcm in1 iref TIA
* x1 vdd GND float1 sl0  vcm in iref TIA
XADC0 vdd vref_adc Vtop Vbot in0 adc0.tmp0 adc0.tmp1 adc0.tmp2 adc0.tmp3 adc0.tmp4 adc0.tmp5 adc0.tmp6 adc0.tmp7 gnd flash_adc_3bit
XADC1 vdd vref_adc Vtop Vbot in1 adc1.tmp0 adc1.tmp1 adc1.tmp2 adc1.tmp3 adc1.tmp4 adc1.tmp5 adc1.tmp6 adc1.tmp7 gnd flash_adc_3bit

XENCODER0 clk adc0.tmp7 adc0.tmp6 adc0.tmp5 adc0.tmp4 adc0.tmp3 adc0.tmp2 adc0.tmp1 adc0.tmp0 
+ adc0.r0 adc0.r1 adc0.r2 adc0.r3 adc0.r4 adc0.r5 adc0.r6 adc0.r7 adc0.out0 adc0.out1 adc0.out2 encoder
XENCODER1 clk adc1.tmp7 adc1.tmp6 adc1.tmp5 adc1.tmp4 adc1.tmp3 adc1.tmp2 adc1.tmp1 adc1.tmp0 
+ adc1.r0 adc1.r1 adc1.r2 adc1.r3 adc1.r4 adc1.r5 adc1.r6 adc1.r7 adc1.out0 adc1.out1 adc1.out2 encoder

* XC0 in0 gnd sky130_fd_pr__cap_mim_m3_1 W=10 L=10 MF=1 m=1
* XC1 in1 gnd sky130_fd_pr__cap_mim_m3_1 W=10 L=10 MF=1 m=1

XDAC_WL0 vdd gnd vrefh vrefl dac_wl0.d0 dac_wl0.d1 dac_wl0.d2 dac_wl0.d3 vout_wl0.in dac_wl
XDAC_WL1 vdd gnd vrefh vrefl dac_wl1.d0 dac_wl1.d1 dac_wl1.d2 dac_wl1.d3 vout_wl1.in dac_wl
XDAC_WL2 vdd gnd vrefh vrefl dac_wl2.d0 dac_wl2.d1 dac_wl2.d2 dac_wl2.d3 vout_wl2.in dac_wl
XDAC_WL3 vdd gnd vrefh vrefl dac_wl3.d0 dac_wl3.d1 dac_wl3.d2 dac_wl3.d3 vout_wl3.in dac_wl
XDAC_WL4 vdd gnd vrefh vrefl dac_wl4.d0 dac_wl4.d1 dac_wl4.d2 dac_wl4.d3 vout_wl4.in dac_wl
XDAC_WL5 vdd gnd vrefh vrefl dac_wl5.d0 dac_wl5.d1 dac_wl5.d2 dac_wl5.d3 vout_wl5.in dac_wl
XDAC_WL6 vdd gnd vrefh vrefl dac_wl6.d0 dac_wl6.d1 dac_wl6.d2 dac_wl6.d3 vout_wl6.in dac_wl
XDAC_WL7 vdd gnd vrefh vrefl dac_wl7.d0 dac_wl7.d1 dac_wl7.d2 dac_wl7.d3 vout_wl7.in dac_wl

XDAC_SL0 vdd gnd vrefh vrefl dac_sl0.d0 vout_sl0.in dac_sl
XDAC_SL1 vdd gnd vrefh vrefl dac_sl1.d0 vout_sl1.in dac_sl
 
XDAC_BL0 vdd gnd vrefh vrefl dac_bl0.d0 dac_bl0.d1 dac_bl0.d2 dac_bl0.d3 vout_bl0.in dac_bl
XDAC_BL1 vdd gnd vrefh vrefl dac_bl1.d0 dac_bl1.d1 dac_bl1.d2 dac_bl1.d3 vout_bl1.in dac_bl


XOPAMP_WL0 vdd gnd vrefwl vout_wl0.in vout_wl0.out vout_wl0.out opamp
XOPAMP_WL1 vdd gnd vrefwl vout_wl1.in vout_wl1.out vout_wl1.out opamp
XOPAMP_WL2 vdd gnd vrefwl vout_wl2.in vout_wl2.out vout_wl2.out opamp
XOPAMP_WL3 vdd gnd vrefwl vout_wl3.in vout_wl3.out vout_wl3.out opamp
XOPAMP_WL4 vdd gnd vrefwl vout_wl4.in vout_wl4.out vout_wl4.out opamp
XOPAMP_WL5 vdd gnd vrefwl vout_wl5.in vout_wl5.out vout_wl5.out opamp
XOPAMP_WL6 vdd gnd vrefwl vout_wl6.in vout_wl6.out vout_wl6.out opamp
XOPAMP_WL7 vdd gnd vrefwl vout_wl7.in vout_wl7.out vout_wl7.out opamp

XOPAMP_BL0 vdd gnd vref vout_bl0.in vout_bl0.out vout_bl0.out opamp
XOPAMP_BL1 vdd gnd vref vout_bl1.in vout_bl1.out vout_bl1.out opamp

XOPAMP_SL0 vdd gnd vref vout_sl0.in vout_sl0.out vout_sl0.out opamp
XOPAMP_SL1 vdd gnd vref vout_sl1.in vout_sl1.out vout_sl1.out opamp

XBAR bl0 bl1 bl2 bl3 bl4 bl5 bl6 bl7 bl8 bl9 bl10 bl11 bl12 bl13 bl14 bl15 
+ bl16 bl17 bl18 bl19 bl20 bl21 bl22 bl23 bl24 bl25 bl26 bl27 bl28 bl29 bl30 bl31
+ bl32 bl33 bl34 bl35 bl36 bl37 bl38 bl39 bl40 bl41 bl42 bl43 bl44 bl45 bl46 bl47 
+ bl48 bl49 bl50 bl51 bl52 bl53 bl54 bl55 bl56 bl57 bl58 bl59 bl60 bl61 bl62 bl63 
+ wl0 wl1 wl2 wl3 wl4 wl5 wl6 wl7 wl8 wl9 wl10 wl11 wl12 wl13 wl14 wl15 
+ wl16 wl17 wl18 wl19 wl20 wl21 wl22 wl23 wl24 wl25 wl26 wl27 wl28 wl29 wl30 wl31 
+ wl32 wl33 wl34 wl35 wl36 wl37 wl38 wl39 wl40 wl41 wl42 wl43 wl44 wl45 wl46 wl47 
+ wl48 wl49 wl50 wl51 wl52 wl53 wl54 wl55 wl56 wl57 wl58 wl59 wl60 wl61 wl62 wl63 
+ wl64 wl65 wl66 wl67 wl68 wl69 wl70 wl71 wl72 wl73 wl74 wl75 wl76 wl77 wl78 wl79 
+ wl80 wl81 wl82 wl83 wl84 wl85 wl86 wl87 wl88 wl89 wl90 wl91 wl92 wl93 wl94 wl95 
+ wl96 wl97 wl98 wl99 wl100 wl101 wl102 wl103 wl104 wl105 wl106 wl107 wl108 wl109 wl110 wl111 
+ wl112 wl113 wl114 wl115 wl116 wl117 wl118 wl119 wl120 wl121 wl122 wl123 wl124 wl125 wl126 wl127
+ wl128 wl129 wl130 wl131 wl132 wl133 wl134 wl135 wl136 wl137 wl138 wl139 wl140 wl141 wl142 wl143
+ wl144 wl145 wl146 wl147 wl148 wl149 wl150 wl151 wl152 wl153 wl154 wl155 wl156 wl157 wl158 wl159
+ wl160 wl161 wl162 wl163 wl164 wl165 wl166 wl167 wl168 wl169 wl170 wl171 wl172 wl173 wl174 wl175
+ wl176 wl177 wl178 wl179 wl180 wl181 wl182 wl183 wl184 wl185 wl186 wl187 wl188 wl189 wl190 wl191
+ wl192 wl193 wl194 wl195 wl196 wl197 wl198 wl199 wl200 wl201 wl202 wl203 wl204 wl205 wl206 wl207
+ wl208 wl209 wl210 wl211 wl212 wl213 wl214 wl215 wl216 wl217 wl218 wl219 wl220 wl221 wl222 wl223
+ wl224 wl225 wl226 wl227 wl228 wl229 wl230 wl231 wl232 wl233 wl234 wl235 wl236 wl237 wl238 wl239
+ wl240 wl241 wl242 wl243 wl244 wl245 wl246 wl247 wl248 wl249 wl250 wl251 wl252 wl253 wl254 wl255
+ sl0 sl1 sl2 sl3 sl4 sl5 sl6 sl7 sl8 sl9 sl10 sl11 sl12 sl13 sl14 sl15
+ sl16 sl17 sl18 sl19 sl20 sl21 sl22 sl23 sl24 sl25 sl26 sl27 sl28 sl29 sl30 sl31
+ sl32 sl33 sl34 sl35 sl36 sl37 sl38 sl39 sl40 sl41 sl42 sl43 sl44 sl45 sl46 sl47
+ sl48 sl49 sl50 sl51 sl52 sl53 sl54 sl55 sl56 sl57 sl58 sl59 sl60 sl61 sl62 sl63 gnd x1T1R_256x64

.ends


.subckt top_lrs vdd v1v8 gnd vrefh vrefl vref vrefwl vcm iref vtop vbot clk
* MUX for select row and col
+ mux_row.d0 mux_row.d1 mux_row.d2 mux_row.d3 mux_row.d4
+ mux_col.d0 mux_col.d1 mux_col.d2 mux_col.d3 mux_col.d4
* DAC control signals (BL/WL/SL)
+ dac_bl0.d0 dac_bl0.d1 dac_bl0.d2 dac_bl0.d3
+ dac_bl1.d0 dac_bl1.d1 dac_bl1.d2 dac_bl1.d3
+ dac_wl0.d0 dac_wl0.d1 dac_wl0.d2 dac_wl0.d3
+ dac_wl1.d0 dac_wl1.d1 dac_wl1.d2 dac_wl1.d3
+ dac_wl2.d0 dac_wl2.d1 dac_wl2.d2 dac_wl2.d3
+ dac_wl3.d0 dac_wl3.d1 dac_wl3.d2 dac_wl3.d3
+ dac_wl4.d0 dac_wl4.d1 dac_wl4.d2 dac_wl4.d3
+ dac_wl5.d0 dac_wl5.d1 dac_wl5.d2 dac_wl5.d3
+ dac_wl6.d0 dac_wl6.d1 dac_wl6.d2 dac_wl6.d3
+ dac_wl7.d0 dac_wl7.d1 dac_wl7.d2 dac_wl7.d3
+ dac_sl0.d0 dac_sl1.d0
* READ/WRITE control
+ rw
* ADC outputs
+ adc0.out0 adc0.out1 adc0.out2 adc1.out0 adc1.out1 adc1.out2

XMUX_WL0 vdd gnd vdd mux_row.d0 mux_row.d1 mux_row.d2 mux_row.d3 mux_row.d4 vout_wl0.out wl0 wl1 wl2 wl3 wl4 wl5 wl6 wl7 wl8 wl9 wl10 wl11 wl12 wl13 wl14 wl15 wl16 wl17 wl18 wl19 wl20 wl21 wl22 wl23 wl24 wl25 wl26 wl27 wl28 wl29 wl30 wl31 5bit_bimux
XMUX_WL1 vdd gnd vdd mux_row.d0 mux_row.d1 mux_row.d2 mux_row.d3 mux_row.d4 vout_wl1.out wl32 wl33 wl34 wl35 wl36 wl37 wl38 wl39 wl40 wl41 wl42 wl43 wl44 wl45 wl46 wl47 wl48 wl49 wl50 wl51 wl52 wl53 wl54 wl55 wl56 wl57 wl58 wl59 wl60 wl61 wl62 wl63 5bit_bimux
XMUX_WL2 vdd gnd vdd mux_row.d0 mux_row.d1 mux_row.d2 mux_row.d3 mux_row.d4 vout_wl2.out wl64 wl65 wl66 wl67 wl68 wl69 wl70 wl71 wl72 wl73 wl74 wl75 wl76 wl77 wl78 wl79 wl80 wl81 wl82 wl83 wl84 wl85 wl86 wl87 wl88 wl89 wl90 wl91 wl92 wl93 wl94 wl95 5bit_bimux
XMUX_WL3 vdd gnd vdd mux_row.d0 mux_row.d1 mux_row.d2 mux_row.d3 mux_row.d4 vout_wl3.out wl96 wl97 wl98 wl99 wl100 wl101 wl102 wl103 wl104 wl105 wl106 wl107 wl108 wl109 wl110 wl111 wl112 wl113 wl114 wl115 wl116 wl117 wl118 wl119 wl120 wl121 wl122 wl123 wl124 wl125 wl126 wl127 5bit_bimux
XMUX_WL4 vdd gnd vdd mux_row.d0 mux_row.d1 mux_row.d2 mux_row.d3 mux_row.d4 vout_wl4.out wl128 wl129 wl130 wl131 wl132 wl133 wl134 wl135 wl136 wl137 wl138 wl139 wl140 wl141 wl142 wl143 wl144 wl145 wl146 wl147 wl148 wl149 wl150 wl151 wl152 wl153 wl154 wl155 wl156 wl157 wl158 wl159 5bit_bimux
XMUX_WL5 vdd gnd vdd mux_row.d0 mux_row.d1 mux_row.d2 mux_row.d3 mux_row.d4 vout_wl5.out wl160 wl161 wl162 wl163 wl164 wl165 wl166 wl167 wl168 wl169 wl170 wl171 wl172 wl173 wl174 wl175 wl176 wl177 wl178 wl179 wl180 wl181 wl182 wl183 wl184 wl185 wl186 wl187 wl188 wl189 wl190 wl191 5bit_bimux
XMUX_WL6 vdd gnd vdd mux_row.d0 mux_row.d1 mux_row.d2 mux_row.d3 mux_row.d4 vout_wl6.out wl192 wl193 wl194 wl195 wl196 wl197 wl198 wl199 wl200 wl201 wl202 wl203 wl204 wl205 wl206 wl207 wl208 wl209 wl210 wl211 wl212 wl213 wl214 wl215 wl216 wl217 wl218 wl219 wl220 wl221 wl222 wl223 5bit_bimux
XMUX_WL7 vdd gnd vdd mux_row.d0 mux_row.d1 mux_row.d2 mux_row.d3 mux_row.d4 vout_wl7.out wl224 wl225 wl226 wl227 wl228 wl229 wl230 wl231 wl232 wl233 wl234 wl235 wl236 wl237 wl238 wl239 wl240 wl241 wl242 wl243 wl244 wl245 wl246 wl247 wl248 wl249 wl250 wl251 wl252 wl253 wl254 wl255 5bit_bimux

XMUX_BL0 vdd gnd vdd mux_col.d0 mux_col.d1 mux_col.d2 mux_col.d3 mux_col.d4 vout_bl0.out bl0 bl1 bl2 bl3 bl4 bl5 bl6 bl7 bl8 bl9 bl10 bl11 bl12 bl13 bl14 bl15 bl16 bl17 bl18 bl19 bl20 bl21 bl22 bl23 bl24 bl25 bl26 bl27 bl28 bl29 bl30 bl31 5bit_bimux
XMUX_BL1 vdd gnd vdd mux_col.d0 mux_col.d1 mux_col.d2 mux_col.d3 mux_col.d4 vout_bl1.out bl32 bl33 bl34 bl35 bl36 bl37 bl38 bl39 bl40 bl41 bl42 bl43 bl44 bl45 bl46 bl47 bl48 bl49 bl50 bl51 bl52 bl53 bl54 bl55 bl56 bl57 bl58 bl59 bl60 bl61 bl62 bl63 5bit_bimux

XMUX_SL0 vdd gnd vdd mux_col.d0 mux_col.d1 mux_col.d2 mux_col.d3 mux_col.d4 sl_net0 sl0 sl1 sl2 sl3 sl4 sl5 sl6 sl7 sl8 sl9 sl10 sl11 sl12 sl13 sl14 sl15 sl16 sl17 sl18 sl19 sl20 sl21 sl22 sl23 sl24 sl25 sl26 sl27 sl28 sl29 sl30 sl31 5bit_bimux
XMUX_SL1 vdd gnd vdd mux_col.d0 mux_col.d1 mux_col.d2 mux_col.d3 mux_col.d4 sl_net1 sl32 sl33 sl34 sl35 sl36 sl37 sl38 sl39 sl40 sl41 sl42 sl43 sl44 sl45 sl46 sl47 sl48 sl49 sl50 sl51 sl52 sl53 sl54 sl55 sl56 sl57 sl58 sl59 sl60 sl61 sl62 sl63 5bit_bimux

* adc0_in <== ADC part
XSW0 vdd gnd vdd rw sl_net0 adc0_in vout_sl0.out sw_bidir
XSW1 vdd gnd vdd rw sl_net1 adc1_in vout_sl1.out sw_bidir

* net5, net6(ref) are floating
XTIA0 v1v8 gnd float1 adc0_in vcm in0 iref TIA
XTIA1 v1v8 gnd float2 adc1_in vcm in1 iref TIA
* x1 vdd GND float1 sl0  vcm in iref TIA
XADC0 vdd vref_adc Vtop Vbot in0 adc0.tmp0 adc0.tmp1 adc0.tmp2 adc0.tmp3 adc0.tmp4 adc0.tmp5 adc0.tmp6 adc0.tmp7 gnd flash_adc_3bit
XADC1 vdd vref_adc Vtop Vbot in1 adc1.tmp0 adc1.tmp1 adc1.tmp2 adc1.tmp3 adc1.tmp4 adc1.tmp5 adc1.tmp6 adc1.tmp7 gnd flash_adc_3bit

XENCODER0 clk adc0.tmp7 adc0.tmp6 adc0.tmp5 adc0.tmp4 adc0.tmp3 adc0.tmp2 adc0.tmp1 adc0.tmp0 
+ adc0.r0 adc0.r1 adc0.r2 adc0.r3 adc0.r4 adc0.r5 adc0.r6 adc0.r7 adc0.out0 adc0.out1 adc0.out2 encoder
XENCODER1 clk adc1.tmp7 adc1.tmp6 adc1.tmp5 adc1.tmp4 adc1.tmp3 adc1.tmp2 adc1.tmp1 adc1.tmp0 
+ adc1.r0 adc1.r1 adc1.r2 adc1.r3 adc1.r4 adc1.r5 adc1.r6 adc1.r7 adc1.out0 adc1.out1 adc1.out2 encoder

* XC0 in0 gnd sky130_fd_pr__cap_mim_m3_1 W=10 L=10 MF=1 m=1
* XC1 in1 gnd sky130_fd_pr__cap_mim_m3_1 W=10 L=10 MF=1 m=1

XDAC_WL0 vdd gnd vrefh vrefl dac_wl0.d0 dac_wl0.d1 dac_wl0.d2 dac_wl0.d3 vout_wl0.in dac_wl
XDAC_WL1 vdd gnd vrefh vrefl dac_wl1.d0 dac_wl1.d1 dac_wl1.d2 dac_wl1.d3 vout_wl1.in dac_wl
XDAC_WL2 vdd gnd vrefh vrefl dac_wl2.d0 dac_wl2.d1 dac_wl2.d2 dac_wl2.d3 vout_wl2.in dac_wl
XDAC_WL3 vdd gnd vrefh vrefl dac_wl3.d0 dac_wl3.d1 dac_wl3.d2 dac_wl3.d3 vout_wl3.in dac_wl
XDAC_WL4 vdd gnd vrefh vrefl dac_wl4.d0 dac_wl4.d1 dac_wl4.d2 dac_wl4.d3 vout_wl4.in dac_wl
XDAC_WL5 vdd gnd vrefh vrefl dac_wl5.d0 dac_wl5.d1 dac_wl5.d2 dac_wl5.d3 vout_wl5.in dac_wl
XDAC_WL6 vdd gnd vrefh vrefl dac_wl6.d0 dac_wl6.d1 dac_wl6.d2 dac_wl6.d3 vout_wl6.in dac_wl
XDAC_WL7 vdd gnd vrefh vrefl dac_wl7.d0 dac_wl7.d1 dac_wl7.d2 dac_wl7.d3 vout_wl7.in dac_wl

XDAC_SL0 vdd gnd vrefh vrefl dac_sl0.d0 vout_sl0.in dac_sl
XDAC_SL1 vdd gnd vrefh vrefl dac_sl1.d0 vout_sl1.in dac_sl
 
XDAC_BL0 vdd gnd vrefh vrefl dac_bl0.d0 dac_bl0.d1 dac_bl0.d2 dac_bl0.d3 vout_bl0.in dac_bl
XDAC_BL1 vdd gnd vrefh vrefl dac_bl1.d0 dac_bl1.d1 dac_bl1.d2 dac_bl1.d3 vout_bl1.in dac_bl


XOPAMP_WL0 vdd gnd vrefwl vout_wl0.in vout_wl0.out vout_wl0.out opamp
XOPAMP_WL1 vdd gnd vrefwl vout_wl1.in vout_wl1.out vout_wl1.out opamp
XOPAMP_WL2 vdd gnd vrefwl vout_wl2.in vout_wl2.out vout_wl2.out opamp
XOPAMP_WL3 vdd gnd vrefwl vout_wl3.in vout_wl3.out vout_wl3.out opamp
XOPAMP_WL4 vdd gnd vrefwl vout_wl4.in vout_wl4.out vout_wl4.out opamp
XOPAMP_WL5 vdd gnd vrefwl vout_wl5.in vout_wl5.out vout_wl5.out opamp
XOPAMP_WL6 vdd gnd vrefwl vout_wl6.in vout_wl6.out vout_wl6.out opamp
XOPAMP_WL7 vdd gnd vrefwl vout_wl7.in vout_wl7.out vout_wl7.out opamp

XOPAMP_BL0 vdd gnd vref vout_bl0.in vout_bl0.out vout_bl0.out opamp
XOPAMP_BL1 vdd gnd vref vout_bl1.in vout_bl1.out vout_bl1.out opamp

XOPAMP_SL0 vdd gnd vref vout_sl0.in vout_sl0.out vout_sl0.out opamp
XOPAMP_SL1 vdd gnd vref vout_sl1.in vout_sl1.out vout_sl1.out opamp

XBAR bl0 bl1 bl2 bl3 bl4 bl5 bl6 bl7 bl8 bl9 bl10 bl11 bl12 bl13 bl14 bl15 
+ bl16 bl17 bl18 bl19 bl20 bl21 bl22 bl23 bl24 bl25 bl26 bl27 bl28 bl29 bl30 bl31
+ bl32 bl33 bl34 bl35 bl36 bl37 bl38 bl39 bl40 bl41 bl42 bl43 bl44 bl45 bl46 bl47 
+ bl48 bl49 bl50 bl51 bl52 bl53 bl54 bl55 bl56 bl57 bl58 bl59 bl60 bl61 bl62 bl63 
+ wl0 wl1 wl2 wl3 wl4 wl5 wl6 wl7 wl8 wl9 wl10 wl11 wl12 wl13 wl14 wl15 
+ wl16 wl17 wl18 wl19 wl20 wl21 wl22 wl23 wl24 wl25 wl26 wl27 wl28 wl29 wl30 wl31 
+ wl32 wl33 wl34 wl35 wl36 wl37 wl38 wl39 wl40 wl41 wl42 wl43 wl44 wl45 wl46 wl47 
+ wl48 wl49 wl50 wl51 wl52 wl53 wl54 wl55 wl56 wl57 wl58 wl59 wl60 wl61 wl62 wl63 
+ wl64 wl65 wl66 wl67 wl68 wl69 wl70 wl71 wl72 wl73 wl74 wl75 wl76 wl77 wl78 wl79 
+ wl80 wl81 wl82 wl83 wl84 wl85 wl86 wl87 wl88 wl89 wl90 wl91 wl92 wl93 wl94 wl95 
+ wl96 wl97 wl98 wl99 wl100 wl101 wl102 wl103 wl104 wl105 wl106 wl107 wl108 wl109 wl110 wl111 
+ wl112 wl113 wl114 wl115 wl116 wl117 wl118 wl119 wl120 wl121 wl122 wl123 wl124 wl125 wl126 wl127
+ wl128 wl129 wl130 wl131 wl132 wl133 wl134 wl135 wl136 wl137 wl138 wl139 wl140 wl141 wl142 wl143
+ wl144 wl145 wl146 wl147 wl148 wl149 wl150 wl151 wl152 wl153 wl154 wl155 wl156 wl157 wl158 wl159
+ wl160 wl161 wl162 wl163 wl164 wl165 wl166 wl167 wl168 wl169 wl170 wl171 wl172 wl173 wl174 wl175
+ wl176 wl177 wl178 wl179 wl180 wl181 wl182 wl183 wl184 wl185 wl186 wl187 wl188 wl189 wl190 wl191
+ wl192 wl193 wl194 wl195 wl196 wl197 wl198 wl199 wl200 wl201 wl202 wl203 wl204 wl205 wl206 wl207
+ wl208 wl209 wl210 wl211 wl212 wl213 wl214 wl215 wl216 wl217 wl218 wl219 wl220 wl221 wl222 wl223
+ wl224 wl225 wl226 wl227 wl228 wl229 wl230 wl231 wl232 wl233 wl234 wl235 wl236 wl237 wl238 wl239
+ wl240 wl241 wl242 wl243 wl244 wl245 wl246 wl247 wl248 wl249 wl250 wl251 wl252 wl253 wl254 wl255
+ sl0 sl1 sl2 sl3 sl4 sl5 sl6 sl7 sl8 sl9 sl10 sl11 sl12 sl13 sl14 sl15
+ sl16 sl17 sl18 sl19 sl20 sl21 sl22 sl23 sl24 sl25 sl26 sl27 sl28 sl29 sl30 sl31
+ sl32 sl33 sl34 sl35 sl36 sl37 sl38 sl39 sl40 sl41 sl42 sl43 sl44 sl45 sl46 sl47
+ sl48 sl49 sl50 sl51 sl52 sl53 sl54 sl55 sl56 sl57 sl58 sl59 sl60 sl61 sl62 sl63 gnd x1T1R_256x64_lrs

.ends


.GLOBAL GND
.end

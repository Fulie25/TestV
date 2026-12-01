# Questa / ModelSim (Intel FPGA Edition). Jalankan dari ROOT repo:
#   1) Questa: File > Change Directory > pilih folder root repo
#   2) Di jendela Transcript ketik:  do sim/sim_questa.do
vlib work
vlog rtl/dff_hc74.v rtl/counter2bit.v rtl/decoder_tens.v rtl/decoder_ones.v rtl/fp_top.v tb/tb_fp_top.v
vsim -voptargs=+acc work.tb_fp_top
add wave -radix binary /tb_fp_top/clk /tb_fp_top/clr_n /tb_fp_top/s1 /tb_fp_top/s0
add wave -radix binary /tb_fp_top/seg_tens /tb_fp_top/seg_ones
run -all
wave zoom full

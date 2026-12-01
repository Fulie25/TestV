# Pemakaian:  make sim | make synth | make all | make clean
RTL = rtl/dff_hc74.v rtl/counter2bit.v rtl/decoder_tens.v rtl/decoder_ones.v rtl/fp_top.v

.PHONY: all sim synth wave clean
all: sim synth

sim:      ## simulasi testbench (Icarus Verilog)
	bash sim/run_iverilog.sh

synth:    ## sintesis RTL + diagram (Yosys + Graphviz)
	bash synthesis/run_yosys.sh

wave:     ## buka waveform di GTKWave
	gtkwave sim/output/tb_fp_top.vcd

clean:
	rm -f sim/output/*.vcd sim/output/sim_* sim/output/*.txt

IVERILOG ?= iverilog
VVP ?= vvp
YOSYS ?= yosys
.PHONY: test synth clean
test:
	mkdir -p build
	$(IVERILOG) -g2012 -s tb_apb4 -Ptb_apb4.WAIT_STATES=0 -o build/apb0 rtl/apb4_regs.sv tb/tb_apb4.sv
	$(VVP) build/apb0
	$(IVERILOG) -g2012 -s tb_apb4 -Ptb_apb4.WAIT_STATES=2 -o build/apb2 rtl/apb4_regs.sv tb/tb_apb4.sv
	$(VVP) build/apb2
synth:
	mkdir -p build
	$(YOSYS) -p 'read_verilog -sv rtl/apb4_regs.sv; synth -top apb4_regs; check; stat; write_json build/apb4.json'
clean:
	rm -rf build

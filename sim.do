# Run from repository root in ModelSim/Questa.
file mkdir build
vlib work
vlog -sv rtl/apb4_regs.sv tb/tb_apb4.sv
vsim work.tb_apb4
add wave -r /*
run -all

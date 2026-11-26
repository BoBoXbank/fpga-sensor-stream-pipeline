transcript on

if {[file exists work]} {
    vdel -all
}
vlib work
vlog rtl/output_packetizer.v testbench/output_packetizer_tb.v
vsim -c work.output_packetizer_tb
vcd file simulation/output_packetizer.vcd
vcd add -r /output_packetizer_tb/*
run -all
vcd flush
quit -f

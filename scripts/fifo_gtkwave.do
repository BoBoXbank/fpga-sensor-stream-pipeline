transcript on

if {[file exists work]} {
    vdel -all
}
vlib work
vlog rtl/fifo_buffer.v testbench/fifo_buffer_tb.v
vsim -c work.fifo_buffer_tb
vcd file simulation/fifo_buffer.vcd
vcd add -r /fifo_buffer_tb/*
run -all
quit -f

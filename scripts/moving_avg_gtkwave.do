transcript on

if {[file exists work]} {
    vdel -all
}
vlib work
vlog rtl/moving_avg.v testbench/moving_avg_tb.v
vsim -c work.moving_avg_tb
vcd file simulation/moving_avg.vcd
vcd add -r /moving_avg_tb/*
run -all
vcd flush
quit -f

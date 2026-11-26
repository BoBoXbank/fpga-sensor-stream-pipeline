transcript on

if {[file exists work]} {
    vdel -all
}
vlib work
vlog rtl/minmax_tracker.v testbench/minmax_tracker_tb.v
vsim -c work.minmax_tracker_tb
vcd file simulation/minmax_tracker.vcd
vcd add -r /minmax_tracker_tb/*
run -all
vcd flush
quit -f

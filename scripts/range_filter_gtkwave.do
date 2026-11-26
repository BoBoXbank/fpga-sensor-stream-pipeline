transcript on

set project_root [file normalize [pwd]]
cd $project_root

if {[file exists work]} {
    vdel -all
}
vlib work
vlog rtl/range_filter.v testbench/range_filter_tb.v
vsim -c work.range_filter_tb
vcd file simulation/range_filter.vcd
vcd add -r /range_filter_tb/*
run -all
vcd flush
quit -f

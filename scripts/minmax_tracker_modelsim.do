transcript on

if {[file exists work]} {
    vdel -all
}
vlib work
vlog rtl/minmax_tracker.v testbench/minmax_tracker_tb.v
vsim -gui work.minmax_tracker_tb +GUI

view wave
add wave -divider {Testbench}
add wave /minmax_tracker_tb/clk
add wave /minmax_tracker_tb/rst_n
add wave /minmax_tracker_tb/in_valid
add wave -radix unsigned /minmax_tracker_tb/in_data
add wave -divider {MinMax Outputs}
add wave -radix unsigned /minmax_tracker_tb/min_data
add wave -radix unsigned /minmax_tracker_tb/max_data

run -all
wave zoom full

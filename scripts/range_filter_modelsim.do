transcript on

if {[file exists work]} {
    vdel -all
}
vlib work
vlog rtl/range_filter.v testbench/range_filter_tb.v
vsim -gui work.range_filter_tb +GUI

view wave
add wave -divider {Testbench}
add wave /range_filter_tb/clk
add wave /range_filter_tb/rst_n
add wave /range_filter_tb/in_valid
add wave -radix unsigned /range_filter_tb/in_data
add wave /range_filter_tb/out_valid
add wave -radix unsigned /range_filter_tb/out_data
add wave -divider {Range Filter Internal}
add wave /range_filter_tb/dut/in_range

run -all
wave zoom full

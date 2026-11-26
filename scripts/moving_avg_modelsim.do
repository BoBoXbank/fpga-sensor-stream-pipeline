transcript on

if {[file exists work]} {
    vdel -all
}
vlib work
vlog rtl/moving_avg.v testbench/moving_avg_tb.v
vsim -gui work.moving_avg_tb +GUI

view wave
add wave -divider {Testbench}
add wave /moving_avg_tb/clk
add wave /moving_avg_tb/rst_n
add wave /moving_avg_tb/in_valid
add wave -radix unsigned /moving_avg_tb/in_data
add wave /moving_avg_tb/avg_valid
add wave -radix unsigned /moving_avg_tb/avg_data
add wave -divider {Moving Average Internal}
add wave -radix unsigned /moving_avg_tb/dut/window
add wave -radix unsigned /moving_avg_tb/dut/write_ptr
add wave -radix unsigned /moving_avg_tb/dut/fill_count
add wave -radix unsigned /moving_avg_tb/dut/sum

run -all
wave zoom full

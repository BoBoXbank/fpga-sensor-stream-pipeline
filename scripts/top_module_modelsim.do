transcript on

if {[file exists work]} {
    vdel -all
}
vlib work
vlog rtl/fifo_buffer.v rtl/range_filter.v rtl/moving_avg.v rtl/minmax_tracker.v rtl/threshold_alarm.v rtl/output_packetizer.v rtl/top_module.v testbench/top_module_tb.v
vsim -gui work.top_module_tb +GUI

view wave
add wave /top_module_tb/clk
add wave /top_module_tb/rst_n
add wave -radix unsigned /top_module_tb/in_data
add wave /top_module_tb/in_valid
add wave /top_module_tb/in_ready
add wave /top_module_tb/out_valid
add wave -radix unsigned /top_module_tb/out_avg
add wave -radix unsigned /top_module_tb/out_min
add wave -radix unsigned /top_module_tb/out_max
add wave /top_module_tb/out_alarm
add wave /top_module_tb/alarm_clear

run -all
wave zoom full

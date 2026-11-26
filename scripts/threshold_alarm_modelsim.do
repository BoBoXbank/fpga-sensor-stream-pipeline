transcript on

if {[file exists work]} {
    vdel -all
}
vlib work
vlog rtl/threshold_alarm.v testbench/threshold_alarm_tb.v
vsim -gui work.threshold_alarm_tb +GUI

view wave
add wave -divider {Testbench}
add wave /threshold_alarm_tb/clk
add wave /threshold_alarm_tb/rst_n
add wave /threshold_alarm_tb/avg_valid
add wave -radix unsigned /threshold_alarm_tb/avg_data
add wave /threshold_alarm_tb/clear
add wave -divider {Alarm Outputs}
add wave /threshold_alarm_tb/alarm
add wave /threshold_alarm_tb/alarm_live
add wave /threshold_alarm_tb/dut/threshold_exceeded

run -all
wave zoom full

transcript on

if {[file exists work]} {
    vdel -all
}
vlib work
vlog rtl/output_packetizer.v testbench/output_packetizer_tb.v
vsim -gui work.output_packetizer_tb +GUI

view wave
add wave -divider {Packet Inputs}
add wave /output_packetizer_tb/clk
add wave /output_packetizer_tb/rst_n
add wave /output_packetizer_tb/avg_valid
add wave -radix unsigned /output_packetizer_tb/avg_data
add wave -radix unsigned /output_packetizer_tb/min_data
add wave -radix unsigned /output_packetizer_tb/max_data
add wave /output_packetizer_tb/alarm_in
add wave -divider {Packet Outputs}
add wave /output_packetizer_tb/out_valid
add wave -radix unsigned /output_packetizer_tb/out_avg
add wave -radix unsigned /output_packetizer_tb/out_min
add wave -radix unsigned /output_packetizer_tb/out_max
add wave /output_packetizer_tb/out_alarm

run -all
wave zoom full

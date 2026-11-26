transcript on

set project_root [file normalize [file join [pwd] .]]
cd $project_root

if {[file exists work]} {
    vdel -all
}
vlib work
vlog rtl/fifo_buffer.v testbench/fifo_buffer_tb.v
vsim -gui work.fifo_buffer_tb +GUI

view wave
add wave -divider {Testbench}
add wave /fifo_buffer_tb/clk
add wave /fifo_buffer_tb/rst_n
add wave /fifo_buffer_tb/wr_valid
add wave -radix unsigned /fifo_buffer_tb/wr_data
add wave /fifo_buffer_tb/rd_ready
add wave /fifo_buffer_tb/rd_valid
add wave -radix unsigned /fifo_buffer_tb/rd_data
add wave /fifo_buffer_tb/empty
add wave /fifo_buffer_tb/full
add wave -divider {FIFO Internal}
add wave -radix unsigned /fifo_buffer_tb/dut/wr_ptr
add wave -radix unsigned /fifo_buffer_tb/dut/rd_ptr
add wave /fifo_buffer_tb/dut/push
add wave /fifo_buffer_tb/dut/pop

run -all
wave zoom full

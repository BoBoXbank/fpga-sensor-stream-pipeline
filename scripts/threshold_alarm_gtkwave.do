transcript on

if {[file exists work]} {
    vdel -all
}
vlib work
vlog rtl/threshold_alarm.v testbench/threshold_alarm_tb.v
vsim -c work.threshold_alarm_tb
vcd file simulation/threshold_alarm.vcd
vcd add -r /threshold_alarm_tb/*
run -all
vcd flush
quit -f

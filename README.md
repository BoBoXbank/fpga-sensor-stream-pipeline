# Streaming Sensor-Data Pipeline in Verilog

A hardware pipeline that processes a stream of 8-bit sensor samples: it buffers the input, drops out-of-range readings, computes a moving average, tracks the minimum and maximum, and raises a latched alarm when the average crosses a threshold. Every module has a self-checking testbench, and one script runs the full regression.

Course assignment: *03603473 Digital Circuit Design with VHDL*, Computer Engineering and Informatics, Kasetsart University Sriracha Campus. Individual work.

---

## Problem & Objective

Raw sensor data on a production line is noisy: there are invalid readings (disconnected or saturated sensors), short spikes, and bursts that arrive faster than the consumer reads them. The objective is to clean and summarize that data in hardware, cycle by cycle, before it reaches software:

- Accept samples with a `valid`/`ready` handshake and absorb bursts.
- Reject readings outside the valid sensor range.
- Smooth the signal and report average, minimum and maximum together.
- Raise an alarm on a sustained high average (not on a single spike), and keep it latched until an operator clears it.

## System Architecture

```mermaid
flowchart LR
    IN[in_data 8b<br/>in_valid] --> FIFO[fifo_buffer<br/>depth 8]
    FIFO -- in_ready = !full --> IN
    FIFO --> RF[range_filter<br/>keep 10..245]
    RF --> MA[moving_avg<br/>window 4]
    RF --> MM[minmax_tracker<br/>running min / max]
    MA --> TA[threshold_alarm<br/>avg > 200, latched]
    CLR[alarm_clear] --> TA
    MA --> PK[output_packetizer]
    MM --> PK
    TA -- alarm_live --> PK
    PK --> OUT[out_valid<br/>out_avg / out_min / out_max<br/>out_alarm]
```

| Module | Function | Parameters (default) |
|---|---|---|
| `fifo_buffer` | Circular buffer with extra pointer bit for full/empty detection; `in_ready` is deasserted when full | `DATA_WIDTH=8`, `DEPTH=8` |
| `range_filter` | Passes a sample only if `MIN_VALUE ≤ x ≤ MAX_VALUE` | `MIN_VALUE=10`, `MAX_VALUE=245` |
| `moving_avg` | Running sum over a circular window; subtracts the oldest sample when the window is full | `WINDOW_SIZE=4` |
| `minmax_tracker` | Running minimum and maximum of valid samples | — |
| `threshold_alarm` | Sets `alarm` when the average exceeds the threshold; stays set until `clear` | `THRESHOLD=200` |
| `output_packetizer` | Registers avg/min/max/alarm together into one output packet with `out_valid` | — |

## Engineering Decisions

| Decision | Reason |
|---|---|
| **FIFO with an extra pointer bit** | Distinguishes full from empty without a separate counter: equal pointers = empty, equal address bits with different MSB = full. |
| **Filter before the average** | An out-of-range reading (for example a disconnected sensor reading 0 or 255) would pull the average and min/max off; it is dropped before any statistic sees it. |
| **Moving average instead of raw value for the alarm** | A single spike (for example one sample of 220) does not trip the alarm; the average has to stay high. In the integration test, the alarm fires only at packet 8, when the 4-sample average reaches 220. |
| **Running sum, not re-adding the window** | Each new sample costs one add and one subtract, independent of window size. During the first samples the average divides by the number of samples received so far, so the output is valid from the first sample. |
| **Latched alarm + `alarm_live`** | `alarm` stays set after the average drops (an operator must acknowledge with `clear`); `alarm_live` also shows the current-cycle condition so the packet that crosses the threshold already carries the alarm. |
| **One registered output packet** | avg, min, max and alarm are captured in the same cycle, so the consumer never reads a mix of old and new values. |

**Known limits:** `moving_avg` uses a 3-bit fill counter, so `WINDOW_SIZE` must be ≤ 7, and it uses a general divider while the window fills; a power-of-two window with a shift would use less logic. Verified in RTL simulation only (not synthesized to a board).

### Verification results

From `simulation/transcript_all.txt` (ModelSim-Altera 10.1d):

| Testbench | Checks | Result |
|---|---|---|
| fifo_buffer_tb | 4 (order, no repeat when empty) | PASS |
| range_filter_tb | 3 (below, inside, above range) | PASS |
| moving_avg_tb | 5 (window filling and sliding) | PASS |
| minmax_tracker_tb | 5 | PASS |
| threshold_alarm_tb | 9 (below threshold, latch, hold, clear) | PASS |
| output_packetizer_tb | 2 (packet capture, hold while idle) | PASS |
| top_module_tb | 8 packets end to end | PASS |

Integration test input `40, 60, 80, 100, 220, 220, 220, 220`:

| Packet | avg | min | max | alarm |
|---|---|---|---|---|
| 1 | 40 | 40 | 40 | 0 |
| 4 | 70 | 40 | 100 | 0 |
| 5 | 115 | 40 | 220 | 0 |
| 7 | 190 | 40 | 220 | 0 |
| 8 | 220 | 40 | 220 | **1** |

## Quick Start

Requirements: ModelSim-Altera (`vsim`, `vlog`, `vlib` on PATH), Windows PowerShell.

Run every testbench:

```powershell
powershell -ExecutionPolicy Bypass -File scripts\run_all_batch.ps1
```

Expected last line: `==> REGRESSION: ALL TESTBENCHES PASSED`. The log is written to `simulation\transcript_all.txt`.

Open one module in the ModelSim GUI with waveforms:

```powershell
powershell -ExecutionPolicy Bypass -File scripts\run_top_module_modelsim.ps1
powershell -ExecutionPolicy Bypass -File scripts\run_moving_avg_modelsim.ps1
```

`run_<module>_gtkwave.ps1` dumps a VCD and opens it in GTKWave instead.

## Repository layout

```
rtl/          fifo_buffer.v range_filter.v moving_avg.v minmax_tracker.v threshold_alarm.v output_packetizer.v top_module.v
testbench/    <module>_tb.v — self-checking testbench per module + top_module_tb.v
scripts/      run_all_batch.ps1, run_<module>_{modelsim,gtkwave}.ps1 + .do files
simulation/   transcript_all.txt (latest regression run)
```

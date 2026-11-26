module top_module (
    input  wire       clk,
    input  wire       rst_n,
    input  wire [7:0] in_data,
    input  wire       in_valid,
    output wire       in_ready,
    output wire       out_valid,
    output wire [7:0] out_avg,
    output wire [7:0] out_min,
    output wire [7:0] out_max,
    output wire       out_alarm,
    input  wire       alarm_clear
);

    wire       fifo_full;
    wire       fifo_empty;
    wire       fifo_rd_valid;
    wire [7:0] fifo_rd_data;

    wire       filtered_valid;
    wire [7:0] filtered_data;

    wire       avg_valid;
    wire [7:0] avg_data;

    wire [7:0] min_data;
    wire [7:0] max_data;

    wire       alarm;
    wire       alarm_live;

    assign in_ready = !fifo_full;

    fifo_buffer fifo_inst (
        .clk(clk),
        .rst_n(rst_n),
        .wr_valid(in_valid),
        .wr_data(in_data),
        .full(fifo_full),
        .rd_ready(1'b1),
        .rd_valid(fifo_rd_valid),
        .rd_data(fifo_rd_data),
        .empty(fifo_empty)
    );

    range_filter range_filter_inst (
        .clk(clk),
        .rst_n(rst_n),
        .in_valid(fifo_rd_valid),
        .in_data(fifo_rd_data),
        .out_valid(filtered_valid),
        .out_data(filtered_data)
    );

    moving_avg moving_avg_inst (
        .clk(clk),
        .rst_n(rst_n),
        .in_valid(filtered_valid),
        .in_data(filtered_data),
        .avg_valid(avg_valid),
        .avg_data(avg_data)
    );

    minmax_tracker minmax_tracker_inst (
        .clk(clk),
        .rst_n(rst_n),
        .in_valid(filtered_valid),
        .in_data(filtered_data),
        .min_data(min_data),
        .max_data(max_data)
    );

    threshold_alarm threshold_alarm_inst (
        .clk(clk),
        .rst_n(rst_n),
        .avg_valid(avg_valid),
        .avg_data(avg_data),
        .clear(alarm_clear),
        .alarm(alarm),
        .alarm_live(alarm_live)
    );

    output_packetizer output_packetizer_inst (
        .clk(clk),
        .rst_n(rst_n),
        .avg_valid(avg_valid),
        .avg_data(avg_data),
        .min_data(min_data),
        .max_data(max_data),
        .alarm_in(alarm_live),
        .out_valid(out_valid),
        .out_avg(out_avg),
        .out_min(out_min),
        .out_max(out_max),
        .out_alarm(out_alarm)
    );

endmodule

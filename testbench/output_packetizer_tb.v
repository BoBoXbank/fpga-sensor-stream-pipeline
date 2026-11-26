`timescale 1ns/1ps

module output_packetizer_tb;

    reg clk;
    reg rst_n;
    reg avg_valid;
    reg [7:0] avg_data;
    reg [7:0] min_data;
    reg [7:0] max_data;
    reg alarm_in;
    wire out_valid;
    wire [7:0] out_avg;
    wire [7:0] out_min;
    wire [7:0] out_max;
    wire out_alarm;

    integer error_count;

    output_packetizer dut (
        .clk(clk),
        .rst_n(rst_n),
        .avg_valid(avg_valid),
        .avg_data(avg_data),
        .min_data(min_data),
        .max_data(max_data),
        .alarm_in(alarm_in),
        .out_valid(out_valid),
        .out_avg(out_avg),
        .out_min(out_min),
        .out_max(out_max),
        .out_alarm(out_alarm)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 1'b0;
        rst_n = 1'b0;
        avg_valid = 1'b0;
        avg_data = 8'd0;
        min_data = 8'd0;
        max_data = 8'd0;
        alarm_in = 1'b0;
        error_count = 0;

        repeat (2) @(posedge clk);
        @(negedge clk);
        rst_n = 1'b1;

        @(negedge clk);
        avg_valid = 1'b1;
        avg_data = 8'd220;
        min_data = 8'd40;
        max_data = 8'd220;
        alarm_in = 1'b1;

        @(posedge clk);
        #1;
        if (out_valid !== 1'b1) begin
            $display("FAIL: expected out_valid=1");
            error_count = error_count + 1;
        end else if ((out_avg !== 8'd220) ||
                     (out_min !== 8'd40) ||
                     (out_max !== 8'd220) ||
                     (out_alarm !== 1'b1)) begin
            $display("FAIL: packet mismatch avg=%0d min=%0d max=%0d alarm=%b",
                     out_avg, out_min, out_max, out_alarm);
            error_count = error_count + 1;
        end else begin
            $display("PASS: packet avg=%0d min=%0d max=%0d alarm=%b",
                     out_avg, out_min, out_max, out_alarm);
        end

        @(negedge clk);
        avg_valid = 1'b0;
        avg_data = 8'd0;
        min_data = 8'd0;
        max_data = 8'd0;
        alarm_in = 1'b0;

        @(posedge clk);
        #1;
        if (out_valid !== 1'b0) begin
            $display("FAIL: out_valid must be 0 without avg_valid");
            error_count = error_count + 1;
        end else if ((out_avg !== 8'd220) ||
                     (out_min !== 8'd40) ||
                     (out_max !== 8'd220) ||
                     (out_alarm !== 1'b1)) begin
            $display("FAIL: registered packet values must hold when invalid");
            error_count = error_count + 1;
        end else begin
            $display("PASS: packet values held while out_valid=0");
        end

        if (error_count == 0)
            $display("TEST PASSED");
        else
            $display("TEST FAILED: %0d error(s)", error_count);

        if ($test$plusargs("GUI"))
            $stop;
        else
            $finish;
    end

endmodule

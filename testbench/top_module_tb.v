`timescale 1ns/1ps

module top_module_tb;

    reg clk;
    reg rst_n;
    reg [7:0] in_data;
    reg in_valid;
    wire in_ready;
    wire out_valid;
    wire [7:0] out_avg;
    wire [7:0] out_min;
    wire [7:0] out_max;
    wire out_alarm;
    reg alarm_clear;

    reg [7:0] expected_avg [0:7];
    reg [7:0] expected_min [0:7];
    reg [7:0] expected_max [0:7];
    reg expected_alarm [0:7];
    integer output_count;
    integer error_count;
    integer sample_index;

    top_module dut (
        .clk(clk),
        .rst_n(rst_n),
        .in_data(in_data),
        .in_valid(in_valid),
        .in_ready(in_ready),
        .out_valid(out_valid),
        .out_avg(out_avg),
        .out_min(out_min),
        .out_max(out_max),
        .out_alarm(out_alarm),
        .alarm_clear(alarm_clear)
    );

    always #5 clk = ~clk;

    always @(posedge clk) begin
        #1;
        if (out_valid) begin
            if (output_count >= 8) begin
                $display("FAIL: unexpected extra output packet");
                error_count = error_count + 1;
            end else if ((out_avg !== expected_avg[output_count]) ||
                         (out_min !== expected_min[output_count]) ||
                         (out_max !== expected_max[output_count]) ||
                         (out_alarm !== expected_alarm[output_count])) begin
                $display("FAIL: packet %0d got avg=%0d min=%0d max=%0d alarm=%b",
                         output_count + 1, out_avg, out_min, out_max, out_alarm);
                $display("      expected avg=%0d min=%0d max=%0d alarm=%b",
                         expected_avg[output_count], expected_min[output_count],
                         expected_max[output_count], expected_alarm[output_count]);
                error_count = error_count + 1;
            end else begin
                $display("PASS: packet %0d avg=%0d min=%0d max=%0d alarm=%b",
                         output_count + 1, out_avg, out_min, out_max, out_alarm);
            end
            output_count = output_count + 1;
        end
    end

    task send_sample;
        input [7:0] sample;
        begin
            @(negedge clk);
            while (!in_ready)
                @(negedge clk);
            in_valid = 1'b1;
            in_data = sample;
        end
    endtask

    initial begin
        expected_avg[0] = 8'd40;
        expected_avg[1] = 8'd50;
        expected_avg[2] = 8'd60;
        expected_avg[3] = 8'd70;
        expected_avg[4] = 8'd115;
        expected_avg[5] = 8'd155;
        expected_avg[6] = 8'd190;
        expected_avg[7] = 8'd220;

        for (sample_index = 0; sample_index < 8; sample_index = sample_index + 1) begin
            expected_min[sample_index] = 8'd40;
            expected_max[sample_index] = 8'd0;
            expected_alarm[sample_index] = 1'b0;
        end
        expected_max[0] = 8'd40;
        expected_max[1] = 8'd60;
        expected_max[2] = 8'd80;
        expected_max[3] = 8'd100;
        expected_max[4] = 8'd220;
        expected_max[5] = 8'd220;
        expected_max[6] = 8'd220;
        expected_max[7] = 8'd220;
        expected_alarm[7] = 1'b1;

        clk = 1'b0;
        rst_n = 1'b0;
        in_data = 8'd0;
        in_valid = 1'b0;
        alarm_clear = 1'b0;
        output_count = 0;
        error_count = 0;

        repeat (2) @(posedge clk);
        @(negedge clk);
        rst_n = 1'b1;

        send_sample(8'd5);
        send_sample(8'd40);
        send_sample(8'd60);
        send_sample(8'd250);
        send_sample(8'd80);
        send_sample(8'd100);
        send_sample(8'd220);
        send_sample(8'd220);
        send_sample(8'd220);
        send_sample(8'd220);

        @(negedge clk);
        in_valid = 1'b0;
        in_data = 8'd0;

        repeat (25) @(posedge clk);
        #1;

        if (output_count !== 8) begin
            $display("FAIL: expected 8 output packets, got %0d", output_count);
            error_count = error_count + 1;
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

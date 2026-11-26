`timescale 1ns/1ps

module minmax_tracker_tb;

    reg clk;
    reg rst_n;
    reg in_valid;
    reg [7:0] in_data;
    wire [7:0] min_data;
    wire [7:0] max_data;

    integer error_count;

    minmax_tracker dut (
        .clk(clk),
        .rst_n(rst_n),
        .in_valid(in_valid),
        .in_data(in_data),
        .min_data(min_data),
        .max_data(max_data)
    );

    always #5 clk = ~clk;

    task apply_and_check;
        input [7:0] sample;
        input [7:0] expected_min;
        input [7:0] expected_max;
        begin
            @(negedge clk);
            in_valid = 1'b1;
            in_data = sample;

            @(posedge clk);
            #1;
            if (min_data !== expected_min) begin
                $display("FAIL: in_data=%0d, expected min=%0d, got %0d",
                         sample, expected_min, min_data);
                error_count = error_count + 1;
            end else if (max_data !== expected_max) begin
                $display("FAIL: in_data=%0d, expected max=%0d, got %0d",
                         sample, expected_max, max_data);
                error_count = error_count + 1;
            end else begin
                $display("PASS: in_data=%0d -> min=%0d, max=%0d",
                         sample, min_data, max_data);
            end
        end
    endtask

    initial begin
        clk = 1'b0;
        rst_n = 1'b0;
        in_valid = 1'b0;
        in_data = 8'd0;
        error_count = 0;

        repeat (2) @(posedge clk);
        @(negedge clk);
        rst_n = 1'b1;

        apply_and_check(8'd40, 8'd40, 8'd40);
        apply_and_check(8'd60, 8'd40, 8'd60);
        apply_and_check(8'd80, 8'd40, 8'd80);
        apply_and_check(8'd100, 8'd40, 8'd100);
        apply_and_check(8'd220, 8'd40, 8'd220);

        @(negedge clk);
        in_valid = 1'b0;
        in_data = 8'd0;

        @(posedge clk);
        #1;
        if ((min_data !== 8'd40) || (max_data !== 8'd220)) begin
            $display("FAIL: min/max changed while in_valid was 0");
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

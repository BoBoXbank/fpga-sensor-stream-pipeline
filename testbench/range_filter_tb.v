`timescale 1ns/1ps

module range_filter_tb;

    reg clk;
    reg rst_n;
    reg in_valid;
    reg [7:0] in_data;
    wire out_valid;
    wire [7:0] out_data;

    integer error_count;

    range_filter dut (
        .clk(clk),
        .rst_n(rst_n),
        .in_valid(in_valid),
        .in_data(in_data),
        .out_valid(out_valid),
        .out_data(out_data)
    );

    always #5 clk = ~clk;

    task apply_and_check;
        input [7:0] sample;
        input expected_valid;
        input [7:0] expected_data;
        begin
            @(negedge clk);
            in_valid = 1'b1;
            in_data = sample;

            @(posedge clk);
            #1;
            if (out_valid !== expected_valid) begin
                $display("FAIL: in_data=%0d, expected out_valid=%b, got %b",
                         sample, expected_valid, out_valid);
                error_count = error_count + 1;
            end else if (out_data !== expected_data) begin
                $display("FAIL: in_data=%0d, expected out_data=%0d, got %0d",
                         sample, expected_data, out_data);
                error_count = error_count + 1;
            end else begin
                $display("PASS: in_data=%0d -> out_valid=%b, out_data=%0d",
                         sample, out_valid, out_data);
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

        apply_and_check(8'd5, 1'b0, 8'd0);
        apply_and_check(8'd40, 1'b1, 8'd40);
        apply_and_check(8'd250, 1'b0, 8'd0);

        @(negedge clk);
        in_valid = 1'b0;
        in_data = 8'd0;

        @(posedge clk);
        #1;
        if (out_valid !== 1'b0) begin
            $display("FAIL: out_valid must be 0 after in_valid is deasserted");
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

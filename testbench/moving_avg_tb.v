`timescale 1ns/1ps

module moving_avg_tb;

    reg clk;
    reg rst_n;
    reg in_valid;
    reg [7:0] in_data;
    wire avg_valid;
    wire [7:0] avg_data;

    integer error_count;

    moving_avg dut (
        .clk(clk),
        .rst_n(rst_n),
        .in_valid(in_valid),
        .in_data(in_data),
        .avg_valid(avg_valid),
        .avg_data(avg_data)
    );

    always #5 clk = ~clk;

    task apply_and_check;
        input [7:0] sample;
        input [7:0] expected_avg;
        begin
            @(negedge clk);
            in_valid = 1'b1;
            in_data = sample;

            @(posedge clk);
            #1;
            if (avg_valid !== 1'b1) begin
                $display("FAIL: in_data=%0d, expected avg_valid=1", sample);
                error_count = error_count + 1;
            end else if (avg_data !== expected_avg) begin
                $display("FAIL: in_data=%0d, expected avg_data=%0d, got %0d",
                         sample, expected_avg, avg_data);
                error_count = error_count + 1;
            end else begin
                $display("PASS: in_data=%0d -> avg_data=%0d", sample, avg_data);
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

        apply_and_check(8'd40, 8'd40);
        apply_and_check(8'd60, 8'd50);
        apply_and_check(8'd80, 8'd60);
        apply_and_check(8'd100, 8'd70);
        apply_and_check(8'd220, 8'd115);

        @(negedge clk);
        in_valid = 1'b0;
        in_data = 8'd0;

        @(posedge clk);
        #1;
        if (avg_valid !== 1'b0) begin
            $display("FAIL: avg_valid must be 0 when in_valid is 0");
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

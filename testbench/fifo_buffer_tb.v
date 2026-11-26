`timescale 1ns/1ps

module fifo_buffer_tb;

    reg clk;
    reg rst_n;
    reg wr_valid;
    reg [7:0] wr_data;
    wire full;
    reg rd_ready;
    wire rd_valid;
    wire [7:0] rd_data;
    wire empty;

    integer error_count;

    fifo_buffer dut (
        .clk(clk),
        .rst_n(rst_n),
        .wr_valid(wr_valid),
        .wr_data(wr_data),
        .full(full),
        .rd_ready(rd_ready),
        .rd_valid(rd_valid),
        .rd_data(rd_data),
        .empty(empty)
    );

    always #5 clk = ~clk;

    task check_pop;
        input [7:0] expected_data;
        begin
            @(posedge clk);
            #1;
            if (!rd_valid) begin
                $display("FAIL: expected rd_valid=1, rd_data=%0d", expected_data);
                error_count = error_count + 1;
            end else if (rd_data !== expected_data) begin
                $display("FAIL: expected rd_data=%0d, got %0d", expected_data, rd_data);
                error_count = error_count + 1;
            end else begin
                $display("PASS: rd_data=%0d", rd_data);
            end
        end
    endtask

    initial begin
        clk = 1'b0;
        rst_n = 1'b0;
        wr_valid = 1'b0;
        wr_data = 8'd0;
        rd_ready = 1'b0;
        error_count = 0;

        repeat (2) @(posedge clk);
        @(negedge clk);
        rst_n = 1'b1;

        @(negedge clk);
        wr_valid = 1'b1;
        wr_data = 8'd40;

        @(negedge clk);
        wr_data = 8'd60;

        @(negedge clk);
        wr_data = 8'd80;

        @(negedge clk);
        wr_valid = 1'b0;
        wr_data = 8'd0;
        rd_ready = 1'b1;

        check_pop(8'd40);
        check_pop(8'd60);
        check_pop(8'd80);

        @(posedge clk);
        #1;
        if (rd_valid !== 1'b0) begin
            $display("FAIL: rd_valid must be 0 when popping an empty FIFO");
            error_count = error_count + 1;
        end else if (!empty) begin
            $display("FAIL: FIFO must be empty after all values are popped");
            error_count = error_count + 1;
        end else begin
            $display("PASS: empty FIFO does not repeat old data");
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

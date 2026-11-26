`timescale 1ns/1ps

module threshold_alarm_tb;

    reg clk;
    reg rst_n;
    reg avg_valid;
    reg [7:0] avg_data;
    reg clear;
    wire alarm;
    wire alarm_live;

    integer error_count;

    threshold_alarm dut (
        .clk(clk),
        .rst_n(rst_n),
        .avg_valid(avg_valid),
        .avg_data(avg_data),
        .clear(clear),
        .alarm(alarm),
        .alarm_live(alarm_live)
    );

    always #5 clk = ~clk;

    task apply_average;
        input [7:0] sample;
        input expected_alarm;
        begin
            @(negedge clk);
            avg_valid = 1'b1;
            avg_data = sample;
            clear = 1'b0;

            @(posedge clk);
            #1;
            if (alarm !== expected_alarm) begin
                $display("FAIL: avg=%0d, expected alarm=%b, got %b",
                         sample, expected_alarm, alarm);
                error_count = error_count + 1;
            end else if (alarm_live !== expected_alarm) begin
                $display("FAIL: avg=%0d, expected alarm_live=%b, got %b",
                         sample, expected_alarm, alarm_live);
                error_count = error_count + 1;
            end else begin
                $display("PASS: avg=%0d -> alarm=%b, alarm_live=%b",
                         sample, alarm, alarm_live);
            end
        end
    endtask

    initial begin
        clk = 1'b0;
        rst_n = 1'b0;
        avg_valid = 1'b0;
        avg_data = 8'd0;
        clear = 1'b0;
        error_count = 0;

        repeat (2) @(posedge clk);
        @(negedge clk);
        rst_n = 1'b1;

        apply_average(8'd40, 1'b0);
        apply_average(8'd50, 1'b0);
        apply_average(8'd80, 1'b0);
        apply_average(8'd120, 1'b0);
        apply_average(8'd160, 1'b0);
        apply_average(8'd190, 1'b0);

        @(negedge clk);
        avg_valid = 1'b1;
        avg_data = 8'd220;
        clear = 1'b0;
        #1;
        if (alarm_live !== 1'b1) begin
            $display("FAIL: alarm_live must assert immediately for avg=220");
            error_count = error_count + 1;
        end

        @(posedge clk);
        #1;
        if ((alarm !== 1'b1) || (alarm_live !== 1'b1)) begin
            $display("FAIL: alarm must latch after avg=220");
            error_count = error_count + 1;
        end else begin
            $display("PASS: avg=220 -> alarm latched");
        end

        @(negedge clk);
        avg_valid = 1'b1;
        avg_data = 8'd180;
        clear = 1'b0;

        @(posedge clk);
        #1;
        if ((alarm !== 1'b1) || (alarm_live !== 1'b1)) begin
            $display("FAIL: alarm did not remain latched below threshold");
            error_count = error_count + 1;
        end else begin
            $display("PASS: avg=180 -> alarm remains latched");
        end

        @(negedge clk);
        avg_valid = 1'b0;
        avg_data = 8'd0;
        clear = 1'b1;

        @(posedge clk);
        #1;
        if ((alarm !== 1'b0) || (alarm_live !== 1'b0)) begin
            $display("FAIL: clear did not reset alarm latch");
            error_count = error_count + 1;
        end else begin
            $display("PASS: clear -> alarm cleared");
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

module output_packetizer (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       avg_valid,
    input  wire [7:0] avg_data,
    input  wire [7:0] min_data,
    input  wire [7:0] max_data,
    input  wire       alarm_in,
    output reg        out_valid,
    output reg  [7:0] out_avg,
    output reg  [7:0] out_min,
    output reg  [7:0] out_max,
    output reg        out_alarm
);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            out_valid <= 1'b0;
            out_avg <= 8'd0;
            out_min <= 8'd0;
            out_max <= 8'd0;
            out_alarm <= 1'b0;
        end else begin
            out_valid <= avg_valid;

            if (avg_valid) begin
                out_avg <= avg_data;
                out_min <= min_data;
                out_max <= max_data;
                out_alarm <= alarm_in;
            end
        end
    end

endmodule

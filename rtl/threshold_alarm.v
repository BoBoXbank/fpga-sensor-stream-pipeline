module threshold_alarm #(
    parameter integer DATA_WIDTH = 8,
    parameter integer THRESHOLD = 200
) (
    input  wire                  clk,
    input  wire                  rst_n,
    input  wire                  avg_valid,
    input  wire [DATA_WIDTH-1:0] avg_data,
    input  wire                  clear,
    output reg                   alarm,
    output wire                  alarm_live
);

    wire threshold_exceeded;

    assign threshold_exceeded = avg_valid && (avg_data > THRESHOLD);
    assign alarm_live = alarm || threshold_exceeded;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            alarm <= 1'b0;
        end else if (clear) begin
            alarm <= 1'b0;
        end else if (threshold_exceeded) begin
            alarm <= 1'b1;
        end
    end

endmodule

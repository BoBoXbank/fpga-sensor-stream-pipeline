module range_filter #(
    parameter integer DATA_WIDTH = 8,
    parameter integer MIN_VALUE = 10,
    parameter integer MAX_VALUE = 245
) (
    input  wire                  clk,
    input  wire                  rst_n,
    input  wire                  in_valid,
    input  wire [DATA_WIDTH-1:0] in_data,
    output reg                   out_valid,
    output reg  [DATA_WIDTH-1:0] out_data
);

    wire in_range;

    assign in_range = (in_data >= MIN_VALUE) &&
                      (in_data <= MAX_VALUE);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            out_valid <= 1'b0;
            out_data <= {DATA_WIDTH{1'b0}};
        end else begin
            out_valid <= in_valid && in_range;

            if (in_valid && in_range)
                out_data <= in_data;
            else
                out_data <= {DATA_WIDTH{1'b0}};
        end
    end

endmodule

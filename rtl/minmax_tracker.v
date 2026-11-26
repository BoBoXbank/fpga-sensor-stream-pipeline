module minmax_tracker (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       in_valid,
    input  wire [7:0] in_data,
    output reg  [7:0] min_data,
    output reg  [7:0] max_data
);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            min_data <= 8'hFF;
            max_data <= 8'h00;
        end else if (in_valid) begin
            if (in_data < min_data)
                min_data <= in_data;

            if (in_data > max_data)
                max_data <= in_data;
        end
    end

endmodule

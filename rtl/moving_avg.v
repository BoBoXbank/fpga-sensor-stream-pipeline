module moving_avg #(
    parameter integer DATA_WIDTH = 8,
    parameter integer WINDOW_SIZE = 4
) (
    input  wire                  clk,
    input  wire                  rst_n,
    input  wire                  in_valid,
    input  wire [DATA_WIDTH-1:0] in_data,
    output reg                   avg_valid,
    output reg  [DATA_WIDTH-1:0] avg_data
);

    localparam integer PTR_WIDTH = $clog2(WINDOW_SIZE);
    localparam integer SUM_WIDTH = DATA_WIDTH + $clog2(WINDOW_SIZE + 1);

    reg [DATA_WIDTH-1:0] window [0:WINDOW_SIZE-1];
    reg [PTR_WIDTH-1:0] write_ptr;
    reg [2:0] fill_count;
    reg [SUM_WIDTH-1:0] sum;

    reg [SUM_WIDTH-1:0] next_sum;
    reg [2:0] next_fill_count;
    reg [DATA_WIDTH-1:0] old_sample;
    reg [DATA_WIDTH-1:0] next_avg;
    integer reset_index;

    always @* begin
        old_sample = window[write_ptr];
        next_sum = sum;
        next_fill_count = fill_count;
        next_avg = avg_data;

        if (in_valid) begin
            if (fill_count == WINDOW_SIZE) begin
                next_sum = sum - old_sample + in_data;
                next_fill_count = fill_count;
            end else begin
                next_sum = sum + in_data;
                next_fill_count = fill_count + 1'b1;
            end

            next_avg = next_sum / next_fill_count;
        end
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            write_ptr <= {PTR_WIDTH{1'b0}};
            fill_count <= 3'd0;
            sum <= {SUM_WIDTH{1'b0}};
            avg_valid <= 1'b0;
            avg_data <= {DATA_WIDTH{1'b0}};

            for (reset_index = 0; reset_index < WINDOW_SIZE; reset_index = reset_index + 1)
                window[reset_index] <= {DATA_WIDTH{1'b0}};
        end else begin
            avg_valid <= in_valid;

            if (in_valid) begin
                window[write_ptr] <= in_data;
                sum <= next_sum;
                fill_count <= next_fill_count;
                avg_data <= next_avg;

                if (write_ptr == WINDOW_SIZE - 1)
                    write_ptr <= {PTR_WIDTH{1'b0}};
                else
                    write_ptr <= write_ptr + 1'b1;
            end
        end
    end

endmodule

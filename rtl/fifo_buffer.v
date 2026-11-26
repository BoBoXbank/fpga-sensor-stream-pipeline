module fifo_buffer #(
    parameter integer DATA_WIDTH = 8,
    parameter integer DEPTH = 8
) (
    input  wire                  clk,
    input  wire                  rst_n,
    input  wire                  wr_valid,
    input  wire [DATA_WIDTH-1:0] wr_data,
    output wire                  full,
    input  wire                  rd_ready,
    output reg                   rd_valid,
    output reg  [DATA_WIDTH-1:0] rd_data,
    output wire                  empty
);

    localparam integer ADDR_WIDTH = $clog2(DEPTH);

    reg [DATA_WIDTH-1:0] mem [0:DEPTH-1];
    reg [ADDR_WIDTH:0] wr_ptr;
    reg [ADDR_WIDTH:0] rd_ptr;

    wire push;
    wire pop;

    assign empty = (wr_ptr == rd_ptr);
    assign full = (wr_ptr[ADDR_WIDTH] != rd_ptr[ADDR_WIDTH]) &&
                  (wr_ptr[ADDR_WIDTH-1:0] == rd_ptr[ADDR_WIDTH-1:0]);

    assign push = wr_valid && !full;
    assign pop = rd_ready && !empty;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            wr_ptr <= {(ADDR_WIDTH + 1){1'b0}};
            rd_ptr <= {(ADDR_WIDTH + 1){1'b0}};
            rd_valid <= 1'b0;
            rd_data <= {DATA_WIDTH{1'b0}};
        end else begin
            rd_valid <= pop;

            if (push) begin
                mem[wr_ptr[ADDR_WIDTH-1:0]] <= wr_data;
                wr_ptr <= wr_ptr + 1'b1;
            end

            if (pop) begin
                rd_data <= mem[rd_ptr[ADDR_WIDTH-1:0]];
                rd_ptr <= rd_ptr + 1'b1;
            end
        end
    end

endmodule

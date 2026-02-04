module pipeline_register #(
    parameter DATA_WIDTH = 32
) (
    input  logic                    clk,
    input  logic                    rst_n,
    
    // Input interface
    input  logic                    in_valid,
    output logic                    in_ready,
    input  logic [DATA_WIDTH-1:0]   in_data,
    
    // Output interface
    output logic                    out_valid,
    input  logic                    out_ready,
    output logic [DATA_WIDTH-1:0]   out_data
);

    logic [DATA_WIDTH-1:0] data_reg;
    logic valid_reg;

    // Ready when register is empty or output is being consumed
    assign in_ready = ~valid_reg | out_ready;
    
    // Output valid when register has data
    assign out_valid = valid_reg;
    assign out_data = data_reg;

    always_ff @(posedge clk or negedge rst_n) begin
        if (~rst_n) begin
            valid_reg <= 1'b0;
            data_reg <= '0;
        end else begin
            if (in_ready) begin
                valid_reg <= in_valid;
                if (in_valid) begin
                    data_reg <= in_data;
                end
            end
        end
    end

endmodule
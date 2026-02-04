module tb_pipeline_register;

    parameter DATA_WIDTH = 32;
    parameter CLK_PERIOD = 10;

    logic                    clk;
    logic                    rst_n;
    logic                    in_valid;
    logic                    in_ready;
    logic [DATA_WIDTH-1:0]   in_data;
    logic                    out_valid;
    logic                    out_ready;
    logic [DATA_WIDTH-1:0]   out_data;

    // DUT instantiation
    pipeline_register #(.DATA_WIDTH(DATA_WIDTH)) dut (
        .clk(clk),
        .rst_n(rst_n),
        .in_valid(in_valid),
        .in_ready(in_ready),
        .in_data(in_data),
        .out_valid(out_valid),
        .out_ready(out_ready),
        .out_data(out_data)
    );

    // Clock generation
    initial begin
        clk = 0;
        forever #(CLK_PERIOD/2) clk = ~clk;
    end

    // Test sequence
    initial begin
        // Initialize
        rst_n = 0;
        in_valid = 0;
        in_data = 0;
        out_ready = 1;
        
        #(CLK_PERIOD*2);
        rst_n = 1;
        #(CLK_PERIOD);

        // Test 1: Basic data transfer
        $display("Test 1: Basic data transfer");
        in_data = 32'hDEADBEEF;
        in_valid = 1;
        #(CLK_PERIOD);
        assert(in_ready) else $error("in_ready should be high");
        assert(out_valid) else $error("out_valid should be high after data input");
        assert(out_data == 32'hDEADBEEF) else $error("out_data mismatch");
        
        in_valid = 0;
        #(CLK_PERIOD);

        // Test 2: Backpressure handling
        $display("Test 2: Backpressure handling");
        out_ready = 0; // Create backpressure
        in_data = 32'h12345678;
        in_valid = 1;
        #(CLK_PERIOD);
        assert(~in_ready) else $error("in_ready should be low during backpressure");
        assert(out_data == 32'hDEADBEEF) else $error("Previous data should be preserved");
        
        out_ready = 1; // Release backpressure
        #(CLK_PERIOD);
        assert(in_ready) else $error("in_ready should be high after backpressure release");
        assert(out_data == 32'h12345678) else $error("New data should appear");

        // Test 3: Reset functionality
        $display("Test 3: Reset functionality");
        rst_n = 0;
        #(CLK_PERIOD);
        assert(~out_valid) else $error("out_valid should be low after reset");
        assert(in_ready) else $error("in_ready should be high after reset");
        
        rst_n = 1;
        #(CLK_PERIOD);

        $display("All tests passed!");
        $finish;
    end

    // Monitor
    initial begin
        $monitor("Time=%0t clk=%b rst_n=%b in_valid=%b in_ready=%b in_data=%h out_valid=%b out_ready=%b out_data=%h",
                 $time, clk, rst_n, in_valid, in_ready, in_data, out_valid, out_ready, out_data);
    end

endmodule
# Single-Stage Pipeline Register with Valid/Ready Handshake

## Overview
This SystemVerilog implementation provides a single-stage pipeline register that uses the standard valid/ready handshake protocol for flow control and backpressure handling.

## Features
- **Parameterizable data width** (default: 32 bits)
- **Standard valid/ready handshake** for reliable data transfer
- **Backpressure support** without data loss or duplication
- **Fully synthesizable** design
- **Clean reset** to empty state

## Interface
```systemverilog
module pipeline_register #(
    parameter DATA_WIDTH = 32
) (
    input  logic                    clk,        // Clock
    input  logic                    rst_n,      // Active-low reset
    
    // Input interface
    input  logic                    in_valid,   // Input data valid
    output logic                    in_ready,   // Ready to accept input
    input  logic [DATA_WIDTH-1:0]   in_data,    // Input data
    
    // Output interface
    output logic                    out_valid,  // Output data valid
    input  logic                    out_ready,  // Downstream ready
    output logic [DATA_WIDTH-1:0]   out_data    // Output data
);
```

## Protocol
- **Data Transfer**: Occurs when both `valid` and `ready` are asserted
- **Backpressure**: When `out_ready` is low, the register holds data and `in_ready` goes low
- **Flow Control**: `in_ready = ~valid_reg | out_ready` ensures no data loss

## Key Design Points
1. **Minimal Logic**: Only essential components for correct operation
2. **No Data Loss**: Backpressure prevents overwriting valid data
3. **No Duplication**: Data advances only on valid handshakes
4. **Reset Behavior**: Clean empty state with `valid_reg = 0`

## Files
- `pipeline_register.sv` - Main module implementation
- `tb_pipeline_register.sv` - Comprehensive testbench
- `README.md` - This documentation

## Testing
The testbench verifies:
- Basic data transfer functionality
- Backpressure handling without data loss
- Reset behavior to clean state
- Handshake protocol compliance

## Usage
```systemverilog
pipeline_register #(.DATA_WIDTH(64)) my_pipe (
    .clk(clk),
    .rst_n(rst_n),
    .in_valid(upstream_valid),
    .in_ready(upstream_ready),
    .in_data(upstream_data),
    .out_valid(downstream_valid),
    .out_ready(downstream_ready),
    .out_data(downstream_data)
);
```
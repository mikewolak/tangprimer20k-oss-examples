// Blackbox for Gowin DLL primitive
// For open-source toolchain compatibility
module DLL (
    input CLKIN,
    input RESET,
    input STOP,
    input UPDNCNTL,
    output [7:0] STEP,
    output LOCK
);

parameter SCAL_EN = "false";
parameter CODESCAL = "000";

// In simulation, just pass through
assign LOCK = !RESET;
assign STEP = 8'd25;  // Typical value for 100MHz (0.625ns / 0.025ns step)

endmodule

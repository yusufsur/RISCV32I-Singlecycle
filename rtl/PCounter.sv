//////////////////////////////////////////////////////////////////////////////////
// Engineer: Yusuf SUR
// Engineer: yusuf.sur@sabanciuniv.edu
//////////////////////////////////////////////////////////////////////////////////
module PCounter
import riscv_pkg::*;
(
    input  logic             clk_i,       // system clock
    input  logic             rstn_i,      // system reset
    input  logic  [XLEN-1:0] PCounter,      
    output logic  [XLEN-1:0] PCNext     
);

parameter START_ADDR = 32'h8000_0000;

always_ff @(posedge clk_i) begin
    if(!rstn_i) begin
        PCNext <= START_ADDR;
    end else begin
        PCNext <= PCounter; // I will compute it at outside
    end
end

endmodule

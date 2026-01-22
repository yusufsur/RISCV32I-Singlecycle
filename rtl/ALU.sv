//////////////////////////////////////////////////////////////////////////////////
// Engineer: Yusuf SUR
// Engineer: yusuf.sur@sabanciuniv.edu
//////////////////////////////////////////////////////////////////////////////////
module ALU 
import riscv_pkg::*; 
(
    input logic [31:0] A,
    input logic [31:0] B,
    input logic [3:0] ALUControl,
    output logic [31:0] ALUResult
);

logic [4:0] shamt; // shift op, only lsb 5 bit 
assign shamt = B[4:0];

always_comb begin
        unique case(ALUControl)
        4'b0000: ALUResult = A + B; 
        4'b0001: ALUResult = A - B; 
        4'b0010: ALUResult = A & B; 
        4'b0011: ALUResult = A | B; 
        4'b0100: ALUResult = A ^ B; 
        4'b0101: ALUResult = A << shamt; 
        4'b0110: ALUResult = A >> shamt; 
        4'b0111: ALUResult = $signed(A) >>> shamt; 
        4'b1000: ALUResult = ($signed(A) < $signed(B)) ? 32'b1 : 32'b0; // SLT
        4'b1001: ALUResult = (A < B) ? 32'b1 : 32'b0;  // SLTU
        4'b1010: ALUResult = (A == B) ? 32'b1 : 32'b0; // BEQ
        4'b1011: ALUResult = (A != B) ? 32'b1 : 32'b0; // BNE
        4'b1100: ALUResult = ($signed(A) >= $signed(B)) ? 32'b1 : 32'b0; // BGE
        4'b1101: ALUResult = (A >= B) ? 32'b1 : 32'b0; // BGEU
        4'b1110: ALUResult = A + 4; // Increment by 4 for PC+4 (JAL and JALR)
        4'b1111: ALUResult = B; //for LUI pass directly
        default: ALUResult = 32'b0; 
        endcase
    end
endmodule

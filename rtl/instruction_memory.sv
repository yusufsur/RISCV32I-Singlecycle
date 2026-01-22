//////////////////////////////////////////////////////////////////////////////////
// Engineer: Yusuf SUR
// Engineer: yusuf.sur@sabanciuniv.edu
//////////////////////////////////////////////////////////////////////////////////
module instruction_memory
import riscv_pkg::*;
#(
    parameter MEMORY_SIZE = 2048
)
(
    input   logic  [31:0] address,      
    output  logic  [31:0] instruction    
);


logic [31:0] mem [0:MEMORY_SIZE-1];

initial $readmemh("imem.mem", mem); 
logic [31:0] addr_offset;
assign addr_offset = address - 32'h8000_0000;
localparam int WORDS_BITS = $clog2(MEMORY_SIZE);

logic[WORDS_BITS-1:0] index ;
assign index = addr_offset[2 +: WORDS_BITS];

always_comb begin
    instruction = mem[index]; //since word addressed
end

endmodule

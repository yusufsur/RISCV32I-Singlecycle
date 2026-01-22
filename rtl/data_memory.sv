//////////////////////////////////////////////////////////////////////////////////
// Engineer: Yusuf SUR
// Engineer: yusuf.sur@sabanciuniv.edu
//////////////////////////////////////////////////////////////////////////////////
module data_memory
import riscv_pkg::*;
#(
    parameter MEMORY_SIZE = 2048
)(
    input logic clk,
    input logic [31:0] addr,                
    input logic [31:0] data_in,
    input logic [3:0] data_lengthtype, // what is the form of data incoming byte hword or word        
    input logic wr_en,                         
    output logic [31:0] data_out           
);

logic [31:0] mem [MEMORY_SIZE-1:0];

initial $readmemh("dmem.mem", mem, 0, MEMORY_SIZE-1); 

localparam ADDR_WIDTH = $clog2(MEMORY_SIZE); 
logic [1:0] addr_ptr;
logic [ADDR_WIDTH-1:0] addr_internal; 
assign addr_internal = addr[ADDR_WIDTH+1:2];
assign addr_ptr  = addr[1:0];

always_ff @(posedge clk) begin  
    if (wr_en) begin
        if (data_lengthtype == 4'b0001) begin
            if (addr_ptr == 0) begin
                mem[addr_internal][7:0] <= data_in[7:0];
            end else if (addr_ptr == 1) begin
                mem[addr_internal][15:8] <= data_in[7:0];
            end else if (addr_ptr == 2) begin
                mem[addr_internal][23:16] <= data_in[7:0];
            end else if (addr_ptr == 3) begin
                mem[addr_internal][31:24] <= data_in[7:0];
            end
        end else if (data_lengthtype == 4'b0011) begin
            if (addr_ptr == 0) begin
                mem[addr_internal][15:0] <= data_in[15:0];
            end else begin
                mem[addr_internal][31:16] <= data_in[15:0];
            end
        end else if (data_lengthtype == 4'b1111) begin
            mem[addr_internal] <= data_in;
        end else begin
            
        end
    end
end

always_comb begin
    if(!wr_en) begin
        unique case (addr_ptr)
                        2'd0:    data_out = mem[addr_internal];
                        2'd1:    data_out = {{8{1'b0}} , mem[addr_internal][31:8]};
                        2'd2:    data_out = {{16{1'b0}}, mem[addr_internal][31:16]};
                        2'd3:    data_out = {{24{1'b0}}, mem[addr_internal][31:24]};
            default: data_out = 0; 
        endcase
    end else begin
        data_out = 0;
    end
end
endmodule

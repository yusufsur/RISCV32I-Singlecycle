//////////////////////////////////////////////////////////////////////////////////
// Engineer: Yusuf SUR
// Engineer: yusuf.sur@sabanciuniv.edu
//////////////////////////////////////////////////////////////////////////////////
module register_file (
    input logic clk,
    input logic rstn_i,
    input logic [4:0] A1,            
    input logic [4:0] A2,            
    input logic [4:0] dest_reg_ptr,  
    input logic we,                  
    input logic [31:0] data_wr,      
    output logic [31:0] data_rd1,    
    output logic [31:0] data_rd2     
);

logic [31:0] mem [31:1];
integer i;

always_ff @(posedge clk) begin
    if(!rstn_i) begin
        for(i = 1; i < 32; i++) begin
            mem[i] <= 0;
        end
    end else begin
        if(we) begin
            mem[dest_reg_ptr] <= data_wr; 
        end
    end
end

always_comb begin
    data_rd1 = (!rstn_i) ? 0 : ((A1 == 0) ? 0 : mem[A1]);
    data_rd2 = (!rstn_i) ? 0 : ((A2 == 0) ? 0 : mem[A2]);
end


endmodule

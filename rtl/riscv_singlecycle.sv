//////////////////////////////////////////////////////////////////////////////////
// Engineer: Yusuf SUR
// Engineer: yusuf.sur@sabanciuniv.edu
//////////////////////////////////////////////////////////////////////////////////

module riscv_singlecycle
import riscv_pkg::*;
#(
    parameter DMemInitFile  = "dmem.mem",       // data memory initialization file
    parameter IMemInitFile  = "imem.mem"       // instruction memory initialization file
)(
    input  logic             clk_i,       // system clock
    input  logic             rstn_i,      // system reset
    input  logic  [XLEN-1:0] addr_i,      
    output logic  [XLEN-1:0] data_o,     
    output logic             update_o,    // retire signal
    output logic  [XLEN-1:0] pc_o,        // retired program counter
    output logic  [XLEN-1:0] instr_o,     // retired instruction
    output logic  [     4:0] reg_addr_o,  // retired register address
    output logic  [XLEN-1:0] reg_data_o,  // retired register data
    output logic  [XLEN-1:0] mem_addr_o,  // retired memory address
    output logic  [XLEN-1:0] mem_data_o,  // retired memory data
    output logic             mem_wrt_o,   // retired memory write enable signal
    output logic             mem_read_o   // retired memory readed signal
);

assign mem_data_o = data_out_2mem;
assign mem_addr_o = ALUResult;
assign mem_wrt_o = DataMem_WrEn;
assign reg_data_o = {32{RegFile_WrEn}} & ResultW;
assign reg_addr_o = {5{RegFile_WrEn}} & rd;
assign pc_o = PCOut;
assign mem_read_o = op_load;
assign data_o = data_in_mem;
assign update_o = (instruction == 0) ? 0 : 1;
assign instr_o = instruction; 

localparam MEMORY_SIZE = 2048;

logic Branch, Jump;                         
logic [3:0] ctrl_ALUControl;                
logic DataMem_WrEn, RegFile_WrEn;           
logic ctrl_ALU_sel_A, ctrl_ALU_sel_B;       
logic [2:0] data_size;                      
logic WB_sel;                               
logic JALR_sel;                             
logic [31:0] ImmExtD;

logic PCSrcE;

// Data signals
logic [31:0] ResultW, data_rd1, data_rd2;    
logic [31:0] data_in_mem, data_out_2regfile, data_out_2mem;      
logic [31:0] ALU_inA, ALU_inB;             
logic [31:0] ALUResult;                        
logic [31:0] PCTargetE_BrPtr;                  
logic [31:0] PCounter, PCOut;               
logic [3:0]  data_lengthtype;                      
logic op_load;
logic [31:0] instruction;

logic [4:0] rd;
logic [4:0] rs1;
logic [4:0] rs2;

assign rd       = instruction[11:7]; //A3
assign rs1      = instruction[19:15]; //A1
assign rs2      = instruction[24:20]; //A2

PCounter programcounter 
( 
    .clk_i(clk_i),
    .rstn_i(rstn_i),
    .PCounter(PCounter),
    .PCNext(PCOut)
);

instruction_memory #(.MEMORY_SIZE(MEMORY_SIZE)) instruction_memory_inst 
(
    .address(PCOut),
    .instruction(instruction)
);  

register_file register_file_inst (
    .clk(clk_i),
    .rstn_i(rstn_i),
    .A1(rs1),
    .A2(rs2),
    .dest_reg_ptr(rd),
    .we(RegFile_WrEn),
    .data_wr(ResultW),
    .data_rd1(data_rd1),
    .data_rd2(data_rd2)
);  

control_unit control_unit_inst (
    .instr_i(instruction),
    .Branch(Branch),
    .Jump(Jump),
    .ALUControl(ctrl_ALUControl),
    .DataMem_WrEn(DataMem_WrEn),
    .RegFile_WrEn(RegFile_WrEn),
    .ALU_sel_A(ctrl_ALU_sel_A),
    .ALU_sel_B(ctrl_ALU_sel_B),
    .data_size(data_size),
    .WB_sel(WB_sel),
    .JALR_sel(JALR_sel),
    .ImmExt(ImmExtD),
    .op_load(op_load)
);

assign ResultW = (WB_sel) ? data_out_2regfile : ALUResult;

ALU ALU_inst (
    .A(ALU_inA), 
    .B(ALU_inB),
    .ALUControl(ctrl_ALUControl),
    .ALUResult(ALUResult)
);

assign ALU_inA = (ctrl_ALU_sel_A) ? PCOut : data_rd1;
assign ALU_inB = (ctrl_ALU_sel_B) ? ImmExtD : data_rd2;

logic [31:0] PCPlus4F;
assign PCPlus4F = PCOut + 4;
assign PCSrcE = (Branch & ALUResult[0]) | Jump;
assign PCTargetE_BrPtr = (JALR_sel) ? data_rd1 + ImmExtD : PCOut + ImmExtD;
assign PCounter = (PCSrcE) ? PCTargetE_BrPtr : PCPlus4F;

ls_memunit ls_memunit_inst (
    .data_in(data_rd2),
    .data_in_mem(data_in_mem),
    .data_size(data_size),
    .data_out_2regfile(data_out_2regfile),
    .data_out_2mem(data_out_2mem),
    .data_lengthtype(data_lengthtype)
);

data_memory #(.MEMORY_SIZE(MEMORY_SIZE)) 
data_memory_inst (
    .clk(clk_i),
    .addr(ALUResult),
    .wr_en(DataMem_WrEn),
    .data_in(data_out_2mem),
    .data_out(data_in_mem),
    .data_lengthtype(data_lengthtype)
);


endmodule


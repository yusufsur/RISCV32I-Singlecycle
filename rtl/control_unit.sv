//////////////////////////////////////////////////////////////////////////////////
// Engineer: Yusuf SUR
// Engineer: yusuf.sur@sabanciuniv.edu
//////////////////////////////////////////////////////////////////////////////////
module control_unit (
    input logic [31:0] instr_i,
    
    output logic Branch, Jump,          
    output logic [3:0] ALUControl,      
    output logic DataMem_WrEn, RegFile_WrEn,             
    output logic ALU_sel_A, ALU_sel_B,  
    output logic [2:0] data_size,       
    output logic WB_sel,                
    output logic JALR_sel,              
    output logic [31:0] ImmExt,         
    output logic op_load
);
    
    import riscv_pkg::*;             

    logic [6:0] opcode;
    logic [6:0] funct7;
    logic [2:0] funct3;

    assign opcode   = instr_i[6:0];   //parse instr to slices
    assign funct7   = instr_i[31:25];
    assign funct3   = instr_i[14:12];


always_comb begin
    op_load = 0;
    JALR_sel = 0;  
    case(opcode)
    OpcodeLoad:begin
        op_load = 1;
        Branch = 0;                                     
        Jump = 0;                                       
        ALU_sel_A = 0;                                  
        ALU_sel_B = 1;                                  
        DataMem_WrEn = 0;                                         
        RegFile_WrEn = 1;                                      
        WB_sel = 1;                                     
        data_size = funct3;                             
        ImmExt = {{20{instr_i[31]}}, instr_i[31:20]};   
        ALUControl = 4'b0000;                           
    end
    OpcodeOpImm:begin
        Branch = 0;                                     
        Jump = 0;                                       
        ALU_sel_A = 0;                                  
        ALU_sel_B = 1;                                  
        DataMem_WrEn = 0;                                         
        RegFile_WrEn = 1;                                      
        WB_sel = 0;                                     
        data_size = 3'b000;                             
        ImmExt = {{20{instr_i[31]}}, instr_i[31:20]};   
        case(funct3)
            F3_ADDI: ALUControl = 4'b0000;
            F3_SLLI: if(funct7 == F7_SRLI) ALUControl = 4'b0101;
            F3_SLTI: ALUControl = 4'b1000;
            F3_SLTIU:ALUControl = 4'b1001;
            F3_XORI: ALUControl = 4'b0100;
            F3_SRLI: if      (funct7 == F7_SRLI) ALUControl = 4'b0110; 
                     else if (funct7 == F7_SRAI) ALUControl = 4'b0111;
            F3_ORI:  ALUControl = 4'b0011;
            F3_ANDI: ALUControl = 4'b0010;
        endcase
    end
    OpcodeAuipc:begin
        Branch = 0;                         
        Jump = 0;                           
        ALU_sel_A = 1;                      
        ALU_sel_B = 1;                      
        DataMem_WrEn = 0;                             
        RegFile_WrEn = 1;                          
        WB_sel = 0;                         
        data_size = 3'b000;                 
        ImmExt = {instr_i[31:12], 12'b0};   
        ALUControl = 4'b0000;               
    end
    OpcodeStore:begin
        Branch = 0;                                                     
        Jump = 0;                                                       
        ALU_sel_A = 0;                                                  
        ALU_sel_B = 1;                                                  
        DataMem_WrEn = 1;                                                         
        RegFile_WrEn = 0;                                                      
        WB_sel = 0;                                                     
        data_size = funct3;                                             
        ImmExt = {{20{instr_i[31]}}, instr_i[31:25], instr_i[11:7]};    
        ALUControl = 4'b0000;                                           
    end
    OpcodeOp:begin
        Branch = 0;                         
        Jump = 0;                           
        ALU_sel_A = 0;                      
        ALU_sel_B = 0;                      
        DataMem_WrEn = 0;                             
        RegFile_WrEn = 1;                          
        WB_sel = 0;                         
        data_size = 3'b000;                 
        ImmExt = 0;                     
        case(funct3)
            F3_ADD: if      (funct7 == F7_ADD) ALUControl = 4'b0000; 
                    else if (funct7 == F7_SUB) ALUControl = 4'b0001;
            F3_SLL: ALUControl = 4'b0101;
            F3_SLT: ALUControl = 4'b1000;
            F3_SLTU:ALUControl = 4'b1001;
            F3_XOR: ALUControl = 4'b0100;
            F3_SRL: if      (funct7 == F7_SRL) ALUControl = 4'b0110; 
                    else if (funct7 == F7_SRA) ALUControl = 4'b0111;
            F3_OR:  ALUControl = 4'b0011;
            F3_AND: ALUControl = 4'b0010;            
        endcase
    end
    OpcodeLui:begin
        Branch = 0;                          
        Jump = 0;                            
        ALU_sel_A = 0;                       
        ALU_sel_B = 1;                       
        DataMem_WrEn = 0;                              
        RegFile_WrEn = 1;                           
        WB_sel = 0;                          
        data_size = 3'b000;                  
        ImmExt = {instr_i[31:12], 12'b0};    
        ALUControl = 4'b1111;               
    end
    OpcodeBranch:begin
        Branch = 1;                                                                     
        Jump = 0;                                                                       
        ALU_sel_A = 0;                                                                  
        ALU_sel_B = 0;                                                                  
        DataMem_WrEn = 0;                                                                         
        RegFile_WrEn = 0;                                                                      
        WB_sel = 0;                                                                     
        data_size = 3'b000;                                                             
        ImmExt = {{20{instr_i[31]}}, instr_i[7], instr_i[30:25], instr_i[11:8], 1'b0};  
        case(funct3)
            F3_BEQ: ALUControl = 4'b1010;
            F3_BNE: ALUControl = 4'b1011;
            F3_BLT: ALUControl = 4'b1000;
            F3_BGE: ALUControl = 4'b1100;
            F3_BLTU:ALUControl = 4'b1001;
            F3_BGEU:ALUControl = 4'b1101;         
            default:ALUControl = 4'b0000;
        endcase
    end
    OpcodeJalr:begin
        Branch = 0;                                     
        Jump = 1;                                       
        ALU_sel_A = 1;                                  
        ALU_sel_B = 0;                                  
        DataMem_WrEn = 0;                                         
        RegFile_WrEn = 1;                                      
        WB_sel = 0;                                     
        JALR_sel = 1;                                   
        data_size = 3'b000;                             
        ImmExt = {{20{instr_i[31]}}, instr_i[31:20]};   
        ALUControl = 4'b1110; //PC + 4                 
    end
    OpcodeJal:begin
        Branch = 0;                                     
        Jump = 1;                                       
        ALU_sel_A = 1;                                  
        ALU_sel_B = 0;                                  
        DataMem_WrEn = 0;                                         
        RegFile_WrEn = 1;                                      
        WB_sel = 0;                                     
        data_size = 3'b000;                             
        ImmExt = {{12{instr_i[31]}}, instr_i[19:12], instr_i[20], instr_i[30:21], 1'b0}; 
        ALUControl = 4'b1110; //PC + 4
    end
    endcase
end

endmodule

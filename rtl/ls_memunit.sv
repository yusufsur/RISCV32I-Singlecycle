//////////////////////////////////////////////////////////////////////////////////
// Engineer: Yusuf SUR
// Engineer: yusuf.sur@sabanciuniv.edu
//////////////////////////////////////////////////////////////////////////////////
module ls_memunit (
    input logic [31:0] data_in,             // core
    input logic [31:0] data_in_mem,         // memory
    input logic [2:0] data_size,            // signedbyte hword sigword unsigbyte
    output logic [31:0] data_out_2regfile, 
    output logic [31:0] data_out_2mem,      
    output logic [3:0] data_lengthtype     //type indicator for dmem
);

    always_comb begin
        case(data_size)
            3'b000: begin // signed byte
                data_out_2regfile = {{24{data_in_mem[7]}}, data_in_mem[7:0]};
                data_out_2mem = {{24{1'b0}}, data_in[7:0]}; //SB
                data_lengthtype = 4'b1;
            end
            3'b001: begin // signed hword
                data_out_2regfile = {{16{data_in_mem[15]}}, data_in_mem[15:0]};
                data_out_2mem = {{16{1'b0}}, data_in[15:0]}; //SH
                data_lengthtype = 4'b11;
            end
            3'b010: begin //signed word
                data_out_2regfile = data_in_mem; //forget signed
                data_out_2mem = data_in; //SW
                data_lengthtype = 4'b1111;
            end
            3'b100: begin //unsigned byte
                data_out_2regfile = {{24{1'b0}}, data_in_mem[7:0]};
                data_out_2mem = {{24{1'b0}}, data_in[7:0]};
                data_lengthtype = 4'b1;
            end
            3'b101: begin // unsig hword
                data_out_2regfile = {{16{1'b0}}, data_in_mem[15:0]};
                data_out_2mem = {{16{1'b0}}, data_in[15:0]};
                data_lengthtype = 4'b11;
            end
            default: begin
                data_out_2regfile = data_in_mem;
                data_out_2mem = data_in;
                data_lengthtype = 4'b1111;
            end
        endcase
    end

endmodule

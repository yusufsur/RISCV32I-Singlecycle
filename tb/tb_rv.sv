//////////////////////////////////////////////////////////////////////////////////
// Engineer: Yusuf SUR
// Engineer: yusuf.sur@sabanciuniv.edu
//////////////////////////////////////////////////////////////////////////////////
module tb_rv
  import riscv_pkg::*;
();

  parameter IMemInitFile = "imem.mem";
  parameter DMemInitFile = "dmem.mem";

// Signal Declerations
  logic                       clk;
  logic                       rstn;
  logic [riscv_pkg::XLEN-1:0] addr;
  logic                       update;
  logic [riscv_pkg::XLEN-1:0] data;
  logic [riscv_pkg::XLEN-1:0] pc;
  logic [riscv_pkg::XLEN-1:0] instr;
  logic [                4:0] reg_addr;
  logic [riscv_pkg::XLEN-1:0] reg_data;
  logic [riscv_pkg::XLEN-1:0] mem_addr;
  logic [riscv_pkg::XLEN-1:0] mem_data;
  logic                       mem_wrt;
  logic                       mem_read;


  // DUT
  riscv_singlecycle 
    #(.IMemInitFile(IMemInitFile),
      .DMemInitFile(DMemInitFile))
  core_ut (
    .clk_i(clk),
    .rstn_i(rstn),
    .addr_i(addr),
    .update_o(update),
    .data_o(data),
    .pc_o(pc),
    .instr_o(instr),
    .reg_addr_o(reg_addr),
    .reg_data_o(reg_data),
    .mem_addr_o(mem_addr),
    .mem_data_o(mem_data),
    .mem_wrt_o(mem_wrt),
    .mem_read_o(mem_read)
  );


initial begin
  forever begin
    clk = 0;
    #1;
    clk = 1;
    #1;
  end
end

initial begin
  rstn = 0;
  addr = 32'h8000_0000;
  #4;
  rstn = 1;
//  while (instr != 0) begin
//      #2;
//  end
//  $finish;
end

string golden [$];

function automatic string rstrip(input string s);
    while( s.len() && ((s[s.len()-1] == "\n") || (s[s.len()-1] == "\r")) )
        s = s.substr(0,s.len()-2);
    return s;
endfunction

task automatic load_golden_from_file(input string fname);
    int fd; 
    string line;
    fd = $fopen(fname,"r");
    if(fd == 0) $fatal(1,"[TB] Couldnt open golden file: %s",fname);
    while ($fgets(line,fd)) golden.push_back(rstrip(line));
    $fclose(fd);
    $display("[TB] golden is read. total line: %0d", golden.size());
endtask

function automatic string make_log_line();
    string s;
    s = $sformatf("0x%08h (0x%08h)",pc,instr);
    if (reg_addr == 0) begin;
        s = $sformatf("0x%08h (0x%08h)",pc,instr);
    end else begin //if(reg_addr != 5'd0)
        s = $sformatf("0x%08h (0x%08h)",pc,instr);
        if (reg_addr > 9) 
            s = {s, $sformatf(" x%0d 0x%08h",reg_addr,reg_data)};
        else 
            s = {s, $sformatf(" x%0d  0x%08h",reg_addr,reg_data)};
    end 
    
    if(mem_wrt||mem_read) begin
        s = {s, $sformatf(" mem 0x%08h 0x%08h", mem_addr, mem_data)};
    end
    return s;
endfunction

int idx = 0;
int pass_cnt = 0;
int fail_cnt = 0;
int max_print = 2000;

initial begin
    load_golden_from_file("base_tests_golden_log.txt");
    @(posedge rstn);
    @(posedge clk); //wait 1 clk
//    #0.1; // ensure
    while (idx != golden.size()) begin
        automatic string got = make_log_line(); 
        automatic string exp = (idx < golden.size()) ? golden[idx] : "";;
        if(got==exp) begin
            pass_cnt++;
            if(idx < max_print) $display("PASS [%0d] %s",idx,got);
        end else begin
            fail_cnt++;
            if(fail_cnt <= max_print) $display("FAIL [%0d]\n EXP: %s\n GOT: %s",idx,exp,got);
        end
        idx++;
        @(posedge clk);
        
    end
    $display("\n[TB] Finished: total=0%d PASS=%0d FAIL=%0d\n", idx, pass_cnt,fail_cnt);
    //if(fail_cnt ==0) $finish; 
     if(fail_cnt !== 0) $fatal(1,"[TB] Golden mismatch. FAIL=%0d", fail_cnt);    
    $finish;
end

endmodule

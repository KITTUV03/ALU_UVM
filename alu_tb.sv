// ██╗  ██╗██╗████████╗████████╗██╗   ██╗
// ██║ ██╔╝██║╚══██╔══╝╚══██╔══╝██║   ██║
// █████╔╝ ██║   ██║      ██║   ██║   ██║
// ██╔═██╗ ██║   ██║      ██║   ██║   ██║
// ██║  ██╗██║   ██║      ██║   ╚██████╔╝
// ╚═╝  ╚═╝╚═╝   ╚═╝      ╚═╝    ╚═════╝
//
//                 ██████╗  █████╗ ████████╗███████╗██╗
//                 ██╔══██╗██╔══██╗╚══██╔══╝██╔════╝██║
//                 ██████╔╝███████║   ██║   █████╗  ██║
//                 ██╔═══╝ ██╔══██║   ██║   ██╔══╝  ██║
//                 ██║     ██║  ██║   ██║   ███████╗███████╗
//                 ╚═╝     ╚═╝  ╚═╝   ╚═╝   ╚══════╝╚══════╝


`include "alu_design.sv"
`include "uvm_macros.svh"
`include "alu_package.sv"
module alu_top;
  import uvm_pkg::*;
  import pkg::*;
  
  bit CLK;
  bit RST = 1; 
  
  ALU_DESIGN dut (.INP_VALID(inf.INP_VALID),.OPA(inf.OPA),.OPB(inf.OPB),.CIN(inf.CIN),.CLK(inf.CLK),.RST(RST),.CMD(inf.CMD),.CE(inf.CE),.MODE(inf.MODE),.COUT(inf.COUT),.OFLOW(inf.OFLOW),.RES(inf.RES),.G(inf.G),.L(inf.L),.E(inf.E),.ERR(inf.ERR));
  
  always #((`TIME_PERIOD)/2) CLK = ~CLK;
  
  alu_intf inf(CLK,RST);
  
  task apply_reset;
    RST=`RESET_ASSERT
    repeat(4) `CLOCK_DELAY
    RST=`RESET_DEASSERT
  endtask

  initial begin
    uvm_config_db #(virtual alu_intf)::set(null,"*","vif",inf);
  end

  initial begin
    apply_reset;
  end
    
  initial begin
    `WAVEFORM
  end

  initial begin
    run_test("base_test");
  end

endmodule


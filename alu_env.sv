`ifndef ALU_ENV
`define ALU_ENV

class alu_env extends uvm_env;
  `uvm_component_utils(alu_env)
  `COMP_CONSTRUCTOR(alu_env)
  
  alu_agent agt;
  alu_scoreboard scb;
  alu_subscriber sub;
  
  extern function void build_phase(uvm_phase phase);
  extern function void connect_phase(uvm_phase phase);

        
endclass

`endif
    
function void alu_env::build_phase(uvm_phase phase);
  super.build_phase(phase);
  agt=alu_agent::type_id::create("agt",this);
  scb=alu_scoreboard::type_id::create("scb",this);
  sub=alu_subscriber::type_id::create("sub",this);

endfunction
    
function void alu_env::connect_phase(uvm_phase phase);
    super.connect_phase(phase);
  agt.mon.ap_port.connect(scb.ap_imp);
  agt.mon.ap_port.connect(sub.analysis_export);

endfunction

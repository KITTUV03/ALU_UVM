`ifndef SUBS
`define SUBS

class alu_subscriber extends uvm_subscriber #(alu_trans);

  `uvm_component_utils(alu_subscriber)
   alu_trans packet;

  covergroup cvg;

   command: coverpoint packet.CMD;
   mode: coverpoint packet.MODE;
   valid: coverpoint packet.INP_VALID;

    covers: cross mode,command;

  endgroup
  
  function new(string name="alu_subscriber",uvm_component parent);
    super.new(name,parent);
    cvg = new();
  endfunction


  
  function void write(alu_trans t);
    packet = t;
    cvg.sample();
  endfunction
  
  
  function void report_phase(uvm_phase phase);
    $display("%0f",cvg.get_coverage());
  endfunction
  

endclass

`endif

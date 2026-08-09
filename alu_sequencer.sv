`ifndef SQR
`define SQR

class alu_sequencer extends uvm_sequencer#(alu_trans);
  
  `uvm_component_utils(alu_sequencer)
  `COMP_CONSTRUCTOR(alu_sequencer)
  
endclass

`endif

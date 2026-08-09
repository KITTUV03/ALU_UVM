`ifndef ALU_SUBS
`define ALU_SUBS

class alu_subscriber extends uvm_subscriber #(alu_trans);

  `uvm_component_utils(alu_subscriber)
  `COMP_CONSTRUCTOR(alu_subscriber)

  virtual function void write(alu_trans t);
    // coverage collection
  endfunction

endclass

`endif

`ifndef TRANS
`define TRANS

typedef enum {CLEAR,SET_A,SET_B,SET_BOTH} inp_val;
typedef enum {ZERO,LOW_RANGE,MID_RANGE,UPPER_RANGE,MAX} operand_range;

class alu_trans extends uvm_sequence_item;
  `OBJ_CONSTRUCTOR(alu_trans)
  
  rand bit [`DATA_WIDTH-1:0] OPA;
  rand bit [`DATA_WIDTH-1:0] OPB;
  rand bit CE;
  rand bit MODE;
  rand bit CIN;
  rand bit [`CMD_WIDTH-1:0] CMD;
  rand bit  [`VALID-1:0] INP_VALID;
  rand inp_val val;
  rand operand_range range;
  bit  [ ((2 * `DATA_WIDTH) -1):0] RES;
  bit COUT;
  bit OFLOW;
  logic G;
  logic L;
  logic E;
  bit ERR;
  bit is_timeout;
  
  `uvm_object_utils_begin(alu_trans)
  `uvm_field_int(OPA,       UVM_ALL_ON | UVM_DEC)
  `uvm_field_int(OPB,       UVM_ALL_ON | UVM_DEC)
  `uvm_field_int(CE,        UVM_ALL_ON)
  `uvm_field_int(MODE,      UVM_ALL_ON)
  `uvm_field_int(CIN,       UVM_ALL_ON)
  `uvm_field_int(CMD,       UVM_ALL_ON | UVM_DEC)
  `uvm_field_int(INP_VALID, UVM_ALL_ON | UVM_DEC)
  `uvm_field_int(RES,       UVM_ALL_ON | UVM_DEC)
  `uvm_field_int(COUT,      UVM_ALL_ON)
  `uvm_field_int(OFLOW,     UVM_ALL_ON)
  `uvm_field_int(G,         UVM_ALL_ON)
  `uvm_field_int(L,         UVM_ALL_ON)
  `uvm_field_int(E,         UVM_ALL_ON)
  `uvm_field_int(ERR,       UVM_ALL_ON)
  `uvm_field_int(is_timeout, UVM_ALL_ON)
`uvm_object_utils_end
  
  extern constraint validity;
  extern constraint data_ranges;
  extern constraint active_transfer;

  
  
endclass
`endif



constraint alu_trans::validity
{
  (val == CLEAR)    -> (INP_VALID == 2'b00);
  (val == SET_A)    -> (INP_VALID == 2'b01);
  (val == SET_B)    -> (INP_VALID == 2'b10);
  (val == SET_BOTH) -> (INP_VALID == 2'b11);
}

constraint alu_trans::data_ranges
{
  (range == ZERO) ->
  {
    soft OPA == 'b0;
    soft OPB == 'b0;
  }

  (range == LOW_RANGE) -> 
  {
    soft OPA inside {[1:30]};
    soft OPB inside {[1:30]};
  }

  (range == MID_RANGE) -> 
  {
    soft OPA inside {[31:100]};
    soft OPB inside {[31:100]};
  }

  (range == UPPER_RANGE) -> 
  {
    soft OPA inside {[101:254]};
    soft OPB inside {[101:254]};
  }

  (range == MAX) -> 
  {
    soft OPA == 255;
    soft OPB == 255;
  }
}

 constraint alu_trans::active_transfer
{
  soft CE==1;
}


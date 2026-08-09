`define CLOCK_DELAY @(posedge CLK);

`define Frequency 100.0 // MHz
`define TIME_PERIOD (1000.0/`Frequency) // ns

`define RESET_ASSERT 1'b1;
`define RESET_DEASSERT 1'b0;

`define DATA_WIDTH 8
`define CMD_WIDTH  4
`define VALID      2

`define TIMEOUT_CYCLES 16
`define NUM_IDLE_CYCLES 3

`define COMP_CONSTRUCTOR(CLASS_NAME)\
function new(string name = "CLASS_NAME",uvm_component parent);\
  super.new(name,parent);\
endfunction

`define OBJ_CONSTRUCTOR(CLASS_NAME)\
function new(string name = "CLASS_NAME");\
  super.new(name);\
endfunction

`define WAVEFORM\
 $dumpfile("dump.vcd");\
 $dumpvars;


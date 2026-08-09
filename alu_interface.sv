interface alu_intf(input CLK,input RST);
  
  logic [`DATA_WIDTH-1:0] OPA;
  logic [`DATA_WIDTH-1:0] OPB;
  logic CE;
  logic MODE;
  logic CIN;
  logic [`CMD_WIDTH-1:0] CMD;
  logic  [`VALID-1:0] INP_VALID;
  logic [ ((2 * `DATA_WIDTH) -1):0] RES;
  logic COUT;
  logic OFLOW;
  logic G;
  logic L;
  logic E;
  logic ERR;
  
  clocking drv_cb @(posedge CLK);
    default input #1 output #0;
    output OPA,OPB,CE,MODE,CIN,CMD,INP_VALID;
    input  RES,COUT,OFLOW,G,L,E,ERR;
  endclocking
  
  clocking mon_cb @(posedge CLK);
    default input #1;
    input OPA,OPB,CE,MODE,CIN,CMD,INP_VALID;
    input  RES,COUT,OFLOW,G,L,E,ERR;
  endclocking
  
  modport drv_mp(clocking drv_cb,input CLK,input RST);
  modport mon_mp(clocking mon_cb,input CLK,input RST);

endinterface

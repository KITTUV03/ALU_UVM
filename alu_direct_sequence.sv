`ifndef DIR_SEQ
`define DIR_SEQ

class dir_sequence extends uvm_sequence #(alu_trans);
  `uvm_object_utils(dir_sequence)
  `OBJ_CONSTRUCTOR(dir_sequence)
  alu_trans packet;

  extern task body;
  extern task send_operation(bit mode, bit [3:0] cmd,
                             bit [`DATA_WIDTH-1:0] opa,
                             bit [`DATA_WIDTH-1:0] opb,
                             bit cin);
  extern task send_idle(int count = `NUM_IDLE_CYCLES);

endclass

`endif



task dir_sequence::body;

  `uvm_info(get_type_name(), "=== Starting Directed Sequence ===", UVM_LOW)

  `uvm_info(get_type_name(), "--- Arithmetic Operations (MODE=1) ---", UVM_LOW)

  // CMD 0: ADD
  send_operation(1, 4'd0, 8'd50,  8'd30,  1'b0);
  send_operation(1, 4'd0, 8'd0,   8'd0,   1'b0);   
  send_operation(1, 4'd0, 8'd255, 8'd255, 1'b0); 

  // CMD 1: SUB
  send_operation(1, 4'd1, 8'd50,  8'd30,  1'b0);
  send_operation(1, 4'd1, 8'd10,  8'd20,  1'b0);   
  send_operation(1, 4'd1, 8'd100, 8'd100, 1'b0);  

  // CMD 2: ADD with Carry-In
  send_operation(1, 4'd2, 8'd100, 8'd200, 1'b0);  
  send_operation(1, 4'd2, 8'd100, 8'd200, 1'b1);   

  // CMD 3: SUB with Carry-In
  send_operation(1, 4'd3, 8'd50,  8'd30,  1'b0);   // CIN-0
  send_operation(1, 4'd3, 8'd50,  8'd30,  1'b1);   //CIN -1

  // CMD 4: INC_A
  send_operation(1, 4'd4, 8'd100, 8'd0,   1'b0);   
  send_operation(1, 4'd4, 8'd255, 8'd0,   1'b0);   

  // CMD 5: DEC_A
  send_operation(1, 4'd5, 8'd100, 8'd0,   1'b0);
  send_operation(1, 4'd5, 8'd0,   8'd0,   1'b0);   // Underflow

  // CMD 6: INC_B
  send_operation(1, 4'd6, 8'd0,   8'd100, 1'b0);
  send_operation(1, 4'd6, 8'd0,   8'd255, 1'b0);   // Wrap around

  // CMD 7: DEC_B
  send_operation(1, 4'd7, 8'd0,   8'd100, 1'b0);
  send_operation(1, 4'd7, 8'd0,   8'd0,   1'b0);   // Underflow

  // CMD 8: COMPARE
  send_operation(1, 4'd8, 8'd10,  8'd10,  1'b0);   // Equal
  send_operation(1, 4'd8, 8'd20,  8'd10,  1'b0);   // Greater
  send_operation(1, 4'd8, 8'd10,  8'd20,  1'b0);   // Less

  // CMD 9: MULT_INC 
  send_operation(1, 4'd9, 8'd5,   8'd3,   1'b0);   
  #10;
  send_operation(1, 4'd9, 8'd255, 8'd255, 1'b0);   

  // CMD 10: MULT_SUB 
  send_operation(1, 4'd10, 8'd100, 8'd50, 1'b0);   // (100<<1)-50=150
  #10;
  send_operation(1, 4'd10, 8'd5,   8'd20, 1'b0);   // (5<<1)-20 underflow

  `uvm_info(get_type_name(), "--- Logical Operations (MODE=0) ---", UVM_LOW)

  // CMD 0–7: Basic logic gates
  send_operation(0, 4'd0,  8'hA5, 8'h5A, 1'b0);   // AND
  send_operation(0, 4'd1,  8'hA5, 8'h5A, 1'b0);   // NAND
  send_operation(0, 4'd2,  8'hA5, 8'h5A, 1'b0);   // OR
  send_operation(0, 4'd3,  8'hA5, 8'h5A, 1'b0);   // NOR
  send_operation(0, 4'd4,  8'hA5, 8'h5A, 1'b0);   // XOR
  send_operation(0, 4'd5,  8'hA5, 8'h5A, 1'b0);   // XNOR
  send_operation(0, 4'd6,  8'hA5, 8'd0,  1'b0);   // NOT_A
  send_operation(0, 4'd7,  8'd0,  8'hA5, 1'b0);   // NOT_B

  // CMD 8–11: Shift operations
  send_operation(0, 4'd8,  8'hA5, 8'd0,  1'b0);   // SHR_A
  send_operation(0, 4'd9,  8'hA5, 8'd0,  1'b0);   // SHL_A
  send_operation(0, 4'd10, 8'd0,  8'hA5, 1'b0);   // SHR_B
  send_operation(0, 4'd11, 8'd0,  8'hA5, 1'b0);   // SHL_B

  // CMD 12: Rotate Left — various amounts
  send_operation(0, 4'd12, 8'hA5, 8'd1,  1'b0);   // Rotate left by 1
  send_operation(0, 4'd12, 8'hA5, 8'd3,  1'b0);   // Rotate left by 3 (1+2)
  send_operation(0, 4'd12, 8'hA5, 8'd7,  1'b0);   // Rotate left by 7 (1+2+4)

  // CMD 13: Rotate Right — various amounts
  send_operation(0, 4'd13, 8'hA5, 8'd1,  1'b0);   // Rotate right by 1
  send_operation(0, 4'd13, 8'hA5, 8'd3,  1'b0);   // Rotate right by 3

  // Rotate with upper bits set (ERR expected)
  send_operation(0, 4'd12, 8'hFF, 8'h13, 1'b0);   // ROT_L, OPB[4]=1 → ERR
  send_operation(0, 4'd13, 8'hFF, 8'h13, 1'b0);   // ROT_R, OPB[4]=1 → ERR

  `uvm_info(get_type_name(), "=== Directed Sequence Complete ===", UVM_LOW)
endtask


task dir_sequence::send_operation(
  bit mode, bit [3:0] cmd,
  bit [`DATA_WIDTH-1:0] opa,
  bit [`DATA_WIDTH-1:0] opb,
  bit cin
);
  packet = alu_trans::type_id::create("op_pkt");
  start_item(packet);
  if (!packet.randomize() with {
    packet.val  == SET_BOTH;
    packet.CMD  == cmd;
    packet.MODE == mode;
    packet.OPA  == opa;
    packet.OPB  == opb;
    packet.CIN  == cin;
    packet.CE   == 1;
  })
    `uvm_fatal("RAND_FAIL", "Operation randomization failed")
  finish_item(packet);

//   send_idle();
endtask


task dir_sequence::send_idle(int count = `NUM_IDLE_CYCLES);
  repeat (count) begin
    packet = alu_trans::type_id::create("idle_pkt");
    start_item(packet);
    if (!packet.randomize() with {
      packet.val == CLEAR;
      packet.CE  == 1;
    })
      `uvm_fatal("RAND_FAIL", "Idle randomization failed")
    finish_item(packet);
  end
endtask

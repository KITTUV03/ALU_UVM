`ifndef WAIT_SEQ
`define WAIT_SEQ

class alu_wait_cycle extends uvm_sequence #(alu_trans);
  `uvm_object_utils(alu_wait_cycle)
  `OBJ_CONSTRUCTOR(alu_wait_cycle)
  alu_trans packet;

  extern task body;
  extern task send_partial_a(bit [3:0] cmd, bit mode,
                             bit [`DATA_WIDTH-1:0] opa, bit cin);
  extern task send_partial_b(bit [3:0] cmd, bit mode,
                             bit [`DATA_WIDTH-1:0] opb, bit cin);
  extern task send_both(bit [3:0] cmd, bit mode,
                        bit [`DATA_WIDTH-1:0] opa,
                        bit [`DATA_WIDTH-1:0] opb, bit cin);
  extern task send_idle(int count = `NUM_IDLE_CYCLES);

endclass


class alu_random_sequence extends uvm_sequence #(alu_trans);
  `uvm_object_utils(alu_random_sequence)
  `OBJ_CONSTRUCTOR(alu_random_sequence)
  alu_trans packet;

  rand int unsigned num_txns;
  constraint default_count { num_txns inside {[80:150]}; }

  extern task body;

endclass

`endif


task alu_wait_cycle::body;

  `uvm_info(get_type_name(), "=== Starting Protocol Test Sequence ===", UVM_LOW)

  
  `uvm_info(get_type_name(), "--- Scenario 1: OPA first, then OPB ---", UVM_MEDIUM)
  send_partial_a(4'd0, 1'b1, 8'd40, 1'b0);        // INP_VALID=01, OPA=40
  send_partial_a(4'd0, 1'b1, 8'd45, 1'b0);        // INP_VALID=01, OPA=40

  send_partial_b(4'd0, 1'b1, 8'd25, 1'b0);         // INP_VALID=10, OPB=25

  `uvm_info(get_type_name(), "--- Scenario 2: OPB first, then OPA ---", UVM_MEDIUM)
  send_partial_b(4'd1, 1'b1, 8'd30, 1'b0);         // INP_VALID=10, OPB=30
  send_idle(2);
  send_partial_a(4'd1, 1'b1, 8'd50, 1'b0);         // INP_VALID=01, OPA=50
  send_idle(4);                                      // Wait for result: SUB(50,30)=20

  `uvm_info(get_type_name(), "--- Scenario 3: OPA overwrite ---", UVM_MEDIUM)
  send_partial_a(4'd0, 1'b1, 8'd10, 1'b0);         // OPA=10
  send_idle(1);
  send_partial_a(4'd0, 1'b1, 8'd25, 1'b0);         // Overwrite OPA=25
  send_idle(1);
  send_partial_b(4'd0, 1'b1, 8'd5, 1'b0);          // OPB=5
  send_idle(4);                                      // ADD(25,5)=30

  `uvm_info(get_type_name(), "--- Scenario 4: OPB overwrite ---", UVM_MEDIUM)
  send_partial_b(4'd0, 1'b1, 8'd100, 1'b0);        // OPB=100
  send_idle(1);
  send_partial_b(4'd0, 1'b1, 8'd200, 1'b0);        // Overwrite OPB=200
  send_idle(1);
  send_partial_a(4'd0, 1'b1, 8'd55, 1'b0);         // OPA=55
  send_idle(4);                                      // ADD(55,200)=255

  `uvm_info(get_type_name(), "--- Scenario 5: Timeout detection ---", UVM_MEDIUM)
  repeat(17) begin
  send_partial_a(4'd2, 1'b1, 8'd77, 1'b0);         // OPA=77, waiting for OPB
  end

  send_idle(1);                                      // ADD(55,200)=255

  `uvm_info(get_type_name(), "--- Scenario 5: Timeout detection ---", UVM_MEDIUM)
  send_partial_b(4'd2, 1'b1, 8'd77, 1'b0);         // OPA=77, waiting for OPB
  send_idle(16);                                      // ADD(55,200)=255
  
  send_idle(1);                                      // ADD(55,200)=255

  `uvm_info(get_type_name(), "--- Scenario 6: Back-to-back operations ---", UVM_MEDIUM)
  send_both(4'd0, 1'b1, 8'd10, 8'd20, 1'b0);       // ADD(10,20)
  send_idle(3);
  send_both(4'd1, 1'b1, 8'd50, 8'd30, 1'b0);       // SUB(50,30)
  send_idle(3);
  send_both(4'd4, 1'b1, 8'd99, 8'd0, 1'b0);        // INC_A(99)
  send_idle(4);

  `uvm_info(get_type_name(), "--- Scenario 7: Partial capture, logical mode ---", UVM_MEDIUM)
  send_partial_a(4'd0, 1'b0, 8'hFF, 1'b0);       
  send_idle(3);
  send_partial_b(4'd0, 1'b0, 8'h0F, 1'b0);         
  send_idle(4);                                      

  `uvm_info(get_type_name(), "--- Scenario 8: Partial + multi-cycle ---", UVM_MEDIUM)
  send_partial_a(4'd9, 1'b1, 8'd3, 1'b0);          // OPA=3
  send_idle(2);
  send_partial_b(4'd9, 1'b1, 8'd4, 1'b0);          // OPB=4
  send_idle(5);                                      // MULT_INC(3,4)=(3+1)*(4+1)=20

  `uvm_info(get_type_name(), "=== Protocol Test Sequence Complete ===", UVM_LOW)

endtask



task alu_wait_cycle::send_partial_a(
  bit [3:0] cmd, bit mode,
  bit [`DATA_WIDTH-1:0] opa, bit cin
);
  packet = alu_trans::type_id::create("partial_a");
  start_item(packet);
  if (!packet.randomize() with {
    packet.val  == SET_A;
    packet.CMD  == local::cmd;
    packet.MODE == local::mode;
    packet.OPA  == local::opa;
    packet.CIN  == local::cin;
    packet.CE   == 1;
  })
    `uvm_fatal("RAND_FAIL", "Partial_A randomization failed")
  finish_item(packet);
endtask


task alu_wait_cycle::send_partial_b(
  bit [3:0] cmd, bit mode,
  bit [`DATA_WIDTH-1:0] opb, bit cin
);
  packet = alu_trans::type_id::create("partial_b");
  start_item(packet);
  if (!packet.randomize() with {
    packet.val  == SET_B;
    packet.CMD  == local::cmd;
    packet.MODE == local::mode;
    packet.OPB  == local::opb;
    packet.CIN  == local::cin;
    packet.CE   == 1;
  })
    `uvm_fatal("RAND_FAIL", "Partial_B randomization failed")
  finish_item(packet);
endtask


task alu_wait_cycle::send_both(
  bit [3:0] cmd, bit mode,
  bit [`DATA_WIDTH-1:0] opa,
  bit [`DATA_WIDTH-1:0] opb, bit cin
);
  packet = alu_trans::type_id::create("both_pkt");
  start_item(packet);
  if (!packet.randomize() with {
    packet.val  == SET_BOTH;
    packet.CMD  == local::cmd;
    packet.MODE == local::mode;
    packet.OPA  == local::opa;
    packet.OPB  == local::opb;
    packet.CIN  == local::cin;
    packet.CE   == 1;
  })
    `uvm_fatal("RAND_FAIL", "Both randomization failed")
  finish_item(packet);
endtask


task alu_wait_cycle::send_idle(int count = `NUM_IDLE_CYCLES);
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


task alu_random_sequence::body;
  `uvm_info(get_type_name(),
    $sformatf("=== Starting Random Sequence (%0d transactions) ===", num_txns), UVM_LOW)

  repeat (num_txns) begin
    packet = alu_trans::type_id::create("rand_pkt");
    start_item(packet);
    if (!packet.randomize())
      `uvm_fatal("RAND_FAIL", "Random transaction randomization failed")
    finish_item(packet);
  end

  repeat (5) begin
    packet = alu_trans::type_id::create("flush_pkt");
    start_item(packet);
    if (!packet.randomize() with {
      packet.val == CLEAR;
      packet.CE  == 1;
    })
      `uvm_fatal("RAND_FAIL", "Flush idle randomization failed")
    finish_item(packet);
  end

  `uvm_info(get_type_name(), "=== Random Sequence Complete ===", UVM_LOW)
endtask

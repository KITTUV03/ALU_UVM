`ifndef MON
`define MON


class alu_monitor extends uvm_monitor;

  `uvm_component_utils(alu_monitor)
  `COMP_CONSTRUCTOR(alu_monitor)

  uvm_analysis_port #(alu_trans) ap_port;
  virtual alu_intf mvif;

  protected bit [`DATA_WIDTH-1:0] stored_opa, stored_opb;
  protected bit                   opa_valid, opb_valid;
  protected bit [`CMD_WIDTH-1:0]  stored_cmd;
  protected bit                   stored_mode, stored_cin, stored_ce;
  protected int                   wait_counter;

  extern function void build_phase(uvm_phase phase);
  extern task          run_phase(uvm_phase phase);
  extern task          process_cycle();
  extern task          sample_and_send(
                         bit [`DATA_WIDTH-1:0] txn_opa,
                         bit [`DATA_WIDTH-1:0] txn_opb,
                         bit [`CMD_WIDTH-1:0]  txn_cmd,
                         bit txn_mode, bit txn_cin, bit txn_ce,
                         bit is_multicycle
                       );
  extern task          send_timeout_transaction();
  extern function void clear_state();

endclass

`endif


function void alu_monitor::build_phase(uvm_phase phase);
  super.build_phase(phase);
  if (!uvm_config_db#(virtual alu_intf)::get(this, "", "vif", mvif))
    `uvm_fatal(get_type_name(), "Virtual interface not found in config_db")
  ap_port = new("ap_port", this);
endfunction


task alu_monitor::run_phase(uvm_phase phase);
  super.run_phase(phase);
  clear_state();

  @(posedge mvif.CLK);
  wait (mvif.RST === 1'b0);

  `uvm_info(get_type_name(), "Protocol-aware monitor started", UVM_LOW)

  forever begin
    @(mvif.mon_cb);

    if (mvif.RST === 1'b1) begin
      clear_state();
      `uvm_info(get_type_name(), "Reset detected — state cleared", UVM_MEDIUM)
      continue;
    end

    process_cycle();
  end
endtask


task alu_monitor::process_cycle();
  bit [1:0]              cur_inp_valid = mvif.mon_cb.INP_VALID;
  bit [`DATA_WIDTH-1:0]  cur_opa       = mvif.mon_cb.OPA;
  bit [`DATA_WIDTH-1:0]  cur_opb       = mvif.mon_cb.OPB;
  bit [`CMD_WIDTH-1:0]   cur_cmd       = mvif.mon_cb.CMD;
  bit                    cur_mode      = mvif.mon_cb.MODE;
  bit                    cur_cin       = mvif.mon_cb.CIN;
  bit                    cur_ce        = mvif.mon_cb.CE;

  bit prev_both_valid = opa_valid && opb_valid;

  case (cur_inp_valid)

    2'b01: begin 
      stored_opa  = cur_opa;
      stored_cmd  = cur_cmd;
      stored_mode = cur_mode;
      stored_cin  = cur_cin;
      stored_ce   = cur_ce;
      opa_valid   = 1;
      wait_counter = 0;
      `uvm_info(get_type_name(),
        $sformatf("Partial capture: OPA=%0d  CMD=%0d MODE=%0b (waiting for OPB)",
                  cur_opa, cur_cmd, cur_mode), UVM_HIGH)
    end

    2'b10: begin  
      stored_opb  = cur_opb;
      stored_cmd  = cur_cmd;
      stored_mode = cur_mode;
      stored_cin  = cur_cin;
      stored_ce   = cur_ce;
      opb_valid   = 1;
      wait_counter = 0;
      `uvm_info(get_type_name(),
        $sformatf("Partial capture: OPB=%0d  CMD=%0d MODE=%0b (waiting for OPA)",
                  cur_opb, cur_cmd, cur_mode), UVM_HIGH)
    end

    2'b11: begin  
      stored_opa  = cur_opa;
      stored_opb  = cur_opb;
      stored_cmd  = cur_cmd;
      stored_mode = cur_mode;
      stored_cin  = cur_cin;
      stored_ce   = cur_ce;
      opa_valid   = 1;
      opb_valid   = 1;
      wait_counter = 0;
      `uvm_info(get_type_name(),
        $sformatf("Full capture: OPA=%0d OPB=%0d CMD=%0d MODE=%0b",
                  cur_opa, cur_opb, cur_cmd, cur_mode), UVM_HIGH)
    end

    2'b00: begin  
      if ((opa_valid && !opb_valid) || (!opa_valid && opb_valid)) begin
        wait_counter++;
        if (wait_counter >= `TIMEOUT_CYCLES) begin
          `uvm_info(get_type_name(),
            $sformatf("TIMEOUT after %0d idle cycles (opa_valid=%0b opb_valid=%0b)",
                      wait_counter, opa_valid, opb_valid), UVM_MEDIUM)
          send_timeout_transaction();
          clear_state();
          return;
        end
      end
    end

  endcase
 
  if (opa_valid && opb_valid) begin
    bit is_new_computation = !prev_both_valid || (cur_inp_valid != 2'b00);

    if (is_new_computation && stored_ce) begin
      automatic bit [`DATA_WIDTH-1:0] txn_opa = stored_opa;
      automatic bit [`DATA_WIDTH-1:0] txn_opb = stored_opb;
      automatic bit [`CMD_WIDTH-1:0]  txn_cmd = stored_cmd;
      automatic bit txn_mode = stored_mode;
      automatic bit txn_cin  = stored_cin;
      automatic bit txn_ce   = stored_ce;
      automatic bit is_mc    = (txn_mode && (txn_cmd == 4'b1001 || txn_cmd == 4'b1010));

      `uvm_info(get_type_name(),
        $sformatf("Operation triggered: MODE=%0b CMD=%0d OPA=%0d OPB=%0d multi_cycle=%0b",
                  txn_mode, txn_cmd, txn_opa, txn_opb, is_mc), UVM_MEDIUM)

      opa_valid    = 0;
      opb_valid    = 0;
      wait_counter = 0;

      fork
        sample_and_send(txn_opa, txn_opb, txn_cmd, txn_mode, txn_cin, txn_ce, is_mc);
      join_none
    end
  end
endtask


task alu_monitor::sample_and_send(
  bit [`DATA_WIDTH-1:0] txn_opa,
  bit [`DATA_WIDTH-1:0] txn_opb,
  bit [`CMD_WIDTH-1:0]  txn_cmd,
  bit txn_mode, bit txn_cin, bit txn_ce,
  bit is_multicycle
);
  alu_trans pkt;
  repeat(2) @(mvif.mon_cb);

  if (is_multicycle) @(mvif.mon_cb);

  pkt = alu_trans::type_id::create("mon_pkt");

  pkt.OPA       = txn_opa;
  pkt.OPB       = txn_opb;
  pkt.CMD       = txn_cmd;
  pkt.MODE      = txn_mode;
  pkt.CIN       = txn_cin;
  pkt.CE        = txn_ce;
  pkt.INP_VALID = 2'b11;     
  pkt.is_timeout = 0;

  pkt.RES   = mvif.mon_cb.RES;
  pkt.COUT  = mvif.mon_cb.COUT;
  pkt.OFLOW = mvif.mon_cb.OFLOW;
  pkt.G     = mvif.mon_cb.G;
  pkt.L     = mvif.mon_cb.L;
  pkt.E     = mvif.mon_cb.E;
  pkt.ERR   = mvif.mon_cb.ERR;

  `uvm_info(get_type_name(), $sformatf(
    "COMPLETE TXN  MODE=%0b CMD=%0d OPA=%0d OPB=%0d CIN=%0b | RES=%0d COUT=%0b OFLOW=%0b G=%0b E=%0b L=%0b ERR=%0b",
    pkt.MODE, pkt.CMD, pkt.OPA, pkt.OPB, pkt.CIN,
    pkt.RES, pkt.COUT, pkt.OFLOW, pkt.G, pkt.E, pkt.L, pkt.ERR), UVM_MEDIUM)

  ap_port.write(pkt);
endtask



task alu_monitor::send_timeout_transaction();
  alu_trans pkt;
  pkt = alu_trans::type_id::create("timeout_pkt");

  pkt.OPA       = stored_opa;
  pkt.OPB       = stored_opb;
  pkt.CMD       = stored_cmd;
  pkt.MODE      = stored_mode;
  pkt.CIN       = stored_cin;
  pkt.CE        = stored_ce;
  pkt.INP_VALID = 2'b00;
  pkt.is_timeout = 1;

  pkt.RES   = mvif.mon_cb.RES;
  pkt.COUT  = mvif.mon_cb.COUT;
  pkt.OFLOW = mvif.mon_cb.OFLOW;
  pkt.G     = mvif.mon_cb.G;
  pkt.L     = mvif.mon_cb.L;
  pkt.E     = mvif.mon_cb.E;
  pkt.ERR   = mvif.mon_cb.ERR;

  `uvm_info(get_type_name(),
    $sformatf("TIMEOUT TXN  CMD=%0d MODE=%0b | DUT ERR=%0b (spec expects ERR=1)",
              pkt.CMD, pkt.MODE, pkt.ERR), UVM_MEDIUM)

  ap_port.write(pkt);
endtask

function void alu_monitor::clear_state();
  stored_opa   = '0;
  stored_opb   = '0;
  opa_valid    = 0;
  opb_valid    = 0;
  stored_cmd   = '0;
  stored_mode  = 0;
  stored_cin   = 0;
  stored_ce    = 0;
  wait_counter = 0;
endfunction

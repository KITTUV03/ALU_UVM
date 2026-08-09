`ifndef ALU_SCO
`define ALU_SCO

class alu_scoreboard extends uvm_scoreboard;

  `uvm_component_utils(alu_scoreboard)
  `COMP_CONSTRUCTOR(alu_scoreboard)

  uvm_analysis_imp #(alu_trans, alu_scoreboard) ap_imp;

  int unsigned pass_count;
  int unsigned fail_count;
  int unsigned timeout_count;

  extern function void build_phase(uvm_phase phase);
  extern function void write(alu_trans pkt);
  extern function void report_phase(uvm_phase phase);

endclass

`endif


function void alu_scoreboard::build_phase(uvm_phase phase);
  super.build_phase(phase);
  ap_imp     = new("ap_imp", this);
  pass_count = 0;
  fail_count = 0;
  timeout_count = 0;
endfunction


function void alu_scoreboard::write(alu_trans pkt);

  bit [2*`DATA_WIDTH-1:0] exp_res;
  bit       exp_cout, exp_oflow, exp_err;
  logic     exp_g, exp_e, exp_l;

  bit mismatch = 0;
  string op_name;

  alu_ref_model::compute_expected(
    pkt, exp_res, exp_cout, exp_oflow, exp_g, exp_e, exp_l, exp_err
  );

  if (pkt.is_timeout) begin
    op_name = "TIMEOUT";
    timeout_count++;
  end else if (pkt.MODE) begin
    case (pkt.CMD)
      4'd0:  op_name = "ADD";
      4'd1:  op_name = "SUB";
      4'd2:  op_name = "ADD_CIN";
      4'd3:  op_name = "SUB_CIN";
      4'd4:  op_name = "INC_A";
      4'd5:  op_name = "DEC_A";
      4'd6:  op_name = "INC_B";
      4'd7:  op_name = "DEC_B";
      4'd8:  op_name = "COMPARE";
      4'd9:  op_name = "MULT_INC";
      4'd10: op_name = "MULT_SUB";
      default: op_name = $sformatf("ARITH_CMD%0d", pkt.CMD);
    endcase
  end else begin
    case (pkt.CMD)
      4'd0:  op_name = "AND";
      4'd1:  op_name = "NAND";
      4'd2:  op_name = "OR";
      4'd3:  op_name = "NOR";
      4'd4:  op_name = "XOR";
      4'd5:  op_name = "XNOR";
      4'd6:  op_name = "NOT_A";
      4'd7:  op_name = "NOT_B";
      4'd8:  op_name = "SHR_A";
      4'd9:  op_name = "SHL_A";
      4'd10: op_name = "SHR_B";
      4'd11: op_name = "SHL_B";
      4'd12: op_name = "ROT_LEFT";
      4'd13: op_name = "ROT_RIGHT";
      default: op_name = $sformatf("LOGIC_CMD%0d", pkt.CMD);
    endcase
  end


  if (!pkt.is_timeout && (pkt.RES !== exp_res)) begin
    `uvm_error(get_type_name(), $sformatf(
      "[%s] RES MISMATCH: OPA=%0d OPB=%0d CIN=%0b | DUT=%0d  EXP=%0d",
      op_name, pkt.OPA, pkt.OPB, pkt.CIN, pkt.RES, exp_res))
    mismatch = 1;
  end

  if (!pkt.is_timeout && (pkt.COUT !== exp_cout)) begin
    `uvm_error(get_type_name(), $sformatf(
      "[%s] COUT MISMATCH: OPA=%0d OPB=%0d | DUT=%0b  EXP=%0b",
      op_name, pkt.OPA, pkt.OPB, pkt.COUT, exp_cout))
    mismatch = 1;
  end

  if (!pkt.is_timeout && (pkt.OFLOW !== exp_oflow)) begin
    `uvm_error(get_type_name(), $sformatf(
      "[%s] OFLOW MISMATCH: OPA=%0d OPB=%0d | DUT=%0b  EXP=%0b",
      op_name, pkt.OPA, pkt.OPB, pkt.OFLOW, exp_oflow))
    mismatch = 1;
  end

  if (!pkt.is_timeout && (pkt.G !== exp_g)) begin
    `uvm_error(get_type_name(), $sformatf(
      "[%s] G MISMATCH: OPA=%0d OPB=%0d | DUT=%0b  EXP=%0b",
      op_name, pkt.OPA, pkt.OPB, pkt.G, exp_g))
    mismatch = 1;
  end

  if (!pkt.is_timeout && (pkt.E !== exp_e)) begin
    `uvm_error(get_type_name(), $sformatf(
      "[%s] E MISMATCH: OPA=%0d OPB=%0d | DUT=%0b  EXP=%0b",
      op_name, pkt.OPA, pkt.OPB, pkt.E, exp_e))
    mismatch = 1;
  end

  if (!pkt.is_timeout && (pkt.L !== exp_l)) begin
    `uvm_error(get_type_name(), $sformatf(
      "[%s] L MISMATCH: OPA=%0d OPB=%0d | DUT=%0b  EXP=%0b",
      op_name, pkt.OPA, pkt.OPB, pkt.L, exp_l))
    mismatch = 1;
  end

  if (pkt.ERR !== exp_err) begin
    `uvm_error(get_type_name(), $sformatf(
      "[%s] ERR MISMATCH: OPA=%0d OPB=%0d | DUT=%0b  EXP=%0b",
      op_name, pkt.OPA, pkt.OPB, pkt.ERR, exp_err))
    mismatch = 1;
  end

  if (!mismatch) begin
    pass_count++;
    `uvm_info(get_type_name(), $sformatf(
      "[%s] PASS: OPA=%0d OPB=%0d CIN=%0b → RES=%0d COUT=%0b OFLOW=%0b ERR=%0b",
      op_name, pkt.OPA, pkt.OPB, pkt.CIN, pkt.RES, pkt.COUT, pkt.OFLOW, pkt.ERR), UVM_MEDIUM)
  end else begin
    fail_count++;
  end

endfunction


function void alu_scoreboard::report_phase(uvm_phase phase);
  super.report_phase(phase);
  `uvm_info(get_type_name(), "\n========================================", UVM_LOW)
  `uvm_info(get_type_name(), "       SCOREBOARD SUMMARY", UVM_LOW)
  `uvm_info(get_type_name(), "========================================", UVM_LOW)
  `uvm_info(get_type_name(), $sformatf("  Total transactions : %0d", pass_count + fail_count), UVM_LOW)
  `uvm_info(get_type_name(), $sformatf("  PASSED             : %0d", pass_count), UVM_LOW)
  `uvm_info(get_type_name(), $sformatf("  FAILED             : %0d", fail_count), UVM_LOW)
  `uvm_info(get_type_name(), $sformatf("  Timeouts checked   : %0d", timeout_count), UVM_LOW)
  `uvm_info(get_type_name(), "========================================\n", UVM_LOW)

  if (fail_count > 0)
    `uvm_error(get_type_name(), $sformatf("TEST FAILED — %0d mismatches detected!", fail_count))
  else
    `uvm_info(get_type_name(), "TEST PASSED — All comparisons matched.", UVM_LOW)
endfunction

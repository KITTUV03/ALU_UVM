`ifndef ALU_REF
`define ALU_REF


class alu_ref_model;

  static function void compute_expected(
    input  alu_trans txn,
    output bit [2*`DATA_WIDTH-1:0] exp_res,
    output bit       exp_cout,
    output bit       exp_oflow,
    output logic     exp_g,
    output logic     exp_e,
    output logic     exp_l,
    output bit       exp_err
  );

    bit [`DATA_WIDTH-1:0] au_tmp1, au_tmp2;
    bit [`DATA_WIDTH-1:0] rot_stage1, rot_stage2;

    exp_res   = '0;
    exp_cout  = 1'b0;
    exp_oflow = 1'b0;
    exp_g     = 1'b0;
    exp_e     = 1'b0;
    exp_l     = 1'b0;
    exp_err   = 1'b0;

    if (txn.is_timeout) begin
      exp_err = 1'b1;
      return;
    end

    if (txn.MODE) begin
      case (txn.CMD)
        4'b0000: begin  // ADD
          exp_res  = txn.OPA + txn.OPB;
          exp_cout = exp_res[`DATA_WIDTH] ? 1'b1 : 1'b0;
        end

        4'b0001: begin  // SUB
          exp_oflow = (txn.OPA < txn.OPB) ? 1'b1 : 1'b0;
          exp_res   = txn.OPA - txn.OPB;
        end

        4'b0010: begin  // ADD with Carry-In
          exp_res  = txn.OPA + txn.OPB + txn.CIN;
          exp_cout = exp_res[`DATA_WIDTH] ? 1'b1 : 1'b0;
        end

        4'b0011: begin  // SUB with Carry-In
          exp_oflow = (txn.OPA < txn.OPB) ? 1'b1 : 1'b0;
          exp_res   = txn.OPA - txn.OPB - txn.CIN;
        end

        4'b0100: begin  // INC_A  (spec: OPA + 1)
          exp_res = txn.OPA + 1;
        end

        4'b0101: begin  // DEC_A  (spec: OPA - 1)
          exp_res = txn.OPA - 1;
        end

        4'b0110: begin  // INC_B  (spec: OPB + 1)
          exp_res = txn.OPB + 1;
        end

        4'b0111: begin  // DEC_B  (spec: OPB - 1)
          exp_res = txn.OPB - 1;
        end

        4'b1000: begin  // COMPARE
          exp_res = '0;
          if (txn.OPA == txn.OPB) begin
            exp_e = 1'b1;  exp_g = 1'bz;  exp_l = 1'bz;
          end
          else if (txn.OPA > txn.OPB) begin
            exp_e = 1'bz;  exp_g = 1'b1;  exp_l = 1'bz;
          end
          else begin
            exp_e = 1'bz;  exp_g = 1'bz;  exp_l = 1'b1;
          end
        end

        4'b1001: begin  
          au_tmp1 = txn.OPA + 1;  // 8-bit, wraps at 255
          au_tmp2 = txn.OPB + 1;
          exp_res = au_tmp1 * au_tmp2;
        end

        4'b1010: begin  
          au_tmp1 = txn.OPA << 1;  // 8-bit, MSB dropped
          au_tmp2 = txn.OPB;
          exp_res = au_tmp1 * au_tmp2;
        end

        default: begin  // Undefined arithmetic CMD
          exp_res   = '0;
          exp_cout  = 1'b0;
          exp_oflow = 1'b0;
          exp_g     = 1'b0;
          exp_e     = 1'b0;
          exp_l     = 1'b0;
          exp_err   = 1'b0;
        end
      endcase
    end

    
    // Logical operations (MODE = 0)
    else begin
      case (txn.CMD)
        4'b0000: exp_res = {1'b0, txn.OPA & txn.OPB};         // AND
        4'b0001: exp_res = {1'b0, ~(txn.OPA & txn.OPB)};      // NAND
        4'b0010: exp_res = {1'b0, txn.OPA | txn.OPB};          // OR  (spec: bitwise OR)
        4'b0011: exp_res = {1'b0, ~(txn.OPA | txn.OPB)};       // NOR
        4'b0100: exp_res = {1'b0, txn.OPA ^ txn.OPB};          // XOR
        4'b0101: exp_res = {1'b0, ~(txn.OPA ^ txn.OPB)};       // XNOR
        4'b0110: exp_res = {1'b0, ~txn.OPA};                    // NOT_A
        4'b0111: exp_res = {1'b0, ~txn.OPB};                    // NOT_B

        4'b1000: exp_res = {1'b0, txn.OPA >> 1};                // SHR_A
        4'b1001: exp_res = {1'b0, txn.OPA << 1};                // SHL_A
        4'b1010: exp_res = {1'b0, txn.OPB >> 1};                // SHR_B
        4'b1011: exp_res = {1'b0, txn.OPB << 1};                // SHL_B

        4'b1100: begin  // ROTATE LEFT (OPA rotated by OPB[2:0] positions)
          rot_stage1 = txn.OPA;
          if (txn.OPB[0]) rot_stage1 = {rot_stage1[6:0], rot_stage1[7]};       // rotate by 1
          rot_stage2 = rot_stage1;
          if (txn.OPB[1]) rot_stage2 = {rot_stage1[5:0], rot_stage1[7:6]};     // rotate by 2
          rot_stage1 = rot_stage2;  // reuse for stage 3
          if (txn.OPB[2]) exp_res = {rot_stage2[3:0], rot_stage2[7:4]};        // rotate by 4
          else            exp_res = rot_stage2;
          if (txn.OPB[4] | txn.OPB[5] | txn.OPB[6] | txn.OPB[7])
            exp_err = 1'b1;
        end

        4'b1101: begin  
          rot_stage1 = txn.OPA;
          if (txn.OPB[0]) rot_stage1 = {rot_stage1[0], rot_stage1[7:1]};       // rotate by 1
          rot_stage2 = rot_stage1;
          if (txn.OPB[1]) rot_stage2 = {rot_stage1[1:0], rot_stage1[7:2]};   
          rot_stage1 = rot_stage2;  // reuse for stage 3
          if (txn.OPB[2]) exp_res = {rot_stage2[3:0], rot_stage2[7:4]};       
          else            exp_res = rot_stage2;
          if (txn.OPB[4] | txn.OPB[5] | txn.OPB[6] | txn.OPB[7])
            exp_err = 1'b1;
        end

        default: begin  // Undefined logical CMD
          exp_res   = '0;
          exp_cout  = 1'b0;
          exp_oflow = 1'b0;
          exp_g     = 1'b0;
          exp_e     = 1'b0;
          exp_l     = 1'b0;
          exp_err   = 1'b0;
        end
      endcase
    end

  endfunction

endclass

`endif


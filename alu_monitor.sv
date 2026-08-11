



`ifndef ALU_MON
`define ALU_MON

class alu_monitor extends uvm_monitor;
  `uvm_component_utils(alu_monitor)
  `COMP_CONSTRUCTOR(alu_monitor)

  alu_trans trans;

  uvm_analysis_port #(alu_trans) ap_port;
  virtual alu_intf mvif;

  extern function void build_phase(uvm_phase phase);
  extern task run_phase(uvm_phase phase);

endclass

`endif


function void alu_monitor::build_phase(uvm_phase phase);

  super.build_phase(phase);

  if (!uvm_config_db#(virtual alu_intf)::get(this, "", "vif", mvif))
    `uvm_fatal(get_type_name(),
               "Virtual interface not found in config_db")

  ap_port = new("ap_port", this);

endfunction


task alu_monitor::run_phase(uvm_phase phase);

  int count = 0;

  bit [`DATA_WIDTH-1:0] exp_OPA;
  bit [`DATA_WIDTH-1:0] exp_OPB;

  bit exp_CE;
  bit exp_MODE;
  bit exp_CIN;

  bit [`CMD_WIDTH-1:0] exp_CMD;

  bit [`VALID-1:0] exp_INP_VALID;
  bit [`VALID-1:0] valid_a;
  bit [`VALID-1:0] valid_b;

  bit both;

  forever begin

    wait (mvif.RST == 0);

    @(mvif.mon_cb);

    if (mvif.mon_cb.INP_VALID == 2'b11) begin

      trans = alu_trans::type_id::create("trans");

      trans.OPA       = mvif.mon_cb.OPA;
      trans.OPB       = mvif.mon_cb.OPB;
      trans.CE        = mvif.mon_cb.CE;
      trans.MODE      = mvif.mon_cb.MODE;
      trans.CIN       = mvif.mon_cb.CIN;
      trans.CMD       = mvif.mon_cb.CMD;
      trans.INP_VALID = mvif.mon_cb.INP_VALID;

      @(mvif.mon_cb);

      trans.RES   = mvif.mon_cb.RES;
      trans.COUT  = mvif.mon_cb.COUT;
      trans.OFLOW = mvif.mon_cb.OFLOW;
      trans.G     = mvif.mon_cb.G;
      trans.L     = mvif.mon_cb.L;
      trans.E     = mvif.mon_cb.E;
      trans.ERR   = mvif.mon_cb.ERR;

      ap_port.write(trans);

    end

    else if ((mvif.mon_cb.INP_VALID == 2'b00) &&
             (count == 0)) begin

      trans = alu_trans::type_id::create("trans");

      trans.OPA       = mvif.mon_cb.OPA;
      trans.OPB       = mvif.mon_cb.OPB;
      trans.CE        = mvif.mon_cb.CE;
      trans.MODE      = mvif.mon_cb.MODE;
      trans.CIN       = mvif.mon_cb.CIN;
      trans.CMD       = mvif.mon_cb.CMD;
      trans.INP_VALID = mvif.mon_cb.INP_VALID;

      @(mvif.mon_cb);

      trans.RES   = mvif.mon_cb.RES;
      trans.COUT  = mvif.mon_cb.COUT;
      trans.OFLOW = mvif.mon_cb.OFLOW;
      trans.G     = mvif.mon_cb.G;
      trans.L     = mvif.mon_cb.L;
      trans.E     = mvif.mon_cb.E;
      trans.ERR   = mvif.mon_cb.ERR;

      ap_port.write(trans);

    end

    else if ((mvif.mon_cb.INP_VALID == 2'b01) &&
             (count < 16)) begin

      exp_OPA       = mvif.mon_cb.OPA;
      exp_CE        = mvif.mon_cb.CE;
      exp_MODE      = mvif.mon_cb.MODE;
      exp_CIN       = mvif.mon_cb.CIN;
      exp_CMD       = mvif.mon_cb.CMD;
      exp_INP_VALID = mvif.mon_cb.INP_VALID;

      valid_a = 1'b1;

      count++;

    end

    else if ((mvif.mon_cb.INP_VALID == 2'b10) &&
             (count < 16)) begin

      exp_OPB       = mvif.mon_cb.OPB;
      exp_CE        = mvif.mon_cb.CE;
      exp_MODE      = mvif.mon_cb.MODE;
      exp_CIN       = mvif.mon_cb.CIN;
      exp_CMD       = mvif.mon_cb.CMD;
      exp_INP_VALID = mvif.mon_cb.INP_VALID;

      valid_b = 1'b1;

      count++;

    end

    else if (mvif.mon_cb.INP_VALID == 2'b00) begin

      if (count > 0)
        count++;

    end

    both = valid_a && valid_b;

   if (both) begin

        trans = alu_trans::type_id::create("trans");

        trans.OPA       = exp_OPA;
        trans.OPB       = exp_OPB;
        trans.CE        = exp_CE;
        trans.MODE      = exp_MODE;
        trans.CIN       = exp_CIN;
        trans.CMD       = exp_CMD;
        trans.INP_VALID = exp_INP_VALID;

     repeat(2) @(mvif.mon_cb);

        trans.RES   = mvif.mon_cb.RES;
        trans.COUT  = mvif.mon_cb.COUT;
        trans.OFLOW = mvif.mon_cb.OFLOW;
        trans.G     = mvif.mon_cb.G;
        trans.L     = mvif.mon_cb.L;
        trans.E     = mvif.mon_cb.E;
        trans.ERR   = mvif.mon_cb.ERR;

        ap_port.write(trans);

        count   = 0;
        valid_a = 0;
        valid_b = 0;

     end
    
    else if (count >= 16) begin

    

  trans = alu_trans::type_id::create("trans");

  if (valid_a)
    trans.OPA = exp_OPA;

  if (valid_b)
    trans.OPB = exp_OPB;

        trans.CE        = exp_CE;
        trans.MODE      = exp_MODE;
        trans.CIN       = exp_CIN;
        trans.CMD       = exp_CMD;
        trans.INP_VALID = exp_INP_VALID;

        trans.RES   = mvif.mon_cb.RES;
        trans.COUT  = mvif.mon_cb.COUT;
        trans.OFLOW = mvif.mon_cb.OFLOW;
        trans.G     = mvif.mon_cb.G;
        trans.L     = mvif.mon_cb.L;
        trans.E     = mvif.mon_cb.E;
        trans.ERR   = mvif.mon_cb.ERR;

        ap_port.write(trans);

        count   = 0;
        valid_a = 0;
        valid_b = 0;

      end

  end

endtask





















`ifndef DRV
`define DRV
class alu_driver extends uvm_driver#(alu_trans,alu_trans);
  `uvm_component_utils(alu_driver)
  `COMP_CONSTRUCTOR(alu_driver)
  virtual alu_intf dvif;
  alu_trans packet;
  extern function void build_phase(uvm_phase phase);
  extern task          run_phase(uvm_phase phase);
  extern task          send_to_dut(alu_trans packet);
  extern task          drive_idle();
endclass
`endif

function void alu_driver::build_phase(uvm_phase phase);
  super.build_phase(phase);
  if(!uvm_config_db#(virtual alu_intf)::get(this,"","vif",dvif))
    `uvm_fatal(get_type_name(),"Virtual interface not found in config_db")
endfunction

task alu_driver::drive_idle();
  dvif.drv_cb.OPA       <= '0;
  dvif.drv_cb.OPB       <= '0;
  dvif.drv_cb.CMD       <= '0;
  dvif.drv_cb.MODE      <= '0;
  dvif.drv_cb.CIN       <= '0;
  dvif.drv_cb.INP_VALID <= '0;
  dvif.drv_cb.CE        <= '0;
endtask

task alu_driver::run_phase(uvm_phase phase);
  super.run_phase(phase);
  drive_idle();

  wait (dvif.RST === 1'b0);

  forever begin
    seq_item_port.get_next_item(packet);
    send_to_dut(packet);
    `uvm_info(get_type_name(), $sformatf("Drove: %s", packet.sprint()), UVM_HIGH)
    seq_item_port.item_done();
  end
endtask

task alu_driver::send_to_dut(alu_trans packet);
  @(dvif.drv_cb);
  dvif.drv_cb.OPA       <= packet.OPA;
  dvif.drv_cb.OPB       <= packet.OPB;
  dvif.drv_cb.CMD       <= packet.CMD;
  dvif.drv_cb.MODE      <= packet.MODE;
  dvif.drv_cb.CIN       <= packet.CIN;
  dvif.drv_cb.INP_VALID <= packet.INP_VALID;
  dvif.drv_cb.CE        <= packet.CE;
  @(dvif.drv_cb);

//   drive_idle();
endtask

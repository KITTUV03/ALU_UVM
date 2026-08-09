class base_test extends uvm_test;
  `uvm_component_utils(base_test)
  `COMP_CONSTRUCTOR(base_test)
  
  alu_env env;
  dir_sequence dir_seq;
  alu_wait_cycle wt_cyc;
  
  extern function void build_phase(uvm_phase phase);
  extern task run_phase(uvm_phase phase);

endclass
    
function void base_test::build_phase(uvm_phase phase);
   env=alu_env::type_id::create("env",this);
endfunction
    
task base_test::run_phase(uvm_phase phase);
  dir_seq=dir_sequence::type_id::create("dir_seq");
  wt_cyc=alu_wait_cycle::type_id::create("wt_cyc");

  phase.raise_objection(this);
  dir_seq.start(env.agt.sqr);
  //wt_cyc.start(env.agt.sqr);

  phase.drop_objection(this);
  phase.phase_done.set_drain_time(this,50ns);
  
endtask

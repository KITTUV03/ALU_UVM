`include "uvm_macros.svh"
`include "alu_defines.svh"
`include "alu_interface.sv"

package pkg;
import uvm_pkg::*;
`include "alu_transaction.sv"
`include "alu_config.sv"
`include "alu_direct_sequence.sv"
`include "alu_wait_cycle.sv"
`include "alu_sequencer.sv"
`include "alu_driver.sv"
`include "alu_monitor.sv"
`include "alu_agent.sv"
`include "alu_reference_model.sv"
`include "alu_scoreboard.sv"
`include "alu_coverage_collector.sv"
`include "alu_env.sv"
`include "alu_test.sv"
endpackage

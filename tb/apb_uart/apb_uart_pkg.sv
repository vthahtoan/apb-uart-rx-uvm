`timescale 1ns/1ps

package apb_uart_pkg;
  import uvm_pkg::*;
  import uart_tlm_pkg::*;
  import uart_cfg_pkg::*;
  import uart_agent_pkg::*;
  import apb_pkg::*;
  `include "uvm_macros.svh"

  localparam logic [31:0] APB_UART_STATUS = 32'h0000_0000;
  localparam logic [31:0] APB_UART_RXDATA = 32'h0000_0004;

  `include "apb_uart_seq.sv"
  `include "apb_uart_sb.sv"
  `include "apb_uart_env.sv"
  `include "apb_uart_test.sv"
  `include "apb_uart_err_test.sv"
endpackage

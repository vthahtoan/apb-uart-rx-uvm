`timescale 1ns/1ps

module apb_uart_top;
  import uvm_pkg::*;
  import apb_uart_pkg::*;
  `include "uvm_macros.svh"

  wire clk;
  wire rst_n;
  int result_code = 1;

  clk_rst_if clock_bus(.clk(clk), .rst_n(rst_n));
  uart_if uart_bus(.clk(clk), .rst_n(rst_n));
  apb_if apb_bus(.PCLK(clk), .PRESETn(rst_n));

  apb_uart_rx dut (
    .PCLK    (clk),
    .PRESETn (rst_n),
    .PSEL    (apb_bus.PSEL),
    .PENABLE (apb_bus.PENABLE),
    .PWRITE  (apb_bus.PWRITE),
    .PADDR   (apb_bus.PADDR),
    .PWDATA  (apb_bus.PWDATA),
    .PRDATA  (apb_bus.PRDATA),
    .PREADY  (apb_bus.PREADY),
    .PSLVERR (apb_bus.PSLVERR),
    .uart_rx (uart_bus.rx_data)
  );

  `include "apb_uart_assertions.svh"

  initial clock_bus.do_reset(3);

  initial begin
    uvm_report_server server;

    uvm_config_db #(virtual clk_rst_if)::set(null, "*", "CLK_RST_VIF", clock_bus);
    uvm_config_db #(virtual uart_if)::set(null, "*", "UART_VIF", uart_bus);
    uvm_config_db #(virtual apb_if)::set(null, "*", "APB_VIF", apb_bus);

    uvm_top.finish_on_completion = 1'b0;
    run_test("apb_uart_test");

    server = uvm_report_server::get_server();
    result_code = (server.get_severity_count(UVM_ERROR) != 0 ||
                   server.get_severity_count(UVM_FATAL) != 0);
    $finish;
  end

  initial begin
    #30ms;
    `uvm_fatal("TEST_TIMEOUT", "APB UART test timed out")
  end
endmodule

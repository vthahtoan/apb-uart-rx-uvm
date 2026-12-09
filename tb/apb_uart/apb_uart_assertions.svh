  wire apb_read_done;
  assign apb_read_done = apb_bus.PSEL && apb_bus.PENABLE &&
                         apb_bus.PREADY && !apb_bus.PWRITE && !apb_bus.PSLVERR;

  // APB phase transition
  apb_setup_access: assert property (
    @(posedge clk) disable iff (!rst_n)
    (apb_bus.PSEL && !apb_bus.PENABLE) |=>
      (apb_bus.PSEL && apb_bus.PENABLE &&
       $stable({apb_bus.PADDR, apb_bus.PWRITE}))
  ) else begin
    `uvm_error("SVA_APB_SETUP", "APB setup must lead to access with stable address and direction")
  end

  // STATUS preserves data
  status_preserves_rx: assert property (
    @(posedge clk) disable iff (!rst_n)
    (apb_read_done && apb_bus.PADDR == APB_UART_STATUS && dut.rx_ready) |=>
      (dut.rx_ready && $stable(dut.rx_data))
  ) else begin
    `uvm_error("SVA_STATUS_HOLD", "STATUS read changed the pending UART byte")
  end

  // RXDATA consumes byte
  rxdata_clears_ready: assert property (
    @(posedge clk) disable iff (!rst_n)
    (apb_read_done && apb_bus.PADDR == APB_UART_RXDATA &&
     dut.rx_ready && !dut.rx_dv) |=> !dut.rx_ready
  ) else begin
    `uvm_error("SVA_RXDATA_CLEAR", "RXDATA read did not clear RX_READY")
  end

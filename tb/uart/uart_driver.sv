// UART driver
class uart_driver extends uvm_driver #(uart_tlm);
  `uvm_component_utils(uart_driver)
  uart_cfg uart_cfg_0;
  virtual clk_rst_if clk_rst_vif;
  virtual uart_if uart_vif;
  uvm_analysis_port #(uart_tlm) ref_ap;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    ref_ap = new("ref_ap", this);
    if (!uvm_config_db #(uart_cfg)::get(this, "", "cfg", uart_cfg_0))
      `uvm_fatal("NO_CFG", "Missing UART configuration")
    if (!uvm_config_db #(virtual clk_rst_if)::get(this, "", "CLK_RST_VIF", clk_rst_vif))
      `uvm_fatal("NO_CLK_RST_VIF", "Missing clock/reset interface")
    if (!uvm_config_db #(virtual uart_if)::get(this, "", "UART_VIF", uart_vif))
      `uvm_fatal("NO_UART_VIF", "Missing UART interface")
  endfunction

  task send_frame(bit [7:0] data);
    bit [9:0] frame;
    wait (uart_vif.rst_n === 1'b1);
    frame = {1'b1, data, 1'b0};

    // Send LSB first
    for (int i = 0; i < $bits(frame); i++) begin
      @(negedge uart_vif.uart_clk);
      uart_vif.rx_data = frame[i];
    end
  endtask

  task run_phase(uvm_phase phase);
    uart_tlm req_pkt;
    uart_tlm rsp_pkt;
    uart_tlm reference_pkt;

    forever begin
      seq_item_port.get_next_item(req_pkt);

      // Handle reset request
      if (req_pkt.to_reset) begin
        `uvm_info("UART_RESET", "MESSAGE: receive packet with to_reset=1", UVM_LOW)
        uart_vif.rx_data = 1'b1;
        clk_rst_vif.do_reset(2);
      end
      else begin
        `uvm_info("UART_TX",
          $sformatf("MESSAGE: receive packet with rx_data=%08b", req_pkt.rx_data),
          UVM_LOW)
        send_frame(req_pkt.rx_data);
        uart_cfg_0.sent_count++;

        // Copy reference packet
        reference_pkt = uart_tlm::type_id::create("reference_pkt");
        reference_pkt.copy(req_pkt);
        // Corrupt reference byte
        if (uart_cfg_0.inject_err) begin
          reference_pkt.rx_data ^= 8'hff;
          `uvm_info("INJECT_ERR", "MESSAGE: modify rx_data", UVM_LOW)
        end
        ref_ap.write(reference_pkt);
        `uvm_info("UART_COVERAGE", "MESSAGE: triggering coverage sample", UVM_LOW)
        -> req_pkt.sample_e;
      end

      // Return sequence response
      rsp_pkt = uart_tlm::type_id::create("rsp_pkt");
      rsp_pkt.set_id_info(req_pkt);
      seq_item_port.item_done(rsp_pkt);
    end
  endtask
endclass

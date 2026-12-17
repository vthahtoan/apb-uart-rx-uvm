class apb_uart_sb extends uvm_scoreboard;
  `uvm_component_utils(apb_uart_sb)

  uvm_tlm_analysis_fifo #(uart_tlm) uart_fifo;
  uvm_tlm_analysis_fifo #(apb_item) apb_fifo;
  uart_cfg cfg;
  int unsigned checked = 0;
  int unsigned mismatches = 0;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db #(uart_cfg)::get(this, "", "cfg", cfg))
      `uvm_fatal("NO_CFG", "Missing UART configuration")
    uart_fifo = new("uart_fifo", this);
    apb_fifo  = new("apb_fifo", this);
  endfunction

  task run_phase(uvm_phase phase);
    uart_tlm expected;
    apb_item actual;

    forever begin
      apb_fifo.get(actual);
      if (actual.write || actual.addr !== APB_UART_RXDATA || actual.error !== 1'b0)
        continue;

      if (!uart_fifo.try_get(expected)) begin
        `uvm_error("UNEXPECTED_RXDATA", "RXDATA read without a UART request")
        continue;
      end

      checked++;
      if (actual.read_data !== {24'h0, expected.rx_data}) begin
        mismatches++;
        if (cfg.inject_err && actual.read_data === {24'h0, (expected.rx_data ^ 8'hff)}) begin
          `uvm_info("EXPECTED_RX_MISMATCH",
            $sformatf("Injected reference %02h, APB read %08h", expected.rx_data, actual.read_data), UVM_LOW)
        end
        else begin
          `uvm_error("RX_MISMATCH",
            $sformatf("Expected %02h, APB read %08h", expected.rx_data, actual.read_data))
        end
      end
      else begin
        `uvm_info("RX_MATCH", $sformatf("UART %02h matched APB read", expected.rx_data), UVM_LOW)
      end
    end
  endtask

  function void check_phase(uvm_phase phase);
    super.check_phase(phase);
    if (uart_fifo.used() != 0 || apb_fifo.used() != 0)
      `uvm_error("PENDING_DATA", "Unmatched UART or APB transfers remain")
  endfunction
endclass

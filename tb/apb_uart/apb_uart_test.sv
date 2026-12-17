class apb_uart_test extends uvm_test;
  `uvm_component_utils(apb_uart_test)

  apb_uart_env env;
  virtual apb_if vif;
  bit [7:0] patterns[10] = '{
    8'h00, 8'hff, 8'h55, 8'haa,
    8'h01, 8'h80, 8'h7f, 8'hfe,
    8'h0f, 8'hf0
  };
  localparam int MAX_STATUS_POLLS = 64;

  protected bit randomize_data;
  protected int unsigned num_packets;
  protected uart_cfg cfg;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db #(virtual apb_if)::get(this, "", "APB_VIF", vif))
      `uvm_fatal("NO_APB_VIF", "Missing APB interface")

    cfg = uart_cfg::type_id::create("cfg");
    num_packets = randomize_data ? cfg.num_packets : $size(patterns);
    uvm_config_db #(uart_cfg)::set(this, "env.uart*", "cfg", cfg);
    uvm_config_db #(uart_cfg)::set(this, "env.sb", "cfg", cfg);
    env = apb_uart_env::type_id::create("env", this);
  endfunction

  task run_access(apb_access_seq seq, bit write, logic [31:0] addr);
    seq.write      = write;
    seq.addr       = addr;
    seq.write_data = '0;
    seq.start(env.apb.sequencer);
  endtask

  task read_reg(apb_access_seq seq, logic [31:0] addr, output logic [31:0] data);
    run_access(seq, 1'b0, addr);
    if (seq.error !== 1'b0)
      `uvm_fatal("READ_ERROR", $sformatf("APB read failed at %08h", addr))
    data = seq.read_data;
  endtask

  task expect_status(apb_access_seq seq, bit ready);
    logic [31:0] value;
    read_reg(seq, APB_UART_STATUS, value);
    if (value !== {31'h0, ready})
      `uvm_error("BAD_STATUS", $sformatf("Expected RX_READY=%0b, STATUS=%08h", ready, value))
  endtask

  task wait_rx_ready(apb_access_seq seq);
    logic [31:0] value;
    repeat (MAX_STATUS_POLLS) begin
      read_reg(seq, APB_UART_STATUS, value);
      case (value)
        32'h0000_0001: return;
        32'h0000_0000: ;
        default: `uvm_fatal("BAD_STATUS", $sformatf("Invalid STATUS value %08h", value))
      endcase
    end
    `uvm_fatal("RX_TIMEOUT", "RX_READY did not assert")
  endtask

  task run_phase(uvm_phase phase);
    apb_access_seq apb_seq;
    apb_uart_send_seq uart_seq;
    logic [31:0] read_data;

    phase.raise_objection(this);
    apb_seq  = apb_access_seq::type_id::create("apb_seq");
    uart_seq = apb_uart_send_seq::type_id::create("uart_seq");

    expect_status(apb_seq, 1'b0);
    uart_seq.randomize_data = randomize_data;
    for (int unsigned i = 0; i < num_packets; i++) begin
      if (!randomize_data)
        uart_seq.data = patterns[i];
      uart_seq.start(env.uart.sequencer);
      wait_rx_ready(apb_seq);

      // Check sticky status
      repeat (4) @(negedge vif.PCLK);
      expect_status(apb_seq, 1'b1);
      read_reg(apb_seq, APB_UART_RXDATA, read_data);
      expect_status(apb_seq, 1'b0);
    end

    // Check invalid accesses
    run_access(apb_seq, 1'b0, 32'h0000_0008);
    if (apb_seq.error !== 1'b1)
      `uvm_error("BAD_ADDR", "Unmapped address did not assert PSLVERR")
    run_access(apb_seq, 1'b1, APB_UART_STATUS);
    if (apb_seq.error !== 1'b1)
      `uvm_error("BAD_WRITE", "Write to STATUS did not assert PSLVERR")

    phase.drop_objection(this);
  endtask

  function void check_phase(uvm_phase phase);
    super.check_phase(phase);
    if (env.sb.checked != num_packets)
      `uvm_error("BAD_COUNT", $sformatf("Expected %0d comparisons, saw %0d",
                                      num_packets, env.sb.checked))
  endfunction

  function void report_phase(uvm_phase phase);
    super.report_phase(phase);
    `uvm_info("APB_UART_SUMMARY",
      $sformatf("checked=%0d mismatches=%0d",
                env.sb.checked, env.sb.mismatches),
      UVM_NONE)
  endfunction
endclass

class apb_uart_random_test extends apb_uart_test;
  `uvm_component_utils(apb_uart_random_test)

  function new(string name, uvm_component parent);
    super.new(name, parent);
    randomize_data = 1'b1;
  endfunction
endclass

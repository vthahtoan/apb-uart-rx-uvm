// UART configuration
class uart_cfg extends uvm_object;
  `uvm_object_utils(uart_cfg)

  virtual uart_if vif;
  int unsigned num_packets = 200;
  bit inject_err = 0;

  // Test counters
  int unsigned sent_count = 0;
  int unsigned received_count = 0;
  int unsigned frames_checked = 0;
  int unsigned stop_error_count = 0;
  int unsigned valid_error_count = 0;

  function new(string name = "uart_cfg");
    super.new(name);
  endfunction
endclass

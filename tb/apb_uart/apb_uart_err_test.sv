class apb_uart_err_test extends apb_uart_test;
  `uvm_component_utils(apb_uart_err_test)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    cfg.inject_err = 1'b1;
  endfunction

  function void check_phase(uvm_phase phase);
    super.check_phase(phase);
    if (env.sb.mismatches != num_packets)
      `uvm_error("INJECTION_COUNT", $sformatf("Expected %0d mismatches, saw %0d",
                                             num_packets, env.sb.mismatches))
  endfunction
endclass

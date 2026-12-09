// UART master agent
class uart_agent extends uvm_agent;
  `uvm_component_utils(uart_agent)
  uart_driver driver;
  uvm_analysis_port #(uart_tlm) ref_ap;
  uvm_sequencer #(uart_tlm) sequencer;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    sequencer = uvm_sequencer #(uart_tlm)::type_id::create("sequencer", this);
    driver = uart_driver::type_id::create("driver", this);
    ref_ap = new("ref_ap", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    driver.ref_ap.connect(ref_ap);
    driver.seq_item_port.connect(sequencer.seq_item_export);
  endfunction
endclass

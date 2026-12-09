class apb_uart_env extends uvm_env;
  `uvm_component_utils(apb_uart_env)

  uart_agent uart;
  apb_agent apb;
  apb_uart_sb sb;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    uart = uart_agent::type_id::create("uart", this);
    apb  = apb_agent::type_id::create("apb", this);
    sb   = apb_uart_sb::type_id::create("sb", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    uart.ref_ap.connect(sb.uart_fifo.analysis_export);
    apb.ap.connect(sb.apb_fifo.analysis_export);
  endfunction
endclass

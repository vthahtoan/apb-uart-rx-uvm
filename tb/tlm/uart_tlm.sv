// UART transaction
class uart_tlm extends uvm_sequence_item;
  rand bit [7:0] rx_data;
  bit to_reset = 1'b0;

  constraint uart_data_c {
    rx_data dist {
      8'h00 :/ 1,
      8'hff :/ 1,
      8'h55 :/ 1,
      8'haa :/ 1,
      [8'h00:8'hfe] :/ 1
    };
  }

  event sample_e;
  `include "rx_data_cov.svh"

  `uvm_object_utils_begin(uart_tlm)
    `uvm_field_int(rx_data, UVM_ALL_ON)
    `uvm_field_int(to_reset, UVM_ALL_ON)
  `uvm_object_utils_end

  function new(string name = "uart_tlm");
    super.new(name);
    `uvm_info("UART_COVERAGE", "MESSAGE: instantiate uart_tlm_cov_grp", UVM_LOW)
    uart_tlm_cov_grp = new();
  endfunction
endclass

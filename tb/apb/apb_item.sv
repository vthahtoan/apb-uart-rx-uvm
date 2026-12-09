class apb_item extends uvm_sequence_item;
  `uvm_object_utils(apb_item)

  bit          write;
  logic [31:0] addr;
  logic [31:0] write_data;
  logic [31:0] read_data;
  logic        error;

  function new(string name = "apb_item");
    super.new(name);
  endfunction
endclass

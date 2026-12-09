class apb_access_seq extends uvm_sequence #(apb_item);
  `uvm_object_utils(apb_access_seq)

  bit          write;
  logic [31:0] addr;
  logic [31:0] write_data;
  logic [31:0] read_data;
  logic        error;

  function new(string name = "apb_access_seq");
    super.new(name);
  endfunction

  task body();
    apb_item request;
    apb_item response;

    request = apb_item::type_id::create("request");
    start_item(request);
    request.write      = write;
    request.addr       = addr;
    request.write_data = write_data;
    finish_item(request);
    get_response(response, request.get_transaction_id());
    read_data = response.read_data;
    error     = response.error;
  endtask
endclass

class apb_uart_send_seq extends uvm_sequence #(uart_tlm);
  `uvm_object_utils(apb_uart_send_seq)

  bit [7:0] data;
  bit randomize_data;

  function new(string name = "apb_uart_send_seq");
    super.new(name);
  endfunction

  task body();
    uart_tlm request;
    uart_tlm response;

    request = uart_tlm::type_id::create("request");
    start_item(request);
    request.to_reset = 1'b0;
    if (randomize_data) begin
      if (!request.randomize())
        `uvm_fatal("UART_RANDOMIZE", "Could not randomize UART byte")
    end
    else begin
      request.rx_data = data;
    end
    finish_item(request);
    get_response(response, request.get_transaction_id());
  endtask
endclass

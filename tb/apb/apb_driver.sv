class apb_driver extends uvm_driver #(apb_item);
  `uvm_component_utils(apb_driver)

  virtual apb_if vif;
  localparam int MAX_ACCESS_CYCLES = 32;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db #(virtual apb_if)::get(this, "", "APB_VIF", vif))
      `uvm_fatal("NO_APB_VIF", "Missing APB interface")
  endfunction

  task drive_transfer(apb_item request, apb_item response);
    wait (vif.PRESETn === 1'b1);
    @(negedge vif.PCLK);
    // Setup phase
    vif.PSEL    = 1'b1;
    vif.PENABLE = 1'b0;
    vif.PWRITE  = request.write;
    vif.PADDR   = request.addr;
    vif.PWDATA  = request.write_data;

    @(negedge vif.PCLK);
    // Access phase
    vif.PENABLE = 1'b1;
    for (int cycle = 0; cycle < MAX_ACCESS_CYCLES; cycle++) begin
      @(posedge vif.PCLK);
      if (vif.PREADY === 1'b1) begin
        response.read_data = vif.PRDATA;
        response.error     = vif.PSLVERR;
        @(negedge vif.PCLK);
        vif.PSEL    = 1'b0;
        vif.PENABLE = 1'b0;
        return;
      end
    end
    `uvm_fatal("APB_TIMEOUT", $sformatf("APB timeout at %08h", request.addr))
  endtask

  task run_phase(uvm_phase phase);
    apb_item request;
    apb_item response;

    vif.PSEL    = 1'b0;
    vif.PENABLE = 1'b0;
    vif.PWRITE  = 1'b0;
    vif.PADDR   = '0;
    vif.PWDATA  = '0;

    forever begin
      seq_item_port.get_next_item(request);
      response = apb_item::type_id::create("response");
      response.set_id_info(request);
      drive_transfer(request, response);
      seq_item_port.item_done(response);
    end
  endtask
endclass

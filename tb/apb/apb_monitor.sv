class apb_monitor extends uvm_monitor;
  `uvm_component_utils(apb_monitor)

  virtual apb_if vif;
  uvm_analysis_port #(apb_item) ap;

  function new(string name, uvm_component parent);
    super.new(name, parent);
    ap = new("ap", this);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db #(virtual apb_if)::get(this, "", "APB_VIF", vif))
      `uvm_fatal("NO_APB_VIF", "Missing APB interface")
  endfunction

  task run_phase(uvm_phase phase);
    apb_item item;

    forever begin
      @(posedge vif.PCLK);
      if (vif.PRESETn && vif.PSEL && vif.PENABLE && vif.PREADY) begin
        item = apb_item::type_id::create("observed_transfer");
        item.write      = vif.PWRITE;
        item.addr       = vif.PADDR;
        item.write_data = vif.PWDATA;
        item.read_data  = vif.PRDATA;
        item.error      = vif.PSLVERR;
        ap.write(item);
      end
    end
  endtask
endclass

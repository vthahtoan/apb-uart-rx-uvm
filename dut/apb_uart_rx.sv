module apb_uart_rx #(
    parameter int CLKS_PER_BIT = 87
) (
  input  logic        PCLK,
  input  logic        PRESETn,
  input  logic        PSEL,
  input  logic        PENABLE,
  input  logic        PWRITE,
  input  logic [31:0] PADDR, 
  input  logic [31:0] PWDATA,
  output logic [31:0] PRDATA,
  output logic        PREADY,
  output logic        PSLVERR,

  input  logic        uart_rx
);
  localparam logic [31:0] STATUS_ADDR = 32'h0000_0000;
  localparam logic [31:0] RXDATA_ADDR = 32'h0000_0004;  

  logic rx_dv;
  logic [7:0] rx_byte;
  logic [7:0] rx_data;
  logic rx_ready;
  
  logic apb_access;
  logic read_rxdata;
    
  receiver #(
    .CLKS_PER_BIT(CLKS_PER_BIT)
  ) u_receiver (
    .i_Clock    (PCLK),
    .i_Rx_Serial(uart_rx),
    .o_Rx_DV    (rx_dv),
    .o_Rx_Byte  (rx_byte)
  );

  // APB transfer
  assign PREADY = 1'b1;
  assign apb_access = PSEL && PENABLE && PREADY;
  assign read_rxdata = apb_access && !PWRITE && (PADDR == RXDATA_ADDR);

  assign PSLVERR = apb_access &&
                   (PWRITE || ((PADDR != STATUS_ADDR) &&
                               (PADDR != RXDATA_ADDR)));

// Store received byte
always_ff @( posedge PCLK or negedge PRESETn ) begin
    if (!PRESETn) begin
        rx_data <= 8'h00;
        rx_ready <= 1'b0;
    end
    else if (rx_dv && (!rx_ready || read_rxdata)) begin
        rx_data <= rx_byte;
        rx_ready <= 1'b1;
    end
    else if (read_rxdata) begin
        rx_ready <= 1'b0;
    end
end

// Read register data
always_comb begin
    PRDATA = 32'h0000_0000;

    if (apb_access && !PWRITE) begin
        case (PADDR)
            STATUS_ADDR: PRDATA[0]   = rx_ready;
            RXDATA_ADDR: PRDATA[7:0] = rx_ready ? rx_data : 8'h00;
            default:     PRDATA      = 32'h0000_0000;
        endcase
    end
end

endmodule
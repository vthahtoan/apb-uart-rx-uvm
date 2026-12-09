`timescale 1ns/1ps

interface uart_if (input logic clk, input logic rst_n);

  logic uart_clk;
  logic rx_data;

	initial begin
    rx_data = 1;
		uart_clk = 1;
		forever begin
      repeat (44) @(posedge clk);
			uart_clk = ~uart_clk;
		end
	end

endinterface

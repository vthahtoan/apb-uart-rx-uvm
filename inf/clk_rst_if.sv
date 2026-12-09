`timescale 1ns/1ps

interface clk_rst_if (output logic clk, output logic rst_n);

	task do_reset (integer reset_length); 
		rst_n = 1'b0;
		repeat (reset_length) @(posedge clk);
		@(negedge clk);
		rst_n = 1'b1;
	endtask

	task do_wait(integer num);
		repeat (num) @(posedge clk);
	endtask
	
	initial begin
		clk = 0;
		forever #50 clk = ~clk;
	end

endinterface

`timescale 1ns / 1ps

module iceblink40_example_tb();
   
   reg  clk;
   
   wire [3:0] btn;
   reg [3:0]  btn_r;
   wire [3:0] led;
   
   wire       astb;
   wire       dstb;
   wire       write;
   wire [7:0] db;

   wire       waiter;
   wire       ss_b; 	      

   iceblink40_example dut
     (
      .CLK_3P3_MHZ(clk),
      
      .BTN1(btn[0]),
      .BTN2(btn[1]),
      .BTN3(btn[2]),
      .BTN4(btn[3]),
      
      .LED1(led[0]),
      .LED2(led[1]),
      .LED3(led[2]),
      .LED4(led[3]),
      
      .ASTB(astb),
      .DSTB(dstb),
      .WRITE(write),
      .DB(db),
      .WAIT(waiter),
      .SS_B(ss_b)
     );

   initial begin
      forever begin
	 clk = 1'b0;
	 #5 clk = !clk;
      end
   end
   
   initial begin
      btn_r = 4'b0000;

      $display("btn: %b, led: %b", btn_r, led);
      #10 btn_r = 4'b0101;
      $display("btn: %b, led: %b", btn_r, led);
      #10 btn_r = 4'b1010;
      $display("btn: %b, led: %b", btn_r, led);
      #10 btn_r = 4'b1111;
      $display("btn: %b, led: %b", btn_r, led);
      #10 $display("btn: %b, led: %b", btn_r, led);
      
      #20 $finish;
   end // initial begin

   assign btn = btn_r;
   
endmodule // iceblink40_example_tb

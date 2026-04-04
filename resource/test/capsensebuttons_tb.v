`timescale 1ns / 1ps

module capsensebuttons_tb();

   wire btn1;
   wire btn2;
   wire btn3;
   wire btn4;
   
   reg  btn_sample;
   reg  clk;
   reg  rst;

   wire any_btn_changed;
   wire	btn1_toggle_status;
   wire	btn2_toggle_status;
   wire	btn3_toggle_status;
   wire	btn4_toggle_status;

   CAPSENSEBUTTONS dut
     (
      .BTN1(btn1),
      .BTN2(btn2),
      .BTN3(btn3),
      .BTN4(btn4),
      .BTN_SAMPLE(btn_sample),
      .CLK(clk),
      .RST(rst),
      .ANY_BTN_CHANGED(any_btn_changed),
      .BTN1_TOGGLE_STATUS(btn1_toggle_changed),
      .BTN2_TOGGLE_STATUS(btn2_toggle_changed),
      .BTN3_TOGGLE_STATUS(btn3_toggle_changed),
      .BTN4_TOGGLE_STATUS(btn4_toggle_changed)
     );

   initial 
     begin
	clk = 1'b0;
	
	forever 
	  begin
	     #5  clk = ~clk;
	  end
     end // initial begin

   initial 
     begin
	btn_sample = 1'b0;
	
	forever 
	  begin
	     #20 btn_sample = ~btn_sample;
	  end
     end // initial begin

   initial begin
      $dumpfile("capsensebuttons.vcd");
      $dumpvars(0, capsensebuttons_tb);
      
      
      rst = 1'b0;
      btn_sample = 1'b0;
      
      $monitor("btns: [%b%b%b%b], btns_toggle: [%b%b%b%b], any_toggle: %b, rst: %b",
	       btn1, btn2, btn3, btn4,
	       btn1_toggle_status, btn2_toggle_status, btn3_toggle_status, btn4_toggle_status,
	       any_btn_changed, rst);

      #15 rst = 1'b1;
      $display("rst start.");
      
      #10 rst = 1'b0;
      $display("rst end.");
      
      #100 $finish;
      
      
   end
   

endmodule; // capsensebuttons_tb
   

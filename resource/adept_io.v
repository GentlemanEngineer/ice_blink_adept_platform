`timescale 1ns / 1ps


module CAPSENSEBUTTONS 
(
 inout 	    BTN1 ,
 inout 	    BTN2 ,
 inout 	    BTN3 ,
 inout 	    BTN4 ,
 input 	    BTN_SAMPLE ,
 input 	    CLK ,
 input 	    RST, 
 output     ANY_BTN_CHANGED ,
 output reg BTN1_TOGGLE_STATUS = 1'b0 ,
 output reg BTN2_TOGGLE_STATUS = 1'b0 ,
 output reg BTN3_TOGGLE_STATUS = 1'b0 ,
 output reg BTN4_TOGGLE_STATUS = 1'b0 
);

   reg 	       STATUS_ALL_BUTTONS = 1'b0 ;        // Indicates the status of all four buttons
   reg 	       STATUS_ALL_BUTTONS_LAST = 1'b0 ;   // Indicates the status during the last clock cycle
   reg 	       SAMPLE_BTN1 = 1'b0 ;		  // Captures the value on BTN1 
   reg 	       SAMPLE_BTN2 = 1'b0 ;		  // Captures the value on BTN2
   reg 	       SAMPLE_BTN3 = 1'b0 ;		  // Captures the value on BTN3
   reg 	       SAMPLE_BTN4 = 1'b0 ;		  // Captures the value on BTN4
   reg 	       SAMPLE_BTN1_LAST = 1'b0 ;          // Hold the previous value of BNT1
   reg 	       SAMPLE_BTN2_LAST = 1'b0 ;          // Hold the previous value of BNT2
   reg 	       SAMPLE_BTN3_LAST = 1'b0 ;          // Hold the previous value of BNT3
   reg 	       SAMPLE_BTN4_LAST = 1'b0 ;          // Hold the previous value of BNT4
   
   wire        BTN1_CHANGED ;                     // Indicates that the value on BTN1 changed from the previous sample
   wire        BTN2_CHANGED ;                     // Indicates that the value on BTN2 changed from the previous sample
   wire        BTN3_CHANGED ;                     // Indicates that the value on BTN3 changed from the previous sample
   wire        BTN4_CHANGED ;                     // Indicates that the value on BTN4 changed from the previous sample

   //To overcome Yosys issue with edge drivers.
   //wire        RST_BTN_SAMPLE;
        
   
   // Capacitive buttons are driven to a steady Low value to bleed off any charge, 
   // then allowed to float High.  An external resistor pulls each button pad High.
   //assign BTN1 = ( (RST) ? 1'bZ : (BTN_SAMPLE) ? 1'bZ : 1'b0 ) ;
   //assign BTN2 = ( (RST) ? 1'bZ : (BTN_SAMPLE) ? 1'bZ : 1'b0 ) ;
   //assign BTN3 = ( (RST) ? 1'bZ : (BTN_SAMPLE) ? 1'bZ : 1'b0 ) ;
   //assign BTN4 = ( (RST) ? 1'bZ : (BTN_SAMPLE) ? 1'bZ : 1'b0 ) ;
   assign BTN1 = ( (BTN_SAMPLE) ? 1'bZ : 1'b0 ) ;
   assign BTN2 = ( (BTN_SAMPLE) ? 1'bZ : 1'b0 ) ;
   assign BTN3 = ( (BTN_SAMPLE) ? 1'bZ : 1'b0 ) ;
   assign BTN4 = ( (BTN_SAMPLE) ? 1'bZ : 1'b0 ) ;
   
   // Indicates when ANY of the four buttons goes High
   always @(posedge CLK)
     begin
	if (~BTN_SAMPLE) // Clear status when buttons driven low
	  STATUS_ALL_BUTTONS <= 1'b0 ;
	else
	  // Trigger whenever any button goes High, but only during first incident
	  STATUS_ALL_BUTTONS <= (BTN1 | BTN2 | BTN3 | BTN4) & ~STATUS_ALL_BUTTONS_LAST ;
     end

   // Required due to Yosys multiple edge-driving issue.
   //assign RST_BTN_SAMPLE = RST | ~BTN_SAMPLE;
   
   // Indicates the last status of all four buttons
   //always @(posedge CLK, posedge RST_BTN_SAMPLE)
   always @(posedge CLK)
     begin
	if (~BTN_SAMPLE) // Clear status when buttons driven low
	  STATUS_ALL_BUTTONS_LAST <= 1'b0 ;
	else if (STATUS_ALL_BUTTONS)
	  STATUS_ALL_BUTTONS_LAST <= STATUS_ALL_BUTTONS ;
     end
   
   always @(posedge CLK)
     begin
	if (STATUS_ALL_BUTTONS) // If any button went High after driving it low ...
	  begin                   //    ... wait one clock cycle before re-sampling the pin value
	     SAMPLE_BTN1 <= ~BTN1 ; // Invert polarity to make buttons active-High
	     SAMPLE_BTN2 <= ~BTN2 ;
	     SAMPLE_BTN3 <= ~BTN3 ;
	     SAMPLE_BTN4 <= ~BTN4 ;
	     SAMPLE_BTN1_LAST <= SAMPLE_BTN1 ; // Save last sample to see if the value changed
	     SAMPLE_BTN2_LAST <= SAMPLE_BTN2 ;
	     SAMPLE_BTN3_LAST <= SAMPLE_BTN3 ;
	     SAMPLE_BTN4_LAST <= SAMPLE_BTN4 ;
	  end // if (STATUS_ALL_BUTTONS)
     end
   
   // Toggle switch effect		  
   assign BTN1_CHANGED = ( SAMPLE_BTN1 & !SAMPLE_BTN1_LAST ) ; // Sampled pin value changed  
   assign BTN2_CHANGED = ( SAMPLE_BTN2 & !SAMPLE_BTN2_LAST ) ;	  
   assign BTN3_CHANGED = ( SAMPLE_BTN3 & !SAMPLE_BTN3_LAST ) ;	  
   assign BTN4_CHANGED = ( SAMPLE_BTN4 & !SAMPLE_BTN4_LAST ) ;	  
   
   // Indicates that one of the buttons was pressed
   assign ANY_BTN_CHANGED = ( BTN1_CHANGED | BTN2_CHANGED | BTN3_CHANGED | BTN4_CHANGED ) ;
   
   // If any button is pressed, toggle the button's current value    	 
   always @(posedge CLK, posedge RST)
     begin
	if (RST)
	  begin
	     BTN1_TOGGLE_STATUS <= 1'b0;
	     BTN2_TOGGLE_STATUS <= 1'b0;
	     BTN3_TOGGLE_STATUS <= 1'b0;
	     BTN4_TOGGLE_STATUS <= 1'b0;
	  end
	else
	  begin
	     if (BTN1_CHANGED)
	       BTN1_TOGGLE_STATUS <= ~(BTN1_TOGGLE_STATUS) ;
	     if (BTN2_CHANGED)
	       BTN2_TOGGLE_STATUS <= ~(BTN2_TOGGLE_STATUS) ;
	     if (BTN3_CHANGED)
	       BTN3_TOGGLE_STATUS <= ~(BTN3_TOGGLE_STATUS) ;
	     if (BTN4_CHANGED)
	       BTN4_TOGGLE_STATUS <= ~(BTN4_TOGGLE_STATUS) ;
	  end
     end
   
endmodule

// The clock divider to generate the LED_CLOCK and BTN_SAMPLE signals
module CLK_DIVIDER_3P3MHz (
   input        CLK_3P3MHz,
   output       LED_CLOCK ,
   output       BTN_SAMPLE,
   output       TC
);

   reg [19:0] COUNTER = 20'b0 ;

   always @(posedge CLK_3P3MHz)
      COUNTER <= COUNTER + 1;
   
   assign LED_CLOCK = COUNTER[17] ;

   assign BTN_SAMPLE = COUNTER[19] ;
   
   assign TC = (COUNTER == 20'b11111111111111111111) ;
   
endmodule

module Digilent_IOX (
    // -- Connections to Digilent Parallel Port (DPP) interface
    // -- Controlled by Digilent ADEPT 2 software and USB controller
    input ASTB ,      // Address strobe
    input DSTB ,      // Data strobe
    input WRITE ,     // Read/Write control
    inout [7:0] DB,   // Data bus, byte-wide
    output WAIT ,     // Wait control
    // --- Virtual I/O signals
    input [7:0] VLEDs ,           // 8 virtual LEDs on GUI, open circles
    input [23:0] VLightBar ,      // 24 virtual lights on GUI (8 green, 8 yellow, 8 red)
    output reg [15:0] VSwitches , // 16 virtual slide switches on GUI
    output reg [15:0] VButtons ,  // 16 virtual momentary pushbuttons on GUI
    input [31:0] FromFPGA ,       // 32-bit value (From FPGA on GUI)
    output reg [31:0] ToFPGA      // 32-bit value (To FPGA on GUI)
);

   reg [7:0] AddressRegister ; // Epp address
   reg [7:0] CommValidRegister = 8'b0;  // Communitation link confirmed by reading complement of value written to FPGA
   reg [7:0] busIOXinternal ; // Internal data bus
   
   // Assert WAIT signal whenever ASTB or DSTB are Low.  Maximum port speed. 
   assign WAIT = ( !ASTB | !DSTB ) ;

   // Control data direction to/from IOX interface
   // If WRITE = 1, then read value on busIOXinternal.  If WRITE = 0, set outputs to three-state (Hi-Z)
   assign DB = ( (WRITE) ? busIOXinternal : 8'bZZZZZZZZ ) ;

   // Read values from inside FPGA application and display on GUI
   always @(*)
   begin
      if (!ASTB)                               // When ASTB is Low
         busIOXinternal <= AddressRegister ;   // ... Read address register
      else if (AddressRegister == 8'h00)       // When address is 0x00
         busIOXinternal <= CommValidRegister ; // ... return the complement value written value to CommValidRegister
      else if (AddressRegister == 8'h01)       // When address is 0x01
         busIOXinternal <= VLEDs ;             // ... read value to be presented on virtual LEDs
      else if (AddressRegister == 8'h02)       // When address is 0x02
         busIOXinternal <= VLightBar[7:0] ;    // ... read value to be presented on right-most Light Bar (red lights) 
      else if (AddressRegister == 8'h03)       // When address is 0x03
         busIOXinternal <= VLightBar[15:8] ;   // ... read value to be presented on middle Light Bar (yellow lights) 
      else if (AddressRegister == 8'h04)       // When address is 0x04
         busIOXinternal <= VLightBar[23:16] ;  // ... read value to be presented on left-most Light Bar (green lights) 
      else if (AddressRegister == 8'h0d)       // When address is 0x0D
         busIOXinternal <= FromFPGA[7:0] ;     // ... read value to be presented in "From FPGA" text box, bits 7:0 
      else if (AddressRegister == 8'h0e)       // When address is 0x0E
         busIOXinternal <= FromFPGA[15:8] ;    // ... read value to be presented in "From FPGA" text box, bits 15:8 
      else if (AddressRegister == 8'h0f)       // When address is 0x0F
         busIOXinternal <= FromFPGA[23:16] ;   // ... read value to be presented in "From FPGA" text box, bits 23:16
      else if (AddressRegister == 8'h10)       // When address is 0x10
         busIOXinternal <= FromFPGA[31:24] ;   // ... read value to be presented in "From FPGA" text box, bits 31:24
     else
         busIOXinternal <= 8'b11111111 ;       // Otherwise, read all ones (or any value that looks like non data)
   end

   // EPP Address Register
   // If WRITE = 0, load Address Register at rising-edge of ASTB
   always @(posedge ASTB)
      if (!WRITE)
         AddressRegister <= DB; 

   // Write Various Registers based on settings from GUI controls
   // If WRITE = 0, load register selected by Address Register at rising-edge of DSTB
   always @(posedge DSTB)
      if (!WRITE)
      begin
         if (AddressRegister == 8'h00)         // When address is 0x00
            CommValidRegister <= ~DB ;         // ... Load Verification register with complement of value written
                                               // ... The GUI writes to this register to verify proper communication with target
         else if (AddressRegister == 8'h05)    // When address is 0x05
            VSwitches[7:0]  <= DB ;            // ... Load value from bottom set of slide switches in GUI
         else if (AddressRegister == 8'h06)    // When address is 0x06
            VSwitches[15:8] <= DB ;            // ... Load value from top set of slide switches in GUI
         else if (AddressRegister == 8'h07)    // When address is 0x07
            VButtons[7:0]   <= DB ;            // ... Load value from bottom set of pushbutton switches in GUI
         else if (AddressRegister == 8'h08)    // When address is 0x08
            VButtons[15:8]  <= DB ;            // ... Load value from top set of pushbutton switches in GUI
         else if (AddressRegister == 8'h09)    // When address is 0x09
            ToFPGA[7:0]  <= DB ;               // ... Load value from "To FPGA"  in GUI, bits 7:0
         else if (AddressRegister == 8'h0a)    // When address is 0x0A
            ToFPGA[15:8]  <= DB ;              // ... Load value from "To FPGA"  in GUI, bits 15:8
         else if (AddressRegister == 8'h0b)    // When address is 0x0B
            ToFPGA[23:16]  <= DB ;             // ... Load value from "To FPGA"  in GUI, bits 23:16
         else if (AddressRegister == 8'h0c)    // When address is 0x0C
            ToFPGA[31:24]  <= DB ;             // ... Load value from "To FPGA"  in GUI, bits 31:24
      end

endmodule

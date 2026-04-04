`timescale 1ns / 1ps

module iceblink40_example
(
 input 	     CLK_3P3_MHZ, // 3.3 MHz clock from LTC1799 oscillator (pin A9)
 inout 	     BTN1, // Connection to cap-sense button BTN1 (pin B22)
 inout 	     BTN2, // Connection to cap-sense button BTN2 (pin B21)
 inout 	     BTN3, // Connection to cap-sense button BTN2 (pin A27)
 inout 	     BTN4, // Connection to cap-sense button BTN3 (pin A26)
 output      LED1, // Drives LED LD2 (pin A29)
 output      LED2, // Drives LED LD3 (pin B20)
 output      LED3, // Drives LED LD4 (pin B19)
 output      LED4, // Drives LED LD5 (pin A25)
     // -- Digilent ADEPT 2 I/O Expander Debug Interface
 input 	     ASTB , // Address strobe 
 input 	     DSTB , // Data strobe
 input 	     WRITE , // Read/Write control
 inout [7:0] DB , // Data bus, byte-wide
 output      WAIT , // Wait signal
 output      SS_B  // SPI slave-select output
);     

   reg [23:0] COUNTER = 20'b0 ;
   
   //reg [3:0]  LEDR = 4'b1;

   wire       LED_CLK;
   wire       BTN_SAMPLE ; 

   wire [15:0] VSwitches;                   // 16 virtual slide switches controlled from the graphical interface (GUI)
   wire [15:0] VButtons;                    // 16 virtual pushbutton switches controlled from the graphical interface (GUI)               
   reg  [7:0]  VLEDs = 8'b0;                // 8 virtual LEDs controlled by FPGA logic and displayed on the graphical interface (GUI)      
   wire [31:0] ToFPGA;                      // 32-bit value written to the FPGA, specified via a textbox on the graphical interface (GUI)
   wire [31:0] FromFPGA;                    // 32-bit value provided by the FPGA and displayed in a textbox on the graphical interface (GUI)
   wire [23:0] VLightBar;                   // 24 virtual lights controlled by the FPGA (8 green, 8 yellow, 8 red)
                                              // ... Green = [23:16], Yellow = [15:8], Red = [7:0]

   
   wire       BTN1_TOGGLE_STATUS;
   wire       BTN2_TOGGLE_STATUS;
   wire       BTN3_TOGGLE_STATUS;
   wire       BTN4_TOGGLE_STATUS;

   wire       RST = 1'b0;

   // Create slower clock signals
   CLK_DIVIDER_3P3MHz CLK_DIV (
      .CLK_3P3MHz(CLK_3P3_MHZ),
      .LED_CLOCK(LED_CLK),
      .BTN_SAMPLE(BTN_SAMPLE),
      .TC(DIVIDER_TC)
   );

   assign SS_B = 1'b1 ;			      // Disable SPI Flash after configuration
   
   // Capacitive-sense button controller
   CAPSENSEBUTTONS BUTTONS (
      .BTN1(BTN1),
      .BTN2(BTN2),
      .BTN3(BTN3),
      .BTN4(BTN4),
      .BTN_SAMPLE(BTN_SAMPLE),
      .CLK(CLK_3P3_MHZ),
      .RST(RST),
      .ANY_BTN_CHANGED(ANY_BTN_CHANGED),
      .BTN1_TOGGLE_STATUS(BTN1_TOGGLE_STATUS),
      .BTN2_TOGGLE_STATUS(BTN2_TOGGLE_STATUS),
      .BTN3_TOGGLE_STATUS(BTN3_TOGGLE_STATUS),
      .BTN4_TOGGLE_STATUS(BTN4_TOGGLE_STATUS)
   );

   Digilent_IOX USB_DEBUG (
    .ASTB(ASTB) ,      // Address strobe
    .DSTB(DSTB) ,      // Data strobe
    .WRITE(WRITE) ,    // Read/Write control
    .DB(DB),           // Data bus, byte-wide
    .WAIT(WAIT) ,      // Wait control
    // --- Virtual I/O signals
    .VLEDs(VLEDs) ,  // 8 virtual LEDs on GUI, open circles
    .VLightBar(VLightBar) , // 24 virtual lights on GUI (8 green, 8 yellow, 8 read)
    .VSwitches(VSwitches) , // 16 virtual slide switches on GUI
    .VButtons(VButtons) ,   // 16 virtual momentary pushbuttons on GUI
    .FromFPGA(FromFPGA) ,   // 32-bit value (From FPGA on GUI)
    .ToFPGA(ToFPGA)         // 32-bit value (To FPGA on GUI)
);

   // ************ Assign Behaviour *****************
   
   // Assign LEDs to Button Toggle Status
   assign LED1 = BTN1_TOGGLE_STATUS;  
   assign LED2 = BTN2_TOGGLE_STATUS;   
   assign LED3 = BTN3_TOGGLE_STATUS; 
   assign LED4 = BTN4_TOGGLE_STATUS;

   always @(posedge CLK_3P3_MHZ)
     begin
	// Assign VLEDs low nibble to be same as actual LEDs.
	VLEDs[0] <= LED1;
	VLEDs[1] <= LED2;
	VLEDs[2] <= LED3;
	VLEDs[3] <= LED4;
	
	FromFPGA <= ToFPGA;

	// VLightBar bottom 16-bits follow VButtons,
	// unless equivalent VSwitch is active, 
	// in which case it is inverted.
	VLightBar[15:0] <= VButtons ^ VSwitches;
     end

   //assign RST = 1'b1;
   
endmodule // iceblink40_example





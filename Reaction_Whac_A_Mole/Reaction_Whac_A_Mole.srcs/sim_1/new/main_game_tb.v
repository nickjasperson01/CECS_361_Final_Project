`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/19/2025 05:08:58 PM
// Design Name: 
// Module Name: main_game_tb
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module main_game_tb( );
    wire [12:0] light_tb;
    reg [12:0] switch_tb;
    wire score_tb;
    reg clk_tb;
    
    main_game uut(.light(light_tb), .switch(switch_tb), .clk(clk_tb),.score(score_tb));
    
    always #10 clk_tb = ~clk_tb;  
      
    initial begin
        clk_tb=0;
        switch_tb=0;
        
       #100;
       
       #50 switch_tb = 13'b0000000000001;
       #50 switch_tb = 13'b0000000000010;
       #50 switch_tb = 0;
        
       #200;
       
    end
endmodule

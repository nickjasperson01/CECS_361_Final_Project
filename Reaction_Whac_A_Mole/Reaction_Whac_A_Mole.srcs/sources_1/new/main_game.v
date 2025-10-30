`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 10/19/2025 04:00:49 PM
// Design Name: 
// Module Name: main_game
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


module main_game(
    output reg [12:0] light,
    input [12:0] switch, 
    input clk,
    output reg [7:0] score,// to keep track of score
    output reg game_active,// overall game is active or not
    output reg round_active,// round is active or not
    output reg [5:0] time_remaining,// for current round
    output reg [5:0] game_time_left // whole game timer(30 seconds)
    );
     reg [12:0] random_num;//for lighting random light of 13
    reg [12:0] target_light;//whatever light got lit
    reg [3:0] counter;//for time light is lit up
    reg [5:0] timer;//time for seeing how long it took them to flip the correct switch
    reg waiting_for_input;//just to keep track of when light has been lit up and we are waiting for player to flip switch
    reg [31:0] game_timer;//overall game timer(30 S)
    
  
    parameter RESPONSE_TIME = 200000000;//play needs to hit switch in this amount of time(should be 2 seconds-we might change)
    parameter LIGHT_DURATION = 200000000;//same because we would want it to change after they missed their chance right?
    parameter GAME_DURATION = 3000000000; //30 seconds(pretty sure clock is 100MHz)
    
    initial begin
        random_num = 0;
        counter = 0;
        light = 0;
        score = 0;
        game_active = 0;
        round_active = 0;
        time_remaining = 0;
        timer = 0;
        waiting_for_input = 0;
        target_light = 0;
        game_timer = GAME_DURATION;
        game_time_left = 30;
    end
    
    //start game on first clock after reset
    initial begin
        #100;
        game_active = 1;
        game_timer = GAME_DURATION;
    end
    
    //overall game timer
    always @(posedge clk) begin
        if (game_active) begin
            if (game_timer > 0) begin
                game_timer <= game_timer - 1;
                game_time_left <= game_timer / 100000000; //to get seconds
            end else begin
                //game over
                game_active <= 0;
                round_active <= 0;
                light <= 0;
                waiting_for_input <= 0;
            end
        end
    end
    
    //random number generation and main timing logic
    always @(posedge clk) begin
        if (game_active) begin
            if (counter == 0 && game_timer > 0) begin
                //new random light
                random_num = $urandom_range(0, 12);
                counter <= LIGHT_DURATION; //start timer for how long that light will be on
                timer <= RESPONSE_TIME;    //start timer for how long play has to hit switch
                waiting_for_input <= 1;
                round_active <= 1;         //round is active
            end else if (counter > 0) begin
                counter <= counter - 1;//decrement time light is on counter
                
                
                if (waiting_for_input && timer > 0) begin
                    timer <= timer - 1;//decrement overall game timer
                end else if (waiting_for_input && timer == 0) begin//if the timer hit zero and we were still waiting for timer
                    waiting_for_input <= 0;
                    round_active <= 0;
                    counter <= 8; // Short pause before next round
                end
            end
            
            time_remaining <= timer; //update the output
        end
    end
    
    //lighting up random lights
    always @(posedge clk) begin
        if (game_active && waiting_for_input) begin
            case(random_num)
                0: light <= 13'b0000000000001;
                1: light <= 13'b0000000000010;
                2: light <= 13'b0000000000100;
                3: light <= 13'b0000000001000;
                4: light <= 13'b0000000010000;
                5: light <= 13'b0000000100000;
                6: light <= 13'b0000001000000;
                7: light <= 13'b0000010000000;
                8: light <= 13'b0000100000000;
                9: light <= 13'b0001000000000;
                10: light <= 13'b0010000000000;
                11: light <= 13'b0100000000000;
                12: light <= 13'b1000000000000;
                default: light <= 13'b0000000000000;
            endcase
            
            target_light <= light;//update the target light
        end else begin//game not active
            light <= 0;
        end
    end
    
    //scoring
    always @(posedge clk) begin
        if (game_active && waiting_for_input && timer > 0) begin
            if (switch == target_light && switch != 0) begin
                score <= score + 1;//score up
                waiting_for_input <= 0;//no longer waiting
                round_active <= 0;//next round
                counter <= 4;//tiny delay
            end
        end
    end
endmodule
    


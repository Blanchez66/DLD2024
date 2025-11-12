module beep_gameover (
    input clk,
    input [1:0] game_state,
    output reg beep
);

reg rst;
reg [31:0] count;
reg [19:0] freq_count;
reg [19:0] freq;
reg [7:0] count_400MS;

wire [19:0] duty;

initial begin
    rst = 0;
    beep = 0;
    count = 0;
    freq_count = 0;
    freq = 0;
    count_400MS = 0;
end

// Calculate the count for a 50% duty cycle
assign duty = freq >> 1'b1;

// Note period parameters
parameter TIME_400ms = 32'd40000000,
            C4 = 19'd381678,
            B4 = 19'd202428,
            A4 = 19'd227273, 
            D4 = 19'd378787,
            E4 = 19'd303030,
            F4 = 19'd286532,
            G4 = 19'd255101,
            C5 = 19'd191204,
            G_4 = 19'd240790,
            D5 = 19'd170358,
            E5 = 19'd151745;
            
//Asynchronously controls the reset signal 'rst' based on 'game_state' changes.
always @(game_state) begin
    if (game_state == 2'b10) begin
        rst = 0;
    end
    else begin
        rst = 1;
    end
end

// PWM Square Wave Generation: Generates the buzzer driving signal by comparing the frequency counter ('freq_count') with the duty cycle value ('duty').
always @(posedge clk or posedge rst) begin
    if (rst) begin
        beep <= 1'b0;
    end 
    else if (freq_count > duty) begin
        beep <= 1'b1;
    end 
    else begin
        beep <= 1'b0;
    end
end

// Music Beat Timer: Cyclically counts up to TIME_400ms to provide a fixed beat for the melody.
always @(posedge clk or posedge rst) begin
    if (rst) begin
        count <= 32'd0;
    end 
    else if (count == TIME_400ms) begin
        count <= 32'd0;
    end 
    else begin
        count <= count + 1'b1;
    end
end

// Melody Sequencer (Note Pointer): Increments at each beat (when count == TIME_400ms) to act as a pointer for note lookup.
always @(posedge clk or posedge rst) begin
    if (rst) begin
        count_400MS <= 8'd0;
    end 
    else if (count == TIME_400ms && count_400MS <= 8'd55) begin
        count_400MS <= count_400MS + 1'b1;
    end
end

// Audio Frequency Counter: Counts system clock cycles up to the current note's period value ('freq'), then resets.
always @(posedge clk or posedge rst) begin
    if (rst) begin
        freq_count <= 19'd0;
    end 
    else if (freq_count >= freq || count == TIME_400ms) begin
        freq_count <= 19'd0;
    end 
    else begin
        freq_count <= freq_count + 1'b1;
    end
end

// Pitch Lookup Table (LUT): Sets the current note's period value ('freq') by looking it up based on the sequencer's value ('count_400MS').
always @(posedge clk or posedge rst) begin
    if (rst) begin
        freq <= 19'd0;
    end 
    else begin
        case (count_400MS)
            7'd0: freq <= F4;
            7'd1: freq <= F4;
            7'd2: freq <= F4;
            7'd3: freq <= A4;
            7'd4: freq <= A4;
            7'd5: freq <= D4;
            7'd6: freq <= E4;
            7'd7: freq <= E4;
            7'd8: freq <= G4;
            7'd9: freq <= F4;
            7'd10: freq <= F4;
            7'd11: freq <= A4;
            7'd12: freq <= B4;
            7'd13: freq <= A4;
            7'd14: freq <= G_4;
            7'd15: freq <= B4;
            7'd16: freq <= B4;
            7'd17: freq <= 19'd0;
            7'd18: freq <= B4;
            7'd19: freq <= C5;
            7'd20: freq <= B4;
            7'd21: freq <= A4;
            7'd22: freq <= A4;
            7'd23: freq <= A4;
            7'd24: freq <= D5;
            7'd25: freq <= D5;
            7'd26: freq <= C5;
            7'd27: freq <= A4;
            7'd28: freq <= F4;
            7'd29: freq <= B4;
            7'd30: freq <= E4;
            7'd31: freq <= F4;
            7'd32: freq <= E4;
            7'd33: freq <= E4;
            7'd34: freq <= 19'd0;
            7'd35: freq <= F4;
            7'd36: freq <= F4;
            7'd37: freq <= B4;
            7'd38: freq <= B4;
            7'd39: freq <= B4;
            7'd40: freq <= A4;
            7'd41: freq <= A4;
            7'd42: freq <= A4;
            7'd43: freq <= D5;
            7'd44: freq <= C5;
            7'd45: freq <= C5;
            7'd46: freq <= D5;
            7'd47: freq <= E5;
            7'd48: freq <= C5;
            7'd49: freq <= A4;
            7'd50: freq <= E4;
            7'd51: freq <= B4;
            7'd52: freq <= C4;
            7'd53: freq <= D4;
            7'd54: freq <= D4;
            7'd55: freq <= D4;
            default: freq <= 19'd0; // Silence after the melody ends
        endcase
    end
end

endmodule
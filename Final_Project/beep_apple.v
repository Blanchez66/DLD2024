module beep_apple (
    input clk,
    input add,
    output reg beep
);

reg rst;
reg [23:0] timer;
reg [19:0] freq_count;
reg [19:0] freq;
reg [1:0] index;
reg add_d;

wire [19:0] duty;
wire add_rising_edge;

initial begin
    rst        = 1'b1;
    beep       = 1'b0;
    timer = 24'd0;
    freq_count = 19'd0;
    freq       = 19'd0;
    index = 2'd0;
    add_d      = 1'b0;
end

assign duty = freq >> 1'b1;

parameter NOTE_DURATION = 24'd5000000,
            C5 = 19'd191113,
            G5 = 19'd127551;

// Rising-edge detection logic for 'add' signal: add_rising_edge is high for one clock cycle when 'add' goes from 0 to 1         
assign add_rising_edge = add && !add_d;
always @(posedge clk) begin
    add_d <= add;
end

// Module State Machine Control: Switches the module between "idle" and "playing" states
always @(posedge clk) begin
    
    if (add_rising_edge) begin
        rst <= 0; 
    end else if (index == 2'd2) begin 
        rst <= 1; 
    end else if (rst == 0) begin
        rst <= 0;
    end
    
end

// Single Note Duration Timer: Resets after the note's playback time reaches NOTE_DURATION
always @(posedge clk or posedge rst) begin
    if (rst) begin
        timer <= 24'd0;
    end else if (timer >= NOTE_DURATION) begin
        timer <= 24'd0;
    end else begin
        timer <= timer + 1'b1;
    end
end

// Note Sequencer: Points to the next note after the current one finishes playing (when the timer ends)
always @(posedge clk or posedge rst) begin
    if (rst) begin
        index <= 2'd0;
    end else if (timer >= NOTE_DURATION) begin
        if (index < 2'd2) begin
            index <= index + 1'b1;
        end
    end
end

// Audio Frequency Counter: Counter used to generate the frequency for each note
always @(posedge clk or posedge rst) begin
    if (rst) begin
        freq_count <= 19'd0;
    end else if (freq_count >= freq || timer >= NOTE_DURATION) begin
        freq_count <= 19'd0;
    end else begin
        freq_count <= freq_count + 1'b1;
    end
end

// PWM Square Wave Generation: Generates the final signal to drive the buzzer
always @(posedge clk or posedge rst) begin
    if (rst) begin
        beep <= 1'b0;
    end else if (freq_count > duty) begin
        beep <= 1'b1;
    end else begin
        beep <= 1'b0;
    end
end

// Pitch Lookup Table (LUT): Sets the correct pitch period value ('freq') based on the sequencer's pointer ('index')
always @(posedge clk or posedge rst) begin
    if (rst) begin
        freq <= 19'd0;
    end else begin
        case (index)
            2'd0:    freq <= C5;
            2'd1:    freq <= G5;
        endcase
    end
end

endmodule
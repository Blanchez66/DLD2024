module ps2_dlc(
    input clk,
    input rst,
    input ps2_clk,
    input ps2_data,
    output reg [3:0] dir // up:0001, down:0010, left:0100, right:1000
);
    wire [8:0] data;

    // Instantiate the PS/2 receiver sub-module
    ps2 ps2(
        .clk(clk),
        .rst(rst),
        .ps2_clk(ps2_clk),
        .ps2_data(ps2_data),
        .data(data)
    );
    
    // PS/2 scan codes for extended arrow keys
    localparam KEY_UP    = 9'h175;
    localparam KEY_DOWN  = 9'h172;
    localparam KEY_LEFT  = 9'h16B;
    localparam KEY_RIGHT = 9'h174;

    // Direction output values
    localparam DIR_UP    = 4'b0001;
    localparam DIR_DOWN  = 4'b0010;
    localparam DIR_LEFT  = 4'b0100;
    localparam DIR_RIGHT = 4'b1000;

    // Internal registers for the 2-cycle stability check
    reg up_detected, down_detected, left_detected, right_detected;
    reg up_detected_d1, down_detected_d1, left_detected_d1, right_detected_d1;

    // Step 1: Detect if the current data matches a key code in this cycle
    always @(posedge clk) begin
        up_detected    <= (data == KEY_UP);
        down_detected  <= (data == KEY_DOWN);
        left_detected  <= (data == KEY_LEFT);
        right_detected <= (data == KEY_RIGHT);
    end

    // Step 2: Store the detection result from the previous cycle
    always @(posedge clk) begin
        up_detected_d1    <= up_detected;
        down_detected_d1  <= down_detected;
        left_detected_d1  <= left_detected;
        right_detected_d1 <= right_detected;
    end
    
    // Step 3: Update direction only when a key is detected for two consecutive cycles
    always @(posedge clk or negedge rst) begin
        if (!rst) begin
            dir <= DIR_RIGHT;
        end 
        else begin
            if (up_detected && up_detected_d1)
                dir <= DIR_UP;
            else if (down_detected && down_detected_d1)
                dir <= DIR_DOWN;
            else if (left_detected && left_detected_d1)
                dir <= DIR_LEFT;
            else if (right_detected && right_detected_d1)
                dir <= DIR_RIGHT;
        end
    end
endmodule
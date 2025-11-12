

module snake(
    input clk,
    input reset,
    input [3:0] BTN,
    input [2:0] SW,
    output reg [9:0] head_x,
    output reg [8:0] head_y,
    input [1:0] game_state,
    input add,
    input [4:0] score,
    output reg hit_wall,
    output reg hit_self,
    output reg [10*16-1:0] snake_x_bus,
    output reg [9*16-1:0] snake_y_bus,
    output reg [4:0] snake_len
);

// --- Parameters ---
localparam UP      = 4'b0001;
localparam DOWN    = 4'b0010;
localparam LEFT    = 4'b0100;
localparam RIGHT   = 4'b1000;

localparam MAX_X   = 10'd624;
localparam MAX_Y   = 9'd464;
localparam MIN_X   = 10'd16;
localparam MIN_Y   = 9'd16;

localparam STATE_START   = 2'b00;
localparam STATE_PAUSE   = 2'b01;
localparam STATE_OVER    = 2'b10;
localparam STATE_PLAYING = 2'b11;

// --- Registers ---
reg [9:0] node_x [0:15];
reg [8:0] node_y [0:15];
reg [4:0] length;
reg [31:0] counter;
reg [31:0] speed;
reg [3:0] direction;

// **FIX**: Declarations for temporary variables moved here
reg [9:0] next_head_x;
reg [8:0] next_head_y;
reg       next_hit_wall;
reg       next_hit_self;

integer i, j; // For loops

// --- Logic ---

// Speed control based on switches
always @(posedge clk) begin
    if (reset) begin
        speed <= 32'd15000000;
    end else begin
        case (SW[2:0])
            3'b001:  speed <= 32'd7000000;
            3'b010:  speed <= 32'd10000000;
            3'b100:  speed <= 32'd15000000;
            default: speed <= 32'd15000000;
        endcase
    end
end

// Direction control based on buttons
always @(posedge clk) begin
    if (reset || game_state == STATE_START) begin
        direction <= RIGHT;
    end else if (game_state == STATE_PLAYING) begin
        case (BTN)
            UP:    if (direction != DOWN)  direction <= UP;
            DOWN:  if (direction != UP)    direction <= DOWN;
            LEFT:  if (direction != RIGHT) direction <= LEFT;
            RIGHT: if (direction != LEFT)  direction <= RIGHT;
            default: direction <= direction;
        endcase
    end
end
reg add_prev;
// Main snake logic: movement, collision, and growth
always @(posedge clk) begin
    if (reset || game_state == STATE_START) begin
        length <= 5'd3;
        counter <= 32'b0;
        hit_wall <= 1'b0;
        hit_self <= 1'b0;
        node_x[0] <= 10'd160; node_y[0] <= 9'd32;
        node_x[1] <= 10'd144; node_y[1] <= 9'd32;
        node_x[2] <= 10'd128; node_y[2] <= 9'd32;
        for (i = 3; i < 16; i = i + 1) begin
            node_x[i] <= 10'd0;
            node_y[i] <= 9'd0;
        end
    end else if (game_state == STATE_PLAYING) begin
        if (counter < speed) begin
            counter <= counter + 1;
            add_prev<=(add==0)?add_prev:1;
        end else begin
            counter <= 32'b0;

            // Pre-calculate next head position
            // **FIX**: Declarations were removed from here
            next_head_x = node_x[0];
            next_head_y = node_y[0];
            case (direction)
                UP:    next_head_y = node_y[0] - 16;
                DOWN:  next_head_y = node_y[0] + 16;
                LEFT:  next_head_x = node_x[0] - 16;
                RIGHT: next_head_x = node_x[0] + 16;
            endcase

            // Collision Detection
            // **FIX**: Declarations were removed from here
            next_hit_wall = (next_head_x >= MAX_X) || (next_head_x < MIN_X) ||
                            (next_head_y >= MAX_Y) || (next_head_y < MIN_Y);
            next_hit_self = 1'b0;
            for (i = 0; i < length; i = i + 1) begin
                if (next_head_x == node_x[i] && next_head_y == node_y[i]) begin
                    next_hit_self = 1'b1;
                end
            end
            
            hit_wall <= next_hit_wall;
            hit_self <= next_hit_self;

            // Movement and Growth
            if (!next_hit_wall && !next_hit_self) begin
                for (j = 16; j > 0; j = j - 1) begin
                    node_x[j] <= node_x[j-1];
                    node_y[j] <= node_y[j-1];
                end
                
                node_x[0] <= next_head_x;
                node_y[0] <= next_head_y;

                if (add_prev && length < 16) begin
                    length <= length + 1;
                end
                add_prev<=0;
            end
        end
    end
end

// Assign outputs based on internal state registers
always @(posedge clk) begin
    head_x <= node_x[0];
    head_y <= node_y[0];
    snake_len <= length;
end

// Bus generation for display
always @(posedge clk) begin
    for (i = 0; i < 16; i = i + 1) begin
        if (i < length) begin
            snake_x_bus[i*10 +: 10] <= node_x[i];
            snake_y_bus[i*9  +: 9 ] <= node_y[i];
        end else begin
            snake_x_bus[i*10 +: 10] <= 10'd0;
            snake_y_bus[i*9  +: 9 ] <= 9'd0;
        end
    end
end

endmodule
module game(
    input clk,
    input reset, 
    input [3:0] BTN,
    input [2:0] SW,
    input re,
    input pause,
    input hit_wall,
    input hit_self,
    output reg [1:0] game_state
);

    // 状态编码
    localparam STATE_START   = 2'b00;
    localparam STATE_PAUSE   = 2'b01;
    localparam STATE_OVER    = 2'b10;
    localparam STATE_PLAYING = 2'b11;

    reg [1:0] next_state;


    always @(posedge clk ) begin
        if (reset)
            game_state <= STATE_START;
        else
            game_state <= next_state;
    end

    //==============================
    // 状态转移逻辑（组合逻辑部分）
    //==============================
    always @(*) begin
        case (game_state)
            STATE_START: begin
                if (SW[0] || SW[1] || SW[2])
                    next_state = STATE_PLAYING;
                else
                    next_state = STATE_START;
            end

            STATE_PAUSE: begin
                if (re)
                    next_state = STATE_PLAYING;
                else
                    next_state = STATE_PAUSE;
            end

            STATE_PLAYING: begin
                if (hit_wall || hit_self)
                    next_state = STATE_OVER;
                else begin
                    if (pause == 1) 
                        next_state= STATE_PAUSE;
                    else 
                        next_state = STATE_PLAYING;
                    end;
            end

            STATE_OVER: begin
                if (re)
                    next_state = STATE_START;
                else
                    next_state = STATE_OVER;
            end

        default: begin
            next_state = STATE_START;
        end
        endcase
    end

endmodule
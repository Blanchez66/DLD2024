module top(
    input clk,
    input reset,
    input [2:0] SW,
    input [3:0] BTN,
    input ps2_clk,
    input ps2_data,
    input re,
    input pause,
    output [3:0] R,
    output [3:0] G,
    output [3:0] B,
    output HS,
    output VS,
    output [3:0] AN,
    output [7:0] SEGMENT,
    output beep
);
    wire [11:0] score;
    wire [11:0] highestScore;
    wire vga_clk;
    wire re;
    wire pause;
    wire [1:0] game_state;
    wire [9:0] head_x;
    wire [8:0] head_y;
    wire [10*16-1:0] snake_x_bus;
    wire [9*16-1:0] snake_y_bus;
    wire [4:0] snake_len;
    wire [9:0] apple_x;
    wire [8:0] apple_y;
    wire add;
    wire hit_wall;
    wire hit_self;

    wire [11:0] rgb_out;
    wire [3:0] dir;
    wire [9:0] col_addr;
    wire [8:0] row_addr;
    wire rdn;
    clk_gen c0(
        .clk(clk),
        .vga_clk(vga_clk)
    );
    DispNum dispnum_inst (
        .clk(clk),
        .reset(reset),
        .highest_score(highestScore),
        .score(score),
        .AN(AN),
        .SEG(SEGMENT)
    );
    
    scores scores_inst (
        .clk(clk),
        .reset(reset),
        .add(add),
        .game_state(game_state),
        .score(score)
    );
    highest_score_ctrl  highest_score_ctrl_inst (
    .clk(clk),
    .reset(reset),
    .score(score),
    .highestScore(highestScore)
  );
    game game_inst (
        .clk(clk),
        .reset(reset),
        .BTN(dir),
        .SW(SW),
        .re(re),
        .pause(pause),
        .hit_wall(hit_wall),
        .hit_self(hit_self),
        .game_state(game_state)
    );
    snake  snake_inst (
        .clk(clk),
        .reset(reset),
        .BTN(dir),
        .SW(SW),
        .head_x(head_x),
        .head_y(head_y),
        .game_state(game_state),
        .add(add),
        .hit_wall(hit_wall),
        .hit_self(hit_self),
        .snake_x_bus(snake_x_bus),
        .snake_y_bus(snake_y_bus),
        .score(score),
        .snake_len(snake_len)
    );

    apple apple_inst (
        .clk(clk),
        .reset(reset),
        .snake_x(head_x),
        .snake_y(head_y),
        .apple_x(apple_x),
        .apple_y(apple_y),
        .add(add)
    );


    vga_ctrl vgac (
        .clk(vga_clk),
        .rst(reset),
        .Din({rgb_out[3:0],rgb_out[7:4],rgb_out[11:8]}),
        .row(row_addr),
        .col(col_addr),
        .R(R),.G(G),.B(B),
        .HS(HS),.VS(VS),
        .rdn(rdn)
    );
    vga_display vgas (
           .node_x(col_addr),
           .node_y(row_addr),
           .snake_x_bus(snake_x_bus),
           .snake_y_bus(snake_y_bus),
           .head_x(head_x),
           .head_y(head_y),
           .apple_x(apple_x),
           .apple_y(apple_y),
           .clk(clk),
           .game_state(game_state),
           .rgb_out(rgb_out)
           //reset waiting for input
    );
    top_beep b0 (
        .clk(clk),
        .game_state(game_state),
        .add(add),
        .beep(beep)
    );
    ps2_dlc u_ps2_dlc (
        .clk(clk),
        .rst(~reset),
        .ps2_clk(ps2_clk),
        .ps2_data(ps2_data),
        .dir(dir)
    );
endmodule
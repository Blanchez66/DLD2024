module top_beep(
    input clk,
    input [1:0] game_state,
    input add,
    output reg beep
    );

    wire b_apple;
    wire b_over;

    initial begin
        beep = 1'b0;
    end

    beep_apple bp_apple(.clk(clk), .add(add), .beep(b_apple));
    beep_gameover bp_over(.clk(clk), .game_state(game_state), .beep(b_over));

// Audio output selection logic (Synchronous MUX)
    always @(posedge clk) begin
        if (game_state == 2'b11) begin
            beep = b_apple;
        end else if (game_state == 2'b10) begin
            beep = b_over;
        end
    end
endmodule
module apple (
    input clk,
    input reset, 
    input [9:0] snake_x,
    input [8:0] snake_y,
    output reg [9:0] apple_x,
    output reg [8:0] apple_y,
    output reg add
);
    reg [15:0] lfsr;
    reg [9:0] random_x;
    reg [8:0] random_y;

    // α���������
    always @(posedge clk) begin
        if (reset) begin
            lfsr <= 16'hACE1;
        end else begin
            lfsr <= {lfsr[14:0], lfsr[15] ^ lfsr[13] ^ lfsr[12] ^ lfsr[10]};
            random_x <= lfsr[9:0];
            random_y <= lfsr[15:7];
        end
    end

    // ƻ���߼�
    always @(posedge clk) begin
        if (reset) begin
            apple_x <= 10'd96;
            apple_y <= 9'd96;
            add <= 1'b0;
        end else if (snake_x == apple_x && snake_y == apple_y) begin
            apple_x <= ((random_x % 38)+1) << 4;
            apple_y <= ((random_y % 28)+1) << 4;
            add <= 1'b1;
        end else begin
            add <= 1'b0;
        end
    end
endmodule

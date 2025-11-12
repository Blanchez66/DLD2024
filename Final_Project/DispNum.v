module DispNum (
    input clk,
    input reset,
    input [7:0] highest_score,
    input [7:0] score,
    output reg [3:0] AN,
    output reg [7:0] SEG
);

    reg [3:0] digit;
    reg [1:0] scan_cnt = 0;
    reg [15:0] div_cnt = 0;
    wire enable = (div_cnt == 0);
    always @(posedge clk or posedge reset) begin
        if (reset)
            div_cnt <= 0;
        else
            div_cnt <= div_cnt + 1;
    end

    always @(posedge clk or posedge reset) begin
        if (reset)
            scan_cnt <= 0;
        else if (enable)
            scan_cnt <= scan_cnt + 1;
    end

    wire [3:0] high_ten = highest_score / 10;
    wire [3:0] high_one = highest_score % 10;
    wire [3:0] score_ten  = score / 10;
    wire [3:0] score_one  = score % 10;

    always @(*) begin
        case (scan_cnt)
            2'b00: begin AN = 4'b1110; digit = score_one; end
            2'b01: begin AN = 4'b1101; digit = score_ten; end
            2'b10: begin AN = 4'b1011; digit = high_one; end
            2'b11: begin AN = 4'b0111; digit = high_ten; end
        endcase
    end

    always @(*) begin
        case (digit)
            4'd0: SEG = 8'b11000000;
            4'd1: SEG = 8'b11111001;
            4'd2: SEG = 8'b10100100;
            4'd3: SEG = 8'b10110000;
            4'd4: SEG = 8'b10011001;
            4'd5: SEG = 8'b10010010;
            4'd6: SEG = 8'b10000010;
            4'd7: SEG = 8'b11111000;
            4'd8: SEG = 8'b10000000;
            4'd9: SEG = 8'b10010000;
            default: SEG = 8'b11111111;
        endcase
    end

endmodule
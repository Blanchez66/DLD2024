`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/06/08 22:27:51
// Design Name: 
// Module Name: highestScore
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

module highest_score_ctrl (
    input wire clk,
    input wire reset,             // 原始机械按键输入
    input wire [11:0] score,      // 当前分数
    output reg [11:0] highestScore  // 输出最高分
);


    // highestScore 更新逻辑
    always @(posedge clk) begin
        if (reset)
            highestScore <= 12'd0;
        else if (score > highestScore)
            highestScore <= score;
    end

endmodule
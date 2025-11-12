// scores.v (Rewritten for rising-edge detection)
module scores (
    input clk,
    input reset,    // Asynchronous reset
    input add,   
    input [2:0] game_state,   // Signal to trigger a score increase
    output reg [11:0] score
);

    // Register to store the previous state of the 'add' signal for edge detection
    reg add_prev;

    // This block continuously captures the state of 'add' into 'add_prev'.
    // This creates a one-cycle delayed version of the 'add' signal,
    // which is necessary to compare the current state with the previous one.
    always @(posedge clk ) begin
        if (reset) begin
            add_prev <= 1'b0;
        end else begin
            add_prev <= add;
        end
    end

    // Main scoring logic, also with an asynchronous reset.
    // The score now only increments on the rising edge of 'add'.
    always @(posedge clk ) begin
        if (reset || game_state ==2'b10) begin
            score <= 12'd0;
        // The rising edge condition:
        // 'add' is high now AND 'add_prev' (the value from the last cycle) was low.
        end else if (add && !add_prev) begin
            if (score < 12'hFFF) begin // Check against max score (4095)
                score <= score + 1;    // Increment score only once per rising edge
            end
        end
    end

endmodule